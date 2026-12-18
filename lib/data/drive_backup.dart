/// Backup to the user's Google Drive.
///
/// Every recipe becomes a normal Google Doc in the "Кухтик" folder, so it can
/// be read on any device without the app. Next to them lies
/// `kuhtyk-backup.json`, which the app uses to restore everything on a new
/// phone. The app only asks for the `drive.file` scope: it sees just the files
/// it created itself, nothing else on the user's Drive.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

import '../config.dart';
import '../logic/categories.dart';
import '../logic/units.dart';
import '../models/recipe.dart';
import 'recipe_store.dart';

class _AuthClient extends http.BaseClient {
  _AuthClient(this._headers);
  final Map<String, String> _headers;
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

class DriveBackup extends ChangeNotifier {
  DriveBackup(this.store) {
    store.onChanged = _scheduleAuto;
  }

  final RecipeStore store;

  static const _scopes = [drive.DriveApi.driveFileScope];
  static const _enabledKey = 'drive_enabled';
  static const _lastKey = 'drive_last_backup';
  static const _filesKey = 'drive_files'; // recipeId -> {f: fileId, u: updatedAt}
  static const _folderKey = 'drive_folder';
  static const _jsonKey = 'drive_json';
  static const folderName = 'Кухтик';
  static const backupFileName = 'kuhtyk-backup.json';

  bool _initialized = false;
  bool busy = false;
  String? lastError;
  Timer? _debounce;

  bool get supported => !kIsWeb;
  bool get enabled => store.prefs.getBool(_enabledKey) ?? false;
  DateTime? get lastBackup => DateTime.tryParse(store.prefs.getString(_lastKey) ?? '');
  String? get folderId => store.prefs.getString(_folderKey);
  String? get folderUrl => folderId == null ? null : 'https://drive.google.com/drive/folders/$folderId';

  Future<void> _init() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: kGoogleServerClientId.isEmpty ? null : kGoogleServerClientId,
    );
    _initialized = true;
  }

  Future<drive.DriveApi?> _api({required bool interactive}) async {
    await _init();
    final headers = await GoogleSignIn.instance.authorizationClient
        .authorizationHeaders(_scopes, promptIfNecessary: interactive);
    if (headers == null) return null;
    return drive.DriveApi(_AuthClient(headers));
  }

  /// Turns backup on: asks for Drive access and makes the first copy.
  Future<bool> connect() async {
    if (!supported) return false;
    try {
      final api = await _api(interactive: true);
      if (api == null) return false;
      await store.prefs.setBool(_enabledKey, true);
      notifyListeners();
      await backupNow(api: api);
      return lastError == null;
    } on GoogleSignInException catch (e) {
      lastError = e.code == GoogleSignInExceptionCode.canceled
          ? 'Вхід скасовано'
          : 'Не вдалося увійти в Google (${e.code.name})';
      notifyListeners();
      return false;
    } catch (e) {
      lastError = 'Не вдалося підключити Google Диск';
      debugPrint('Drive connect: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> disconnect() async {
    await store.prefs.setBool(_enabledKey, false);
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (_) {}
    notifyListeners();
  }

  void _scheduleAuto() {
    if (!enabled || !supported) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 4), () => backupNow());
  }

  Map<String, dynamic> get _files =>
      Map<String, dynamic>.from(jsonDecode(store.prefs.getString(_filesKey) ?? '{}') as Map);

  Future<String> _ensureFolder(drive.DriveApi api) async {
    final known = folderId;
    if (known != null) {
      try {
        final f = await api.files.get(known, $fields: 'id,trashed') as drive.File;
        if (f.trashed != true) return known;
      } catch (_) {}
    }
    final found = await api.files.list(
      q: "mimeType='application/vnd.google-apps.folder' and name='$folderName' and trashed=false",
      $fields: 'files(id)',
      spaces: 'drive',
    );
    final id = found.files?.isNotEmpty == true
        ? found.files!.first.id!
        : (await api.files.create(drive.File(
            name: folderName,
            mimeType: 'application/vnd.google-apps.folder',
          ))).id!;
    await store.prefs.setString(_folderKey, id);
    return id;
  }

  Future<void> backupNow({drive.DriveApi? api}) async {
    if (busy || !supported) return;
    busy = true;
    lastError = null;
    notifyListeners();
    try {
      api ??= await _api(interactive: false);
      if (api == null) {
        lastError = 'Потрібно знову увійти в Google';
        return;
      }
      final folder = await _ensureFolder(api);
      final files = _files;

      for (final r in store.recipes) {
        final known = files[r.id] as Map?;
        if (known != null && known['u'] == r.updatedAt.toIso8601String()) continue;
        final media = drive.Media(
          Stream.value(utf8.encode(recipeToHtml(r))),
          null,
          contentType: 'text/html',
        );
        String? fileId = known?['f'] as String?;
        if (fileId != null) {
          try {
            await api.files.update(drive.File(name: r.title), fileId, uploadMedia: media);
          } catch (_) {
            fileId = null;
          }
        }
        if (fileId == null) {
          final created = await api.files.create(
            drive.File(
              name: r.title,
              parents: [folder],
              mimeType: 'application/vnd.google-apps.document',
              appProperties: {'kuhtykId': r.id},
            ),
            uploadMedia: drive.Media(
              Stream.value(utf8.encode(recipeToHtml(r))),
              null,
              contentType: 'text/html',
            ),
          );
          fileId = created.id;
        }
        files[r.id] = {'f': fileId, 'u': r.updatedAt.toIso8601String()};
      }

      // Recipes deleted in the app go to the Drive trash (restorable there).
      final ids = store.recipes.map((r) => r.id).toSet();
      for (final gone in files.keys.where((k) => !ids.contains(k)).toList()) {
        final f = (files[gone] as Map)['f'] as String?;
        if (f != null) {
          try {
            await api.files.update(drive.File(trashed: true), f);
          } catch (_) {}
        }
        files.remove(gone);
      }

      // The machine-readable copy for restoring.
      final jsonMedia = drive.Media(
        Stream.value(utf8.encode(store.exportJson())),
        null,
        contentType: 'application/json',
      );
      var jsonId = store.prefs.getString(_jsonKey);
      if (jsonId != null) {
        try {
          await api.files.update(drive.File(), jsonId, uploadMedia: jsonMedia);
        } catch (_) {
          jsonId = null;
        }
      }
      if (jsonId == null) {
        final created = await api.files.create(
          drive.File(name: backupFileName, parents: [folder], mimeType: 'application/json'),
          uploadMedia: drive.Media(
            Stream.value(utf8.encode(store.exportJson())),
            null,
            contentType: 'application/json',
          ),
        );
        await store.prefs.setString(_jsonKey, created.id!);
      }

      await store.prefs.setString(_filesKey, jsonEncode(files));
      await store.prefs.setString(_lastKey, DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Drive backup: $e');
      lastError = 'Не вдалося зберегти копію. Перевір інтернет.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Restores recipes from the Drive copy. Returns how many were added or updated.
  Future<int?> restore() async {
    if (!supported) return null;
    busy = true;
    lastError = null;
    notifyListeners();
    try {
      final api = await _api(interactive: true);
      if (api == null) return null;
      final found = await api.files.list(
        q: "name='$backupFileName' and trashed=false",
        orderBy: 'modifiedTime desc',
        $fields: 'files(id)',
        spaces: 'drive',
      );
      if (found.files == null || found.files!.isEmpty) {
        lastError = 'На Диску ще немає копії Кухтика';
        return 0;
      }
      final id = found.files!.first.id!;
      final media = await api.files.get(id, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
      final bytes = <int>[];
      await for (final chunk in media.stream) {
        bytes.addAll(chunk);
      }
      final recipes = RecipeStore.parseExport(utf8.decode(bytes));
      await store.prefs.setString(_jsonKey, id);
      await store.prefs.setBool(_enabledKey, true);
      return await store.mergeAll(recipes);
    } catch (e) {
      debugPrint('Drive restore: $e');
      lastError = 'Не вдалося відновити з Диску';
      return null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

String _esc(String s) => const HtmlEscape().convert(s);

/// A readable document for Google Docs: both grams and spoons are written,
/// so it is handy even without the app.
String recipeToHtml(Recipe r) {
  final b = StringBuffer()
    ..write('<html><head><meta charset="utf-8"></head><body style="font-family:Arial">')
    ..write('<h1 style="color:#D63A17">${_esc(r.title)}</h1>');
  final meta = [
    ...r.categories.map((c) => categoriesById[c]?.title).whereType<String>(),
    if (r.time != null) r.time!,
    if (r.servings != null) '${r.servings} порц.',
    if (r.author != null) 'Автор: ${r.author}',
    if (r.receivedFrom != null) 'Від: ${r.receivedFrom}',
  ];
  if (meta.isNotEmpty) b.write('<p style="color:#5C4A3D">${_esc(meta.join(' · '))}</p>');
  b.write('<h2>Інгредієнти</h2><ul>');
  for (final i in r.ingredients) {
    if (i.isHeader) {
      b.write('</ul><h3>${_esc(i.name)}</h3><ul>');
      continue;
    }
    final g = displayAmount(i, UnitMode.grams);
    final s = displayAmount(i, UnitMode.spoons);
    var line = '<b>${_esc(i.name)}</b>';
    if (g != null) line += ' — ${_esc(g.toString())}';
    if (s != null && g != null && s.text != g.text) line += ' <i>(${_esc(s.toString())})</i>';
    if (i.note != null && i.amount != null) line += ', ${_esc(i.note!)}';
    b.write('<li>$line</li>');
  }
  b.write('</ul>');
  if (r.steps.isNotEmpty) {
    b.write('<h2>Приготування</h2><ol>');
    for (final s in r.steps) {
      b.write('<li>${_esc(s)}</li>');
    }
    b.write('</ol>');
  }
  if (r.notes != null) b.write('<h2>Поради</h2><p>${_esc(r.notes!).replaceAll('\n', '<br>')}</p>');
  b.write('<p style="color:#9a8a7d;font-size:9pt">Збережено з додатку Кухтик · ${r.updatedAt.toIso8601String().substring(0, 10)}</p>');
  b.write('</body></html>');
  return b.toString();
}

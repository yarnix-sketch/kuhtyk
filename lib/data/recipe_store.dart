/// Local storage of recipes and settings on the device.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart' show ChangeNotifier, VoidCallback, debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../logic/categories.dart';
import '../logic/parser.dart';
import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore(this._prefs) {
    _load();
  }

  static const _recipesKey = 'recipes_v1';
  static const _nameKey = 'my_name';
  static const _seenKey = 'seen_intro';

  final SharedPreferences _prefs;
  final List<Recipe> _recipes = [];

  /// Called after every change, used for automatic Google Drive backups.
  VoidCallback? onChanged;

  static Future<RecipeStore> open() async =>
      RecipeStore(await SharedPreferences.getInstance());

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  /// Your own recipes plus accepted ones from friends, newest first.
  List<Recipe> get sorted {
    final list = [..._recipes]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<Recipe> get fromFriends => sorted.where((r) => r.isFromFriend).toList();

  String? get myName => _prefs.getString(_nameKey);
  Future<void> setMyName(String name) async {
    await _prefs.setString(_nameKey, name.trim());
    notifyListeners();
  }

  bool get seenIntro => _prefs.getBool(_seenKey) ?? false;
  Future<void> markIntroSeen() => _prefs.setBool(_seenKey, true);

  SharedPreferences get prefs => _prefs;

  Recipe? byId(String id) {
    for (final r in _recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Categories that have at least one recipe, with counts, in base order.
  List<(Category, int)> get usedCategories {
    final counts = <String, int>{};
    for (final r in _recipes) {
      for (final c in r.categories) {
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    return [
      for (final c in allCategories)
        if ((counts[c.id] ?? 0) > 0) (c, counts[c.id]!),
    ];
  }

  void _load() {
    final raw = _prefs.getString(_recipesKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      _recipes
        ..clear()
        ..addAll(list.map((e) => Recipe.fromJson(Map<String, dynamic>.from(e as Map))));
    } catch (e) {
      debugPrint('Could not read recipes: $e');
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_recipesKey, jsonEncode(_recipes.map((r) => r.toJson()).toList()));
    notifyListeners();
    onChanged?.call();
  }

  String newId() => const Uuid().v4();

  Recipe fromParsed(ParsedRecipe p, {String? id, DateTime? createdAt, String? receivedFrom}) {
    final now = DateTime.now();
    return Recipe(
      id: id ?? newId(),
      title: p.title,
      ingredients: p.ingredients,
      steps: p.steps,
      categories: p.categories,
      servings: p.servings,
      time: p.time,
      notes: p.notes,
      author: p.author,
      receivedFrom: receivedFrom,
      illustration: p.illustration,
      createdAt: createdAt ?? now,
      updatedAt: now,
    );
  }

  Future<void> upsert(Recipe recipe) async {
    final i = _recipes.indexWhere((r) => r.id == recipe.id);
    if (i >= 0) {
      _recipes[i] = recipe;
    } else {
      _recipes.add(recipe);
    }
    await _save();
  }

  Future<void> delete(String id) async {
    _recipes.removeWhere((r) => r.id == id);
    await _save();
  }

  /// Merges recipes from a backup: newer versions win, nothing is deleted.
  Future<int> mergeAll(List<Recipe> incoming) async {
    var changed = 0;
    for (final r in incoming) {
      final i = _recipes.indexWhere((x) => x.id == r.id);
      if (i < 0) {
        _recipes.add(r);
        changed++;
      } else if (r.updatedAt.isAfter(_recipes[i].updatedAt)) {
        _recipes[i] = r;
        changed++;
      }
    }
    if (changed > 0) await _save();
    return changed;
  }

  String exportJson() => const JsonEncoder.withIndent(' ').convert({
        'app': 'kuhtyk',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'recipes': _recipes.map((r) => r.toJson()).toList(),
      });

  static List<Recipe> parseExport(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    return (data['recipes'] as List)
        .map((e) => Recipe.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

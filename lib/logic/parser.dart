/// Turns free recipe text (pasted from a chat, a note or a website) into a
/// structured [Recipe].
library;

import '../models/recipe.dart';
import 'categories.dart';
import 'illustration_picker.dart';
import 'units.dart';

class ParsedRecipe {
  ParsedRecipe({
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.categories,
    required this.illustration,
    this.servings,
    this.time,
    this.notes,
    this.author,
  });

  final String title;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final Set<String> categories;
  final String illustration;
  final int? servings;
  final String? time;
  final String? notes;
  final String? author;
}

enum _Section { none, ingredients, steps, notes }

final _bullet = RegExp(r'^\s*(?:[-–—•*·▪●◦+✓✔►▶]+|\d{1,2}\s*[.)]|крок\s*\d+\s*[:.)]?)\s*',
    caseSensitive: false, unicode: true);
final _numbered = RegExp(r'^\s*(?:\d{1,2}\s*[.)]|крок\s*\d+)', caseSensitive: false, unicode: true);
final _ingredientHeader = RegExp(
    r'^(інгредієнти|інгрідієнти|інгредієнт|продукти|склад|нам знадобиться|вам знадобиться|знадобиться|потрібно|що потрібно|що треба|треба|ingredients)(?![а-яґєіїa-z])',
    caseSensitive: false,
    unicode: true);
final _stepsHeader = RegExp(
    r'^(приготування|спосіб приготування|як готувати|як приготувати|готуємо|кроки|процес|інструкція|рецепт приготування|method|instructions|directions)',
    caseSensitive: false,
    unicode: true);
final _notesHeader = RegExp(r'^(порада|поради|примітка|примітки|нотатки|нотатка|секрет|лайфхак|подача|важливо)',
    caseSensitive: false, unicode: true);
final _meta = RegExp(
    r'^(час приготування|час|порцій|порції|кількість порцій|вихід|кухня|автор|від кого|рецепт від)\s*[:\-–—]\s*(.+)$',
    caseSensitive: false,
    unicode: true);
final _number = RegExp(
    r'(\d+\s+\d+/\d+|\d+/\d+|\d+[½¼¾⅓⅔]|\d+(?:[.,]\d+)?|[½¼¾⅓⅔⅛])(?:\s*[-–—]\s*(\d+(?:[.,]\d+)?))?',
    unicode: true);
final _toTaste = RegExp(
    r'(за смаком|до смаку|по смаку|на смак|за бажанням|для подачі|для смаження|для змащування|для обсипки|скільки візьме|на око)',
    caseSensitive: false,
    unicode: true);
final _letter = RegExp(r"[a-zа-яґєіїё'ʼ]", caseSensitive: false, unicode: true);
final _servingsInText = RegExp(r'(?:на\s+)?(\d+)\s*(?:порці[йяї]|персон|осіб|людей)', caseSensitive: false, unicode: true);

const _wordNumbers = <String, double>{
  'півтори': 1.5,
  'півтора': 1.5,
  'пів': 0.5,
  'половина': 0.5,
  'половинка': 0.5,
  'одна': 1,
  'один': 1,
  'одну': 1,
  'два': 2,
  'дві': 2,
  'три': 3,
  'чотири': 4,
  "п'ять": 5,
  'пʼять': 5,
};

double? _parseNumber(String s) {
  s = s.trim().replaceAll(',', '.');
  const vulgar = {'½': 0.5, '¼': 0.25, '¾': 0.75, '⅓': 1 / 3, '⅔': 2 / 3, '⅛': 0.125};
  if (vulgar.containsKey(s)) return vulgar[s];
  final mixedVulgar = RegExp(r'^(\d+)([½¼¾⅓⅔])$').firstMatch(s);
  if (mixedVulgar != null) {
    return double.parse(mixedVulgar.group(1)!) + vulgar[mixedVulgar.group(2)!]!;
  }
  final mixed = RegExp(r'^(\d+)\s+(\d+)/(\d+)$').firstMatch(s);
  if (mixed != null) {
    return double.parse(mixed.group(1)!) +
        double.parse(mixed.group(2)!) / double.parse(mixed.group(3)!);
  }
  final frac = RegExp(r'^(\d+)/(\d+)$').firstMatch(s);
  if (frac != null) {
    final d = double.parse(frac.group(2)!);
    return d == 0 ? null : double.parse(frac.group(1)!) / d;
  }
  return double.tryParse(s);
}

/// Matches a unit at the start of [s]; returns the unit and its length.
(Unit, int)? _unitAt(String s) {
  final lower = s.toLowerCase();
  for (final (spelling, unit) in unitSpellings) {
    if (lower.startsWith(spelling)) {
      final rest = lower.substring(spelling.length);
      // The unit must not be the start of a longer word ("г" in "гречка").
      if (rest.isEmpty || !_letter.hasMatch(rest[0]) || spelling.endsWith('.')) {
        return (unit, spelling.length);
      }
    }
  }
  return null;
}

String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String _cleanName(String s) {
  s = s.replaceAll(RegExp(r'\s{2,}'), ' ');
  s = s.replaceAll(RegExp(r'^[\s\-–—:,.;]+|[\s\-–—:,.;]+$', unicode: true), '');
  return s.trim();
}

/// Parses one ingredient line such as "Борошно — 500 г" or "1/2 ч. л. солі".
Ingredient parseIngredient(String line) {
  var text = line.replaceFirst(_bullet, '').trim();
  final notes = <String>[];

  // Notes in parentheses, unless they hold the amount: "Сир (200 г)".
  text = text.replaceAllMapped(RegExp(r'\(([^)]*)\)'), (m) {
    final inner = m.group(1)!.trim();
    if (_number.hasMatch(inner) && _unitAt(inner.replaceFirst(_number, '').trim()) != null) {
      return ' $inner ';
    }
    if (inner.isNotEmpty) notes.add(inner);
    return ' ';
  });

  final taste = _toTaste.firstMatch(text);
  if (taste != null) {
    notes.insert(0, taste.group(0)!.toLowerCase());
    text = text.replaceRange(taste.start, taste.end, ' ');
  }

  double? amount, amountMax;
  Unit? unit;
  String? unitText;

  final m = _number.firstMatch(text);
  if (m != null) {
    amount = _parseNumber(m.group(1)!);
    if (m.group(2) != null) amountMax = _parseNumber(m.group(2)!);
    var end = m.end;
    final after = text.substring(end);
    final spaces = after.length - after.trimLeft().length;
    final u = _unitAt(after.trimLeft());
    if (u != null) {
      unit = u.$1;
      end += spaces + u.$2;
    }
    text = text.replaceRange(m.start, end, ' ');
  } else {
    // Word numbers only count when followed by a unit: "пів склянки цукру".
    final lower = text.toLowerCase();
    for (final entry in _wordNumbers.entries) {
      final idx = lower.indexOf(RegExp('(^|\\s)${entry.key}\\s', unicode: true));
      if (idx < 0) continue;
      final start = lower[idx] == ' ' ? idx + 1 : idx;
      final afterWord = text.substring(start + entry.key.length).trimLeft();
      final u = _unitAt(afterWord);
      if (u == null) continue;
      amount = entry.value;
      unit = u.$1;
      final consumed = text.length - afterWord.length + u.$2;
      text = text.replaceRange(start, consumed, ' ');
      break;
    }
  }

  var name = _cleanName(text);
  if (name.isEmpty) name = _cleanName(line.replaceFirst(_bullet, ''));
  return Ingredient(
    name: _capitalize(name),
    amount: amount,
    amountMax: amountMax,
    unit: unit,
    unitText: unitText,
    note: notes.isEmpty ? null : notes.join(', '),
  );
}

bool _hasAmountWithUnit(String line) {
  for (final m in _number.allMatches(line)) {
    if (_unitAt(line.substring(m.end).trimLeft()) != null) return true;
  }
  return false;
}

bool _hasWordAmount(String line) {
  final lower = line.toLowerCase();
  for (final w in _wordNumbers.keys) {
    final m = RegExp('(^|\\s)$w\\s+', unicode: true).firstMatch(lower);
    if (m != null && _unitAt(lower.substring(m.end)) != null) return true;
  }
  return false;
}

/// Heuristic for text without section headers.
bool looksLikeIngredient(String line) {
  final clean = line.replaceFirst(_bullet, '').trim();
  if (clean.isEmpty || clean.length > 70) return false;
  final sentenceLike = clean.split(' ').length > 9 || RegExp(r'[а-яґєіїa-z]{3,}[.!?]\s+\S', caseSensitive: false, unicode: true).hasMatch(clean);
  if (sentenceLike) return false;
  if (_hasAmountWithUnit(clean) || _hasWordAmount(clean)) return true;
  if (_toTaste.hasMatch(clean)) return true;
  // "Цибуля — 2", "Яйця 3", "3 яйця".
  if (RegExp(r'^[^\d]{2,40}\s*[-–—:]?\s*\d+(?:[.,]\d+)?\s*$', unicode: true).hasMatch(clean)) return true;
  if (RegExp(r'^\d+(?:[.,]\d+)?\s+[^\d\s]', unicode: true).hasMatch(clean) && clean.split(' ').length <= 4) return true;
  return false;
}

String _stripHeader(String line) =>
    line.trim().replaceAll(RegExp(r'[:\s]+$'), '').replaceAll(RegExp(r'^[#*_\s]+|[#*_\s]+$'), '');

int? minutesFromTime(String? time) {
  if (time == null) return null;
  final t = time.toLowerCase();
  var minutes = 0;
  var found = false;
  final h = RegExp(r'(\d+(?:[.,]\d+)?)\s*(?:год|г\.|h)', unicode: true).firstMatch(t);
  if (h != null) {
    minutes += (double.parse(h.group(1)!.replaceAll(',', '.')) * 60).round();
    found = true;
  }
  final m = RegExp(r'(\d+)\s*(?:хв|мін|min)', unicode: true).firstMatch(t);
  if (m != null) {
    minutes += int.parse(m.group(1)!);
    found = true;
  }
  return found ? minutes : null;
}

List<String> _splitParagraph(String p) {
  if (p.length < 260) return [p];
  final sentences = p.split(RegExp(r'(?<=[.!?])\s+'));
  final steps = <String>[];
  var buf = StringBuffer();
  for (final s in sentences) {
    if (buf.isNotEmpty && buf.length + s.length > 220) {
      steps.add(buf.toString().trim());
      buf = StringBuffer();
    }
    buf.write('$s ');
  }
  if (buf.isNotEmpty) steps.add(buf.toString().trim());
  return steps;
}

/// Main entry point: parses pasted recipe text.
ParsedRecipe parseRecipeText(String input) {
  final lines = input
      .replaceAll('\r', '')
      .split('\n')
      .map((l) => l.replaceAll('\u00a0', ' ').trimRight())
      .toList();

  String? title;
  String? time;
  int? servings;
  String? author;
  String? cuisineHint;
  final ingredients = <Ingredient>[];
  final stepLines = <String>[];
  final noteLines = <String>[];
  final unsorted = <String>[];
  var section = _Section.none;
  var anyHeader = false;

  for (var raw in lines) {
    final line = raw.trim();
    if (line.isEmpty) {
      if (section == _Section.steps && stepLines.isNotEmpty && stepLines.last != '') {
        stepLines.add('');
      }
      if (section == _Section.none && unsorted.isNotEmpty && unsorted.last != '') {
        unsorted.add('');
      }
      continue;
    }
    final header = _stripHeader(line);
    final headerLower = header.toLowerCase();

    final meta = _meta.firstMatch(header);
    if (meta != null && header.length < 60) {
      final key = meta.group(1)!.toLowerCase();
      final value = meta.group(2)!.trim();
      if (key.startsWith('час')) {
        time = value;
      } else if (key.startsWith('порц') || key.startsWith('кількість') || key == 'вихід') {
        final n = RegExp(r'\d+').firstMatch(value);
        if (n != null) servings = int.parse(n.group(0)!);
      } else if (key == 'кухня') {
        cuisineHint = value;
      } else {
        author = value;
      }
      continue;
    }

    if (header.length < 45) {
      if (_ingredientHeader.hasMatch(headerLower)) {
        section = _Section.ingredients;
        anyHeader = true;
        final rest = header.replaceFirst(_ingredientHeader, '').trim();
        if (rest.length > 3) {
          ingredients.add(Ingredient(name: _capitalize(_cleanName(rest)), isHeader: true));
        }
        continue;
      }
      if (_stepsHeader.hasMatch(headerLower) && !looksLikeIngredient(line)) {
        section = _Section.steps;
        anyHeader = true;
        continue;
      }
      if (_notesHeader.hasMatch(headerLower) && header.length < 25) {
        section = _Section.notes;
        anyHeader = true;
        continue;
      }
    }

    if (title == null && section == _Section.none && unsorted.isEmpty && ingredients.isEmpty) {
      if (!looksLikeIngredient(line) && line.length <= 80) {
        title = header.replaceFirst(RegExp(r'^рецепт\s*[:\-–—]\s*', caseSensitive: false, unicode: true), '');
        final sv = _servingsInText.firstMatch(title);
        if (sv != null) servings ??= int.parse(sv.group(1)!);
        continue;
      }
    }

    switch (section) {
      case _Section.ingredients:
        final isGroup = line.endsWith(':') && !_number.hasMatch(line) && line.length < 40;
        if (isGroup) {
          ingredients.add(Ingredient(name: _capitalize(_cleanName(header)), isHeader: true));
        } else if (!looksLikeIngredient(line) && line.length > 70) {
          // A long sentence right after the list: the steps have started.
          section = _Section.steps;
          stepLines.add(line);
        } else {
          ingredients.add(parseIngredient(line));
        }
      case _Section.steps:
        stepLines.add(line);
      case _Section.notes:
        noteLines.add(line.replaceFirst(_bullet, ''));
      case _Section.none:
        unsorted.add(line);
    }
  }

  // No explicit sections: sort lines by how they look.
  if (unsorted.isNotEmpty) {
    for (final line in unsorted) {
      if (line.isEmpty) {
        if (stepLines.isNotEmpty && stepLines.last != '') stepLines.add('');
        continue;
      }
      final isGroup = line.endsWith(':') && line.length < 40 && !_number.hasMatch(line);
      if (!anyHeader && stepLines.isEmpty && isGroup) {
        ingredients.add(Ingredient(name: _capitalize(_cleanName(_stripHeader(line))), isHeader: true));
      } else if (looksLikeIngredient(line) && (stepLines.isEmpty || !_numbered.hasMatch(line))) {
        ingredients.add(parseIngredient(line));
      } else {
        stepLines.add(line);
      }
    }
  }

  // Build steps: numbered lines start a new step; plain lines join paragraphs.
  final steps = <String>[];
  final hasNumbers = stepLines.any(_numbered.hasMatch);
  var buf = StringBuffer();
  void flush() {
    final s = buf.toString().trim();
    if (s.isNotEmpty) steps.addAll(hasNumbers ? [s] : _splitParagraph(s));
    buf = StringBuffer();
  }

  for (final l in stepLines) {
    if (l.isEmpty) {
      flush();
      continue;
    }
    if (hasNumbers && _numbered.hasMatch(l)) {
      flush();
      buf.write(l.replaceFirst(_bullet, ''));
    } else if (!hasNumbers && RegExp(r'^\s*[-–—•*·]').hasMatch(l)) {
      flush();
      buf.write(l.replaceFirst(_bullet, ''));
    } else {
      if (buf.isNotEmpty) buf.write(' ');
      buf.write(l.replaceFirst(_bullet, ''));
    }
  }
  flush();

  title ??= ingredients.isEmpty && steps.isNotEmpty ? 'Мій рецепт' : 'Новий рецепт';
  final body = [
    ...ingredients.map((i) => i.name),
    ...steps,
    ...noteLines,
    ?cuisineHint,
  ].join('\n');
  final categories = detectCategories(
    title: '$title ${cuisineHint ?? ''}',
    body: body,
    totalMinutes: minutesFromTime(time),
  );

  return ParsedRecipe(
    title: _capitalize(title.trim()),
    ingredients: ingredients,
    steps: steps,
    categories: categories,
    illustration: pickIllustration(title, body, categories),
    servings: servings,
    time: time,
    notes: noteLines.isEmpty ? null : noteLines.join('\n'),
    author: author,
  );
}

/// Turns a recipe back into plain text (for editing, sharing and backups).
String recipeToText(Recipe r, {bool withMeta = true}) {
  final b = StringBuffer()..writeln(r.title);
  if (withMeta) {
    if (r.time != null) b.writeln('Час: ${r.time}');
    if (r.servings != null) b.writeln('Порцій: ${r.servings}');
    if (r.author != null) b.writeln('Автор: ${r.author}');
  }
  b
    ..writeln()
    ..writeln('Інгредієнти:');
  for (final i in r.ingredients) {
    b.writeln(ingredientToText(i));
  }
  if (r.steps.isNotEmpty) {
    b
      ..writeln()
      ..writeln('Приготування:');
    for (var n = 0; n < r.steps.length; n++) {
      b.writeln('${n + 1}. ${r.steps[n]}');
    }
  }
  if (r.notes != null && r.notes!.trim().isNotEmpty) {
    b
      ..writeln()
      ..writeln('Поради:')
      ..writeln(r.notes);
  }
  return b.toString().trimRight();
}

String ingredientToText(Ingredient i) {
  if (i.isHeader) return '${i.name}:';
  final amount = displayAmount(i, UnitMode.grams, scale: 1);
  final original = i.amount == null
      ? null
      : (i.unit == null
          ? formatFraction(i.amount!)
          : '${i.amountMax != null ? '${formatFraction(i.amount!)}-${formatFraction(i.amountMax!)}' : _plain(i.amount!)} ${unitLabel(i.unit!, i.amountMax ?? i.amount!)}');
  final parts = <String>[
    i.name,
    if (original != null) '— $original' else if (amount != null && i.note == null) '— $amount',
  ];
  var s = parts.join(' ');
  if (i.note != null) s += original == null ? ' — ${i.note}' : ' (${i.note})';
  return '- $s';
}

String _plain(double v) {
  if (v == v.roundToDouble()) return '${v.round()}';
  final f = formatFraction(v);
  return f;
}

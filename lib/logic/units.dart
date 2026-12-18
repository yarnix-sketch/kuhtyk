/// Unit parsing, formatting and the grams ↔ spoons conversion.
library;

import '../models/recipe.dart';

/// How amounts are displayed on the recipe screen.
enum UnitMode {
  /// Grams and millilitres ("на вагах").
  grams,

  /// Spoons and cups ("польові умови").
  spoons,
}

/// Unit spellings found in Ukrainian (and some Russian/English) recipes.
/// Order matters: longer spellings go first.
const List<(String, Unit)> unitSpellings = [
  ('чайних ложок', Unit.tsp),
  ('чайної ложки', Unit.tsp),
  ('чайні ложки', Unit.tsp),
  ('чайна ложка', Unit.tsp),
  ('чайну ложку', Unit.tsp),
  ('чайних ложки', Unit.tsp),
  ('чайних л', Unit.tsp),
  ('столових ложок', Unit.tbsp),
  ('столової ложки', Unit.tbsp),
  ('столові ложки', Unit.tbsp),
  ('столова ложка', Unit.tbsp),
  ('столову ложку', Unit.tbsp),
  ('столових ложки', Unit.tbsp),
  ('ч. л.', Unit.tsp),
  ('ч.л.', Unit.tsp),
  ('ч.л', Unit.tsp),
  ('ч/л', Unit.tsp),
  ('чл', Unit.tsp),
  ('ч. ложки', Unit.tsp),
  ('ч.ложки', Unit.tsp),
  ('ст. л.', Unit.tbsp),
  ('ст.л.', Unit.tbsp),
  ('ст.л', Unit.tbsp),
  ('ст/л', Unit.tbsp),
  ('ст. ложки', Unit.tbsp),
  ('ст.ложки', Unit.tbsp),
  ('ложок', Unit.tbsp),
  ('ложки', Unit.tbsp),
  ('ложка', Unit.tbsp),
  ('tsp', Unit.tsp),
  ('tbsp', Unit.tbsp),
  ('склянок', Unit.cup),
  ('склянки', Unit.cup),
  ('склянка', Unit.cup),
  ('склянку', Unit.cup),
  ('стакана', Unit.cup),
  ('стаканів', Unit.cup),
  ('стакан', Unit.cup),
  ('скл.', Unit.cup),
  ('скл', Unit.cup),
  ('cups', Unit.cup),
  ('cup', Unit.cup),
  ('кілограмів', Unit.kg),
  ('кілограми', Unit.kg),
  ('кілограм', Unit.kg),
  ('кг', Unit.kg),
  ('kg', Unit.kg),
  ('грамів', Unit.g),
  ('грами', Unit.g),
  ('грам', Unit.g),
  ('гр.', Unit.g),
  ('гр', Unit.g),
  ('г.', Unit.g),
  ('г', Unit.g),
  ('g', Unit.g),
  ('мілілітрів', Unit.ml),
  ('мілілітри', Unit.ml),
  ('мілілітр', Unit.ml),
  ('мл', Unit.ml),
  ('ml', Unit.ml),
  ('літрів', Unit.l),
  ('літри', Unit.l),
  ('літра', Unit.l),
  ('літр', Unit.l),
  ('л.', Unit.l),
  ('л', Unit.l),
  ('штук', Unit.pcs),
  ('штуки', Unit.pcs),
  ('штука', Unit.pcs),
  ('шт.', Unit.pcs),
  ('шт', Unit.pcs),
  ('зубчиків', Unit.clove),
  ('зубчики', Unit.clove),
  ('зубчик', Unit.clove),
  ('зуб.', Unit.clove),
  ('щіпки', Unit.pinch),
  ('щіпка', Unit.pinch),
  ('щіпку', Unit.pinch),
  ('дрібка', Unit.pinch),
  ('дрібку', Unit.pinch),
  ('пучки', Unit.bunch),
  ('пучка', Unit.bunch),
  ('пучок', Unit.bunch),
  ('пачки', Unit.pack),
  ('пачка', Unit.pack),
  ('пачку', Unit.pack),
  ('упаковки', Unit.pack),
  ('упаковка', Unit.pack),
  ('уп.', Unit.pack),
];

/// Density in g/ml for products where it matters. Keys are lowercase word
/// stems matched against the ingredient name. The first match wins, so more
/// specific stems go first.
const List<(String, double)> densities = [
  ('цукрова пудра', 0.56),
  ('пудр', 0.56),
  ('ванільн', 0.85),
  ('цукор', 0.85),
  ('цукр', 0.85),
  ('морська сіль', 1.2),
  ('сіль', 1.2),
  ('солі', 1.2),
  ('сода', 1.1),
  ('соди', 1.1),
  ('розпушувач', 0.8),
  ('крохмал', 0.6),
  ('какао', 0.45),
  ('борошн', 0.6),
  ('манк', 0.65),
  ('манної', 0.65),
  ('пластівц', 0.36),
  ('вівсян', 0.36),
  ('гречк', 0.84),
  ('рис', 0.8),
  ('пшон', 0.82),
  ('булгур', 0.75),
  ('кус-кус', 0.7),
  ('сочевиц', 0.8),
  ('квасол', 0.75),
  ('мед', 1.42),
  ('сироп', 1.3),
  ('олі', 0.92),
  ('олив', 0.92),
  ('вершкове масло', 0.95),
  ('масл', 0.92),
  ('маргарин', 0.95),
  ('сметан', 1.05),
  ('йогурт', 1.03),
  ('кефір', 1.03),
  ('молок', 1.03),
  ('вершк', 1.0),
  ('майонез', 0.95),
  ('соєв', 1.15),
  ('оцт', 1.0),
  ('оцет', 1.0),
  ('вино', 1.0),
  ('вина', 1.0),
  ('сік', 1.03),
  ('соку', 1.03),
  ('вод', 1.0),
  ('бульйон', 1.0),
  ('томатн', 1.1),
  ('кетчуп', 1.15),
  ('гірчиц', 1.05),
  ('аджик', 1.05),
  ('сирн', 0.4),
  ('пармезан', 0.4),
  ('тертий сир', 0.4),
  ('родзин', 0.6),
  ('горіх', 0.5),
  ('кунжут', 0.6),
  ('насіння', 0.55),
  ('мак', 0.6),
  ('желатин', 0.7),
  ('дріжджі', 0.6),
  ('дріжджів', 0.6),
  ('кориц', 0.53),
  ('куркум', 0.6),
  ('паприк', 0.46),
  ('хмелі-сунелі', 0.4),
  ('хмелі', 0.4),
  ('зір', 0.45),
  ('кмин', 0.45),
  ('коріандр', 0.4),
  ('імбир', 0.45),
  ('мускат', 0.5),
  ('чилі', 0.45),
  ('перц', 0.45),
  ('перець', 0.45),
  ('часник сушен', 0.5),
  ('сушен', 0.25),
  ('орегано', 0.25),
  ('базилік', 0.25),
  ('чебрець', 0.25),
  ('прованськ', 0.25),
  ('спеці', 0.45),
  ('приправ', 0.45),
];

/// Finds the density (g/ml) for a product name, or null if unknown.
double? densityFor(String name) {
  final n = name.toLowerCase();
  for (final (stem, d) in densities) {
    if (n.contains(stem)) return d;
  }
  return null;
}

/// An amount ready to show: a number (maybe with fraction) and a unit label.
class DisplayAmount {
  const DisplayAmount(this.text, {this.approximate = false});
  final String text;

  /// True when the value came from a density conversion.
  final bool approximate;

  @override
  String toString() => approximate ? '≈ $text' : text;
}

const Map<Unit, (String, String, String)> _unitLabels = {
  // one, few (2-4), many
  Unit.g: ('г', 'г', 'г'),
  Unit.kg: ('кг', 'кг', 'кг'),
  Unit.ml: ('мл', 'мл', 'мл'),
  Unit.l: ('л', 'л', 'л'),
  Unit.tsp: ('ч. л.', 'ч. л.', 'ч. л.'),
  Unit.tbsp: ('ст. л.', 'ст. л.', 'ст. л.'),
  Unit.cup: ('склянка', 'склянки', 'склянок'),
  Unit.pcs: ('шт.', 'шт.', 'шт.'),
  Unit.clove: ('зубчик', 'зубчики', 'зубчиків'),
  Unit.pinch: ('щіпка', 'щіпки', 'щіпок'),
  Unit.bunch: ('пучок', 'пучки', 'пучків'),
  Unit.pack: ('пачка', 'пачки', 'пачок'),
};

/// Ukrainian plural form of a unit label for an amount.
String unitLabel(Unit unit, double amount) {
  final labels = _unitLabels[unit]!;
  if (amount != amount.roundToDouble()) return labels.$2; // 1½ склянки
  final n = amount.round().abs();
  final mod10 = n % 10, mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return labels.$1;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return labels.$2;
  }
  return labels.$3;
}

const _fractions = <(double, String)>[
  (0, ''),
  (0.25, '¼'),
  (1 / 3, '⅓'),
  (0.5, '½'),
  (2 / 3, '⅔'),
  (0.75, '¾'),
  (1, ''),
];

/// Formats a number with kitchen fractions: 1.5 → "1½", 0.25 → "¼".
String formatFraction(double value) {
  final whole = value.floor();
  final rest = value - whole;
  var best = _fractions.first;
  for (final f in _fractions) {
    if ((rest - f.$1).abs() < (rest - best.$1).abs()) best = f;
  }
  final w = best.$1 == 1 ? whole + 1 : whole;
  if (best.$2.isEmpty) return '$w';
  return w == 0 ? best.$2 : '$w${best.$2}';
}

/// Formats a plain metric number: 2.5 → "2,5", 500.0 → "500".
String formatNumber(double value) {
  if (value >= 20) return '${(value / 5).round() * 5}';
  if (value >= 10) return '${value.round()}';
  final r = (value * 10).round() / 10;
  if (r == r.roundToDouble()) return '${r.round()}';
  return r.toString().replaceAll('.', ',');
}

String _formatIn(Unit unit, double amount, double? max) {
  final fractional = unit == Unit.tsp ||
      unit == Unit.tbsp ||
      unit == Unit.cup ||
      unit == Unit.pcs ||
      unit == Unit.clove ||
      unit == Unit.pinch ||
      unit == Unit.bunch ||
      unit == Unit.pack;
  String f(double v) => fractional ? formatFraction(v) : formatNumber(v);
  final num = max != null ? '${f(amount)}–${f(max)}' : f(amount);
  return '$num ${unitLabel(unit, max ?? amount)}';
}

/// Picks the nicest spoon / cup unit for a volume in ml.
(Unit, double) _bestSpoon(double ml) {
  if (ml < 13) return (Unit.tsp, _roundTo(ml / 5, 0.25));
  if (ml < 55) return (Unit.tbsp, _roundTo(ml / 15, 0.5));
  return (Unit.cup, ml / 250); // formatFraction rounds to ¼ / ⅓
}

double _roundTo(double v, double step) {
  final r = (v / step).round() * step;
  return r == 0 ? step : r;
}

/// Converts an ingredient to the requested mode and formats it.
/// [scale] multiplies the amount (for changing the number of servings).
DisplayAmount? displayAmount(Ingredient ing, UnitMode mode, {double scale = 1}) {
  final amount = ing.amount == null ? null : ing.amount! * scale;
  final max = ing.amountMax == null ? null : ing.amountMax! * scale;
  final unit = ing.unit;
  if (amount == null) {
    return ing.note != null ? DisplayAmount(ing.note!) : null;
  }
  if (unit == null) {
    final n = max != null
        ? '${formatFraction(amount)}–${formatFraction(max)}'
        : formatFraction(amount);
    return DisplayAmount(ing.unitText != null ? '$n ${ing.unitText}' : n);
  }

  final density = densityFor(ing.name);

  if (mode == UnitMode.spoons) {
    double? ml;
    var approx = false;
    if (unit.isVolume) {
      ml = amount * unit.inMl;
    } else if (unit.isMass && density != null) {
      ml = amount * unit.inGrams / density;
      approx = true;
    }
    if (ml == null || ml > 2000 || (unit.isVolume && unit != Unit.ml && unit != Unit.l)) {
      return DisplayAmount(_formatIn(unit, amount, max));
    }
    final (u, v) = _bestSpoon(ml);
    final vMax = max == null ? null : _bestSpoonValue(u, max * (unit.isVolume ? unit.inMl : unit.inGrams / density!));
    return DisplayAmount(_formatIn(u, v, vMax), approximate: approx);
  }

  // Grams mode.
  if (unit.isMass || unit == Unit.ml || unit == Unit.l) {
    return DisplayAmount(_formatIn(unit, amount, max));
  }
  if (unit.isVolume) {
    final ml = amount * unit.inMl;
    final mlMax = max == null ? null : max * unit.inMl;
    if (density != null) {
      return DisplayAmount(
        _formatIn(Unit.g, ml * density, mlMax == null ? null : mlMax * density),
        approximate: true,
      );
    }
    return DisplayAmount(_formatIn(Unit.ml, ml, mlMax), approximate: true);
  }
  return DisplayAmount(_formatIn(unit, amount, max));
}

double _bestSpoonValue(Unit u, double ml) => switch (u) {
      Unit.tsp => _roundTo(ml / 5, 0.25),
      Unit.tbsp => _roundTo(ml / 15, 0.5),
      _ => ml / 250,
    };

/// Whether switching modes changes anything for this ingredient.
bool isConvertible(Ingredient ing) {
  final u = ing.unit;
  if (u == null || ing.amount == null) return false;
  if (u.isVolume) return true;
  return u.isMass && densityFor(ing.name) != null;
}

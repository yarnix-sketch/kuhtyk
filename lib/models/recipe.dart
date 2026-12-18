/// Data model of a recipe and its ingredients.
library;

/// Canonical units the app understands. Anything else is kept as raw text.
enum Unit {
  g,
  kg,
  ml,
  l,
  tsp,
  tbsp,
  cup,
  pcs,
  clove,
  pinch,
  bunch,
  pack;

  static Unit? fromName(String? name) {
    if (name == null) return null;
    for (final u in Unit.values) {
      if (u.name == name) return u;
    }
    return null;
  }

  bool get isMass => this == Unit.g || this == Unit.kg;
  bool get isVolume =>
      this == Unit.ml ||
      this == Unit.l ||
      this == Unit.tsp ||
      this == Unit.tbsp ||
      this == Unit.cup;

  /// Millilitres in one unit (volume units only).
  double get inMl => switch (this) {
        Unit.ml => 1,
        Unit.l => 1000,
        Unit.tsp => 5,
        Unit.tbsp => 15,
        Unit.cup => 250,
        _ => 0,
      };

  /// Grams in one unit (mass units only).
  double get inGrams => switch (this) {
        Unit.g => 1,
        Unit.kg => 1000,
        _ => 0,
      };
}

class Ingredient {
  Ingredient({
    required this.name,
    this.amount,
    this.amountMax,
    this.unit,
    this.unitText,
    this.note,
    this.isHeader = false,
  });

  /// Product name as the user wrote it, e.g. "Борошно".
  final String name;

  /// Numeric amount, if any (lower bound for ranges like "2-3").
  final double? amount;

  /// Upper bound for ranges like "2-3 зубчики".
  final double? amountMax;

  /// Recognised unit.
  final Unit? unit;

  /// Unit text that was not recognised (kept for display).
  final String? unitText;

  /// Free note: "за смаком", "дрібно порізана".
  final String? note;

  /// A group header inside the ingredient list, e.g. "Для тіста".
  final bool isHeader;

  Ingredient copyWith({String? name}) => Ingredient(
        name: name ?? this.name,
        amount: amount,
        amountMax: amountMax,
        unit: unit,
        unitText: unitText,
        note: note,
        isHeader: isHeader,
      );

  Map<String, dynamic> toJson() => {
        'n': name,
        if (amount != null) 'a': amount,
        if (amountMax != null) 'x': amountMax,
        if (unit != null) 'u': unit!.name,
        if (unitText != null) 't': unitText,
        if (note != null) 'o': note,
        if (isHeader) 'h': true,
      };

  factory Ingredient.fromJson(Map<String, dynamic> j) => Ingredient(
        name: j['n'] as String? ?? '',
        amount: (j['a'] as num?)?.toDouble(),
        amountMax: (j['x'] as num?)?.toDouble(),
        unit: Unit.fromName(j['u'] as String?),
        unitText: j['t'] as String?,
        note: j['o'] as String?,
        isHeader: j['h'] as bool? ?? false,
      );
}

class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.categories,
    this.servings,
    this.time,
    this.notes,
    this.author,
    this.receivedFrom,
    required this.illustration,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final List<Ingredient> ingredients;
  final List<String> steps;

  /// Category ids, see `logic/categories.dart`.
  final Set<String> categories;
  final int? servings;

  /// Free-text time, e.g. "1 год 20 хв".
  final String? time;
  final String? notes;

  /// Whose recipe it is: "від мами", "тато".
  final String? author;

  /// Name of the friend who shared it, when it came through a link.
  final String? receivedFrom;

  /// Key of the main illustration, see `widgets/illustrations.dart`.
  final String illustration;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isFromFriend => receivedFrom != null;

  Recipe copyWith({
    String? id,
    String? title,
    List<Ingredient>? ingredients,
    List<String>? steps,
    Set<String>? categories,
    int? servings,
    String? time,
    String? notes,
    String? author,
    String? receivedFrom,
    String? illustration,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Recipe(
        id: id ?? this.id,
        title: title ?? this.title,
        ingredients: ingredients ?? this.ingredients,
        steps: steps ?? this.steps,
        categories: categories ?? this.categories,
        servings: servings ?? this.servings,
        time: time ?? this.time,
        notes: notes ?? this.notes,
        author: author ?? this.author,
        receivedFrom: receivedFrom ?? this.receivedFrom,
        illustration: illustration ?? this.illustration,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'steps': steps,
        'categories': categories.toList(),
        if (servings != null) 'servings': servings,
        if (time != null) 'time': time,
        if (notes != null) 'notes': notes,
        if (author != null) 'author': author,
        if (receivedFrom != null) 'receivedFrom': receivedFrom,
        'illustration': illustration,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Recipe.fromJson(Map<String, dynamic> j) {
    final now = DateTime.now();
    return Recipe(
      id: j['id'] as String,
      title: j['title'] as String? ?? 'Без назви',
      ingredients: (j['ingredients'] as List? ?? const [])
          .map((e) => Ingredient.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      steps: (j['steps'] as List? ?? const []).cast<String>(),
      categories: (j['categories'] as List? ?? const []).cast<String>().toSet(),
      servings: (j['servings'] as num?)?.toInt(),
      time: j['time'] as String?,
      notes: j['notes'] as String?,
      author: j['author'] as String?,
      receivedFrom: j['receivedFrom'] as String?,
      illustration: j['illustration'] as String? ?? 'pot',
      createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ?? now,
    );
  }
}

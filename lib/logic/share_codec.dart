/// Packs a recipe into a short link and back. No server involved: the recipe
/// travels inside the link itself (compressed, after the `#`).
library;

import 'dart:convert';

import 'package:archive/archive.dart';

import '../config.dart';
import '../models/recipe.dart';

class SharedRecipe {
  SharedRecipe(this.recipe, this.from);
  final Recipe recipe;
  final String? from;
}

String encodeRecipe(Recipe r, {String? from}) {
  final data = {
    'v': 1,
    if (from != null && from.isNotEmpty) 'f': from,
    't': r.title,
    'i': r.ingredients.map((e) => e.toJson()).toList(),
    's': r.steps,
    'c': r.categories.toList(),
    if (r.servings != null) 'p': r.servings,
    if (r.time != null) 'm': r.time,
    if (r.notes != null) 'n': r.notes,
    if (r.author != null) 'a': r.author,
    'l': r.illustration,
  };
  final bytes = GZipEncoder().encode(utf8.encode(jsonEncode(data)), level: 9)!;
  return base64Url.encode(bytes).replaceAll('=', '');
}

String shareLink(Recipe r, {String? from}) => '$kShareBaseUrl#${encodeRecipe(r, from: from)}';

/// Extracts the payload from any of our links (https or kuhtyk://).
String? payloadFromUri(Uri uri) {
  final isOurs = uri.scheme == kAppScheme || uri.toString().startsWith(kShareBaseUrl);
  if (!isOurs) return null;
  if (uri.fragment.isNotEmpty) return uri.fragment;
  return uri.queryParameters['d'];
}

SharedRecipe? decodeRecipe(String payload, {required String newId}) {
  try {
    var p = payload.trim();
    while (p.length % 4 != 0) {
      p += '=';
    }
    final json = utf8.decode(GZipDecoder().decodeBytes(base64Url.decode(p)));
    final d = jsonDecode(json) as Map<String, dynamic>;
    final now = DateTime.now();
    final recipe = Recipe(
      id: newId,
      title: d['t'] as String? ?? 'Рецепт від друга',
      ingredients: (d['i'] as List? ?? const [])
          .map((e) => Ingredient.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      steps: (d['s'] as List? ?? const []).cast<String>(),
      categories: (d['c'] as List? ?? const []).cast<String>().toSet(),
      servings: (d['p'] as num?)?.toInt(),
      time: d['m'] as String?,
      notes: d['n'] as String?,
      author: d['a'] as String?,
      receivedFrom: (d['f'] as String?) ?? 'друг',
      illustration: d['l'] as String? ?? 'pot',
      createdAt: now,
      updatedAt: now,
    );
    return SharedRecipe(recipe, d['f'] as String?);
  } catch (_) {
    return null;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kuhtyk/logic/parser.dart';
import 'package:kuhtyk/logic/share_codec.dart';
import 'package:kuhtyk/models/recipe.dart';

import 'parser_test.dart' show khinkali;

void main() {
  test('share link round trip', () {
    final p = parseRecipeText(khinkali);
    final r = Recipe(
      id: 'a', title: p.title, ingredients: p.ingredients, steps: p.steps,
      categories: p.categories, servings: p.servings, time: p.time,
      illustration: p.illustration, createdAt: DateTime(2026), updatedAt: DateTime(2026));
    final link = shareLink(r, from: 'Ярослав');
    // ignore: avoid_print
    print('LINK ${link.length} $link');
    final payload = payloadFromUri(Uri.parse(link))!;
    final back = decodeRecipe(payload, newId: 'b')!;
    expect(back.from, 'Ярослав');
    expect(back.recipe.title, 'Хінкалі');
    expect(back.recipe.receivedFrom, 'Ярослав');
    expect(back.recipe.ingredients.length, r.ingredients.length);
    expect(back.recipe.steps, r.steps);
    expect(payloadFromUri(Uri.parse('kuhtyk://r#$payload')), payload);
    expect(decodeRecipe('garbage', newId: 'c'), isNull);
  });
}

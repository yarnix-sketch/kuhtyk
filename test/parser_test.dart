import 'package:flutter_test/flutter_test.dart';
import 'package:kuhtyk/logic/parser.dart';
import 'package:kuhtyk/logic/units.dart';
import 'package:kuhtyk/models/recipe.dart';

const khinkali = '''Хінкалі
Час: 1 год 20 хв
Порцій: 4

Інгредієнти:
Для тіста:
- Борошно — 500 г
- Вода холодна — 150 мл
- Сіль — 10 г
Для начинки:
- Фарш яловичина + свинина 500 г
- Цибуля 2 шт.
- Перець чорний мелений 2 г
- Хмелі-сунелі 3 г
- Зелень за смаком

Приготування:
1. Замісити тісто з борошна, води й солі, накрити і дати відпочити 30 хв.
2. Фарш змішати з дрібно порізаною цибулею, спеціями та водою до соковитості.
3. Розкачати, наліпити хінкалі та варити 12 хв у підсоленій воді.
''';

const marinade = '''Маринад на кефірі від тата
1 л кефіру
3 цибулини
1 ч.л. солі
пів ч. л. перцю
2 ст.л. олії

Цибулю нарізати кільцями, змішати з кефіром і спеціями. Мясо залити маринадом і залишити на ніч у холодильнику. Смажити на мангалі до готовності.''';

void main() {
  test('parses a structured recipe', () {
    final r = parseRecipeText(khinkali);
    expect(r.title, 'Хінкалі');
    expect(r.time, '1 год 20 хв');
    expect(r.servings, 4);
    expect(r.ingredients.where((i) => i.isHeader).map((i) => i.name), ['Для тіста', 'Для начинки']);
    final flour = r.ingredients.firstWhere((i) => i.name == 'Борошно');
    expect(flour.amount, 500);
    expect(flour.unit, Unit.g);
    final onion = r.ingredients.firstWhere((i) => i.name == 'Цибуля');
    expect(onion.amount, 2);
    expect(onion.unit, Unit.pcs);
    final greens = r.ingredients.firstWhere((i) => i.name == 'Зелень');
    expect(greens.note, 'за смаком');
    expect(r.steps.length, 3);
    expect(r.steps.first, startsWith('Замісити'));
    expect(r.categories, containsAll(['georgian', 'mains']));
    expect(r.illustration, 'dumpling');
  });

  test('parses free text without headers', () {
    final r = parseRecipeText(marinade);
    expect(r.title, 'Маринад на кефірі від тата');
    expect(r.ingredients.length, 5);
    final pepper = r.ingredients[3];
    expect(pepper.amount, 0.5);
    expect(pepper.unit, Unit.tsp);
    expect(r.ingredients[0].unit, Unit.l);
    expect(r.steps, isNotEmpty);
    expect(r.categories, contains('grill'));
    expect(r.categories, contains('sauces'));
    expect(r.illustration, 'skewer');
  });

  test('genitive amounts first', () {
    final i = parseIngredient('1/2 склянки цукру');
    expect(i.amount, 0.5);
    expect(i.unit, Unit.cup);
    expect(i.name, 'Цукру');
    final g = parseIngredient('Гречка 200г');
    expect(g.name, 'Гречка');
    expect(g.unit, Unit.g);
    final r = parseIngredient('Часник 2-3 зубчики');
    expect(r.amount, 2);
    expect(r.amountMax, 3);
    expect(r.unit, Unit.clove);
  });

  test('grams to spoons', () {
    String s(String line) => displayAmount(parseIngredient(line), UnitMode.spoons).toString();
    String g(String line) => displayAmount(parseIngredient(line), UnitMode.grams).toString();
    expect(s('Сіль — 10 г'), '≈ 1¾ ч. л.');
    expect(s('Перець чорний мелений 2 г'), '≈ 1 ч. л.');
    expect(s('Борошно 500 г'), '≈ 3⅓ склянки');
    expect(s('Фарш 500 г'), '500 г');
    expect(s('Вода 150 мл'), '⅔ склянки');
    expect(s('Олія 30 мл'), '2 ст. л.');
    expect(g('2 ст.л. цукру'), '≈ 25 г');
    expect(g('1 склянка борошна'), '≈ 150 г');
    expect(g('3 яйця'), '3');
  });

  test('round trip to text', () {
    final p = parseRecipeText(khinkali);
    final recipe = Recipe(
      id: '1', title: p.title, ingredients: p.ingredients, steps: p.steps,
      categories: p.categories, servings: p.servings, time: p.time,
      illustration: p.illustration, createdAt: DateTime(2026), updatedAt: DateTime(2026));
    final again = parseRecipeText(recipeToText(recipe));
    expect(again.ingredients.length, p.ingredients.length);
    expect(again.steps, p.steps);
    expect(again.time, p.time);
  });
}

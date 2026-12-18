import 'package:flutter_test/flutter_test.dart';
import 'package:kuhtyk/logic/parser.dart';
import '../parser_test.dart' as t;
void main() {
  test('dbg', () {
    for (final txt in [t.khinkali, t.marinade]) {
      final r = parseRecipeText(txt);
      print('TITLE ${r.title} | ${r.time} | ${r.servings} | ${r.categories} | ${r.illustration}');
      for (final i in r.ingredients) { print('  ING ${i.isHeader ? "#" : ""}${i.name} | ${i.amount} ${i.amountMax} ${i.unit} | ${i.note}'); }
      for (final s in r.steps) { print('  STEP $s'); }
    }
  });
}

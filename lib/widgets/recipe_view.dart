/// The nicely packed recipe: illustration, ingredients with the unit switch,
/// illustrated steps. Used on the recipe screen, in previews and imports.
library;

import 'package:material_ui/material_ui.dart';

import '../logic/categories.dart';
import '../logic/illustration_picker.dart';
import '../logic/units.dart';
import '../models/recipe.dart';
import '../theme.dart';
import 'illustrations.dart';

class RecipeHero extends StatelessWidget {
  const RecipeHero({super.key, required this.illustration});
  final String illustration;

  @override
  Widget build(BuildContext context) {
    return KCard(
      color: dishTints[illustration] ?? KColors.yellowSoft,
      radius: 24,
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DishIllustration(illustration, size: 92),
          const SizedBox(width: 18),
          const KLogo(size: 76),
        ],
      ),
    );
  }
}

String recipeMeta(Recipe r) {
  final parts = <String>[
    ...r.categories.map((c) => categoriesById[c]?.title).whereType<String>(),
    if (r.time != null) r.time!,
  ];
  return parts.join(' · ');
}

class RecipeView extends StatefulWidget {
  const RecipeView({super.key, required this.recipe, this.footer});
  final Recipe recipe;
  final Widget? footer;

  @override
  State<RecipeView> createState() => _RecipeViewState();
}

class _RecipeViewState extends State<RecipeView> {
  UnitMode _mode = UnitMode.grams;
  int? _servings;

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final theme = Theme.of(context);
    final servings = _servings ?? r.servings;
    final scale = (r.servings != null && servings != null) ? servings / r.servings! : 1.0;
    final convertible = r.ingredients.any(isConvertible);
    final who = [
      if (r.author != null) 'Автор: ${r.author}',
      if (r.receivedFrom != null) 'Надіслав(ла): ${r.receivedFrom}',
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecipeHero(illustration: r.illustration),
        const SizedBox(height: 16),
        Text(r.title, style: theme.textTheme.headlineLarge),
        if (recipeMeta(r).isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(recipeMeta(r), style: theme.textTheme.bodySmall?.copyWith(fontSize: 14)),
        ],
        if (who.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(who, style: theme.textTheme.bodySmall?.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
        ],
        const SizedBox(height: 16),
        if (r.ingredients.isNotEmpty)
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text('Інгредієнти', style: theme.textTheme.titleMedium),
                    if (convertible) _UnitSwitch(mode: _mode, onChanged: (m) => setState(() => _mode = m)),
                  ],
                ),
                if (r.servings != null) ...[
                  const SizedBox(height: 8),
                  _ServingsStepper(
                    value: servings!,
                    onChanged: (v) => setState(() => _servings = v),
                  ),
                ],
                const SizedBox(height: 4),
                for (final ing in r.ingredients) _IngredientRow(ing: ing, mode: _mode, scale: scale),
                if (convertible) ...[
                  const SizedBox(height: 8),
                  Text(
                    _mode == UnitMode.grams
                        ? 'Перемкни на «Ложки», щоб рахувати без ваг.'
                        : 'Перераховано з урахуванням щільності кожного продукту, ≈ означає приблизно.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        if (r.steps.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Приготування', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          for (var i = 0; i < r.steps.length; i++) _StepRow(number: i + 1, text: r.steps[i]),
        ],
        if (r.notes != null && r.notes!.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          KCard(
            color: KColors.yellowSoft,
            shadow: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline_rounded, color: KColors.ink),
                const SizedBox(width: 10),
                Expanded(child: Text(r.notes!, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
        ],
        if (widget.footer != null) ...[const SizedBox(height: 16), widget.footer!],
      ],
    );
  }
}

class _UnitSwitch extends StatelessWidget {
  const _UnitSwitch({required this.mode, required this.onChanged});
  final UnitMode mode;
  final ValueChanged<UnitMode> onChanged;

  Widget _button(String label, UnitMode m) {
    final selected = mode == m;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? KColors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onChanged(m),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: selected ? KColors.tomatoDeep : KColors.inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Одиниці виміру',
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: KColors.sand, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [_button('Грами', UnitMode.grams), _button('Ложки', UnitMode.spoons)],
        ),
      ),
    );
  }
}

class _ServingsStepper extends StatelessWidget {
  const _ServingsStepper({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, String tip, VoidCallback? onTap) => IconButton(
          tooltip: tip,
          onPressed: onTap,
          icon: Icon(icon),
          style: IconButton.styleFrom(
            backgroundColor: KColors.sand,
            foregroundColor: KColors.ink,
            minimumSize: const Size(44, 44),
          ),
        );
    return Row(
      children: [
        const Text('Порцій:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(width: 8),
        btn(Icons.remove_rounded, 'Менше порцій', value > 1 ? () => onChanged(value - 1) : null),
        SizedBox(
          width: 36,
          child: Text('$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: KColors.tomatoDeep)),
        ),
        btn(Icons.add_rounded, 'Більше порцій', value < 99 ? () => onChanged(value + 1) : null),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.ing, required this.mode, required this.scale});
  final Ingredient ing;
  final UnitMode mode;
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (ing.isHeader) {
      return Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 4),
        child: Text(ing.name,
            style: const TextStyle(fontFamily: kTitleFont, fontWeight: FontWeight.w700, fontSize: 16, color: KColors.tomatoDeep)),
      );
    }
    final amount = displayAmount(ing, mode, scale: scale);
    final noteBelow = ing.note != null && ing.amount != null;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: KColors.sand))),
      child: Row(
        children: [
          IngredientIcon(ingredientIcon(ing.name), size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ing.name, style: const TextStyle(fontSize: 15)),
                if (noteBelow) Text(ing.note!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (amount != null) ...[
            const SizedBox(width: 8),
            Text(
              amount.toString(),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: KColors.tomatoDeep),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: KColors.tomatoDeep,
                  shape: BoxShape.circle,
                  border: Border.all(color: KColors.ink, width: 2.5),
                ),
                child: Text('$number',
                    style: const TextStyle(color: KColors.white, fontWeight: FontWeight.w800, fontSize: 14)),
              ),
              const SizedBox(height: 6),
              StepIcon(stepIcon(text), size: 26),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16, height: 1.45))),
        ],
      ),
    );
  }
}

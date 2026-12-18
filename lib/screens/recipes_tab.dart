import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/drive_backup.dart';
import '../data/recipe_store.dart';
import '../models/recipe.dart';
import '../theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/recipe_view.dart';
import 'add_recipe_screen.dart';
import 'recipe_screen.dart';
import 'settings_screen.dart';

class RecipesTab extends StatefulWidget {
  const RecipesTab({super.key});

  @override
  State<RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends State<RecipesTab> {
  String? _category;
  String _query = '';

  bool _matches(Recipe r) {
    if (_category != null && !r.categories.contains(_category)) return false;
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return r.title.toLowerCase().contains(q) ||
        r.ingredients.any((i) => i.name.toLowerCase().contains(q)) ||
        (r.author?.toLowerCase().contains(q) ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecipeStore>();
    final backup = context.watch<DriveBackup>();
    final used = store.usedCategories;
    if (_category != null && !used.any((c) => c.$1.id == _category)) _category = null;
    final list = store.sorted.where(_matches).toList();
    final theme = Theme.of(context);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  const KLogo(size: 48),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Кухтик',
                      style: TextStyle(
                        fontFamily: kTitleFont,
                        fontWeight: FontWeight.w800,
                        fontSize: 28,
                        color: KColors.tomato,
                        shadows: [Shadow(color: KColors.ink, offset: Offset(2, 2))],
                      ),
                    ),
                  ),
                  KIconButton(
                    icon: backup.enabled ? Icons.cloud_done_rounded : Icons.cloud_outlined,
                    color: backup.enabled ? KColors.green : KColors.ink,
                    tooltip: 'Резервна копія і налаштування',
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (store.recipes.isNotEmpty) ...[
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Знайти рецепт або продукт',
                    prefixIcon: Icon(Icons.search_rounded, color: KColors.inkSoft),
                  ),
                ),
                const SizedBox(height: 18),
                const SectionLabel('Мої розділи'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    KPill(
                      label: 'Усі · ${store.recipes.length}',
                      selected: _category == null,
                      onTap: () => setState(() => _category = null),
                    ),
                    for (final (c, n) in used)
                      KPill(
                        label: '${c.title} · $n',
                        selected: _category == c.id,
                        onTap: () => setState(() => _category = _category == c.id ? null : c.id),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Нові розділи з\'являться самі, коли додаси рецепт.', style: theme.textTheme.bodySmall),
                const SizedBox(height: 18),
                SectionLabel(_category == null && _query.isEmpty ? 'Нещодавні' : 'Знайдено: ${list.length}'),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        if (store.recipes.isEmpty)
          const SliverFillRemaining(hasScrollBody: false, child: _EmptyState())
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => RecipeCard(recipe: list[i]),
            ),
          ),
      ],
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final meta = recipeMeta(recipe);
    final who = recipe.receivedFrom != null
        ? 'від ${recipe.receivedFrom}'
        : recipe.author;
    final subtitle = [if (meta.isNotEmpty) meta, ?who].join(' · ');
    return KCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RecipeScreen(recipeId: recipe.id)),
      ),
      child: Row(
        children: [
          DishTile(recipe.illustration),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: kTitleFont, fontSize: 19, fontWeight: FontWeight.w700)),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const KLogo(size: 140),
          const SizedBox(height: 16),
          Text('Тут житимуть твої сімейні рецепти',
              textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 10),
          Text(
            'Встав текст рецепту з повідомлення чи нотатки, а Кухтик сам гарно його оформить, '
            'розкладе по розділах і порахує грами в ложках.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 22),
          KButton(
            label: 'Додати перший рецепт',
            icon: Icons.add_rounded,
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AddRecipeScreen())),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddRecipeScreen(initialText: sampleRecipe)),
            ),
            child: const Text('Спробувати на прикладі',
                style: TextStyle(fontWeight: FontWeight.w800, color: KColors.tomatoDeep, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}

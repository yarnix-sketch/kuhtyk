import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/recipe_store.dart';
import '../logic/share_codec.dart';
import '../theme.dart';
import '../widgets/recipe_view.dart';
import 'recipe_screen.dart';

/// A recipe that arrived from a friend's link: preview and save.
class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key, required this.shared});
  final SharedRecipe shared;

  Future<void> _save(BuildContext context) async {
    final store = context.read<RecipeStore>();
    await store.upsert(shared.recipe);
    if (!context.mounted) return;
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    nav.push(MaterialPageRoute(builder: (_) => RecipeScreen(recipeId: shared.recipe.id)));
  }

  @override
  Widget build(BuildContext context) {
    final from = shared.from ?? 'Друг';
    final already = context
        .watch<RecipeStore>()
        .recipes
        .any((r) => r.title == shared.recipe.title && r.receivedFrom == shared.recipe.receivedFrom);
    return Scaffold(
      appBar: AppBar(title: const Text('Рецепт від друга')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('$from ділиться з тобою рецептом. Збережи його, і він завжди буде під рукою.',
                style: Theme.of(context).textTheme.bodyLarge),
          ),
          if (already)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text('Цей рецепт уже є у тебе. Можна зберегти ще одну копію.',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          RecipeView(recipe: shared.recipe),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: KButton(
          label: 'Зберегти в мої рецепти',
          icon: Icons.favorite_rounded,
          expand: true,
          onPressed: () => _save(context),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/drive_backup.dart';
import '../data/recipe_store.dart';
import '../logic/parser.dart';
import '../logic/share_codec.dart';
import '../models/recipe.dart';
import '../theme.dart';
import '../widgets/recipe_view.dart';
import 'add_recipe_screen.dart';
import 'friends_tab.dart';

class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key, required this.recipeId});
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecipeStore>();
    final backup = context.watch<DriveBackup>();
    final recipe = store.byId(recipeId);
    if (recipe == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Рецепт видалено')));
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  KIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Назад',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  KIconButton(
                    icon: Icons.ios_share_rounded,
                    tooltip: 'Поділитися з другом',
                    label: 'Поділитися',
                    color: KColors.tomatoDeep,
                    onPressed: () => shareRecipe(context, recipe),
                  ),
                  const SizedBox(width: 10),
                  _Menu(recipe: recipe),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  RecipeView(
                    recipe: recipe,
                    footer: backup.enabled
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                                color: KColors.greenSoft, borderRadius: BorderRadius.circular(16)),
                            child: const Row(
                              children: [
                                Icon(Icons.cloud_done_rounded, color: KColors.greenDeep),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Збережено на Google Диску як документ, читається й без додатку',
                                    style: TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w700, color: KColors.greenDeep),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.recipe});
  final Recipe recipe;

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити рецепт?'),
        content: Text('«${recipe.title}» зникне з додатку. Копія на Google Диску піде в кошик Диску.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Скасувати')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити', style: TextStyle(color: KColors.tomatoDeep, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final store = context.read<RecipeStore>();
    Navigator.of(context).pop();
    await store.delete(recipe.id);
  }

  @override
  Widget build(BuildContext context) {
    return KCard(
      radius: 14,
      shadow: 3,
      padding: EdgeInsets.zero,
      child: PopupMenuButton<String>(
        tooltip: 'Ще',
        icon: const Icon(Icons.more_horiz_rounded, color: KColors.ink),
        color: KColors.white,
        onSelected: (v) {
          switch (v) {
            case 'edit':
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => AddRecipeScreen(editing: recipe),
              ));
            case 'delete':
              _delete(context);
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Змінити')),
          PopupMenuItem(value: 'delete', child: Text('Видалити')),
        ],
      ),
    );
  }
}

/// Opens the system share sheet with a link that opens in a friend's Кухтик,
/// plus the plain text for friends who don't have the app yet.
Future<void> shareRecipe(BuildContext context, Recipe recipe) async {
  final store = context.read<RecipeStore>();
  var name = store.myName;
  if (name == null || name.isEmpty) {
    name = await askMyName(context);
    if (name == null || !context.mounted) return;
  }
  final link = shareLink(recipe, from: name);
  final text = '${recipe.title}\n'
      'Відкрий у Кухтику: $link\n\n'
      '${recipeToText(recipe.copyWith(), withMeta: true)}';
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(ShareParams(
    text: text,
    subject: recipe.title,
    sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
  ));
}

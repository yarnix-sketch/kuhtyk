import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/recipe_store.dart';
import '../logic/share_codec.dart';
import '../theme.dart';
import '../widgets/illustrations.dart';
import 'recipes_tab.dart';

/// Asks how to sign shared recipes ("Ярослав поділився рецептом").
Future<String?> askMyName(BuildContext context) async {
  final store = context.read<RecipeStore>();
  final controller = TextEditingController(text: store.myName ?? '');
  final name = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Як тебе підписати?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Друг побачить: «Ім\'я поділився рецептом».'),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Твоє ім\'я'),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Скасувати')),
        TextButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: const Text('Готово', style: TextStyle(fontWeight: FontWeight.w800, color: KColors.tomatoDeep)),
        ),
      ],
    ),
  );
  if (name == null || name.trim().isEmpty) return null;
  await store.setMyName(name);
  return name.trim();
}

class FriendsTab extends StatelessWidget {
  const FriendsTab({super.key, required this.onOpenLink});
  final void Function(String payload) onOpenLink;

  Future<void> _pasteLink(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    final match = RegExp(r'(https?://\S+|kuhtyk://\S+)').firstMatch(text);
    final uri = match == null ? null : Uri.tryParse(match.group(0)!);
    final payload = uri == null ? null : payloadFromUri(uri);
    if (!context.mounted) return;
    if (payload == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Скопіюй повідомлення з посиланням на рецепт і натисни ще раз')),
      );
      return;
    }
    onOpenLink(payload);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecipeStore>();
    final theme = Theme.of(context);
    final received = store.fromFriends;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text('Друзі', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 16),
        KCard(
          color: KColors.yellowSoft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KLogo(size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Як поділитися', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Відкрий рецепт і натисни «Поділитися». Надішли посилання в будь-який месенджер: '
                      'у друга з Кухтиком рецепт відкриється прямо в додатку.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        KCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          onTap: () => askMyName(context),
          child: Row(
            children: [
              const Icon(Icons.badge_outlined, color: KColors.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Мій підпис', style: TextStyle(fontWeight: FontWeight.w800)),
                      Text(store.myName ?? 'Ще не вказано', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const Icon(Icons.edit_outlined, color: KColors.inkSoft),
            ],
          ),
        ),
        const SizedBox(height: 14),
        KButton(
          label: 'Відкрити скопійоване посилання',
          icon: Icons.link_rounded,
          color: KColors.white,
          foreground: KColors.ink,
          expand: true,
          onPressed: () => _pasteLink(context),
        ),
        const SizedBox(height: 24),
        SectionLabel('Від друзів · ${received.length}'),
        const SizedBox(height: 10),
        if (received.isEmpty)
          Text('Тут з\'являться рецепти, якими поділяться з тобою.', style: theme.textTheme.bodyMedium)
        else
          for (final r in received) ...[
            RecipeCard(recipe: r),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

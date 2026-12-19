import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/recipe_store.dart';
import '../logic/share_codec.dart';
import '../theme.dart';
import 'add_recipe_screen.dart';
import 'friends_tab.dart';
import 'import_screen.dart';
import 'recipes_tab.dart';

/// Set by main() on the web build before Flutter touches the URL.
String? initialWebFragment;

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    _listenForLinks();
  }

  Future<void> _listenForLinks() async {
    if (kIsWeb) {
      // On the web build the shared recipe arrives in the address bar.
      final fragment = initialWebFragment ?? '';
      final payload = fragment.length > 20 ? fragment : null;
      if (payload != null) WidgetsBinding.instance.addPostFrameCallback((_) => openPayload(payload));
      return;
    }
    final appLinks = AppLinks();
    _links = appLinks.uriLinkStream.listen((uri) {
      final payload = payloadFromUri(uri);
      if (payload != null) openPayload(payload);
    });
  }

  void openPayload(String payload) {
    final store = context.read<RecipeStore>();
    final shared = decodeRecipe(payload, newId: store.newId());
    if (!mounted) return;
    if (shared == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Посилання пошкоджене, попроси надіслати ще раз')),
      );
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ImportScreen(shared: shared)));
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            const RecipesTab(),
            FriendsTab(onOpenLink: openPayload),
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(
        tab: _tab,
        onTab: (t) => setState(() => _tab = t),
        onAdd: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddRecipeScreen())),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.tab, required this.onTab, required this.onAdd});
  final int tab;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

  Widget _item(IconData icon, String label, int index) {
    final selected = tab == index;
    final color = selected ? KColors.tomatoDeep : KColors.inkSoft;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onTab(index),
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color),
                const SizedBox(height: 2),
                Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: KColors.white,
        border: Border(top: BorderSide(color: KColors.ink, width: 2.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
          child: Row(
            children: [
              _item(Icons.menu_book_rounded, 'Рецепти', 0),
              Tooltip(
                message: 'Додати рецепт',
                child: KCard(
                  color: KColors.tomato,
                  radius: 20,
                  shadow: 3,
                  padding: const EdgeInsets.all(14),
                  onTap: onAdd,
                  semanticLabel: 'Додати рецепт',
                  child: const Icon(Icons.add_rounded, color: KColors.white, size: 30),
                ),
              ),
              _item(Icons.people_alt_rounded, 'Друзі', 1),
            ],
          ),
        ),
      ),
    );
  }
}

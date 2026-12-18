import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/recipe_store.dart';
import '../logic/categories.dart';
import '../logic/illustration_picker.dart';
import '../logic/parser.dart';
import '../models/recipe.dart';
import '../theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/recipe_view.dart';
import 'recipe_screen.dart';

const sampleRecipe = '''Хінкалі
Час: 1 год 20 хв
Порцій: 4
Автор: бабуся Ніна

Інгредієнти:
Для тіста:
- Борошно — 500 г
- Вода холодна — 150 мл
- Сіль — 10 г
Для начинки:
- Фарш яловичина + свинина — 500 г
- Цибуля — 2 шт.
- Перець чорний мелений — 2 г
- Хмелі-сунелі — 3 г
- Кінза за смаком

Приготування:
1. Замісити тісто з борошна, води й солі, накрити і дати відпочити 30 хв.
2. Фарш змішати з дрібно порізаною цибулею, спеціями та водою до соковитості.
3. Розкачати тісто, нарізати кружечки, покласти начинку і зліпити хінкалі.
4. Варити в підсоленій воді 12 хв після спливання.

Поради:
Їдять руками, тримаючи за хвостик, спершу випивши бульйон.''';

/// Step 1: paste the recipe text.
class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, this.initialText, this.editing});
  final String? initialText;

  /// The recipe being edited, if any.
  final Recipe? editing;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialText ?? (widget.editing != null ? recipeToText(widget.editing!) : ''),
  );

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final t = data?.text?.trim();
    if (t == null || t.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('У буфері немає тексту')));
      return;
    }
    _text.text = _text.text.trim().isEmpty ? t : '${_text.text.trimRight()}\n$t';
  }

  void _format() {
    final parsed = parseRecipeText(_text.text);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => RecipeEditScreen(parsed: parsed, editing: widget.editing),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _text.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(widget.editing == null ? 'Новий рецепт' : 'Змінити рецепт')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Встав текст рецепту як є: з месенджера, нотатки чи сайту. '
                'Кухтик сам знайде назву, інгредієнти й кроки.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _text,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Наприклад:\nСирники від мами\n\nСир кисломолочний — 500 г\nЯйця — 2 шт.\nЦукор — 2 ст. л.\n\nУсе змішати, сформувати й обсмажити...',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: KButton(
                      label: 'Вставити',
                      icon: Icons.content_paste_rounded,
                      color: KColors.white,
                      foreground: KColors.ink,
                      onPressed: _paste,
                      expand: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: KButton(
                      label: 'Оформити',
                      icon: Icons.auto_awesome_rounded,
                      onPressed: hasText ? _format : null,
                      expand: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Step 2: check how it looks, fix the title, sections and picture, save.
class RecipeEditScreen extends StatefulWidget {
  const RecipeEditScreen({super.key, required this.parsed, this.editing});
  final ParsedRecipe parsed;
  final Recipe? editing;

  @override
  State<RecipeEditScreen> createState() => _RecipeEditScreenState();
}

class _RecipeEditScreenState extends State<RecipeEditScreen> {
  late final TextEditingController _title = TextEditingController(text: widget.parsed.title);
  late final TextEditingController _author =
      TextEditingController(text: widget.parsed.author ?? widget.editing?.author ?? '');
  late Set<String> _categories = {...widget.parsed.categories};
  late String _illustration = widget.parsed.illustration;
  bool _showAllCategories = false;

  @override
  void initState() {
    super.initState();
    // When editing, keep the user's own choices unless the text says otherwise.
    final e = widget.editing;
    if (e != null) {
      _categories = {...e.categories};
      _illustration = e.illustration;
    }
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    super.dispose();
  }

  Recipe _build(RecipeStore store) {
    final base = store.fromParsed(
      widget.parsed,
      id: widget.editing?.id,
      createdAt: widget.editing?.createdAt,
      receivedFrom: widget.editing?.receivedFrom,
    );
    final author = _author.text.trim();
    return Recipe(
      id: base.id,
      title: _title.text.trim().isEmpty ? base.title : _title.text.trim(),
      ingredients: base.ingredients,
      steps: base.steps,
      categories: _categories,
      servings: base.servings,
      time: base.time,
      notes: base.notes,
      author: author.isEmpty ? null : author,
      receivedFrom: base.receivedFrom,
      illustration: _illustration,
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
    );
  }

  Future<void> _save() async {
    final store = context.read<RecipeStore>();
    final recipe = _build(store);
    await store.upsert(recipe);
    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    nav.push(MaterialPageRoute(builder: (_) => RecipeScreen(recipeId: recipe.id)));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<RecipeStore>();
    final theme = Theme.of(context);
    final shownCategories = _showAllCategories
        ? allCategories
        : allCategories.where((c) => _categories.contains(c.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Ось що вийшло')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
        children: [
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontFamily: kTitleFont, fontWeight: FontWeight.w700, fontSize: 18),
            decoration: const InputDecoration(labelText: 'Назва'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _author,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Чий рецепт (необов\'язково)',
              hintText: 'мама, бабуся Ніна, тато',
            ),
          ),
          const SizedBox(height: 20),
          const SectionLabel('Картинка'),
          const SizedBox(height: 10),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dishIllustrationKeys.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final k = dishIllustrationKeys[i];
                final selected = k == _illustration;
                return Semantics(
                  label: dishLabels[k],
                  selected: selected,
                  button: true,
                  child: GestureDetector(
                    onTap: () => setState(() => _illustration = k),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: selected ? KColors.tomatoDeep : Colors.transparent, width: 3),
                      ),
                      child: DishTile(k, size: 60),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: SectionLabel('Розділи')),
              TextButton(
                onPressed: () => setState(() => _showAllCategories = !_showAllCategories),
                child: Text(_showAllCategories ? 'Лише вибрані' : 'Змінити',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: KColors.tomatoDeep)),
              ),
            ],
          ),
          if (shownCategories.isEmpty)
            Text('Кухтик не впізнав розділ. Натисни «Змінити» і вибери сам.', style: theme.textTheme.bodySmall)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in shownCategories)
                  KPill(
                    label: c.title,
                    selected: _categories.contains(c.id),
                    onTap: () => setState(() {
                      if (!_categories.remove(c.id)) _categories.add(c.id);
                    }),
                  ),
              ],
            ),
          const SizedBox(height: 24),
          const SectionLabel('Попередній перегляд'),
          const SizedBox(height: 10),
          if (widget.parsed.ingredients.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: KCard(
                color: KColors.yellowSoft,
                shadow: 0,
                child: Text(
                  'Не знайшов інгредієнтів. Спробуй написати кожен продукт з нового рядка, '
                  'наприклад «Борошно — 500 г», або додай рядок «Інгредієнти:».',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          RecipeView(recipe: _build(store)),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Expanded(
              child: KButton(
                label: 'Змінити текст',
                color: KColors.white,
                foreground: KColors.ink,
                onPressed: () => Navigator.of(context).pop(),
                expand: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KButton(label: 'Зберегти', icon: Icons.check_rounded, onPressed: _save, expand: true),
            ),
          ],
        ),
      ),
    );
  }
}

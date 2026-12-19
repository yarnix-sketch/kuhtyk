/// The built-in base of categories. A category shows up in the menu only once
/// at least one recipe belongs to it.
library;

enum CategoryGroup { dish, cuisine, theme }

class Category {
  const Category(this.id, this.title, this.group, this.keywords, {this.illustration});
  final String id;
  final String title;
  final CategoryGroup group;

  /// Lowercase word stems that hint at this category.
  final List<String> keywords;

  /// Default illustration key for recipes of this category.
  final String? illustration;
}

const List<Category> allCategories = [
  // Dish types.
  Category('soups', 'Перші страви', CategoryGroup.dish, [
    'суп', 'борщ', 'юшк', 'бульйон', 'солянк', 'розсольник', 'окрошк',
    'харчо', 'капусняк', 'крем-суп', 'щі', 'рамен', 'фо бо', 'гаспачо',
  ], illustration: 'soup'),
  Category('mains', 'Другі страви', CategoryGroup.dish, [
    'котлет', 'плов', 'хінкал', 'варени', 'пельмен', 'рагу', 'запіканк',
    'голубц', 'деруни', 'гуляш', 'стейк', 'відбивн', 'тушкован', 'печеня',
    'зраз', 'фарширован', 'гарнір', 'паст', 'спагеті', 'різотто', 'лазань',
    'манти', 'долма', 'чахохбілі', 'шніцель', 'курка', 'риба', 'філе',
    'макарон', 'каша', 'пюре', 'картопл', 'бефстроганов', 'тефтел',
    'фрикадел', 'лагман', 'буріто', 'тако', 'шашлик', 'люля',
  ], illustration: 'pot'),
  Category('salads', 'Салати', CategoryGroup.dish, [
    'салат', 'вінегрет', 'олів\'є', 'олівʼє', 'цезар', 'шуба',
  ], illustration: 'salad'),
  Category('snacks', 'Закуски', CategoryGroup.dish, [
    'закуск', 'бутерброд', 'канапе', 'брускет', 'паштет', 'хумус',
    'гуакамоле', 'рулетик', 'тарталетк', 'намазк', 'холодець', 'сало',
  ], illustration: 'snack'),
  Category('baking', 'Випічка', CategoryGroup.dish, [
    'пиріг', 'пирог', 'пиріжк', 'булоч', 'хліб', 'хачапурі', 'піца',
    'круасан', 'штрудел', 'паляниц', 'пампушк', 'багет', 'лаваш', 'кекс',
    'мафін', 'печиво', 'дріжджове тісто', 'листкове', 'пончик',
  ], illustration: 'bread'),
  Category('desserts', 'Десерти', CategoryGroup.dish, [
    'торт', 'десерт', 'тірамісу', 'пудинг', 'морозиво', 'мус', 'крем',
    'чізкейк', 'цукерк', 'желе', 'панакота', 'брауні', 'тістечк', 'наполеон',
    'медовик', 'шоколад', 'безе', 'макарун', 'карамел',
  ], illustration: 'cake'),
  Category('breakfast', 'Сніданки', CategoryGroup.dish, [
    'сніданок', 'омлет', 'яєчн', 'млинц', 'млинч', 'оладк', 'оладь',
    'гранол', 'вівсянк', 'тост', 'шакшук', 'скрембл', 'сирники',
  ], illustration: 'pancake'),
  Category('sauces', 'Соуси й маринади', CategoryGroup.dish, [
    'соус', 'маринад', 'заправк', 'підлив', 'аджик', 'ткемал', 'сацебел',
    'песто', 'кетчуп', 'майонез домашн', 'дзадзикі', 'тартар', 'гірчиц',
  ], illustration: 'jar'),
  Category('drinks', 'Напої', CategoryGroup.dish, [
    'компот', 'узвар', 'лимонад', 'коктейл', 'глінтвейн', 'чай', 'кава',
    'смузі', 'морс', 'кисіль', 'наливк', 'настоянк', 'какао-напій', 'квас',
  ], illustration: 'drink'),
  Category('preserves', 'Заготовки', CategoryGroup.dish, [
    'на зиму', 'закрут', 'консерв', 'варення', 'джем', 'повидло',
    'мариновані огірк', 'квашен', 'солоні огірк', 'лечо', 'ікра кабачков',
    'стерилізу',
  ], illustration: 'jar'),

  // Cuisines.
  Category('ukrainian', 'Українська кухня', CategoryGroup.cuisine, [
    'борщ', 'варени', 'деруни', 'голубц', 'сало', 'пампушк', 'узвар',
    'кутя', 'капусняк', 'галушк', 'бануш', 'паляниц', 'холодець',
    'грибна юшка', 'юшк', 'по-українськи', 'українськ', 'налисник', 'вергун',
    'крученик', 'січеник', 'товченик',
  ]),
  Category('georgian', 'Грузинська кухня', CategoryGroup.cuisine, [
    'хінкал', 'хачапурі', 'хмелі-сунелі', 'хмелі сунелі', 'сацив',
    'сацебел', 'ткемал', 'чахохбілі', 'лобіо', 'пхалі', 'харчо', 'аджик',
    'чурчхел', 'шкмерулі', 'чашушулі', 'грузинськ', 'уцхо-сунелі', 'сулугуні',
  ]),
  Category('italian', 'Італійська кухня', CategoryGroup.cuisine, [
    'паст', 'спагеті', 'різотто', 'піца', 'лазань', 'пармезан', 'моцарел',
    'тірамісу', 'панакота', 'песто', 'карбонар', 'болоньєз', 'брускет',
    'фокач', 'ньокі', 'італійськ', 'маскарпоне', 'прошуто',
  ]),
  Category('asian', 'Азійська кухня', CategoryGroup.cuisine, [
    'суші', 'рол', 'рамен', 'місо', 'соєвий соус', 'соєв', 'вок', 'теріякі',
    'кімчі', 'фо бо', 'пад тай', 'карі', 'кокосове молоко', 'імбир',
    'рисовий оцет', 'нори', 'васабі', 'японськ', 'китайськ', 'корейськ',
    'тайськ', 'удон', 'локшина фунчоза', 'фунчоз',
  ]),
  Category('uzbek', 'Узбецька кухня', CategoryGroup.cuisine, [
    'плов', 'лагман', 'самс', 'манти', 'шурп', 'зір', 'узбецьк', 'казан',
  ]),
  Category('french', 'Французька кухня', CategoryGroup.cuisine, [
    'круасан', 'кіш', 'рататуй', 'крем-брюле', 'жульєн', 'француз',
    'бешамель', 'конфі', 'еклер', 'профітрол', 'макарун', 'тарт',
  ]),
  Category('mexican', 'Мексиканська кухня', CategoryGroup.cuisine, [
    'тако', 'буріто', 'гуакамоле', 'начос', 'кесаділ', 'тортиль', 'сальса',
    'мексиканськ', 'халапеньо', 'чилі кон карне',
  ]),
  Category('middle_east', 'Близькосхідна кухня', CategoryGroup.cuisine, [
    'хумус', 'фалафел', 'шакшук', 'тахін', 'кускус', 'кус-кус', 'табуле',
    'шаурм', 'пахлав', 'долма', 'кебаб', 'бабагануш', 'нут',
  ]),

  // Themes.
  Category('grill', 'Мангал', CategoryGroup.theme, [
    'шашлик', 'мангал', 'гриль', 'барбекю', 'шампур', 'решітк', 'вугілл',
    'люля', 'на вогні', 'маринад для м', 'кебаб', 'ковбаск', 'реберц',
  ], illustration: 'skewer'),
  Category('holiday', 'Святковий стіл', CategoryGroup.theme, [
    'святков', 'новорічн', 'різдв', 'кутя', 'паск', 'великодн', 'на свято',
    'день народження', 'святвечір',
  ]),
  Category('lent', 'Пісне й веган', CategoryGroup.theme, [
    'пісн', 'веган', 'вегетаріан', 'без м\'яса', 'без мʼяса',
  ]),
  Category('kids', 'Для дітей', CategoryGroup.theme, [
    'для дітей', 'дитяч', 'малюк',
  ]),
  Category('quick', 'Швидко', CategoryGroup.theme, [
    'швидк', 'за 5 хвилин', 'за 10 хвилин', 'за 15 хвилин', 'нашвидкуруч',
    'на швидку руку', 'поспіх',
  ]),
];

final Map<String, Category> categoriesById = {
  for (final c in allCategories) c.id: c,
};

int _hits(String text, List<String> keywords) {
  var n = 0;
  for (final k in keywords) {
    if (text.contains(k)) n++;
  }
  return n;
}

/// Guesses categories from a recipe's title and full text.
/// Picks the best dish type, any cuisines with a clear signal and any themes.
Set<String> detectCategories({
  required String title,
  required String body,
  int? totalMinutes,
}) {
  final t = title.toLowerCase();
  final b = body.toLowerCase();
  final result = <String>{};

  // Dish type: title counts much more than the body.
  String? bestDish;
  var bestScore = 0;
  for (final c in allCategories.where((c) => c.group == CategoryGroup.dish)) {
    final score = _hits(t, c.keywords) * 5 + _hits(b, c.keywords);
    if (score > bestScore) {
      bestScore = score;
      bestDish = c.id;
    }
  }
  if (bestDish != null && bestScore >= 2) result.add(bestDish);

  for (final c in allCategories.where((c) => c.group == CategoryGroup.cuisine)) {
    final score = _hits(t, c.keywords) * 3 + _hits(b, c.keywords);
    if (score >= 3) result.add(c.id);
  }

  for (final c in allCategories.where((c) => c.group == CategoryGroup.theme)) {
    final score = _hits(t, c.keywords) * 3 + _hits(b, c.keywords);
    if (score >= 2 || (c.id == 'grill' && score >= 1)) result.add(c.id);
  }
  if (totalMinutes != null && totalMinutes <= 20) result.add('quick');

  return result;
}

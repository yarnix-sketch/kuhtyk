import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/drive_backup.dart';
import 'data/recipe_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

Future<void> main() async {
  // On the web build a shared recipe arrives in the address bar after '#'.
  if (kIsWeb) initialWebFragment = Uri.base.fragment;
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Rubik', 'Nunito']) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$font.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
  final store = await RecipeStore.open();
  final backup = DriveBackup(store);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider.value(value: backup),
      ],
      child: const KuhtykApp(),
    ),
  );
}

class KuhtykApp extends StatelessWidget {
  const KuhtykApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кухтик',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('uk'),
      supportedLocales: const [Locale('uk'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: const HomeShell(),
    );
  }
}

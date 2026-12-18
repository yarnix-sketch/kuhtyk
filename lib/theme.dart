/// Кухтик's bright cartoon look: thick dark outlines, hard offset shadows.
library;

import 'package:material_ui/material_ui.dart';

abstract final class KColors {
  static const tomato = Color(0xFFFF5A1F);
  static const tomatoDeep = Color(0xFFD63A17); // for white text / small colored text
  static const yellow = Color(0xFFFFC400);
  static const yellowSoft = Color(0xFFFFE066);
  static const green = Color(0xFF1DB954);
  static const greenSoft = Color(0xFFB9F0CF);
  static const greenDeep = Color(0xFF1E6B3D);
  static const pink = Color(0xFFFF8FB1);
  static const cream = Color(0xFFFFF4DC);
  static const sand = Color(0xFFF3EADC);
  static const ink = Color(0xFF2B211B);
  static const inkSoft = Color(0xFF5C4A3D);
  static const white = Color(0xFFFFFFFF);
}

const _rubik = 'Rubik';
const _nunito = 'Nunito';

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: KColors.tomato,
    primary: KColors.tomatoDeep,
    onPrimary: KColors.white,
    secondary: KColors.yellow,
    surface: KColors.cream,
    onSurface: KColors.ink,
    error: const Color(0xFFB3261E),
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: _nunito);
  final text = base.textTheme.apply(bodyColor: KColors.ink, displayColor: KColors.ink);
  return base.copyWith(
    scaffoldBackgroundColor: KColors.cream,
    textTheme: text.copyWith(
      headlineLarge: const TextStyle(fontFamily: _rubik, fontWeight: FontWeight.w800, fontSize: 32, color: KColors.ink, height: 1.1),
      headlineMedium: const TextStyle(fontFamily: _rubik, fontWeight: FontWeight.w800, fontSize: 26, color: KColors.ink),
      titleLarge: const TextStyle(fontFamily: _rubik, fontWeight: FontWeight.w700, fontSize: 20, color: KColors.ink),
      titleMedium: const TextStyle(fontFamily: _nunito, fontWeight: FontWeight.w800, fontSize: 18, color: KColors.ink),
      bodyLarge: const TextStyle(fontFamily: _nunito, fontSize: 16, color: KColors.ink, height: 1.45),
      bodyMedium: const TextStyle(fontFamily: _nunito, fontSize: 15, color: KColors.ink, height: 1.4),
      bodySmall: const TextStyle(fontFamily: _nunito, fontSize: 13, color: KColors.inkSoft),
      labelLarge: const TextStyle(fontFamily: _nunito, fontWeight: FontWeight.w800, fontSize: 15),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: KColors.cream,
      foregroundColor: KColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: _rubik, fontWeight: FontWeight.w800, fontSize: 22, color: KColors.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: KColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: KColors.inkSoft),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: KColors.ink, width: 2.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: KColors.ink, width: 2.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: KColors.tomatoDeep, width: 3),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: KColors.ink,
      contentTextStyle: const TextStyle(fontFamily: _nunito, color: KColors.white, fontWeight: FontWeight.w700),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: KColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: KColors.ink, width: 2.5),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? KColors.white : KColors.inkSoft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? KColors.green : KColors.sand),
      trackOutlineColor: const WidgetStatePropertyAll(KColors.ink),
    ),
  );
}

const kTitleFont = _rubik;

/// White card with a thick outline and a hard offset shadow.
class KCard extends StatelessWidget {
  const KCard({
    super.key,
    required this.child,
    this.color = KColors.white,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.shadow = 4,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final double radius;
  final double shadow;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: const BorderSide(color: KColors.ink, width: 2.5),
    );
    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = InkWell(
        customBorder: shape,
        onTap: onTap,
        child: content,
      );
    }
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadow > 0
              ? [BoxShadow(color: KColors.ink, offset: Offset(shadow, shadow))]
              : null,
        ),
        child: Material(color: color, shape: shape, clipBehavior: Clip.antiAlias, child: content),
      ),
    );
  }
}

/// Chunky primary button.
class KButton extends StatelessWidget {
  const KButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = KColors.tomatoDeep,
    this.foreground = KColors.white,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color foreground;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, color: foreground, size: 22), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: _nunito, fontWeight: FontWeight.w800, fontSize: 16, color: foreground),
          ),
        ),
      ],
    );
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: KCard(
        color: color,
        radius: 16,
        shadow: 3,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        onTap: onPressed,
        child: row,
      ),
    );
  }
}

/// Square outlined icon button (back, share, settings).
class KIconButton extends StatelessWidget {
  const KIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed, this.color = KColors.ink, this.label});
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: KCard(
        radius: 14,
        shadow: 3,
        padding: EdgeInsets.symmetric(horizontal: label == null ? 10 : 14, vertical: 10),
        onTap: onPressed,
        semanticLabel: label == null ? tooltip : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            if (label != null) ...[
              const SizedBox(width: 8),
              Text(label!, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: color)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Rounded pill used for categories.
class KPill extends StatelessWidget {
  const KPill({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? KColors.tomatoDeep : KColors.white,
        shape: const StadiumBorder(side: BorderSide(color: KColors.ink, width: 2.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: selected ? KColors.white : KColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1, color: KColors.inkSoft),
      );
}

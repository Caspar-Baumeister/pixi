import 'package:flutter/material.dart';

/// Pixi design tokens: warm paper, white cards, one colour per habit.
class PixiColors {
  PixiColors._();

  static const Color paper = Color(0xFFFAF6F0);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFEFE8DE);
  static const Color soft = Color(0xFFF6F1EA);
  static const Color ink = Color(0xFF2A2521);
  static const Color inkSoft = Color(0xFF6B625A);
  static const Color muted = Color(0xFF91877C);
  static const Color faint = Color(0xFFC2B8AB);

  /// Days that do not count: future, not planned, before the habit existed.
  static const Color neutral = Color(0xFFF2EDE6);
  static const Color dim = Color(0xFFE9E2D8);
  static const Color danger = Color(0xFFD9534F);

  /// Colours a habit can have.
  static const List<Color> habit = [
    Color(0xFFE9A13B), // amber
    Color(0xFFE56B52), // coral
    Color(0xFFD7739A), // pink
    Color(0xFF8E5A7E), // plum
    Color(0xFF2A9D94), // teal
    Color(0xFF6C8FC7), // blue
    Color(0xFF7FA36B), // sage
    Color(0xFFC4634F), // terracotta
    Color(0xFFD9B44A), // honey
    Color(0xFFA48FD6), // lilac
    Color(0xFF5BA9C9), // sky
    Color(0xFFA4BC55), // olive
  ];

  /// App accent (buttons, switches, overview), chosen in the settings.
  /// The first one is the default: the amber of the app icon.
  static const List<Color> accents = [
    Color(0xFFE9A13B),
    Color(0xFFE56B52),
    Color(0xFFD7739A),
    Color(0xFF8E5A7E),
    Color(0xFF2A9D94),
  ];
  static const List<String> accentNames = ['theme_apricot', 'theme_coral', 'theme_rose', 'theme_plum', 'theme_teal'];

  static Color accent(int i) => accents[i.clamp(0, accents.length - 1)];

  /// How much of the habit colour a done day shows, by level: light, medium,
  /// full. The widgets use the same numbers (ios/PixiWidgets/WidgetViews.swift).
  static const List<double> levelStrength = [.42, .68, 1];

  /// Fill of a done day of [level] (1 light, 2 medium, 3 full): the habit
  /// colour laid over the fill of an open day, [open].
  static Color level(Color color, int level, Color open) => Color.lerp(open, color, levelStrength[level.clamp(1, 3) - 1])!;
}

class PixiText {
  PixiText._();

  static const String display = 'Fraunces';
  static const String body = 'Manrope';

  static TextStyle w(double size, int weight, {Color color = PixiColors.ink, double? height, double spacing = 0}) => TextStyle(
        fontFamily: body,
        fontSize: size,
        height: height,
        letterSpacing: spacing,
        color: color,
        fontWeight: FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)],
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );

  /// Big numbers and screen titles.
  static TextStyle heavy(double size, {Color color = PixiColors.ink}) => w(size, 800, color: color, height: 1.05, spacing: -size * .025);
  static TextStyle title({double size = 17, Color color = PixiColors.ink}) => w(size, 700, color: color, spacing: -.15);
  static TextStyle body1({double size = 15, Color color = PixiColors.ink}) => w(size, 600, color: color, height: 1.3);
  static TextStyle label({double size = 13, Color color = PixiColors.muted}) => w(size, 600, color: color, height: 1.25);
  static TextStyle caps({Color color = PixiColors.muted}) => w(12.5, 700, color: color, spacing: .9);
  static TextStyle button({Color color = Colors.white, double size = 17}) => w(size, 700, color: color);

  /// Serif, for the month band of the year circle and for headlines in the first-run flow.
  static TextStyle serif(double size, {Color color = PixiColors.ink, int weight = 600}) => TextStyle(
        fontFamily: display,
        fontSize: size,
        height: 1.12,
        letterSpacing: -0.3,
        color: color,
        fontWeight: FontWeight.w600,
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );
}

const List<BoxShadow> kCardShadow = [BoxShadow(color: Color(0x123C2814), blurRadius: 2, offset: Offset(0, 1))];

ThemeData buildPixiTheme([Color accent = const Color(0xFFE9A13B)]) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: PixiColors.paper,
    colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light, surface: PixiColors.paper, primary: accent),
    fontFamily: PixiText.body,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: PixiColors.paper,
      foregroundColor: PixiColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    textTheme: base.textTheme.apply(bodyColor: PixiColors.ink, displayColor: PixiColors.ink, fontFamily: PixiText.body),
    dividerColor: PixiColors.line,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: PixiColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(34))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: PixiColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: accent, selectionColor: accent.withValues(alpha: .25), selectionHandleColor: accent),
  );
}

extension PixiColorX on Color {
  /// Mix with another colour, t in 0..1.
  Color mix(Color other, double t) => Color.lerp(this, other, t)!;

  /// This colour thinned out on white (or another ground).
  Color tint(double t, [Color ground = Colors.white]) => Color.lerp(ground, this, t)!;

  bool get isDark => computeLuminance() < 0.35;
}

int colorToInt(Color c) => c.toARGB32();
Color colorFromInt(int v) => Color(v);

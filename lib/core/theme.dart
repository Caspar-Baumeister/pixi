import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The light look: warm paper, white cards. Use it directly only for things
/// that look the same in both modes, like the cards and posters people share.
class PixiLight {
  PixiLight._();

  static const Color paper = Color(0xFFFAF6F0);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFEFE8DE);
  static const Color soft = Color(0xFFF6F1EA);
  static const Color ink = Color(0xFF2A2521);
  static const Color inkSoft = Color(0xFF6B625A);
  static const Color muted = Color(0xFF91877C);
  static const Color faint = Color(0xFFC2B8AB);
  static const Color neutral = Color(0xFFF2EDE6);
  static const Color dim = Color(0xFFE9E2D8);
}

/// The dark look: espresso. The widgets use the same numbers
/// (ios/PixiWidgets/WidgetViews.swift).
class PixiNight {
  PixiNight._();

  static const Color paper = Color(0xFF171412);
  static const Color card = Color(0xFF211D1A);
  static const Color line = Color(0xFF332D28);
  static const Color soft = Color(0xFF2C2723);
  static const Color ink = Color(0xFFF6F0E8);
  static const Color inkSoft = Color(0xFFCBC1B6);
  static const Color muted = Color(0xFFA1968A);
  static const Color faint = Color(0xFF6F665D);
  static const Color neutral = Color(0xFF2C2723);
  static const Color dim = Color(0xFF3A332D);
}

/// Pixi design tokens of the current look, one colour per habit. [dark] is
/// set by the app (app.dart), which then also rebuilds every widget.
class PixiColors {
  PixiColors._();

  static bool dark = false;

  static Color get paper => dark ? PixiNight.paper : PixiLight.paper;
  static Color get card => dark ? PixiNight.card : PixiLight.card;
  static Color get line => dark ? PixiNight.line : PixiLight.line;
  static Color get soft => dark ? PixiNight.soft : PixiLight.soft;
  static Color get ink => dark ? PixiNight.ink : PixiLight.ink;
  static Color get inkSoft => dark ? PixiNight.inkSoft : PixiLight.inkSoft;
  static Color get muted => dark ? PixiNight.muted : PixiLight.muted;
  static Color get faint => dark ? PixiNight.faint : PixiLight.faint;

  /// Days that do not count: future, not planned, before the habit existed.
  static Color get neutral => dark ? PixiNight.neutral : PixiLight.neutral;
  static Color get dim => dark ? PixiNight.dim : PixiLight.dim;
  static const Color danger = Color(0xFFD9534F);

  /// Text and icons on a surface of [ink].
  static Color get onInk => dark ? PixiNight.paper : Colors.white;

  /// The chosen half of a segmented control.
  static Color get raised => dark ? const Color(0xFF453C35) : Colors.white;

  /// Behind sheets and pickers.
  static Color get barrier => dark ? const Color(0x8C000000) : PixiLight.ink.withValues(alpha: .18);

  /// The colour [argb] of a habit as it is shown: on espresso the darker ones
  /// are lifted a little. What is stored never changes.
  static Color hue(int argb) => shown(Color(argb), dark);

  static Color shown(Color c, bool dark) {
    if (!dark) return c;
    final h = HSLColor.fromColor(c);
    return h.lightness >= .66 ? c : h.withLightness(h.lightness + (.66 - h.lightness) * .35).toColor();
  }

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

  static TextStyle w(double size, int weight, {Color? color, double? height, double spacing = 0}) => TextStyle(
        fontFamily: body,
        fontSize: size,
        height: height,
        letterSpacing: spacing,
        color: color ?? PixiColors.ink,
        fontWeight: FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)],
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );

  /// Big numbers and screen titles.
  static TextStyle heavy(double size, {Color? color}) => w(size, 800, color: color, height: 1.05, spacing: -size * .025);
  static TextStyle title({double size = 17, Color? color}) => w(size, 700, color: color, spacing: -.15);
  static TextStyle body1({double size = 15, Color? color}) => w(size, 600, color: color, height: 1.3);
  static TextStyle label({double size = 13, Color? color}) => w(size, 600, color: color ?? PixiColors.muted, height: 1.25);
  static TextStyle caps({Color? color}) => w(12.5, 700, color: color ?? PixiColors.muted, spacing: .9);
  static TextStyle button({Color? color, double size = 17}) => w(size, 700, color: color ?? Colors.white);

  /// Serif, for the month band of the year circle and for headlines in the first-run flow.
  static TextStyle serif(double size, {Color? color, int weight = 600}) => TextStyle(
        fontFamily: display,
        fontSize: size,
        height: 1.12,
        letterSpacing: -0.3,
        color: color ?? PixiColors.ink,
        fontWeight: FontWeight.w600,
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );
}

/// The edge of a card: a soft shadow on paper, a hairline on espresso.
List<BoxShadow> get kCardShadow => PixiColors.dark ? const [BoxShadow(color: PixiNight.line, spreadRadius: 1)] : kPaperShadow;
const List<BoxShadow> kPaperShadow = [BoxShadow(color: Color(0x123C2814), blurRadius: 2, offset: Offset(0, 1))];

ThemeData buildPixiTheme([Color accent = const Color(0xFFE9A13B)]) {
  final brightness = PixiColors.dark ? Brightness.dark : Brightness.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: PixiColors.paper,
    colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: brightness, surface: PixiColors.paper, primary: accent),
    fontFamily: PixiText.body,
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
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
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: PixiColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(34))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: PixiColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: accent, selectionColor: accent.withValues(alpha: .25), selectionHandleColor: accent),
  );
}

/// The status bar of the current look.
SystemUiOverlayStyle pixiOverlay() => SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: PixiColors.dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: PixiColors.dark ? Brightness.dark : Brightness.light,
    );

/// Is the app dark? [look] is the setting: 0 like the phone, 1 light, 2 dark.
bool pixiDark(int look, Brightness phone) => look == 2 || (look == 0 && phone == Brightness.dark);

/// Builds and paints everything below [root] again: the tokens are plain
/// getters, so no widget is told when they change.
void repaintAll(BuildContext root) {
  void build(Element e) {
    e.markNeedsBuild();
    e.visitChildren(build);
  }

  void paint(RenderObject o) {
    o.markNeedsPaint();
    o.visitChildren(paint);
  }

  build(root as Element);
  final o = root.findRenderObject();
  if (o != null) paint(o);
}

extension PixiColorX on Color {
  /// Mix with another colour, t in 0..1.
  Color mix(Color other, double t) => Color.lerp(this, other, t)!;

  /// This colour thinned out on a card (or another ground). On espresso it
  /// takes a little more of it to be seen.
  Color tint(double t, [Color? ground]) {
    final g = ground ?? PixiColors.card;
    return Color.lerp(g, this, (g == PixiNight.card || g == PixiNight.paper) && t < .5 ? t * 1.2 : t)!;
  }

  bool get isDark => computeLuminance() < 0.35;
}

int colorToInt(Color c) => c.toARGB32();
Color colorFromInt(int v) => Color(v);

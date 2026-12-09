import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/habit.dart';
import 'demo_data.dart';

/// Store screenshot mode: `flutter run --dart-define=SCREENSHOT=true`
/// Seeds a full, good-looking year, skips the first-run flow and unlocks Pro.
const bool kScreenshotMode = bool.fromEnvironment('SCREENSHOT');

/// Language of the demo data and the UI in screenshot mode ("de" or "en").
const String kScreenshotLang = String.fromEnvironment('SHOT_LANG', defaultValue: '');

/// Language override (screenshot mode only). null = system language.
final localeOverrideProvider = StateProvider<Locale?>((ref) => kScreenshotLang.isEmpty ? null : Locale(kScreenshotLang));

AppData buildScreenshotData() => Demo.data(de: kScreenshotLang == 'de');

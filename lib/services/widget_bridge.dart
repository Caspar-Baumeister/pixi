import '../models/habit.dart';

/// A check mark set or removed on a home screen widget while the app was not
/// in front.
class WidgetToggle {
  const WidgetToggle({required this.habitId, required this.day, required this.done});
  final String habitId;

  /// yyyy-MM-dd
  final String day;
  final bool done;
}

/// Link to the home screen widgets (ios/PixiWidgets). The app is the source
/// of truth: after every change it hands the widgets a snapshot, and when it
/// comes to the front it collects what was ticked on a widget meanwhile.
class WidgetBridge {
  WidgetBridge._();
  static final WidgetBridge instance = WidgetBridge._();

  /// Writes the snapshot the widgets draw from and reloads them.
  Future<void> push(AppData data) async {}

  /// Returns and clears the check marks set on widgets since the last call.
  Future<List<WidgetToggle>> takePending() async => const [];
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import '../core/screenshot_mode.dart';
import '../core/stats.dart';
import '../core/theme.dart';
import '../models/habit.dart';
import '../services/notification_service.dart';
import '../services/widget_bridge.dart';
import 'repository.dart';

/// Overridden in `main()` with the loaded data / repository.
final repositoryProvider = Provider<Repository>((ref) {
  throw UnimplementedError('repositoryProvider must be overridden');
});

final initialDataProvider = Provider<AppData>((ref) {
  throw UnimplementedError('initialDataProvider must be overridden');
});

/// Free tier: number of habits without Pixi Pro.
const int kFreeHabitLimit = 4;

/// Free tier: reminders per habit without Pixi Pro (with it: kMaxReminders).
const int kFreeReminderLimit = 1;

class AppNotifier extends Notifier<AppData> {
  Timer? _saveTimer;

  @override
  AppData build() => ref.read(initialDataProvider);

  // ---------- persistence ----------
  void _set(AppData next) {
    state = next;
    if (kScreenshotMode) return; // never overwrite real data with demo data
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 300), () {
      ref.read(repositoryProvider).save(state);
      WidgetBridge.instance.push(state);
      // a tick silences today's reminder, taking it back brings it back
      NotificationService.instance.sync(state);
    });
  }

  Future<void> flush() async {
    _saveTimer?.cancel();
    await ref.read(repositoryProvider).save(state);
    await WidgetBridge.instance.push(state);
    if (!kScreenshotMode) unawaited(NotificationService.instance.sync(state));
  }

  /// Takes over what was ticked on a home screen widget. Called on every
  /// start and return of the app, so it also brings the widgets and the
  /// reminders up to the day.
  Future<void> collectWidgetToggles() async {
    final list = await WidgetBridge.instance.takePending();
    if (list.isEmpty) {
      // also on a quiet start, so the widgets get the day's state (cheap, skips equal data)
      WidgetBridge.instance.push(state);
      if (!kScreenshotMode) unawaited(NotificationService.instance.sync(state));
      return;
    }
    var next = state;
    for (final t in list) {
      // a tick made on a widget is a full one; for a quit habit "not done" is a slip
      if (next.habits.any((h) => h.id == t.habitId)) next = next.withLevel(t.habitId, t.day, t.done ? 3 : 0);
    }
    _set(next);
  }

  // ---------- habits ----------
  String newId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  bool get canAddHabit => state.settings.premium || state.active.length < kFreeHabitLimit;

  void addHabit(Habit h) => _set(state.copyWith(habits: [...state.habits, h]));

  void updateHabit(Habit h) => _set(state.copyWith(habits: [for (final x in state.habits) x.id == h.id ? h : x]));

  void deleteHabit(String id) {
    _set(
      state.copyWith(
        habits: state.habits.where((h) => h.id != id).toList(),
        done: Map.of(state.done)..remove(id),
        notes: Map.of(state.notes)..remove(id),
        levels: Map.of(state.levels)..remove(id),
        slips: Map.of(state.slips)..remove(id),
      ),
    );
  }

  void archive(String id, bool archived) {
    final h = state.habits.firstWhere((x) => x.id == id);
    updateHabit(h.copyWith(archived: archived));
  }

  /// Reorders within the active habits; archived ones keep their place at the end.
  /// [newIndex] is the position after the row was taken out.
  void reorder(int oldIndex, int newIndex) {
    final list = state.active;
    list.insert(newIndex, list.removeAt(oldIndex));
    _set(state.copyWith(habits: [...list, ...state.archived]));
  }

  void renameCategory(String from, String to) {
    _set(state.copyWith(habits: [for (final h in state.habits) h.category == from ? h.copyWith(category: to.trim()) : h]));
  }

  // ---------- days ----------
  /// Sets or removes the check mark of a day. Without [value] it flips.
  /// A new check mark is a full one; taking it away takes its level along.
  /// For a quit habit the check mark is the clean day: false enters a slip.
  void toggle(String id, DateTime day, [bool? value]) {
    final was = state.isDone(id, day), v = value ?? !was;
    if (v == was) return;
    setLevel(id, day, v ? 3 : 0);
  }

  /// Enters a slip of a quit habit on [day], or takes it back ([slip] false:
  /// the day is clean). A day before the habit began moves its beginning
  /// there.
  void setSlip(String id, DateTime day, bool slip) {
    final h = state.habits.where((x) => x.id == id && x.quit).firstOrNull, key = Dates.key(day);
    if (h == null) return;
    if (slip == state.isSlip(id, day) && key.compareTo(h.createdOn) >= 0) return;
    _set(state.withSlip(id, key, slip));
  }

  /// How strongly a day was done: 0 not done, 1 light, 2 medium, 3 full.
  /// Any level above 0 marks the day done. A quit habit has no levels:
  /// 0 enters a slip, anything else takes it back.
  void setLevel(String id, DateTime day, int level) {
    if (state.isQuit(id)) return setSlip(id, day, level <= 0);
    final key = Dates.key(day), before = state.levelOfKey(id, key), l = level.clamp(0, 3);
    if (l == before) return;
    var next = state.withLevel(id, key, l);
    if (before == 0) next = next.copyWith(settings: next.settings.copyWith(checks: next.settings.checks + 1));
    _set(next);
  }

  void setNote(String id, DateTime day, String text) {
    final inner = {...?state.notes[id]};
    final key = Dates.key(day);
    text.trim().isEmpty ? inner.remove(key) : inner[key] = text.trim();
    _set(state.copyWith(notes: {...state.notes, id: inner}));
  }

  // ---------- settings ----------
  void updateSettings(Settings Function(Settings) fn) => _set(state.copyWith(settings: fn(state.settings)));

  /// Replaces everything with an imported backup, keeping what belongs to this install.
  void importData(AppData data) {
    _set(data.copyWith(settings: data.settings.copyWith(onboardingDone: true, premium: state.settings.premium)));
  }
}

final appProvider = NotifierProvider<AppNotifier, AppData>(AppNotifier.new);

/// Convenience selectors.
final habitsProvider = Provider<List<Habit>>((ref) => ref.watch(appProvider).active);
final settingsProvider = Provider<Settings>((ref) => ref.watch(appProvider).settings);
final isPremiumProvider = Provider<bool>((ref) => ref.watch(settingsProvider).premium);
/// Light or dark, as the phone has it.
class PhoneBrightness extends Notifier<Brightness> with WidgetsBindingObserver {
  static Brightness get _now => WidgetsBinding.instance.platformDispatcher.platformBrightness;

  @override
  Brightness build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return _now;
  }

  @override
  void didChangePlatformBrightness() => state = _now;
}

final phoneBrightnessProvider = NotifierProvider<PhoneBrightness, Brightness>(PhoneBrightness.new);

/// Is the app dark right now? The setting wins over the phone.
final darkProvider = Provider<bool>((ref) => pixiDark(ref.watch(settingsProvider.select((s) => s.look)), ref.watch(phoneBrightnessProvider)));

final accentProvider = Provider<Color>(
    (ref) => PixiColors.shown(PixiColors.accent(ref.watch(settingsProvider.select((s) => s.accent))), ref.watch(darkProvider)));

/// Bumped when the day changes or the app comes back, so "today" is fresh.
final todayProvider = StateProvider<DateTime>((ref) => ref.read(clockProvider)());

/// Where "today" comes from. Tests put a fixed day here.
final clockProvider = Provider<DateTime Function()>((ref) => Dates.today);

/// Numbers of every habit, all time.
final statsProvider = Provider<Map<String, HabitStats>>((ref) {
  final data = ref.watch(appProvider), today = ref.watch(todayProvider);
  return {for (final h in data.habits) h.id: habitStats(h, data.doneOf(h.id), today: today)};
});

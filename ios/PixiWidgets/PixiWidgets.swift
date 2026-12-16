import AppIntents
import SwiftUI
import WidgetKit

/// The home screen widgets of Pixi (iOS 17 and later, because the check
/// buttons are interactive):
///
///  - HabitWidget, small: one habit, its year circle, the check button in the
///    hole. Which habit is picked in "Edit Widget".
///  - TodayWidget, medium: the first four habits side by side.
///
/// Everything they show comes from the App Group, see
/// ios/Shared/PixiWidgetShared.swift.
@main
struct PixiWidgetBundle: WidgetBundle {
  var body: some Widget {
    HabitWidget()
    TodayWidget()
  }
}

struct PixiEntry: TimelineEntry {
  let date: Date
  let snapshot: PixiSnapshot
  var habitId: String?

  var today: PixiDay { PixiDay(date) }

  /// What the stored snapshot looks like on the day of `date`.
  static func at(_ date: Date, habitId: String? = nil) -> PixiEntry {
    PixiEntry(date: date, snapshot: .load(today: PixiDay(date)), habitId: habitId)
  }

  /// Made-up habits: the placeholder, and the gallery before the first habit.
  static func sample(_ date: Date) -> PixiEntry {
    let today = PixiDay(date)
    let german = PixiSnapshot.load(today: today).isGerman
    return PixiEntry(date: date, snapshot: .sample(today: today, german: german), habitId: nil)
  }

  static func preview(_ date: Date, habitId: String? = nil) -> PixiEntry {
    let real = at(date, habitId: habitId)
    return real.snapshot.habits.isEmpty ? sample(date) : real
  }

  /// One entry for now and one just after midnight, so the circle moves on
  /// to the next day by itself.
  static func timeline(habitId: String? = nil) -> Timeline<PixiEntry> {
    let now = Date()
    let turn = PixiDay(now).nextMidnight().addingTimeInterval(1)
    return Timeline(entries: [at(now, habitId: habitId), at(turn, habitId: habitId)], policy: .after(turn))
  }
}

// MARK: - Small: one habit

struct HabitProvider: AppIntentTimelineProvider {
  func placeholder(in context: Context) -> PixiEntry { .sample(Date()) }

  func snapshot(for configuration: SelectHabitIntent, in context: Context) async -> PixiEntry {
    context.isPreview ? .preview(Date(), habitId: configuration.habit?.id) : .at(Date(), habitId: configuration.habit?.id)
  }

  func timeline(for configuration: SelectHabitIntent, in context: Context) async -> Timeline<PixiEntry> {
    PixiEntry.timeline(habitId: configuration.habit?.id)
  }
}

struct HabitWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: "PixiHabitWidget", intent: SelectHabitIntent.self, provider: HabitProvider()) { entry in
      PixiLook(look: entry.snapshot.look) {
        HabitWidgetView(snapshot: entry.snapshot, today: entry.today, habitId: entry.habitId)
      }
        .containerBackground(for: .widget) { PixiGround(look: entry.snapshot.look) }
    }
    .configurationDisplayName("Habit")
    .description("One habit with its year circle. Tick off today right on the widget.")
    .supportedFamilies([.systemSmall])
    .contentMarginsDisabled()
  }
}

// MARK: - Medium: today

struct TodayProvider: TimelineProvider {
  func placeholder(in context: Context) -> PixiEntry { .sample(Date()) }

  func getSnapshot(in context: Context, completion: @escaping (PixiEntry) -> Void) {
    completion(context.isPreview ? .preview(Date()) : .at(Date()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<PixiEntry>) -> Void) {
    completion(PixiEntry.timeline())
  }
}

struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PixiTodayWidget", provider: TodayProvider()) { entry in
      PixiLook(look: entry.snapshot.look) {
        TodayWidgetView(snapshot: entry.snapshot, today: entry.today)
      }
        .containerBackground(for: .widget) { PixiGround(look: entry.snapshot.look) }
    }
    .configurationDisplayName("Today")
    .description("Your first four habits with their year circles, ready to tick off.")
    .supportedFamilies([.systemMedium])
    .contentMarginsDisabled()
  }
}

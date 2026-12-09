import AppIntents
import UserNotifications
import WidgetKit

/// The check button of the widgets: sets or removes today's check mark of one
/// habit without opening the app. For a quit habit, whose today is clean by
/// default, it enters today's slip or takes it back. Runs in the widget
/// extension.
struct ToggleHabitIntent: AppIntent {
  static var title: LocalizedStringResource = "Tick off habit"
  static var isDiscoverable = false

  @Parameter(title: "Habit")
  var habitId: String

  init() {}

  init(habitId: String) {
    self.habitId = habitId
  }

  func perform() async throws -> some IntentResult {
    if PixiStore.toggleToday(habitId: habitId) {
      // Done on the widget: today's reminder of this habit must stay silent.
      // The extension shares the notification centre of the app, so it can
      // take the waiting reminder away itself.
      let ids = PixiStore.silencedReminders(habitId: habitId)
      if !ids.isEmpty {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
      }
    }
    // the other Pixi widgets show the same habit
    PixiShared.reloadWidgets()
    return .result()
  }
}

/// A habit to pick in "Edit Widget".
struct HabitEntity: AppEntity {
  static var typeDisplayRepresentation: TypeDisplayRepresentation = "Habit"
  static var defaultQuery = HabitQuery()

  let id: String
  let name: String

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(title: "\(name)")
  }
}

struct HabitQuery: EntityQuery {
  private func all() -> [HabitEntity] {
    PixiSnapshot.load(today: PixiDay(Date())).habits.map { HabitEntity(id: $0.id, name: $0.name) }
  }

  /// A habit that is gone (deleted or archived) is not returned, so the
  /// widget falls back to the first one.
  func entities(for identifiers: [String]) async throws -> [HabitEntity] {
    all().filter { identifiers.contains($0.id) }
  }

  func suggestedEntities() async throws -> [HabitEntity] {
    all()
  }

  func defaultResult() async -> HabitEntity? {
    all().first
  }
}

/// Configuration of the small widget: which habit it shows.
struct SelectHabitIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "Choose habit"
  static var description = IntentDescription("Pick the habit this widget shows.")

  @Parameter(title: "Habit")
  var habit: HabitEntity?
}

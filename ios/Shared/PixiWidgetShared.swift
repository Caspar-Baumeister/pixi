import Foundation
import WidgetKit

/// Shared between the app (Runner) and the widget extension (PixiWidgets):
/// the App Group store and the rules both sides follow.
///
/// Two keys in the App Group's UserDefaults:
///
///  - `snapshot`: JSON written by the app (lib/services/widget_bridge.dart).
///    The widgets draw from it. A check mark set on a widget flips today's
///    character in `states` right in the stored snapshot (and clears the
///    day's character in `levels`: a tick made on a widget is a full one).
///  - `pending`: JSON array `[{"id","day","done"}]`. The widget appends what
///    was ticked, the app reads and clears it when it comes to the front.
///
/// A habit to quit (`quit` true) turns the default around: every day up to
/// today is done unless a slip was entered, so the days the widget brings
/// forward itself are done, and a tap on its button enters today's slip
/// (`done` false in `pending`) or takes it back.
enum PixiShared {
  static let group = "group.com.casparbaumeister.pixi"
  static let snapshotKey = "snapshot"
  static let pendingKey = "pending"

  /// False when the App Group is missing from the signature. The app goes on
  /// as before, the widgets show the empty state.
  static var hasGroup: Bool {
    FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) != nil
  }

  static var defaults: UserDefaults? {
    hasGroup ? UserDefaults(suiteName: group) : nil
  }

  static func reloadWidgets() {
    WidgetCenter.shared.reloadAllTimelines()
  }
}

// MARK: - Days

/// A calendar day without a time, with the little arithmetic the widgets need.
struct PixiDay: Equatable, Comparable {
  let year: Int
  let month: Int
  let day: Int

  init(year: Int, month: Int, day: Int) {
    self.year = year
    self.month = month
    self.day = day
  }

  /// The device's day at `date`.
  init(_ date: Date, calendar: Calendar = PixiDay.calendar) {
    let c = calendar.dateComponents([.year, .month, .day], from: date)
    self.init(year: c.year ?? 1970, month: c.month ?? 1, day: c.day ?? 1)
  }

  /// "yyyy-MM-dd"
  init?(key: String) {
    let p = key.split(separator: "-")
    guard p.count == 3, let y = Int(p[0]), let m = Int(p[1]), let d = Int(p[2]),
          (1...12).contains(m), (1...31).contains(d) else { return nil }
    self.init(year: y, month: m, day: d)
  }

  /// Days since 1970-01-01.
  init(serial: Int) {
    let z = serial + 719_468
    let era = (z >= 0 ? z : z - 146_096) / 146_097
    let doe = z - era * 146_097
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    let mp = (5 * doy + 2) / 153
    let m = mp < 10 ? mp + 3 : mp - 9
    self.init(year: yoe + era * 400 + (m <= 2 ? 1 : 0), month: m, day: doy - (153 * mp + 2) / 5 + 1)
  }

  static var calendar: Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = .current
    return c
  }

  /// Days since 1970-01-01.
  var serial: Int {
    let y = month <= 2 ? year - 1 : year
    let era = (y >= 0 ? y : y - 399) / 400
    let yoe = y - era * 400
    let doy = (153 * (month > 2 ? month - 3 : month + 9) + 2) / 5 + day - 1
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146_097 + doe - 719_468
  }

  /// Monday = 1 ... Sunday = 7.
  var weekday: Int { ((serial + 3) % 7 + 7) % 7 + 1 }

  /// Zero-based day of the year.
  var dayOfYear: Int { serial - PixiDay(year: year, month: 1, day: 1).serial }

  var key: String { String(format: "%04d-%02d-%02d", year, month, day) }

  static func daysInYear(_ y: Int) -> Int {
    (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 ? 366 : 365
  }

  static func < (a: PixiDay, b: PixiDay) -> Bool { a.serial < b.serial }

  /// The first moment of the next day.
  func nextMidnight(calendar: Calendar = PixiDay.calendar) -> Date {
    let next = PixiDay(serial: serial + 1)
    let c = DateComponents(year: next.year, month: next.month, day: next.day)
    return calendar.date(from: c) ?? Date().addingTimeInterval(86_400)
  }
}

// MARK: - Model

/// State of one day in the year circle, as the characters of `states`.
enum PixiCell {
  static let neutral = UInt8(ascii: ".")
  static let open = UInt8(ascii: "0")
  static let done = UInt8(ascii: "1")
}

/// How strongly a done day was done, as the characters of `levels`. Any
/// other character, or no character at all, is a full day.
enum PixiLevel {
  static let light = UInt8(ascii: "1")
  static let medium = UInt8(ascii: "2")
  static let none = UInt8(ascii: ".")
}

struct PixiHabit: Equatable {
  var id: String
  var name: String
  var short: String
  var icon: String
  /// ARGB.
  var color: UInt32
  /// "day", "week" or "month".
  var period: String
  /// Weekdays for `period == "day"`, Monday = 1.
  var days: [Int]
  var times: Int
  /// yyyy-MM-dd; days before it are never counted as missed.
  var created: String
  /// Streak that was running on 31 December of the year before.
  var carry: Int
  /// Streak as the app words it ("23 days", "5 weeks").
  var streakLabel: String
  /// One cell per day of the snapshot's year, already brought up to today.
  var states: [UInt8]
  /// One character per day, see `PixiLevel`. Empty in snapshots written
  /// before the levels existed: every done day is full then.
  var levels: [UInt8]
  /// A habit to quit: a day is clean (done) until a slip is entered for it.
  /// False in snapshots written before the quit habits existed.
  var quit: Bool

  init(json j: [String: Any]) {
    id = j["id"] as? String ?? ""
    name = j["name"] as? String ?? ""
    short = j["short"] as? String ?? ""
    icon = j["icon"] as? String ?? ""
    color = UInt32(truncatingIfNeeded: (j["color"] as? NSNumber)?.int64Value ?? 0xFFE9_A13B)
    period = j["period"] as? String ?? "day"
    days = (j["days"] as? [Any])?.compactMap { ($0 as? NSNumber)?.intValue } ?? [1, 2, 3, 4, 5, 6, 7]
    times = (j["times"] as? NSNumber)?.intValue ?? 1
    created = j["created"] as? String ?? ""
    carry = (j["carry"] as? NSNumber)?.intValue ?? 0
    streakLabel = j["streakLabel"] as? String ?? ""
    states = Array((j["states"] as? String ?? "").utf8)
    levels = Array((j["levels"] as? String ?? "").utf8)
    quit = j["quit"] as? Bool ?? false
  }

  /// How strongly the day with index `i` was done: 0 not done, 1 light,
  /// 2 medium, 3 full.
  func level(at i: Int) -> Int {
    guard i >= 0, i < states.count, states[i] == PixiCell.done else { return 0 }
    guard i < levels.count else { return 3 }
    return levels[i] == PixiLevel.light ? 1 : (levels[i] == PixiLevel.medium ? 2 : 3)
  }

  func level(_ today: PixiDay) -> Int { level(at: today.dayOfYear) }

  /// True when `day` is a day this habit asks for. Week and month goals have
  /// no fixed days.
  func planned(_ day: PixiDay) -> Bool {
    guard quit || (period == "day" && days.contains(day.weekday)) else { return false }
    if let first = PixiDay(key: created), day < first { return false }
    return true
  }

  func isDone(_ today: PixiDay) -> Bool {
    let i = today.dayOfYear
    return i < states.count && states[i] == PixiCell.done
  }

  /// The number next to the flame. Daily habits are counted here, so a check
  /// mark set on the widget shows at once; week and month goals take the
  /// number the app worked out. For a quit habit it is the days since the
  /// last slip: a slip today has happened and ends it, where an open today
  /// of another habit can still be done.
  func streak(_ today: PixiDay) -> Int {
    if quit {
      return PixiRules.streak(states, upTo: today.dayOfYear, lastCounts: true, carry: carry)
    }
    guard period == "day" else {
      return Int(streakLabel.prefix { $0.isASCII && $0.isNumber }) ?? 0
    }
    return PixiRules.streak(states, upTo: today.dayOfYear, lastCounts: false, carry: carry)
  }
}

struct PixiSnapshot: Equatable {
  var year: Int
  var lang: String
  /// ARGB, the app's accent colour.
  var accent: UInt32
  /// The app's setting: 0 like the phone, 1 always light, 2 always dark.
  var look = 0
  var habits: [PixiHabit]

  static func empty(_ today: PixiDay) -> PixiSnapshot {
    PixiSnapshot(year: today.year, lang: Locale.current.identifier.hasPrefix("de") ? "de" : "en",
                 accent: 0xFFD7_739A, habits: [])
  }

  /// What the widgets show on `today`: the stored snapshot, brought forward
  /// to that day.
  static func load(today: PixiDay, defaults: UserDefaults? = PixiShared.defaults) -> PixiSnapshot {
    guard let raw = defaults?.string(forKey: PixiShared.snapshotKey) else { return .empty(today) }
    return parse(raw, today: today) ?? .empty(today)
  }

  static func parse(_ raw: String, today: PixiDay) -> PixiSnapshot? {
    guard let stored = PixiRules.object(raw) else { return nil }
    let root = PixiRules.rolled(stored, to: today)
    let lang = root["lang"] as? String ?? "en"
    return PixiSnapshot(
      year: today.year,
      lang: lang == "de" ? "de" : "en",
      accent: UInt32(truncatingIfNeeded: (root["accent"] as? NSNumber)?.int64Value ?? 0xFFD7_739A),
      look: (root["look"] as? NSNumber)?.intValue ?? 0,
      habits: PixiRules.habits(root).map { PixiHabit(json: $0) }.filter { !$0.id.isEmpty })
  }

  var isGerman: Bool { lang == "de" }

  func doneCount(_ today: PixiDay) -> Int { habits.filter { $0.isDone(today) }.count }
}

// MARK: - Rules

/// The rules of the data contract, on the raw JSON so that fields a newer app
/// adds survive a check mark set on a widget.
enum PixiRules {
  static func object(_ raw: String) -> [String: Any]? {
    guard let data = raw.data(using: .utf8) else { return nil }
    return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
  }

  static func string(_ value: Any) -> String? {
    // sorted keys: the same content always gives the same text
    guard let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]) else { return nil }
    return String(data: data, encoding: .utf8)
  }

  static func habits(_ root: [String: Any]) -> [[String: Any]] {
    (root["habits"] as? [Any])?.compactMap { $0 as? [String: Any] } ?? []
  }

  /// Counts back from index `last`: done days count, days that are not
  /// planned are skipped, the first planned day left open ends it. With
  /// `lastCounts == false` an open `last` (today) does not break the streak.
  /// When the count reaches 1 January, `carry` is added.
  static func streak(_ states: [UInt8], upTo last: Int, lastCounts: Bool, carry: Int) -> Int {
    var n = 0
    var i = min(last, states.count - 1)
    while i >= 0 {
      let c = states[i]
      if c == PixiCell.done {
        n += 1
      } else if c == PixiCell.open && (lastCounts || i != last) {
        return n
      }
      i -= 1
    }
    return n + carry
  }

  /// The snapshot as it stands on `today`.
  ///
  /// Same year: days after `written` up to today that are still neutral
  /// become open when the habit is planned on them. A later year: the circle
  /// starts empty, the planned days since 1 January are open, and the streak
  /// that was running on 31 December becomes `carry`. For a quit habit those
  /// days are done instead of open: nothing was entered, so they are clean.
  static func rolled(_ root: [String: Any], to today: PixiDay) -> [String: Any] {
    var out = root
    let year = (root["year"] as? NSNumber)?.intValue ?? today.year
    let written = (root["written"] as? String).flatMap { PixiDay(key: $0) }
    let n = PixiDay.daysInYear(today.year)
    let jan1 = PixiDay(year: today.year, month: 1, day: 1).serial
    let todayIndex = today.dayOfYear

    out["habits"] = habits(root).map { raw -> [String: Any] in
      var h = raw
      let model = PixiHabit(json: raw)
      var cells: [UInt8]
      var from: Int  // first index to bring forward

      if year == today.year {
        cells = model.states
        from = written.map { $0.serial - jan1 + 1 } ?? todayIndex + 1
      } else if year < today.year {
        cells = []
        from = 0
        var carry = 0
        if year == today.year - 1 {
          // close the old year first: what was the streak on 31 December?
          var old = fitted(model.states, PixiDay.daysInYear(year))
          let oldJan1 = PixiDay(year: year, month: 1, day: 1).serial
          open(&old, from: written.map { $0.serial - oldJan1 + 1 } ?? old.count, through: old.count - 1,
               jan1: oldJan1, habit: model)
          carry = streak(old, upTo: old.count - 1, lastCounts: true, carry: model.carry)
        }
        h["carry"] = carry
        h["levels"] = nil  // they belong to the old year
      } else {
        // the clock went back: nothing is known about this year
        cells = []
        from = todayIndex
        h["carry"] = 0
        h["levels"] = nil
      }
      cells = fitted(cells, n)
      open(&cells, from: from, through: todayIndex, jan1: jan1, habit: model)
      h["states"] = String(decoding: cells, as: UTF8.self)
      return h
    }
    out["year"] = today.year
    out["written"] = today.key
    return out
  }

  private static func fitted(_ cells: [UInt8], _ n: Int) -> [UInt8] {
    var c = cells.prefix(n).map { $0 == PixiCell.done || $0 == PixiCell.open ? $0 : PixiCell.neutral }
    if c.count < n { c += [UInt8](repeating: PixiCell.neutral, count: n - c.count) }
    return c
  }

  private static func open(_ cells: inout [UInt8], from: Int, through: Int, jan1: Int, habit: PixiHabit) {
    let lo = max(0, from), hi = min(through, cells.count - 1)
    guard lo <= hi else { return }
    for i in lo...hi where cells[i] == PixiCell.neutral && habit.planned(PixiDay(serial: jan1 + i)) {
      cells[i] = habit.quit ? PixiCell.done : PixiCell.open
    }
  }

  /// Sets or removes the check mark of `day` for one habit. `root` must
  /// already be rolled to the year of `day`. Returns false when nothing fits.
  /// For a quit habit removing it enters a slip: the day shows as open.
  static func setDone(_ done: Bool, habitId: String, day: PixiDay, in root: inout [String: Any]) -> Bool {
    guard (root["year"] as? NSNumber)?.intValue == day.year else { return false }
    var list = habits(root)
    guard let k = list.firstIndex(where: { $0["id"] as? String == habitId }) else { return false }
    let model = PixiHabit(json: list[k])
    var cells = fitted(model.states, PixiDay.daysInYear(day.year))
    let i = day.dayOfYear
    cells[i] = done ? PixiCell.done : (model.planned(day) ? PixiCell.open : PixiCell.neutral)
    list[k]["states"] = String(decoding: cells, as: UTF8.self)
    // a tick made here is a full one, and a day that is not done has no level
    if i < model.levels.count, model.levels[i] != PixiLevel.none {
      var levels = model.levels
      levels[i] = PixiLevel.none
      list[k]["levels"] = String(decoding: levels, as: UTF8.self)
    }
    root["habits"] = list
    return true
  }
}

// MARK: - Store

/// Reads and writes of the App Group store (`defaults` is only passed by
/// the checks in ios/PixiWidgets/dev).
enum PixiStore {
  /// Widget side: flips today's check mark of one habit in the stored
  /// snapshot and notes it in `pending` for the app. On a quit habit, whose
  /// today is done by default, the first tap enters a slip.
  @discardableResult
  static func toggleToday(habitId: String, now: Date = Date(),
                          defaults: UserDefaults? = PixiShared.defaults) -> Bool {
    guard let defaults = defaults,
          let raw = defaults.string(forKey: PixiShared.snapshotKey),
          let stored = PixiRules.object(raw) else { return false }
    let today = PixiDay(now)
    var root = PixiRules.rolled(stored, to: today)
    guard let habit = PixiRules.habits(root).first(where: { $0["id"] as? String == habitId }) else { return false }
    let done = !PixiHabit(json: habit).isDone(today)
    guard PixiRules.setDone(done, habitId: habitId, day: today, in: &root),
          let json = PixiRules.string(root) else { return false }
    defaults.set(json, forKey: PixiShared.snapshotKey)

    var pending = pendingList(defaults)
    pending.removeAll { $0["id"] as? String == habitId && $0["day"] as? String == today.key }
    pending.append(["id": habitId, "day": today.key, "done": done])
    if let p = PixiRules.string(pending) { defaults.set(p, forKey: PixiShared.pendingKey) }
    return true
  }

  /// The reminders of today that a check mark set on a widget has made
  /// pointless, as the identifiers the app scheduled them under. Read after
  /// `toggleToday`. The app cannot take them back itself, because it is not
  /// running when a widget is tapped.
  ///
  /// The numbers follow `_id` in lib/core/reminders.dart: the days since
  /// 1 January 2020 (modulo 10000) times 100000, plus the slot. A habit's
  /// slots are its place in the list times four plus the reminder, the daily
  /// check-in has slot 99999. The check-in goes too once nothing planned for
  /// today is open any more. A quit habit keeps its reminders, and a check
  /// mark that was taken back gets its reminder again when the app opens.
  static func silencedReminders(habitId: String, now: Date = Date(),
                                defaults: UserDefaults? = PixiShared.defaults) -> [String] {
    guard let defaults = defaults,
          let raw = defaults.string(forKey: PixiShared.snapshotKey),
          let stored = PixiRules.object(raw) else { return [] }
    let today = PixiDay(now)
    let habits = PixiRules.habits(PixiRules.rolled(stored, to: today)).map { PixiHabit(json: $0) }
    guard let k = habits.firstIndex(where: { $0.id == habitId }) else { return [] }
    let habit = habits[k]
    guard !habit.quit, habit.isDone(today) else { return [] }
    let base = ((today.serial - PixiDay(year: 2020, month: 1, day: 1).serial) % 10_000) * 100_000
    var ids = (0..<4).map { String(base + k * 4 + $0) }
    let i = today.dayOfYear
    let open = habits.contains { !$0.quit && i < $0.states.count && $0.states[i] == PixiCell.open }
    if !open && (habit.period != "day" || habit.planned(today)) { ids.append(String(base + 99_999)) }
    return ids
  }

  /// App side: stores the snapshot the app built. Check marks from a widget
  /// that the app has not collected yet stay visible. Returns true when the
  /// stored snapshot changed.
  @discardableResult
  static func write(snapshot json: String, defaults: UserDefaults? = PixiShared.defaults) -> Bool {
    guard let defaults = defaults else { return false }
    var out = json
    let pending = pendingList(defaults)
    if !pending.isEmpty, var root = PixiRules.object(json) {
      var touched = false
      for p in pending {
        guard let id = p["id"] as? String, let day = (p["day"] as? String).flatMap({ PixiDay(key: $0) }),
              let done = p["done"] as? Bool else { continue }
        if PixiRules.setDone(done, habitId: id, day: day, in: &root) { touched = true }
      }
      if touched, let s = PixiRules.string(root) { out = s }
    }
    guard defaults.string(forKey: PixiShared.snapshotKey) != out else { return false }
    defaults.set(out, forKey: PixiShared.snapshotKey)
    return true
  }

  /// App side: hands out what was ticked on widgets (a JSON array) and
  /// forgets it.
  static func takePending(defaults: UserDefaults? = PixiShared.defaults) -> String {
    guard let defaults = defaults, let raw = defaults.string(forKey: PixiShared.pendingKey) else {
      return "[]"
    }
    defaults.removeObject(forKey: PixiShared.pendingKey)
    return raw
  }

  private static func pendingList(_ defaults: UserDefaults) -> [[String: Any]] {
    guard let raw = defaults.string(forKey: PixiShared.pendingKey), let data = raw.data(using: .utf8),
          let list = (try? JSONSerialization.jsonObject(with: data)) as? [Any] else { return [] }
    return list.compactMap { $0 as? [String: Any] }
  }
}

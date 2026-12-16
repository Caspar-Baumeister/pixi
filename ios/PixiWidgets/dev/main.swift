// Checks of the widget code that run on the Mac, without Xcode project,
// simulator or app. Not part of any target. Run with ./check.sh
//
//   geo <dump>             the Swift year circle against the Dart one
//   rules <dump>           the rules of ios/Shared/PixiWidgetShared.swift
//   render <dump> <out>    the widget views as PNG files
//
// <dump> is the folder test/widget_bridge_test.dart wrote to.
import CoreText
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers
import WidgetKit

let args = CommandLine.arguments
guard args.count >= 3 else {
  print("usage: widget_check geo|rules|render <dump> [<out>]")
  exit(2)
}
let dump = URL(fileURLWithPath: args[2])
var failures = 0

func check(_ ok: Bool, _ what: String, line: Int = #line) {
  if !ok {
    failures += 1
    print("FAILED (line \(line)): \(what)")
  }
}

func equal<T: Equatable>(_ a: T, _ b: T, _ what: String, line: Int = #line) {
  check(a == b, "\(what): got \(a), want \(b)", line: line)
}

// MARK: - geo

func geo() {
  guard let data = try? Data(contentsOf: dump.appendingPathComponent("geo_dart.json")),
        let list = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] else {
    print("no geo_dart.json in \(dump.path)")
    exit(2)
  }
  for item in list {
    let year = (item["year"] as! NSNumber).intValue
    let r0 = (item["r0"] as! NSNumber).doubleValue, r1 = (item["r1"] as! NSNumber).doubleValue
    let gap = (item["gap"] as! NSNumber).doubleValue
    let dart = item["cells"] as! [[NSNumber]]
    let swift = MosaicGeo.of(year, r0, r1, gap).cells
    equal(swift.count, dart.count, "\(year) cells")
    var worst = 0.0, corners = 0
    for (i, cell) in swift.enumerated() where i < dart.count {
      if cell.count * 2 != dart[i].count {
        check(false, "\(year) r0=\(r0) day \(i): \(cell.count) corners, Dart has \(dart[i].count / 2)")
        continue
      }
      corners += cell.count
      for (k, p) in cell.enumerated() {
        worst = max(worst, abs(p.x - dart[i][2 * k].doubleValue), abs(p.y - dart[i][2 * k + 1].doubleValue))
      }
    }
    print("\(year) r0=\(r0) r1=\(r1) gap=\(gap): \(swift.count) cells, \(corners) corners, largest difference \(worst)")
    check(worst < 1e-6, "\(year) r0=\(r0): difference \(worst)")
  }
  // the numbers test/widget_bridge_test.dart holds
  let big = MosaicGeo.of(2026, 46, 98, 1.7).cells
  for day in [0, 165, 364] {
    let c = big[day]
    print("2026 r0=46 gap=1.7 day \(day): \(c.count) corners, \(c[0].x), \(c[0].y), \(c[2].x), \(c[2].y)")
  }
  let small = MosaicGeo.of(2026, 50, 98, 2.2).cells[0]
  print("2026 r0=50 gap=2.2 day 0: \(small.count) corners, \(small[0].x), \(small[0].y)")
}

// MARK: - rules

func demo(_ name: String = "snapshot_demo.json") -> String {
  guard let s = try? String(contentsOf: dump.appendingPathComponent(name), encoding: .utf8) else {
    print("no \(name) in \(dump.path)")
    exit(2)
  }
  return s
}

func day(_ key: String) -> PixiDay { PixiDay(key: key)! }

func cell(_ h: PixiHabit, _ key: String) -> Character {
  Character(UnicodeScalar(h.states[day(key).dayOfYear]))
}

func rules() {
  // days
  let d = day("2026-12-08")
  equal(d.weekday, 2, "8 December 2026 is a Tuesday")
  equal(d.dayOfYear, 341, "day of year")
  equal(PixiDay(serial: d.serial), d, "serial round trip")
  equal(day("2024-12-31").dayOfYear, 365, "leap year")
  equal(day("1970-01-01").serial, 0, "epoch")
  equal(day("2027-01-03").weekday, 7, "3 January 2027 is a Sunday")
  equal(PixiDay(serial: day("2026-12-31").serial + 1).key, "2027-01-01", "next day over the year")
  var utc = Calendar(identifier: .gregorian)
  utc.timeZone = TimeZone(identifier: "UTC")!
  equal(PixiDay(d.nextMidnight(calendar: utc), calendar: utc).key, "2026-12-09", "next midnight")

  // the day the snapshot was written for
  let raw = demo()
  var s = PixiSnapshot.parse(raw, today: d)!
  equal(s.habits.count, 6, "habits")
  equal(s.lang, "en", "lang")
  let walk = s.habits[0], yoga = s.habits[2]
  equal(walk.name, "Morning walk", "name")
  equal(walk.color, 0xFFE9_A13B, "colour")
  equal(walk.states.count, 365, "states")
  equal(walk.isDone(d), true, "walk done today")
  equal(walk.streak(d), 23, "walk streak")
  equal(yoga.isDone(d), false, "yoga open today")
  equal(yoga.streak(d), 6, "yoga streak: today open does not break it")
  equal(s.doneCount(d), 4, "done today, the quit habit is clean")
  equal(String(decoding: walk.states, as: UTF8.self), (PixiRules.habits(PixiRules.object(raw)!)[0]["states"] as! String),
        "same day: states untouched")

  // one day later, the app was not opened
  s = PixiSnapshot.parse(raw, today: day("2026-12-09"))!
  equal(cell(s.habits[0], "2026-12-08"), "1", "yesterday stays done")
  equal(cell(s.habits[0], "2026-12-09"), "0", "today becomes open")
  equal(cell(s.habits[0], "2026-12-10"), ".", "tomorrow stays neutral")
  equal(s.habits[0].streak(day("2026-12-09")), 23, "streak holds while today is open")
  equal(cell(s.habits[2], "2026-12-09"), ".", "yoga is not planned on a Wednesday")
  equal(s.habits[2].streak(day("2026-12-09")), 0, "yoga missed its Tuesday")
  equal(s.doneCount(day("2026-12-09")), 1, "nothing done yet, only the quit habit is clean by itself")

  // three days later
  s = PixiSnapshot.parse(raw, today: day("2026-12-11"))!
  equal(s.habits[0].streak(day("2026-12-11")), 0, "two open days end the streak")
  equal(cell(s.habits[2], "2026-12-10"), "0", "yoga was planned on Thursday")

  // the year turns
  let jan1 = day("2027-01-01")
  s = PixiSnapshot.parse(raw, today: jan1)!
  equal(s.year, 2027, "year")
  for h in s.habits {
    equal(h.states.count, 365, "2027 states")
    let rest = h.states.enumerated().filter { $0.offset != 0 && $0.element != PixiCell.neutral }
    equal(rest.count, 0, "\(h.name): neutral except today")
  }
  equal(cell(s.habits[0], "2027-01-01"), "0", "1 January open")
  equal(cell(s.habits[2], "2027-01-01"), ".", "yoga: Friday is not planned")
  equal(s.habits[0].streak(jan1), 0, "streak lost in December")

  // a streak that runs over the year's end
  func own(_ habit: [String: Any], year: Int = 2026, written: String = "2026-12-31") -> String {
    PixiRules.string(["v": 1, "year": year, "written": written, "lang": "de", "habits": [habit]])!
  }
  let full = own(["id": "a", "name": "A", "period": "day", "days": [1, 2, 3, 4, 5, 6, 7], "created": "2025-06-01",
                  "carry": 5, "states": String(repeating: "1", count: 365)])
  s = PixiSnapshot.parse(full, today: jan1)!
  equal(s.isGerman, true, "German")
  equal(s.habits[0].carry, 370, "carry over the year")
  equal(s.habits[0].streak(jan1), 370, "streak on 1 January, today open")
  s = PixiSnapshot.parse(full, today: day("2027-01-03"))!
  equal(s.habits[0].streak(day("2027-01-03")), 0, "1 and 2 January missed")
  equal(String(decoding: s.habits[0].states.prefix(4), as: UTF8.self), "000.", "planned days since 1 January are open")
  s = PixiSnapshot.parse(full, today: day("2029-03-01"))!
  equal(s.habits[0].carry, 0, "more than a year: no carry")
  s = PixiSnapshot.parse(full, today: day("2025-12-30"))!
  equal(String(decoding: s.habits[0].states.suffix(3), as: UTF8.self), ".0.", "clock set back: only today")

  // within the year the carry counts only when the streak reaches 1 January
  var states = String(repeating: "1", count: 10) + String(repeating: ".", count: 355)
  var h: [String: Any] = ["id": "a", "name": "A", "period": "day", "days": [1, 2, 3, 4, 5, 6, 7],
                          "created": "2025-06-01", "carry": 4, "states": states]
  s = PixiSnapshot.parse(own(h, written: "2026-01-10"), today: day("2026-01-11"))!
  equal(s.habits[0].streak(day("2026-01-11")), 14, "10 days plus carry")
  states = "10" + String(repeating: "1", count: 8) + String(repeating: ".", count: 355)
  h["states"] = states
  s = PixiSnapshot.parse(own(h, written: "2026-01-10"), today: day("2026-01-11"))!
  equal(s.habits[0].streak(day("2026-01-11")), 8, "a gap cuts the carry off")

  // weekdays: days that are not planned are skipped
  h = ["id": "y", "name": "Y", "period": "day", "days": [2, 4, 6], "created": "2026-12-10", "carry": 0,
       "states": String(repeating: ".", count: 365)]
  s = PixiSnapshot.parse(own(h, written: "2026-12-08"), today: day("2026-12-15"))!
  equal(String(decoding: s.habits[0].states[341...348], as: UTF8.self), "..0.0..0", "open from the day it was created")

  // week and month goals: the number of the label, no open days
  h = ["id": "w", "name": "W", "period": "week", "times": 3, "created": "2026-01-01", "carry": 0,
       "streakLabel": "5 Wochen", "states": String(repeating: ".", count: 365)]
  s = PixiSnapshot.parse(own(h, written: "2026-12-01"), today: d)!
  equal(s.habits[0].streak(d), 5, "week goal")
  equal(s.habits[0].states.filter { $0 != PixiCell.neutral }.count, 0, "week goal has no open days")

  // broken input never crashes
  check(PixiSnapshot.parse("nonsense", today: d) == nil, "nonsense")
  equal(PixiSnapshot.parse("{}", today: d)!.habits.count, 0, "empty object")
  s = PixiSnapshot.parse(#"{"year":2026,"habits":[{"id":"q","states":"11"},{"name":"no id"},7]}"#, today: d)!
  equal(s.habits.count, 1, "half a habit")
  equal(s.habits[0].states.count, 365, "short states are filled up")
  equal(s.habits[0].streak(d), 2, "short states: neutral days are skipped")

  // the store: what the check button and the app do
  let suite = "pixi.widget.check.\(UUID().uuidString)"
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  let noon = { (key: String) -> Date in
    let p = day(key)
    return PixiDay.calendar.date(from: DateComponents(year: p.year, month: p.month, day: p.day, hour: 12))!
  }
  equal(PixiStore.toggleToday(habitId: "demo-yoga", now: noon("2026-12-08"), defaults: defaults), false, "no snapshot yet")
  equal(PixiStore.takePending(defaults: defaults), "[]", "nothing pending")
  equal(PixiStore.write(snapshot: raw, defaults: defaults), true, "first write")
  equal(PixiStore.write(snapshot: raw, defaults: defaults), false, "same again")
  equal(defaults.string(forKey: "snapshot"), raw, "stored as the app sent it")

  equal(PixiStore.toggleToday(habitId: "demo-yoga", now: noon("2026-12-08"), defaults: defaults), true, "tick yoga")
  // a tick on the widget silences today's reminders of that habit (ids as in lib/core/reminders.dart)
  let yogaIds = PixiStore.silencedReminders(habitId: "demo-yoga", now: noon("2026-12-08"), defaults: defaults)
  equal(Array(yogaIds.prefix(4)), ["253300008", "253300009", "253300010", "253300011"], "third habit, 8 December 2026")
  equal(PixiStore.silencedReminders(habitId: "nobody", now: noon("2026-12-08"), defaults: defaults), [], "unknown habit: nothing")
  s = PixiSnapshot.load(today: d, defaults: defaults)
  equal(s.habits[2].isDone(d), true, "yoga done")
  equal(s.habits[2].streak(d), 7, "yoga streak grows at once")
  equal(s.doneCount(d), 5, "five done")
  equal(s.habits[0].name, "Morning walk", "the rest is kept")
  var pending = PixiRules.object("{\"p\":\(defaults.string(forKey: "pending")!)}")!["p"] as! [[String: Any]]
  equal(pending.count, 1, "one pending")
  equal(pending[0]["id"] as? String, "demo-yoga", "pending id")
  equal(pending[0]["day"] as? String, "2026-12-08", "pending day")
  equal(pending[0]["done"] as? Bool, true, "pending done")

  // the app writes an older state before it collected: the tick stays
  equal(PixiStore.write(snapshot: raw, defaults: defaults), false, "pending tick survives a push")
  equal(PixiSnapshot.load(today: d, defaults: defaults).habits[2].isDone(d), true, "still done")

  equal(PixiStore.toggleToday(habitId: "demo-yoga", now: noon("2026-12-08"), defaults: defaults), true, "untick yoga")
  equal(PixiStore.silencedReminders(habitId: "demo-yoga", now: noon("2026-12-08"), defaults: defaults), [], "open again: nothing to silence")
  s = PixiSnapshot.load(today: d, defaults: defaults)
  equal(cell(s.habits[2], "2026-12-08"), "0", "open again, it is planned")
  equal(PixiStore.toggleToday(habitId: "demo-walk", now: noon("2026-12-08"), defaults: defaults), true, "untick walk")
  equal(PixiSnapshot.load(today: d, defaults: defaults).habits[0].streak(d), 22, "walk streak without today")
  pending = PixiRules.object("{\"p\":\(defaults.string(forKey: "pending")!)}")!["p"] as! [[String: Any]]
  equal(pending.count, 2, "one entry per habit and day")
  equal(pending[0]["done"] as? Bool, false, "yoga replaced")
  equal(PixiStore.toggleToday(habitId: "nobody", now: noon("2026-12-08"), defaults: defaults), false, "unknown habit")

  // next day: a tick on a day that is not planned, and back
  equal(PixiStore.toggleToday(habitId: "demo-yoga", now: noon("2026-12-09"), defaults: defaults), true, "yoga on Wednesday")
  s = PixiSnapshot.load(today: day("2026-12-09"), defaults: defaults)
  equal(cell(s.habits[2], "2026-12-09"), "1", "done")
  equal(cell(s.habits[0], "2026-12-08"), "0", "walk stays unticked for yesterday")
  equal(PixiStore.toggleToday(habitId: "demo-yoga", now: noon("2026-12-09"), defaults: defaults), true, "and back")
  equal(cell(PixiSnapshot.load(today: day("2026-12-09"), defaults: defaults).habits[2], "2026-12-09"), ".", "neutral again")

  let taken = PixiStore.takePending(defaults: defaults)
  equal((PixiRules.object("{\"p\":\(taken)}")!["p"] as! [Any]).count, 3, "three collected")
  equal(PixiStore.takePending(defaults: defaults), "[]", "and gone")
  equal(PixiStore.write(snapshot: raw, defaults: defaults), true, "the app's state wins after collecting")
  equal(defaults.string(forKey: "snapshot"), raw, "exactly")

  // a tick in the new year
  equal(PixiStore.write(snapshot: full, defaults: defaults), true, "full year")
  equal(PixiStore.toggleToday(habitId: "a", now: noon("2027-01-02"), defaults: defaults), true, "tick on 2 January")
  s = PixiSnapshot.load(today: day("2027-01-02"), defaults: defaults)
  equal(String(decoding: s.habits[0].states.prefix(3), as: UTF8.self), "01.", "1 January open, 2 January done")
  equal(s.habits[0].streak(day("2027-01-02")), 1, "streak starts again")
  s = PixiSnapshot.load(today: day("2027-01-03"), defaults: defaults)
  equal(String(decoding: s.habits[0].states.prefix(4), as: UTF8.self), "010.", "next day")
  equal(PixiStore.takePending(defaults: defaults).contains("2027-01-02"), true, "pending carries the new year's day")

  // levels: how strongly a done day was done
  equal(PixiSnapshot.parse(raw, today: d)!.habits[0].levels.count, 365, "the app sends one level per day")
  var lv = [UInt8](repeating: PixiLevel.none, count: 365)
  lv[340] = PixiLevel.light
  lv[341] = PixiLevel.medium
  h = ["id": "l", "name": "L", "period": "day", "days": [1, 2, 3, 4, 5, 6, 7], "created": "2026-01-01", "carry": 0,
       "states": String(repeating: "1", count: 342) + String(repeating: ".", count: 23),
       "levels": String(decoding: lv, as: UTF8.self)]
  let levelled = own(h, written: "2026-12-08")
  s = PixiSnapshot.parse(levelled, today: d)!
  equal(s.habits[0].level(at: 339), 3, "a done day without a level is full")
  equal(s.habits[0].level(at: 340), 1, "light")
  equal(s.habits[0].level(d), 2, "medium today")
  equal(s.habits[0].level(at: 350), 0, "not done has no level")
  equal(s.habits[0].streak(d), 342, "every level counts for the streak")
  s = PixiSnapshot.parse(#"{"year":2026,"habits":[{"id":"q","states":"11"}]}"#, today: d)!
  equal(s.habits[0].level(at: 0), 3, "a snapshot without levels: full")
  equal(s.habits[0].level(at: 5), 0, "and nothing where nothing is done")
  equal(PixiSnapshot.parse(levelled, today: jan1)!.habits[0].levels.count, 0, "a new year starts without levels")
  equal(PixiStore.takePending(defaults: defaults), "[]", "nothing pending before the level checks")
  equal(PixiStore.write(snapshot: levelled, defaults: defaults), true, "levelled snapshot")
  equal(PixiStore.toggleToday(habitId: "l", now: noon("2026-12-08"), defaults: defaults), true, "untick the medium day")
  equal(PixiSnapshot.load(today: d, defaults: defaults).habits[0].level(d), 0, "gone")
  equal(PixiStore.toggleToday(habitId: "l", now: noon("2026-12-08"), defaults: defaults), true, "tick it again")
  s = PixiSnapshot.load(today: d, defaults: defaults)
  equal(s.habits[0].level(d), 3, "a tick made on a widget is a full one")
  equal(s.habits[0].level(at: 340), 1, "the other days keep their level")
  // the app pushes its older state before it collected: the widget's full tick stays
  equal(PixiStore.write(snapshot: levelled, defaults: defaults), false, "pending full tick survives a push")
  equal(PixiSnapshot.load(today: d, defaults: defaults).habits[0].level(d), 3, "still full")
  _ = PixiStore.takePending(defaults: defaults)

  // a habit to quit: clean by default, a tap enters a slip
  s = PixiSnapshot.parse(raw, today: d)!
  let sugar = s.habits[5]
  equal(sugar.id, "demo-sugar", "the quit habit of the demo")
  equal(sugar.quit, true, "quit flag")
  equal(s.habits[0].quit, false, "the others are not")
  equal(sugar.isDone(d), true, "clean today")
  equal(cell(sugar, "2026-11-26"), "0", "the last slip shows as an open day")
  equal(sugar.streak(d), 12, "days since the last slip")
  equal(sugar.level(d), 3, "no levels: a clean day is full")
  s = PixiSnapshot.parse(raw, today: day("2026-12-11"))!
  equal(cell(s.habits[5], "2026-12-10"), "1", "days nobody entered are clean")
  equal(s.habits[5].isDone(day("2026-12-11")), true, "today is clean by default")
  equal(s.habits[5].streak(day("2026-12-11")), 15, "the streak runs on by itself")
  equal(cell(s.habits[5], "2026-12-12"), ".", "tomorrow stays neutral")
  s = PixiSnapshot.parse(raw, today: jan1)!
  equal(s.habits[5].carry, 35, "clean through December")
  equal(s.habits[5].isDone(jan1), true, "1 January is clean")
  equal(s.habits[5].streak(jan1), 36, "and the streak crosses the year")
  equal(PixiStore.write(snapshot: raw, defaults: defaults), true, "demo snapshot again")
  equal(PixiStore.toggleToday(habitId: "demo-sugar", now: noon("2026-12-08"), defaults: defaults), true, "a tap enters a slip")
  equal(PixiStore.silencedReminders(habitId: "demo-sugar", now: noon("2026-12-08"), defaults: defaults), [], "a quit habit keeps its reminders")
  s = PixiSnapshot.load(today: d, defaults: defaults)
  equal(s.habits[5].isDone(d), false, "slip today")
  equal(cell(s.habits[5], "2026-12-08"), "0", "the slip is an open day")
  equal(s.habits[5].streak(d), 0, "a slip today ends the streak")
  equal(s.doneCount(d), 3, "one less done")
  pending = PixiRules.object("{\"p\":\(defaults.string(forKey: "pending")!)}")!["p"] as! [[String: Any]]
  equal(pending.count, 1, "the slip is pending")
  equal(pending[0]["done"] as? Bool, false, "as not done")
  // the app pushes its older state before it collected: the slip stays
  equal(PixiStore.write(snapshot: raw, defaults: defaults), false, "pending slip survives a push")
  equal(PixiSnapshot.load(today: d, defaults: defaults).habits[5].isDone(d), false, "still a slip")
  // the next day begins clean, the slip stays where it was
  s = PixiSnapshot.load(today: day("2026-12-09"), defaults: defaults)
  equal(String(decoding: s.habits[5].states[341...342], as: UTF8.self), "01", "slip, then a clean day")
  equal(s.habits[5].streak(day("2026-12-09")), 1, "one day since the slip")
  equal(PixiStore.toggleToday(habitId: "demo-sugar", now: noon("2026-12-08"), defaults: defaults), true, "another tap takes it back")
  s = PixiSnapshot.load(today: d, defaults: defaults)
  equal(s.habits[5].isDone(d), true, "clean again")
  equal(s.habits[5].streak(d), 12, "and the streak is back")
  _ = PixiStore.takePending(defaults: defaults)
  // a snapshot from before the quit habits: no field, an ordinary habit
  h = ["id": "o", "name": "O", "period": "day", "days": [1, 2, 3, 4, 5, 6, 7], "created": "2026-01-01", "carry": 0,
       "states": String(repeating: "1", count: 341) + String(repeating: ".", count: 24)]
  s = PixiSnapshot.parse(own(h, written: "2026-12-07"), today: d)!
  equal(s.habits[0].quit, false, "no quit field")
  equal(cell(s.habits[0], "2026-12-08"), "0", "its today is open, not done")
  h["quit"] = true
  s = PixiSnapshot.parse(own(h, written: "2026-12-07"), today: d)!
  equal(cell(s.habits[0], "2026-12-08"), "1", "with the field its today is clean")
}

// MARK: - render

@MainActor
func save<V: View>(_ view: V, _ size: CGSize, _ name: String, to out: URL, wall: Color, dark: Bool = false) {
  let card = view
    .frame(width: size.width, height: size.height)
    .background(wall == .black ? Color.white.opacity(0.12) : PixiTone(dark ? .dark : .light).card)
    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    .padding(16)
    .background(wall)
    .environment(\.colorScheme, dark ? .dark : .light)
  let renderer = ImageRenderer(content: card)
  renderer.scale = 3
  guard let image = renderer.cgImage,
        let dest = CGImageDestinationCreateWithURL(out.appendingPathComponent(name) as CFURL,
                                                   UTType.png.identifier as CFString, 1, nil) else {
    check(false, "could not render \(name)")
    return
  }
  CGImageDestinationAddImage(dest, image, nil)
  check(CGImageDestinationFinalize(dest), "could not write \(name)")
  print("wrote \(name)")
}

@MainActor
func render() {
  guard args.count >= 4 else {
    print("usage: widget_check render <dump> <out>")
    exit(2)
  }
  let out = URL(fileURLWithPath: args[3])
  try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
  // the app's font, straight from the repo (this file: ios/PixiWidgets/dev)
  let font = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("../../../assets/fonts/Manrope-Variable.ttf").standardized
  check(PixiFont.register(font), "Manrope not found at \(font.path)")

  let wall = Color(.sRGB, red: 0.93, green: 0.90, blue: 0.86, opacity: 1)
  let small = CGSize(width: 158, height: 158), medium = CGSize(width: 338, height: 158)
  let d = day("2026-12-08")
  let en = PixiSnapshot.parse(demo(), today: d)!
  let de = PixiSnapshot.parse(demo("snapshot_demo_de.json"), today: d)!

  save(HabitWidgetView(snapshot: en, today: d, habitId: nil), small, "small_walk_done.png", to: out, wall: wall)
  // the dark look, and the app's setting over the phone's
  save(HabitWidgetView(snapshot: en, today: d, habitId: nil), small, "small_dark.png", to: out, wall: wall, dark: true)
  save(HabitWidgetView(snapshot: en, today: d, habitId: "demo-yoga"), small, "small_dark_yoga.png", to: out, wall: wall, dark: true)
  save(TodayWidgetView(snapshot: en, today: d), medium, "medium_dark.png", to: out, wall: wall, dark: true)
  save(PixiLook(look: 2) { TodayWidgetView(snapshot: en, today: d).background(PixiGround(look: 2)) }, medium, "medium_forced_dark.png", to: out, wall: wall)
  save(HabitWidgetView(snapshot: en, today: d, habitId: "demo-yoga"), small, "small_yoga_open.png", to: out, wall: wall)
  save(HabitWidgetView(snapshot: de, today: d, habitId: "demo-journal"), small, "small_de_journal.png", to: out, wall: wall)
  save(TodayWidgetView(snapshot: en, today: d), medium, "medium_today.png", to: out, wall: wall)
  save(TodayWidgetView(snapshot: de, today: d), medium, "medium_today_de.png", to: out, wall: wall)

  // other sizes: the smallest and the largest iPhone
  save(HabitWidgetView(snapshot: en, today: d, habitId: nil), CGSize(width: 148, height: 148), "small_148.png", to: out, wall: wall)
  save(HabitWidgetView(snapshot: en, today: d, habitId: nil), CGSize(width: 170, height: 170), "small_170.png", to: out, wall: wall)
  save(TodayWidgetView(snapshot: en, today: d), CGSize(width: 321, height: 148), "medium_321.png", to: out, wall: wall)
  save(TodayWidgetView(snapshot: en, today: d), CGSize(width: 364, height: 170), "medium_364.png", to: out, wall: wall)

  // fewer habits, long names, nothing at all
  var two = en
  two.habits = Array(en.habits.prefix(2))
  two.habits[0].name = "Morning walk around the lake"
  save(TodayWidgetView(snapshot: two, today: d), medium, "medium_two_habits.png", to: out, wall: wall)
  save(HabitWidgetView(snapshot: two, today: d, habitId: nil), small, "small_long_name.png", to: out, wall: wall)
  save(HabitWidgetView(snapshot: .empty(d), today: d, habitId: nil), small, "small_empty.png", to: out, wall: wall)
  var none = PixiSnapshot.empty(d)
  none.lang = "de"
  save(HabitWidgetView(snapshot: none, today: d, habitId: nil), small, "small_empty_de.png", to: out, wall: wall)
  save(TodayWidgetView(snapshot: .empty(d), today: d), medium, "medium_empty.png", to: out, wall: wall)

  // the day after, the year after, the gallery sample
  let next = day("2026-12-09")
  save(TodayWidgetView(snapshot: PixiSnapshot.parse(demo(), today: next)!, today: next), medium, "medium_next_day.png", to: out, wall: wall)
  let jan = day("2027-01-01")
  save(HabitWidgetView(snapshot: PixiSnapshot.parse(demo(), today: jan)!, today: jan, habitId: nil), small, "small_new_year.png", to: out, wall: wall)
  save(TodayWidgetView(snapshot: .sample(today: d, german: false), today: d), medium, "medium_sample.png", to: out, wall: wall)
  save(HabitWidgetView(snapshot: .sample(today: d, german: true), today: d, habitId: nil), small, "small_sample_de.png", to: out, wall: wall)

  // today done lightly and half: the check buttons take the shade
  var shades = en
  shades.habits[0].levels[d.dayOfYear] = PixiLevel.light
  shades.habits[1].levels[d.dayOfYear] = PixiLevel.medium
  save(HabitWidgetView(snapshot: shades, today: d, habitId: nil), small, "small_light_today.png", to: out, wall: wall)
  save(TodayWidgetView(snapshot: shades, today: d), medium, "medium_levels_today.png", to: out, wall: wall)

  // a habit to quit: clean today, and after a slip
  save(HabitWidgetView(snapshot: en, today: d, habitId: "demo-sugar"), small, "small_quit_clean.png", to: out, wall: wall)
  var slip = en
  slip.habits[5].states[d.dayOfYear] = PixiCell.open
  save(HabitWidgetView(snapshot: slip, today: d, habitId: "demo-sugar"), small, "small_quit_slip.png", to: out, wall: wall)
  var clean = en.habits[5]
  clean.id = "demo-sugar-clean"  // the row tells its habits apart by id
  clean.short = "Sugar"
  var mixed = slip
  mixed.habits = [slip.habits[5], clean] + en.habits.prefix(2)
  mixed.habits[0].short = "Screens"
  save(TodayWidgetView(snapshot: mixed, today: d), medium, "medium_quit.png", to: out, wall: wall)
  save(HabitWidgetView(snapshot: slip, today: d, habitId: "demo-sugar").environment(\.widgetRenderingMode, .accented), small,
       "small_quit_slip_tinted.png", to: out, wall: .black)

  // tinted home screen and StandBy: no colours
  save(HabitWidgetView(snapshot: en, today: d, habitId: nil).environment(\.widgetRenderingMode, .accented), small,
       "small_tinted.png", to: out, wall: .black)
  save(TodayWidgetView(snapshot: en, today: d).environment(\.widgetRenderingMode, .accented), medium,
       "medium_tinted.png", to: out, wall: .black)
}

switch args[1] {
case "geo": geo()
case "rules": rules()
case "render": MainActor.assumeIsolated { render() }
default:
  print("unknown: \(args[1])")
  exit(2)
}
if failures > 0 {
  print("\(failures) failed")
  exit(1)
}
print("\(args[1]): ok")

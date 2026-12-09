import AppIntents
import CoreText
import SwiftUI
import WidgetKit

// MARK: - Tokens

/// The few design tokens of lib/core/theme.dart the widgets need.
enum PixiPalette {
  static let ink = color(0xFF2A_2521)
  static let muted = color(0xFF91_877C)
  static let faint = color(0xFFC2_B8AB)
  /// Days that do not count: future, not planned, before the habit existed.
  static let neutral = color(0xFFF2_EDE6)

  static func color(_ argb: UInt32) -> Color {
    Color(.sRGB, red: Double((argb >> 16) & 0xFF) / 255, green: Double((argb >> 8) & 0xFF) / 255,
          blue: Double(argb & 0xFF) / 255, opacity: 1)
  }

  /// The colour thinned on white, `t` of it.
  static func tint(_ argb: UInt32, _ t: Double) -> Color {
    func mix(_ shift: UInt32) -> Double {
      let c = Double((argb >> shift) & 0xFF) / 255
      return 1 + (c - 1) * t
    }
    return Color(.sRGB, red: mix(16), green: mix(8), blue: mix(0), opacity: 1)
  }

  /// How much of the habit colour a done day shows: light, medium, full.
  /// The same numbers as PixiColors.levelStrength in lib/core/theme.dart.
  static let levelStrength: [Double] = [0.42, 0.68, 1]

  /// Fill of a done day of `level` (1 light, 2 medium, 3 full): the habit
  /// colour laid over the fill of an open day, which is `open` of it on white.
  static func level(_ argb: UInt32, _ level: Int, open: Double = 0.17) -> Color {
    let t = levelStrength[min(max(level, 1), 3) - 1]
    return tint(argb, open + (1 - open) * t)
  }

  /// The same steps without colours (tinted home screen, StandBy): the
  /// strength of white for an open day (0) and the three levels.
  static func plainLevel(_ level: Int) -> Double {
    let open = 0.36
    return level <= 0 ? open : open + (1 - open) * levelStrength[min(level, 3) - 1]
  }
}

/// Manrope, the app's typeface (the variable font of assets/fonts, bundled
/// with the extension). Falls back to the system font when it is missing.
enum PixiFont {
  private static let family = "Manrope"

  /// Registers the font file for this process. The extension also lists it
  /// under UIAppFonts; registering twice does no harm.
  @discardableResult
  static func register(_ url: URL?) -> Bool {
    guard let url = url else { return false }
    return CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
  }

  private static let available: Bool = {
    register(Bundle.main.url(forResource: "Manrope-Variable", withExtension: "ttf"))
    let probe = CTFontCreateWithName(family as CFString, 12, nil)
    return (CTFontCopyFamilyName(probe) as String) == family
  }()

  static func manrope(_ size: CGFloat, _ weight: Int) -> Font {
    guard available else {
      return .system(size: size, weight: weight >= 800 ? .heavy : weight >= 700 ? .bold : .semibold)
    }
    let wght = 0x7767_6874  // the 'wght' axis
    let attributes: [CFString: Any] = [
      kCTFontFamilyNameAttribute: family,
      kCTFontVariationAttribute: [wght: weight],
    ]
    let descriptor = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
    return Font(CTFontCreateWithFontDescriptor(descriptor, size, nil))
  }
}

/// The strings inside the widgets, in the language of the app (`lang` of the
/// snapshot), not of the system.
struct PixiWords {
  let german: Bool

  var today: String { german ? "Heute" : "Today" }
  func count(_ n: Int, of m: Int) -> String { german ? "\(n) von \(m)" : "\(n) of \(m)" }
  var empty: String { german ? "Lege in Pixi deine erste Gewohnheit an" : "Add your first habit in Pixi" }
}

// MARK: - Icons

/// The check of the mock, in its 24 unit box.
struct CheckShape: Shape {
  func path(in rect: CGRect) -> Path {
    let k = min(rect.width, rect.height) / 24
    var p = Path()
    p.move(to: CGPoint(x: 5, y: 12.6))
    p.addLine(to: CGPoint(x: 9.6, y: 17.2))
    p.addLine(to: CGPoint(x: 19, y: 7.6))
    return p.applying(CGAffineTransform(scaleX: k, y: k))
  }
}

/// The cross of a slip, in its 24 unit box (the app's icon "x").
struct CrossShape: Shape {
  func path(in rect: CGRect) -> Path {
    let k = min(rect.width, rect.height) / 24
    var p = Path()
    p.move(to: CGPoint(x: 6, y: 6))
    p.addLine(to: CGPoint(x: 18, y: 18))
    p.move(to: CGPoint(x: 18, y: 6))
    p.addLine(to: CGPoint(x: 6, y: 18))
    return p.applying(CGAffineTransform(scaleX: k, y: k))
  }
}

/// The flame of the mock, in its 24 unit box.
struct FlameShape: Shape {
  func path(in rect: CGRect) -> Path {
    let k = min(rect.width, rect.height) / 24
    var p = Path()
    p.move(to: CGPoint(x: 12, y: 3.5))
    p.addCurve(to: CGPoint(x: 17.2, y: 13.7), control1: CGPoint(x: 12.6, y: 6.7), control2: CGPoint(x: 17.2, y: 8.5))
    p.addArc(center: CGPoint(x: 12, y: 13.7), radius: 5.2, startAngle: .degrees(0), endAngle: .degrees(180),
             clockwise: false)
    p.addCurve(to: CGPoint(x: 8.8, y: 9.4), control1: CGPoint(x: 6.8, y: 11.8), control2: CGPoint(x: 7.7, y: 10.5))
    p.addCurve(to: CGPoint(x: 10.8, y: 12.5), control1: CGPoint(x: 9, y: 11.2), control2: CGPoint(x: 9.7, y: 12.2))
    p.addCurve(to: CGPoint(x: 12, y: 3.5), control1: CGPoint(x: 10.4, y: 9.5), control2: CGPoint(x: 10.9, y: 6.6))
    p.closeSubpath()
    return p.applying(CGAffineTransform(scaleX: k, y: k))
  }
}

// MARK: - Parts

/// The round check button: filled with the habit colour when today is done,
/// white with a coloured border and a faint check when not. A quit habit is
/// done by default; after a slip it shows a grey ring with a small cross.
struct CheckFace: View {
  let argb: UInt32
  let done: Bool
  /// Diameter: 44 in the small widget, 30 in the medium one.
  let size: CGFloat
  var plain = false
  /// How strongly today was done: 1 light, 2 medium, anything else full.
  /// The button is filled in that shade, like the app's.
  var level = 3
  /// A quit habit that is not done today had a slip: a quiet grey ring with
  /// a small cross instead of the open check, like the app's.
  var quit = false

  var body: some View {
    let small = size < 38
    let icon = size * (small ? 13.0 / 30 : 18.0 / 44)
    let line = icon / 24 * (small ? 3.2 : 2.8)
    let border = size * (small ? 2.0 / 30 : 2.5 / 44)
    let color = plain ? Color.white : PixiPalette.color(argb)
    let check = CheckShape()
      .stroke(style: StrokeStyle(lineWidth: line, lineCap: .round, lineJoin: .round))
      .frame(width: icon, height: icon)
    ZStack {
      if done {
        if plain {
          Circle().fill(color)
          // no second colour to draw with: cut the check out
          check.foregroundStyle(.black).blendMode(.destinationOut)
        } else if level == 1 || level == 2 {
          Circle().fill(PixiPalette.level(argb, level, open: 0.15))
          Circle().strokeBorder(color, lineWidth: border)
          // on the light shade a white check would get lost
          check.foregroundStyle(level == 1 ? color : Color.white)
        } else {
          Circle().fill(color)
          check.foregroundStyle(.white)
        }
      } else if quit {
        let cross = size * 0.36
        Circle().fill(plain ? Color.clear : Color.white)
        Circle().strokeBorder(plain ? Color.white.opacity(0.5) : PixiPalette.faint, lineWidth: border)
        CrossShape()
          .stroke(style: StrokeStyle(lineWidth: cross / 24 * (small ? 3.0 : 2.6), lineCap: .round, lineJoin: .round))
          .frame(width: cross, height: cross)
          .foregroundStyle(plain ? Color.white.opacity(0.7) : PixiPalette.muted)
      } else {
        Circle().fill(plain ? Color.clear : Color.white)
        Circle().strokeBorder(color, lineWidth: border)
        check.foregroundStyle(color).opacity(0.35)
      }
    }
    .compositingGroup()
    .frame(width: size, height: size)
  }
}

/// A year circle with the check button in its hole.
struct HabitRing: View {
  let habit: PixiHabit
  let year: Int
  let today: PixiDay
  let size: CGFloat
  /// Hole radius in units: 46 for the big circle, 50 for the small ones.
  let r0: Double
  let gap: Double
  let button: CGFloat
  var plain = false

  var body: some View {
    ZStack {
      MosaicView(year: year, states: habit.states, levels: habit.levels, argb: habit.color, r0: r0, gap: gap,
                 plain: plain)
      Button(intent: ToggleHabitIntent(habitId: habit.id)) {
        CheckFace(argb: habit.color, done: habit.isDone(today), size: button, plain: plain,
                  level: habit.level(today), quit: habit.quit)
      }
      .buttonStyle(.plain)
    }
    .frame(width: size, height: size)
  }
}

/// Nothing to show yet: a calm circle and one line.
struct EmptyRing: View {
  let year: Int
  let size: CGFloat
  var plain = false

  var body: some View {
    MosaicView(year: year, states: [], argb: 0, plain: plain)
      .frame(width: size, height: size)
  }
}

// MARK: - Small widget: one habit

struct HabitWidgetView: View {
  let snapshot: PixiSnapshot
  let today: PixiDay
  /// The habit picked in "Edit Widget"; nil or unknown shows the first one.
  let habitId: String?

  @Environment(\.widgetRenderingMode) private var mode

  private var habit: PixiHabit? {
    snapshot.habits.first { $0.id == habitId } ?? snapshot.habits.first
  }

  var body: some View {
    let plain = mode != .fullColor
    GeometryReader { geo in
      if let habit = habit {
        // the mock: 160 wide, 13 around, 9 below, a 112 circle
        let room = min(geo.size.width - 26, geo.size.height - 22 - 18)
        let ring = max(60, min(112, room))
        VStack(spacing: 0) {
          HStack(spacing: 6) {
            Text(habit.name)
              .font(PixiFont.manrope(12.5, 700))
              .foregroundStyle(PixiPalette.ink)
              .lineLimit(1)
              .truncationMode(.tail)
              .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 2) {
              FlameShape()
                .stroke(style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round))
                .frame(width: 12, height: 12)
              Text("\(habit.streak(today))")
                .font(PixiFont.manrope(12, 700))
            }
            .foregroundStyle(plain ? Color.white : PixiPalette.color(habit.color))
          }
          .frame(height: 18)
          HabitRing(habit: habit, year: snapshot.year, today: today, size: ring, r0: 46, gap: 1.7,
                    button: 44 * ring / 112, plain: plain)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(EdgeInsets(top: 13, leading: 13, bottom: 9, trailing: 13))
        .frame(width: geo.size.width, height: geo.size.height)
      } else {
        VStack(spacing: 8) {
          EmptyRing(year: snapshot.year, size: min(78, geo.size.height - 78), plain: plain)
          Text(PixiWords(german: snapshot.isGerman).empty)
            .font(PixiFont.manrope(12, 600))
            .foregroundStyle(PixiPalette.muted)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
  }
}

// MARK: - Medium widget: today

struct TodayWidgetView: View {
  let snapshot: PixiSnapshot
  let today: PixiDay

  @Environment(\.widgetRenderingMode) private var mode

  var body: some View {
    let plain = mode != .fullColor
    let words = PixiWords(german: snapshot.isGerman)
    GeometryReader { geo in
      if snapshot.habits.isEmpty {
        HStack(spacing: 18) {
          EmptyRing(year: snapshot.year, size: min(96, geo.size.height - 36), plain: plain)
          Text(words.empty)
            .font(PixiFont.manrope(14, 600))
            .foregroundStyle(PixiPalette.muted)
            .lineLimit(3)
            .fixedSize(horizontal: false, vertical: true)
          Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      } else {
        // the mock: 14 above and below, 18 at the sides, four 70 circles
        let shown = Array(snapshot.habits.prefix(4))
        let width = geo.size.width - 36
        let ring = max(48, min(70, geo.size.height - 28 - 20 - 10 - 21, (width - 18) / 4))
        let space = max(6, (width - 4 * ring) / 3)
        VStack(spacing: 10) {
          HStack(alignment: .firstTextBaseline) {
            Text(words.today)
              .font(PixiFont.manrope(14, 800))
              .foregroundStyle(PixiPalette.ink)
            Spacer(minLength: 8)
            Text(words.count(snapshot.doneCount(today), of: snapshot.habits.count))
              .font(PixiFont.manrope(12.5, 700))
              .foregroundStyle(PixiPalette.muted)
          }
          .frame(height: 20)
          // fewer than four habits keep their places from the left
          HStack(alignment: .top, spacing: space) {
            ForEach(shown, id: \.id) { habit in
              VStack(spacing: 5) {
                HabitRing(habit: habit, year: snapshot.year, today: today, size: ring, r0: 50, gap: 2.2,
                          button: 30 * ring / 70, plain: plain)
                Text(habit.short.isEmpty ? habit.name : habit.short)
                  .font(PixiFont.manrope(11.5, 600))
                  .foregroundStyle(PixiPalette.muted)
                  .lineLimit(1)
                  .minimumScaleFactor(0.85)
                  .frame(width: ring + min(space, 10))
              }
              .frame(width: ring)
            }
            Spacer(minLength: 0)
          }
        }
        .padding(EdgeInsets(top: 14, leading: 18, bottom: 14, trailing: 18))
        .frame(width: geo.size.width, height: geo.size.height)
      }
    }
  }
}

// MARK: - Sample

extension PixiSnapshot {
  /// Made-up habits for the widget gallery and the placeholder, so the
  /// preview shows what the widget is about before the first habit exists.
  static func sample(today: PixiDay, german: Bool) -> PixiSnapshot {
    let names: [(String, String, UInt32, [Int], Bool)] = german
      ? [("Morgenrunde", "Morgen", 0xFFE9_A13B, [1, 2, 3, 4, 5, 6, 7], true),
         ("Lesen", "Lesen", 0xFF2A_9D94, [1, 2, 3, 4, 5, 6, 7], true),
         ("Yoga", "Yoga", 0xFF8E_5A7E, [2, 4, 6], false),
         ("Tagebuch", "Tagebuch", 0xFFE5_6B52, [1, 2, 3, 4, 5, 6, 7], false),
         ("Atmen", "Atmen", 0xFF7F_A36B, [1, 2, 3, 4, 5, 6, 7], true)]
      : [("Morning walk", "Morning", 0xFFE9_A13B, [1, 2, 3, 4, 5, 6, 7], true),
         ("Read", "Read", 0xFF2A_9D94, [1, 2, 3, 4, 5, 6, 7], true),
         ("Yoga", "Yoga", 0xFF8E_5A7E, [2, 4, 6], false),
         ("Journal", "Journal", 0xFFE5_6B52, [1, 2, 3, 4, 5, 6, 7], false),
         ("Meditate", "Meditate", 0xFF7F_A36B, [1, 2, 3, 4, 5, 6, 7], true)]
    let n = PixiDay.daysInYear(today.year), last = today.dayOfYear
    let jan1 = PixiDay(year: today.year, month: 1, day: 1).serial
    var habits: [PixiHabit] = []
    for (k, item) in names.enumerated() {
      var seed = 7 + k * 131
      var cells = [UInt8](repeating: PixiCell.neutral, count: n)
      var on = true
      for i in 0...last where item.3.contains(PixiDay(serial: jan1 + i).weekday) {
        seed = (seed &* 1_103_515_245 &+ 12_345) & 0x7fff_ffff
        let r = Double(seed) / Double(0x7fff_ffff)
        on = r < (on ? 0.9 : 0.45) || i > last - 6
        cells[i] = on ? PixiCell.done : PixiCell.open
      }
      cells[last] = item.4 ? PixiCell.done : (item.3.contains(today.weekday) ? PixiCell.open : PixiCell.neutral)
      var h = PixiHabit(json: ["id": "sample-\(k)", "name": item.0, "short": item.1, "days": item.3])
      h.color = item.2
      h.states = cells
      habits.append(h)
    }
    return PixiSnapshot(year: today.year, lang: german ? "de" : "en", accent: 0xFFD7_739A, habits: habits)
  }
}

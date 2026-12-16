import Foundation
import SwiftUI

/// Geometry of the Pixi year circle: twelve month wedges, each a mosaic of
/// uneven, angular day cells (Voronoi cells around jittered seeds), day 1 at
/// the hole, January centred at the top.
///
/// All coordinates are in units: the circle has radius 100 around (0, 0).
/// This is a line by line port of `MosaicGeo` in lib/widgets/year_mosaic.dart.
/// Keep the two in step: same random numbers, same order of operations
/// (test/widget_bridge_test.dart holds reference numbers for both).
final class MosaicGeo {
  let year: Int
  let r0: Double
  let r1: Double
  let gap: Double

  /// One polygon per day of the year.
  private(set) var cells: [[CGPoint]] = []

  static let wedge = Double.pi / 6
  static let startAngle = -Double.pi / 2 - Double.pi / 12

  private static var cache: [String: MosaicGeo] = [:]
  private static let lock = NSLock()

  /// Timelines re-render often, so every geometry is built once per process.
  static func of(_ year: Int, _ r0: Double, _ r1: Double, _ gap: Double) -> MosaicGeo {
    let key = "\(year)|\(r0)|\(r1)|\(gap)"
    lock.lock()
    defer { lock.unlock() }
    if let hit = cache[key] { return hit }
    let geo = MosaicGeo(year: year, r0: r0, r1: r1, gap: gap)
    cache[key] = geo
    return geo
  }

  private init(year: Int, r0: Double, r1: Double, gap: Double) {
    self.year = year
    self.r0 = r0
    self.r1 = r1
    self.gap = gap
    build()
  }

  private static func daysInMonth(_ year: Int, _ month: Int) -> Int {
    switch month {
    case 2: return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 ? 29 : 28
    case 4, 6, 9, 11: return 30
    default: return 31
    }
  }

  private func build() {
    let wedge = MosaicGeo.wedge
    let g = gap / 2
    for m in 1...12 {
      let a0 = MosaicGeo.startAngle + Double(m - 1) * wedge
      let days = MosaicGeo.daysInMonth(year, m)
      var rnd = Rng(year * 31 + m * 7)
      let side = (wedge / 2 * (r1 * r1 - r0 * r0) / Double(days)).squareRoot()
      let rows = max(2, Int(((r1 - r0) / side).rounded()))
      let rh = (r1 - r0) / Double(rows)
      // days per row, in proportion to the row's radius
      var rad: [Double] = [], cnt: [Int] = [], frac: [(Double, Int)] = []
      var sum = 0.0, left = days
      for r in 0..<rows {
        rad.append(r0 + rh * (Double(r) + 0.5))
        sum += rad[r]
      }
      for r in 0..<rows {
        let v = Double(days) * rad[r] / sum
        cnt.append(Int(v.rounded(.down)))
        frac.append((v - Double(cnt[r]), r))
        left -= cnt[r]
      }
      // largest remainders first; ties go to the inner row
      frac.sort { x, y in y.0 != x.0 ? x.0 > y.0 : x.1 < y.1 }
      for k in 0..<left {
        cnt[frac[k].1] += 1
      }
      var s: [CGPoint] = []
      for r in 0..<rows {
        for k in 0..<cnt[r] {
          let ang = a0 + wedge * (Double(k) + 0.5) / Double(cnt[r])
          let jr = (rnd.next() - 0.5) * rh * 0.55
          let ja = (rnd.next() - 0.5) * wedge / Double(cnt[r]) * 0.55
          s.append(CGPoint(x: (rad[r] + jr) * cos(ang + ja), y: (rad[r] + jr) * sin(ang + ja)))
        }
      }
      let seg = 10
      let ri = r0 + g, ro = r1 - g
      var w: [CGPoint] = []
      for i in 0...seg {
        let a = a0 + g / ri + (wedge - 2 * g / ri) * Double(i) / Double(seg)
        w.append(CGPoint(x: ri * cos(a), y: ri * sin(a)))
      }
      for i in stride(from: seg, through: 0, by: -1) {
        let a = a0 + g / ro + (wedge - 2 * g / ro) * Double(i) / Double(seg)
        w.append(CGPoint(x: ro * cos(a), y: ro * sin(a)))
      }
      for i in 0..<s.count {
        var poly = w
        var j = 0
        while j < s.count && poly.count >= 3 {
          if j != i { poly = MosaicGeo.clip(poly, s[i], s[j], g) }
          j += 1
        }
        cells.append(poly)
      }
    }
  }

  /// Keeps the part of `poly` closer to `a` than to `b`, pulled back by `g`.
  private static func clip(_ poly: [CGPoint], _ a: CGPoint, _ b: CGPoint, _ g: Double) -> [CGPoint] {
    let mx = (a.x + b.x) / 2, my = (a.y + b.y) / 2, nx = b.x - a.x, ny = b.y - a.y
    let nl = (nx * nx + ny * ny).squareRoot()
    func side(_ p: CGPoint) -> Double { ((p.x - mx) * nx + (p.y - my) * ny) / nl + g }
    var out: [CGPoint] = []
    out.reserveCapacity(poly.count + 1)
    for i in 0..<poly.count {
      let cur = poly[i], prev = poly[(i + poly.count - 1) % poly.count]
      let sc = side(cur), sp = side(prev)
      func cross() -> CGPoint {
        let t = sp / (sp - sc)
        return CGPoint(x: prev.x + (cur.x - prev.x) * t, y: prev.y + (cur.y - prev.y) * t)
      }
      if sc <= 0 {
        if sp > 0 { out.append(cross()) }
        out.append(cur)
      } else if sp <= 0 {
        out.append(cross())
      }
    }
    return out
  }

  /// The same generator as `_Rng` in the Dart code.
  private struct Rng {
    private var s: Int
    init(_ seed: Int) { s = seed & 0x7fff_ffff }
    mutating func next() -> Double {
      s = (s &* 1_103_515_245 &+ 12_345) & 0x7fff_ffff
      return Double(s) / Double(0x7fff_ffff)
    }
  }
}

/// The year circle of one habit, in the look with gaps between the cells.
struct MosaicView: View {
  let year: Int
  /// One cell per day, see `PixiCell`. Missing days are neutral.
  let states: [UInt8]
  /// How strongly the done days were done, see `PixiLevel`. Missing days
  /// are full.
  var levels: [UInt8] = []
  /// ARGB of the habit colour.
  let argb: UInt32
  var r0: Double = 46
  var r1: Double = 98
  var gap: Double = 1.7
  /// Tinted home screens and StandBy have no colours, only strength.
  var plain = false

  @Environment(\.colorScheme) private var scheme
  private var tone: PixiTone { PixiTone(scheme) }

  var body: some View {
    let tone = self.tone
    return Canvas(rendersAsynchronously: false) { context, size in
      let geo = MosaicGeo.of(year, r0, r1, gap)
      var done = Path(), medium = Path(), light = Path(), open = Path(), neutral = Path()
      for (i, cell) in geo.cells.enumerated() where cell.count >= 3 {
        let c = i < states.count ? states[i] : PixiCell.neutral
        if c == PixiCell.done {
          let l = i < levels.count ? levels[i] : PixiLevel.none
          if l == PixiLevel.light {
            light.addLines(cell)
            light.closeSubpath()
          } else if l == PixiLevel.medium {
            medium.addLines(cell)
            medium.closeSubpath()
          } else {
            done.addLines(cell)
            done.closeSubpath()
          }
        } else if c == PixiCell.open {
          open.addLines(cell)
          open.closeSubpath()
        } else {
          neutral.addLines(cell)
          neutral.closeSubpath()
        }
      }
      let k = min(size.width, size.height) / 200
      context.translateBy(x: size.width / 2, y: size.height / 2)
      context.scaleBy(x: k, y: k)
      let edge = StrokeStyle(lineWidth: 0.7, lineJoin: .round)
      let fills: [(Path, Color)] = plain
        ? [(neutral, .white.opacity(0.14)), (open, .white.opacity(PixiPalette.plainLevel(0))),
           (light, .white.opacity(PixiPalette.plainLevel(1))), (medium, .white.opacity(PixiPalette.plainLevel(2))),
           (done, .white)]
        : [(neutral, tone.neutral), (open, tone.tint(argb, 0.17)),
           (light, tone.level(argb, 1)), (medium, tone.level(argb, 2)),
           (done, tone.hue(argb))]
      for (path, fill) in fills where !path.isEmpty {
        context.fill(path, with: .color(fill))
        // a thin stroke in the same colour rounds the corners
        if !plain { context.stroke(path, with: .color(fill), style: edge) }
      }
    }
    .aspectRatio(1, contentMode: .fit)
  }
}

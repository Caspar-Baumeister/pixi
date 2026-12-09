// Store pictures of the home screen widgets: a cut down copy of
// ios/PixiWidgets/dev/main.swift (only its "render" part). It draws the real
// SwiftUI widget views with the demo data, at the sizes of a 390 pt wide
// iPhone, without wallpaper or rounded corners (the composer adds those).
// Not part of any target. Run with ./render.sh
//
//   widget_shots <folder with snapshot_demo*.json> <out>
import CoreText
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers
import WidgetKit

let args = CommandLine.arguments
guard args.count >= 3 else {
  print("usage: widget_shots <dump> <out>")
  exit(2)
}
let dump = URL(fileURLWithPath: args[1]), out = URL(fileURLWithPath: args[2])
var failures = 0

func snapshot(_ name: String, today: PixiDay) -> PixiSnapshot {
  guard let s = try? String(contentsOf: dump.appendingPathComponent(name), encoding: .utf8),
        let snap = PixiSnapshot.parse(s, today: today) else {
    print("no usable \(name) in \(dump.path)")
    exit(2)
  }
  return snap
}

@MainActor
func save<V: View>(_ view: V, _ size: CGSize, _ name: String) {
  let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height).background(Color.white))
  renderer.scale = 4
  guard let image = renderer.cgImage,
        let dest = CGImageDestinationCreateWithURL(out.appendingPathComponent(name) as CFURL,
                                                   UTType.png.identifier as CFString, 1, nil) else {
    failures += 1
    print("could not render \(name)")
    return
  }
  CGImageDestinationAddImage(dest, image, nil)
  if !CGImageDestinationFinalize(dest) { failures += 1 }
  print("wrote \(name)")
}

@MainActor
func render() {
  try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
  // the app's font, straight from the repo (this file: tool/shot_concepts/final2/widgets)
  let font = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("../../../../assets/fonts/Manrope-Variable.ttf").standardized
  if !PixiFont.register(font) { print("Manrope not found at \(font.path)") }

  let small = CGSize(width: 158, height: 158), medium = CGSize(width: 338, height: 158)
  let d = PixiDay(key: "2026-12-08")!
  for (lang, file) in [("en", "snapshot_demo.json"), ("de", "snapshot_demo_de.json")] {
    let all = snapshot(file, today: d)
    // The "Today" widget shows the first four habits. For the store picture the
    // order is walk, read, meditate, journal: three done today and one still open.
    var today = all
    let order = ["demo-walk", "demo-read", "demo-meditate", "demo-journal"]
    today.habits = order.compactMap { id in all.habits.first { $0.id == id } } + all.habits.filter { !order.contains($0.id) }
    save(TodayWidgetView(snapshot: today, today: d), medium, "widget_medium_\(lang).png")
    save(HabitWidgetView(snapshot: all, today: d, habitId: "demo-walk"), small, "widget_small_\(lang).png")
    save(HabitWidgetView(snapshot: all, today: d, habitId: "demo-sugar"), small, "widget_small_quit_\(lang).png")
  }
}

MainActor.assumeIsolated { render() }
if failures > 0 {
  print("\(failures) failed")
  exit(1)
}

import Flutter
import Foundation

/// Channel `pixi/widget`: the app side of the home screen widgets.
///
///  - `push` (argument: the snapshot JSON of lib/services/widget_bridge.dart):
///    stored in the App Group; the widgets are reloaded when it changed.
///  - `takePending`: returns the check marks set on widgets since the last
///    call as a JSON array `[{"id","day","done"}]` and clears them.
///  - `isAvailable`: false while the App Group is missing from the signature.
///
/// The widgets live in ios/PixiWidgets, the shared rules in
/// ios/Shared/PixiWidgetShared.swift.
final class WidgetBridge {
  static let shared = WidgetBridge()

  private let channelName = "pixi/widget"
  private var channel: FlutterMethodChannel?

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "isAvailable":
        result(PixiShared.hasGroup)
      case "push":
        if let json = call.arguments as? String, PixiStore.write(snapshot: json) {
          PixiShared.reloadWidgets()
        }
        result(nil)
      case "takePending":
        result(PixiStore.takePending())
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }
}

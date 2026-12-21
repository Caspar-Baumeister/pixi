import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets flutter_local_notifications see taps on the morning reminder
    // (also when the tap starts the app), so Pixi can open the questions.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Home screen widgets: snapshot out, check marks from the widgets in.
    WidgetBridge.shared.register(messenger: engineBridge.applicationRegistrar.messenger())
    // Links of the own scheme (pixi://plan?d=…), warm and from a cold start.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PixiLinks") {
      LinkBridge.shared.register(registrar: registrar)
    }
  }
}

/// Channel `pixi/links`: the links that open the app (scheme `pixi`).
///
///  - `take`: the links that arrived before Dart asked, oldest first (the
///    one that started the app). From then on every link is sent at once.
///  - `link` (to Dart, argument: the URL): a link opened while the app runs.
///
/// Registered as a scene delegate, so it sees the URL of a cold start in the
/// connection options and of a warm start in `openURLContexts`. It answers
/// "handled" for its own scheme: the engine then does not push the URL as a
/// route (lib/services/plan_links.dart says why that is not enough).
final class LinkBridge: NSObject, FlutterSceneLifeCycleDelegate {
  static let shared = LinkBridge()

  private var channel: FlutterMethodChannel?
  private var waiting: [String] = []
  private var listening = false

  func register(registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "pixi/links", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self, call.method == "take" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.listening = true
      result(self.waiting)
      self.waiting = []
    }
    self.channel = channel
    registrar.addSceneDelegate(self)
  }

  private func take(_ urls: [URL]) -> Bool {
    let own = urls.filter { $0.scheme?.lowercased() == "pixi" }
    for url in own {
      if listening {
        channel?.invokeMethod("link", arguments: url.absoluteString)
      } else {
        waiting.append(url.absoluteString)
      }
    }
    return !own.isEmpty
  }

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    guard let options = connectionOptions else { return false }
    return take(options.urlContexts.map { $0.url })
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    return take(URLContexts.map { $0.url })
  }
}

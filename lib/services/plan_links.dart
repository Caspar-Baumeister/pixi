import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/plan_link.dart';

/// Receives the links of Pixi's own scheme (`pixi://…`, Info.plist).
///
/// They come over the channel `pixi/links` (ios/Runner/AppDelegate.swift,
/// `LinkBridge`): `take` returns the links that arrived before Dart was
/// listening (the one that started the app), `link` brings every later one.
/// Flutter's built in deep linking is not enough here: after a cold start
/// the engine waits three seconds for the first frame and drops the link
/// when the app takes longer.
///
/// This is also an observer, registered in `main()` before the app: should
/// the engine ever hand a link to the framework, it ends here and the
/// Navigator never sees it as a route to push.
///
/// A plan link waits in [pending] until the app shell or the onboarding
/// takes it; every other link is dropped.
class PlanLinks with WidgetsBindingObserver {
  PlanLinks._();
  static final PlanLinks instance = PlanLinks._();

  static const _channel = MethodChannel('pixi/links');

  /// The plan link that was opened and not yet looked at.
  final ValueNotifier<String?> pending = ValueNotifier(null);

  bool _attached = false;

  void attach() {
    if (_attached) return;
    _attached = true;
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    // An engine started with a link as its first route.
    _take(binding.platformDispatcher.defaultRouteName);
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'link' && call.arguments is String) _take(call.arguments as String);
    });
    _waiting();
  }

  /// The links that arrived before this was listening.
  Future<void> _waiting() async {
    try {
      final list = await _channel.invokeListMethod<String>('take');
      for (final link in list ?? const <String>[]) {
        _take(link);
      }
    } catch (_) {
      // no such channel: tests, Android
    }
  }

  bool _take(String location) {
    if (!isPixiLink(location)) return false;
    final uri = Uri.tryParse(location.trim());
    if (uri != null && uri.host.toLowerCase() == kPlanHost) pending.value = location.trim();
    return true;
  }

  /// Takes the waiting link, so it is handled once.
  String? take() {
    final v = pending.value;
    pending.value = null;
    return v;
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) async {
    _take(routeInformation.uri.toString());
    // Pixi has no routes that a link could open: whatever arrives ends here.
    return true;
  }
}

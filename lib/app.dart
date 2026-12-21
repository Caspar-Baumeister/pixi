import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/dev_flow.dart';
import 'core/screenshot_mode.dart';
import 'core/theme.dart';
import 'data/providers.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/plan/plan_import.dart';
import 'features/premium/paywall_screen.dart';
import 'models/habit.dart';
import 'services/notification_service.dart';
import 'services/plan_links.dart';
import 'services/premium_service.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Wrapped around the whole app in screenshot mode, so a test driver can
/// capture the screen.
final GlobalKey shotBoundaryKey = GlobalKey();

class PixiApp extends ConsumerStatefulWidget {
  const PixiApp({super.key});

  @override
  ConsumerState<PixiApp> createState() => _PixiAppState();
}

class _PixiAppState extends ConsumerState<PixiApp> {
  /// This launch began with the onboarding: Pixi Pro is offered once after it.
  late final bool _firstRun = _onboarding(ref.read(settingsProvider));
  bool _offerSeen = false;

  final _gate = Listenable.merge([DevFlow.onboardingDone, DevFlow.paywallSkipped]);

  bool _onboarding(Settings s) => !kScreenshotMode && (!s.onboardingDone || (kDevFlow && !DevFlow.onboardingDone.value));

  /// The store is the truth about Pro. Debug builds may grant it by hand
  /// (settings switch), so they never take it away.
  void _syncPremium() {
    final v = PremiumService.instance.pro.value;
    if (v == null || !PremiumService.instance.isConfigured) return;
    final cur = ref.read(settingsProvider).premium;
    if (cur != v && (v || !kDebugMode)) {
      ref.read(appProvider.notifier).updateSettings((s) => s.copyWith(premium: v));
    }
  }

  @override
  void initState() {
    super.initState();
    _firstRun; // fix the value before the onboarding changes the settings
    PremiumService.instance.pro.addListener(_syncPremium);
    if (!kScreenshotMode) PremiumService.instance.init();
    // A reminder brings the user straight to the list with the check marks.
    NotificationService.instance.onTap = _openHome;
    PlanLinks.instance.pending.addListener(_planLink);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appProvider.notifier).collectWidgetToggles();
      _planLink(); // the link that started the app
    });
  }

  /// A plan of the resolution calculator was opened (pixi://plan?d=…).
  /// During the first run the onboarding takes it and goes on with it.
  void _planLink() {
    if (!mounted || PlanLinks.instance.pending.value == null) return;
    if (_onboarding(ref.read(settingsProvider))) return;
    final sheetContext = rootNavigatorKey.currentState?.overlay?.context;
    if (sheetContext == null) return;
    final link = PlanLinks.instance.take();
    if (link != null) PlanImport.run(sheetContext, ref, link, source: 'link');
  }

  /// Switches the colour tokens when the setting or the phone changed.
  void _look(bool dark) {
    if (dark == PixiColors.dark) return;
    PixiColors.dark = dark;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) repaintAll(context);
      SystemChrome.setSystemUIOverlayStyle(pixiOverlay());
    });
  }

  void _openHome() => rootNavigatorKey.currentState?.popUntil((r) => r.isFirst);

  @override
  void dispose() {
    PremiumService.instance.pro.removeListener(_syncPremium);
    PlanLinks.instance.pending.removeListener(_planLink);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    _look(ref.watch(darkProvider));
    return MaterialApp(
      title: 'Pixi',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      // never the route a link asks for: Pixi has one home and no named routes
      initialRoute: '/',
      theme: buildPixiTheme(ref.watch(accentProvider)),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('de')],
      locale: ref.watch(localeOverrideProvider),
      builder: (context, child) => kScreenshotMode ? RepaintBoundary(key: shotBoundaryKey, child: child) : child!,
      home: ListenableBuilder(
        listenable: _gate,
        builder: (context, _) => AnimatedSwitcher(duration: const Duration(milliseconds: 450), child: _home(settings)),
      ),
    );
  }

  Widget _home(Settings settings) {
    if (_onboarding(settings)) return const OnboardingScreen(key: ValueKey('onboarding'));
    final offer = _firstRun && !_offerSeen && !DevFlow.paywallSkipped.value && !settings.premium && !kScreenshotMode;
    if (offer) {
      return PaywallScreen(key: const ValueKey('paywall'), source: 'onboarding', onClose: () => setState(() => _offerSeen = true));
    }
    return const HomeScreen(key: ValueKey('home'));
  }
}

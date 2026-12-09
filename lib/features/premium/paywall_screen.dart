import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/dev_flow.dart';
import '../../core/icons.dart';
import '../../core/links.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../services/analytics.dart';
import '../../services/premium_service.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import 'paywall_story.dart';

/// Pixi Pro. Pixi is free with four habits, so this screen can always be
/// closed. It is shown once after the onboarding ([source] 'onboarding'),
/// when someone wants a fifth habit ('habit_limit') and from the settings.
///
/// Two plans: monthly with a free trial (default) and lifetime. Prices and
/// trial length come from StoreKit, the terms stand next to the button, with
/// Restore, Terms (Apple EULA) and Privacy.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.source = 'settings', this.onClose});

  /// Where it was opened from, for analytics and the line under the title.
  final String source;

  /// Called to close the screen when it is not a pushed route. Without it
  /// the screen pops itself.
  final VoidCallback? onClose;

  /// Tests only: stands in for the store.
  @visibleForTesting
  static Future<List<Package>> Function()? loadPackages;

  /// Tests only: hide what only debug builds show, so pictures look like a
  /// release build.
  @visibleForTesting
  static bool hideDebug = false;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> with WidgetsBindingObserver {
  List<Package>? _packages;
  Package? _selected;
  bool _busy = false;

  /// 'load' or 'config', see the error box.
  String? _error;
  int _attempt = 0;
  Timer? _retry;

  bool get _debug => kDebugMode && !PaywallScreen.hideDebug;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Analytics.instance.track('paywall_viewed', {'source': widget.source, 'hard': false});
    _load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back in the app (for example after fixing the connection): try again.
    if (state == AppLifecycleState.resumed && (_packages?.isEmpty ?? false)) _load(silent: true);
  }

  String _plan(Package? p) => switch (p?.packageType) {
        PackageType.monthly => 'monthly',
        PackageType.lifetime => 'lifetime',
        _ => 'other',
      };

  /// Loads the plans. StoreKit can fail for a moment, so this retries with a
  /// growing delay and only shows the error box after the quick retries.
  /// While the screen is open it keeps trying.
  Future<void> _load({bool silent = false}) async {
    _retry?.cancel();
    if (!silent) {
      setState(() {
        _error = null;
        _packages = null;
      });
    }
    var all = const <Package>[];
    try {
      all = await (PaywallScreen.loadPackages ?? PremiumService.instance.packages)();
    } catch (e) {
      debugPrint('Loading plans failed: $e');
    }
    final pk = all.where((p) => p.packageType == PackageType.monthly || p.packageType == PackageType.lifetime).toList();
    if (!mounted) return;
    _attempt++;
    if (pk.isNotEmpty) {
      if (_attempt > 1) Analytics.instance.track('paywall_load_recovered', {'attempt': _attempt});
      _attempt = 0;
      setState(() {
        _packages = pk;
        _selected = pk.first;
        _error = null;
      });
      return;
    }
    Analytics.instance.track('paywall_load_failed', {'attempt': _attempt, 'reason': PremiumService.instance.lastError ?? 'unknown'});
    const quick = [2, 4, 8];
    final delay = _attempt <= quick.length ? quick[_attempt - 1] : 30;
    _retry = Timer(Duration(seconds: delay), () {
      if (mounted) _load(silent: true);
    });
    if (_attempt <= quick.length && _packages == null) return;
    setState(() {
      _packages = const [];
      _selected = null;
      _error = PremiumService.instance.isConfigured ? 'load' : 'config';
    });
  }

  void _leave() {
    final close = widget.onClose;
    if (close != null) {
      close();
    } else if (mounted) {
      Navigator.of(context).maybePop();
    }
  }

  void _close() {
    Analytics.instance.track('paywall_closed', {'source': widget.source});
    _leave();
  }

  void _granted() {
    ref.read(appProvider.notifier).updateSettings((s) => s.copyWith(premium: true));
    if (!mounted) return;
    showPixiSnack(context, S.of(context).t('pw_active'));
    _leave();
  }

  Future<void> _buy() async {
    final p = _selected;
    if (p == null || _busy) return;
    setState(() => _busy = true);
    Analytics.instance.track('purchase_started', {'plan': _plan(p)});
    final ok = await PremiumService.instance.purchase(p);
    Analytics.instance.track(ok ? 'purchase_completed' : 'purchase_not_completed', {'plan': _plan(p)});
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) _granted();
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await PremiumService.instance.restore();
    Analytics.instance.track('restore_tapped', {'restored': ok});
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _granted();
    } else {
      showPixiSnack(context, S.of(context).t('pw_no_purchase'));
    }
  }

  void _select(Package p) {
    HapticFeedback.selectionClick();
    Analytics.instance.track('paywall_plan_selected', {'plan': _plan(p)});
    setState(() => _selected = p);
  }

  Package? _find(PackageType t) => _packages?.where((p) => p.packageType == t).firstOrNull;

  /// Length of the free trial in days, as StoreKit reports it.
  static int? _trialDays(Package? p) {
    final intro = PremiumService.freeTrial(p);
    if (intro == null) return null;
    final per = switch (intro.periodUnit) { PeriodUnit.week => 7, PeriodUnit.month => 30, PeriodUnit.year => 365, _ => 1 };
    return intro.periodNumberOfUnits * per * (intro.cycles < 1 ? 1 : intro.cycles);
  }

  int? get _selectedTrial => _selected?.packageType == PackageType.monthly ? _trialDays(_selected) : null;

  String _cta(S s) {
    final p = _selected, trial = _selectedTrial;
    if (p == null) return s.t('pw_cta_continue');
    if (trial != null) return s.t('pw_cta_trial', {'n': '$trial'});
    if (p.packageType == PackageType.lifetime) return s.t('pw_cta_lifetime');
    return s.t('pw_cta_subscribe');
  }

  String _legal(S s) {
    final p = _selected, trial = _selectedTrial;
    if (p == null) return '';
    final price = p.storeProduct.priceString;
    if (trial != null) return s.t('pw_legal_trial', {'n': '$trial', 'price': price});
    return s.t(p.packageType == PackageType.lifetime ? 'pw_legal_lifetime' : 'pw_legal_monthly', {'price': price});
  }

  String _tagline(S s, int habits) {
    if (widget.source == 'reminder_limit') return s.t('pw_tag_reminders');
    if (widget.source.contains('limit')) return s.t('pw_tag_limit');
    if (widget.source == 'onboarding' && habits > 0 && habits <= kFreeHabitLimit) return s.n('pw_tag_yours', habits);
    return s.t('pw_tag_default');
  }

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Opening $url failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), accent = ref.watch(accentProvider), today = ref.watch(todayProvider);
    final habits = ref.watch(habitsProvider).length;
    final pad = MediaQuery.of(context).padding;
    final monthly = _find(PackageType.monthly), lifetime = _find(PackageType.lifetime);
    final monthlyTrial = _trialDays(monthly);
    final demo = StoryDemo(today, de: s.isDe);

    return Scaffold(
      backgroundColor: PixiColors.paper,
      body: Column(children: [
        Expanded(
          child: Stack(children: [
            ListView(
              padding: EdgeInsets.fromLTRB(20, pad.top + 20, 20, 18),
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onLongPress: kDebugMode
                      ? () {
                          PremiumService.instance.debugGrant();
                          _granted();
                        }
                      : null,
                  child: _Hero(demo: demo, accent: accent),
                ),
                const SizedBox(height: 10),
                Text(s.t('pw_title'), textAlign: TextAlign.center, style: PixiText.heavy(28)),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(_tagline(s, habits), textAlign: TextAlign.center, style: PixiText.w(15, 500, color: PixiColors.inkSoft, height: 1.36)),
                ),
                const SizedBox(height: 14),
                _Benefit(icon: 'ring', color: PixiColors.habit[2], title: s.t('pw_b_habits_t'), body: s.t('pw_b_habits_b')),
                _Benefit(icon: 'palette', color: PixiColors.habit[3], title: s.t('pw_b_themes_t'), body: s.t('pw_b_themes_b')),
                _Benefit(icon: 'coin', color: PixiColors.habit[4], title: s.t('pw_b_once_t'), body: s.t('pw_b_once_b')),
                _Benefit(icon: 'heart', color: PixiColors.habit[1], title: s.t('pw_b_indie_t'), body: s.t('pw_b_indie_b')),
                const SizedBox(height: 4),
                if (_packages == null && _error == null)
                  SizedBox(height: 150, child: Center(child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(color: accent, strokeWidth: 2.6))))
                else if (_error != null)
                  _ErrorBox(message: s.t(_error == 'config' ? 'pw_error_config' : 'pw_error_load'), retry: s.t('pw_try_again'), onRetry: _load)
                else ...[
                  if (monthly != null)
                    _PlanCard(
                      title: s.t('pw_plan_monthly'),
                      badge: monthlyTrial != null ? s.t('pw_badge_trial', {'n': '$monthlyTrial'}) : null,
                      badgeStrong: true,
                      price: monthly.storeProduct.priceString,
                      unit: s.t('pw_unit_month'),
                      sub: s.t('pw_sub_monthly'),
                      selected: _selected == monthly,
                      accent: accent,
                      onTap: () => _select(monthly),
                    ),
                  if (lifetime != null) ...[
                    const SizedBox(height: 8),
                    _PlanCard(
                      title: s.t('pw_plan_lifetime'),
                      badge: s.t('pw_badge_once'),
                      price: lifetime.storeProduct.priceString,
                      unit: s.t('pw_unit_once'),
                      sub: s.t('pw_sub_lifetime'),
                      selected: _selected == lifetime,
                      accent: accent,
                      onTap: () => _select(lifetime),
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                _FreeNote(title: s.t('pw_free_title'), body: s.t('pw_free_body')),
                const SizedBox(height: 12),
                const SocialProof(),
                const SizedBox(height: 34),
                ...paywallStory(context, demo: demo),
              ],
            ),
            Positioned(
              top: pad.top + 6,
              right: 16,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (_debug) ...[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      DevFlow.paywallSkipped.value = true;
                      _leave();
                    },
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: PixiColors.dim, borderRadius: BorderRadius.circular(16)),
                      alignment: Alignment.center,
                      child: Text('Skip (debug)', style: PixiText.w(12.5, 700, color: PixiColors.inkSoft)),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                RoundBtn('x', onTap: _close),
              ]),
            ),
          ]),
        ),
        // Sticky footer: one button and the terms that belong to it.
        Container(
          padding: EdgeInsets.fromLTRB(20, 12, 20, pad.bottom + 6),
          decoration: const BoxDecoration(color: PixiColors.paper, border: Border(top: BorderSide(color: PixiColors.line))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(alignment: Alignment.center, children: [
              PrimaryBtn(label: _busy ? '' : _cta(s), color: PixiColors.ink, onTap: _selected == null ? null : (_busy ? () {} : _buy)),
              if (_busy) const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.6)),
            ]),
            if (_selected != null) ...[
              const SizedBox(height: 8),
              Text(_legal(s), textAlign: TextAlign.center, style: PixiText.w(11, 500, color: PixiColors.muted, height: 1.3)),
            ],
            const SizedBox(height: 2),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Link(label: s.t('pw_restore'), onTap: _restore),
              Text('·', style: PixiText.label()),
              _Link(label: s.t('pw_terms'), onTap: () => _open(Links.terms)),
              Text('·', style: PixiText.label()),
              _Link(label: s.t('pw_privacy'), onTap: () => _open(Links.privacy)),
            ]),
            if (_debug)
              ValueListenableBuilder<String>(
                valueListenable: Analytics.debugStatus,
                builder: (context, v, _) => Text('analytics: $v', style: const TextStyle(fontSize: 10, color: PixiColors.danger)),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// Five year circles side by side, wider than the screen: there is room for
/// more than fits.
class _Hero extends StatelessWidget {
  const _Hero({required this.demo, required this.accent});
  final StoryDemo demo;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    // demo habit, colour, size, ticked today
    final items = [
      (3, PixiColors.habit[3], 58.0, false),
      (1, PixiColors.habit[0], 74.0, true),
      (0, accent, 100.0, true),
      (4, PixiColors.habit[4], 74.0, true),
      (2, PixiColors.habit[6], 58.0, false),
    ];
    return SizedBox(
      height: 116,
      child: OverflowBox(
        maxWidth: double.infinity,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final (i, color, size, done) in items)
            Container(
              width: size + 16,
              height: size + 16,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: const BoxDecoration(color: PixiColors.card, shape: BoxShape.circle, boxShadow: kCardShadow),
              alignment: Alignment.center,
              child: YearMosaic(
                year: demo.year,
                states: demo.states(i),
                color: color,
                size: size,
                r0: 44,
                center: Tick(done: done, color: color, size: size * .29, border: size > 90 ? 2.5 : 2),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.color, required this.title, required this.body});
  final String icon, title, body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 9),
      child: Row(children: [
        IconTile(icon, color: color, ground: color.tint(.15), size: 38, radius: 12, iconSize: 19),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: PixiText.title(size: 15.5)),
            const SizedBox(height: 1),
            Text(body, style: PixiText.label(size: 13)),
          ]),
        ),
      ]),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.unit,
    required this.sub,
    required this.selected,
    required this.accent,
    required this.onTap,
    this.badge,
    this.badgeStrong = false,
  });

  final String title, price, unit, sub;
  final String? badge;
  final bool badgeStrong, selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        decoration: BoxDecoration(
          color: selected ? accent.tint(.06) : PixiColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? accent : Colors.transparent, width: 2),
          boxShadow: selected ? null : kCardShadow,
        ),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? accent : Colors.transparent,
              border: Border.all(color: selected ? accent : PixiColors.faint, width: 1.8),
            ),
            alignment: Alignment.center,
            child: selected ? const PixiIcon('check', size: 13, stroke: 3, color: Colors.white) : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title(size: 16.5))),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: badgeStrong ? accent : PixiColors.soft, borderRadius: BorderRadius.circular(9)),
                    child: Text(badge!, style: PixiText.w(11.5, 700, color: badgeStrong ? Colors.white : PixiColors.inkSoft)),
                  ),
                ],
              ]),
              const SizedBox(height: 3),
              Text(sub, maxLines: 2, style: PixiText.label(size: 12.5)),
            ]),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(price, style: PixiText.w(17, 800, spacing: -.3)),
            const SizedBox(height: 2),
            Text(unit, style: PixiText.label(size: 12.5)),
          ]),
        ]),
      ),
    );
  }
}

/// What nobody has to pay for.
class _FreeNote extends StatelessWidget {
  const _FreeNote({required this.title, required this.body});
  final String title, body;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
        decoration: BoxDecoration(color: PixiColors.soft, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title.toUpperCase(), style: PixiText.caps()),
          const SizedBox(height: 5),
          Text(body, style: PixiText.w(14, 600, color: PixiColors.inkSoft, height: 1.36)),
        ]),
      );
}

/// Social proof, version 1 (no reviews yet): two researched numbers and one
/// fact about the app. Version 2 replaces it with real App Store reviews
/// once there are some.
class SocialProof extends StatelessWidget {
  const SocialProof({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget tile(int i, Color color) => Expanded(
          child: PCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(10, 13, 10, 13),
            child: Column(children: [
              Text(s.t('pw_proof_${i}_n'), style: PixiText.heavy(26, color: color.mix(PixiColors.ink, .18))),
              const SizedBox(height: 4),
              Text(s.t('pw_proof_${i}_t'), textAlign: TextAlign.center, style: PixiText.label(size: 12, color: PixiColors.inkSoft)),
            ]),
          ),
        );
    return Column(children: [
      IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          tile(1, PixiColors.habit[4]),
          const SizedBox(width: 8),
          tile(2, PixiColors.habit[0]),
          const SizedBox(width: 8),
          tile(3, PixiColors.habit[2]),
        ]),
      ),
      const SizedBox(height: 8),
      Text(s.t('pw_proof_src'), textAlign: TextAlign.center, style: PixiText.label(size: 11.5)),
    ]);
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.retry, required this.onRetry});
  final String message, retry;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final reason = PremiumService.instance.lastError;
    return PCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(children: [
        Text(message, textAlign: TextAlign.center, style: PixiText.w(14.5, 600, height: 1.36)),
        // Tiny technical reason: lets a user's screenshot tell what the store said.
        if (reason != null) ...[
          const SizedBox(height: 6),
          Text(reason.split(':').first, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 11)),
        ],
        const SizedBox(height: 12),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onRetry,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(color: PixiColors.soft, borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const PixiIcon('repeat', size: 16, stroke: 2, color: PixiColors.ink),
              const SizedBox(width: 7),
              Text(retry, style: PixiText.w(14, 700)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Text(label, style: PixiText.w(12.5, 600, color: PixiColors.inkSoft)),
        ),
      );
}

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/icons.dart';
import '../../core/stats_more.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../services/share_service.dart';
import '../../widgets/ui.dart';
import 'review_cards.dart';

/// Hands finished pictures on: to the share sheet, or ([save]) to Photos.
/// [origin] is the tapped button (the share sheet needs its place on screen).
typedef ReviewDeliver = Future<bool> Function(List<Uint8List> pngs, {required bool save, required int year, BuildContext? origin});

/// The year in review as a story: full screen cards, progress segments on
/// top, tap right or left to move, hold to pause, a share button on every
/// card and "Share all" / "Save all" on the last one.
class ReviewStory extends ConsumerStatefulWidget {
  const ReviewStory({super.key, required this.year, this.startAt = 0, this.autoPlay = true, this.deliver});

  final int year;

  /// Card to open on, and whether the cards play by themselves. Pictures in
  /// tests open a finished card that stands still.
  final int startAt;
  final bool autoPlay;

  /// Replaces the share sheet and the photo library (tests).
  final ReviewDeliver? deliver;

  static Route<void> route(int year) => PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => ReviewStory(year: year),
        transitionsBuilder: (_, a, __, child) {
          final v = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(opacity: v, child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(v), child: child));
        },
      );

  static Future<void> open(BuildContext context, int year) => Navigator.of(context).push(route(year));

  @override
  ConsumerState<ReviewStory> createState() => _ReviewStoryState();
}

class _ReviewStoryState extends ConsumerState<ReviewStory> with SingleTickerProviderStateMixin {
  /// How long a card stays, and how much of that its own animation takes.
  static const _stay = Duration(milliseconds: 7000);
  static const _play = .4;

  late final AnimationController _c = AnimationController(vsync: this, duration: _stay);
  final _shareKey = GlobalKey(), _allKey = GlobalKey(), _saveKey = GlobalKey();

  int _i = 0;
  bool _busy = false;

  AppData? _data;
  DateTime? _today;
  late YearReview _review;
  late List<ReviewKind> _kinds;

  /// Cards being rendered for an export, each behind its own boundary.
  List<ReviewKind> _export = const [];
  List<GlobalKey> _exportKeys = const [];

  @override
  void initState() {
    super.initState();
    Analytics.instance.screen('review');
    _i = widget.startAt;
    _c.addStatusListener((st) {
      if (st == AnimationStatus.completed && widget.autoPlay && _i < _kinds.length - 1) _go(_i + 1, haptic: false);
    });
    if (widget.autoPlay) {
      _c.forward();
    } else {
      _c.value = .62;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    // A dark card switches the status bar to light text. The rest of the app
    // is light, so hand the dark text back on the way out.
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
    super.dispose();
  }

  void _go(int i, {bool haptic = true}) {
    if (i < 0) i = 0;
    if (i >= _kinds.length) {
      // a tap past the last card: stay, the buttons are the way on
      return;
    }
    if (haptic) HapticFeedback.selectionClick();
    setState(() => _i = i);
    if (widget.autoPlay) {
      _c.forward(from: 0);
    }
  }

  void _pause() => _c.stop();

  void _resume() {
    if (widget.autoPlay && !_busy && mounted && _c.value < 1) _c.forward();
  }

  /// The finished pictures of [kinds], 1080 x 1920 each. The cards are laid
  /// out once more underneath the page, where nobody sees them, and read
  /// from there.
  Future<List<Uint8List>> _render(List<ReviewKind> kinds) async {
    setState(() {
      _export = kinds;
      _exportKeys = [for (final _ in kinds) GlobalKey()];
    });
    await WidgetsBinding.instance.endOfFrame;
    // vector icons are decoded off the frame
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (!mounted) return const [];
    setState(() {});
    await WidgetsBinding.instance.endOfFrame;
    final out = <Uint8List>[];
    for (final k in _exportKeys) {
      final png = await ShareService.capture(k, pixelRatio: 1080 / kReviewSize.width);
      if (png != null) out.add(png);
    }
    if (mounted) {
      setState(() {
        _export = const [];
        _exportKeys = const [];
      });
    }
    return out;
  }

  Future<void> _send({required bool all, required bool save, required GlobalKey origin}) async {
    if (_busy) return;
    HapticFeedback.lightImpact();
    _pause();
    setState(() => _busy = true);
    final s = S.of(context), kinds = all ? _kinds : [_kinds[_i]];
    Analytics.instance.track('review_shared', {'how': save ? 'save' : 'share', 'scope': all ? 'all' : _kinds[_i].name});
    final pngs = await _render(kinds);
    var ok = pngs.length == kinds.length;
    if (ok) ok = await (widget.deliver ?? deliverReview)(pngs, save: save, year: widget.year, origin: origin.currentContext);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      showPixiSnack(context, s.t(save ? 'save_failed' : 'share_failed'));
    } else if (save) {
      showPixiSnack(context, s.n('rv_saved', pngs.length));
    }
    _resume();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appProvider), today = ref.watch(todayProvider), accent = ref.watch(accentProvider);
    if (!identical(data, _data) || today != _today) {
      _data = data;
      _today = today;
      _review = yearReview(data, widget.year, today: today);
      _kinds = reviewKinds(_review);
      if (_i >= _kinds.length) _i = _kinds.length - 1;
    }
    final s = S.of(context), kind = _kinds[_i], last = _i == _kinds.length - 1;
    final ground = reviewGround(kind, _review, accent), fg = reviewInk(ground), pad = MediaQuery.of(context).padding;
    final dark = fg != PixiColors.ink;
    // The buttons at the bottom may lie over the empty foot of a card, never
    // over its mark: on a screen that is itself 9:16 the card gives way a little.
    final zone = (pad.bottom > 0 ? pad.bottom : 12.0) + 4 + 46 + 8, reserve = zone > 52 ? zone - 52.0 : 0.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ground,
        body: Stack(children: [
          // the export, underneath everything
          for (var k = 0; k < _export.length; k++)
            Positioned(
              left: 0,
              top: 0,
              width: kReviewSize.width,
              height: kReviewSize.height,
              child: RepaintBoundary(key: _exportKeys[k], child: ReviewCard(kind: _export[k], review: _review, data: data, accent: accent)),
            ),
          Positioned.fill(child: AnimatedContainer(duration: const Duration(milliseconds: 220), color: ground)),
          // the card: tap the right side to go on, the left to go back, hold to pause
          Positioned.fill(
            child: Listener(
              onPointerDown: (_) => _pause(),
              onPointerUp: (_) => _resume(),
              onPointerCancel: (_) => _resume(),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _go(d.localPosition.dx < MediaQuery.of(context).size.width * .3 ? _i - 1 : _i + 1),
                onLongPress: () {},
                onVerticalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) > 280) Navigator.of(context).maybePop();
                },
                child: Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.only(bottom: reserve),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: AnimatedBuilder(
                        key: ValueKey(_i),
                        animation: _c,
                        builder: (context, _) => ReviewCard(kind: kind, review: _review, data: data, accent: accent, t: (_c.value / _play).clamp(0.0, 1.0)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // progress
          Positioned(
            top: pad.top + 10,
            left: 14,
            right: 14,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Row(children: [
                  for (var k = 0; k < _kinds.length; k++) ...[
                    if (k > 0) const SizedBox(width: 4),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: Container(
                          height: 3,
                          color: fg.withValues(alpha: .22),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(widthFactor: k < _i ? 1 : (k == _i ? _c.value : 0), child: Container(color: fg)),
                        ),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ),
          Positioned(top: pad.top + 24, right: 12, child: _ChromeBtn(icon: 'x', fg: fg, onTap: () => Navigator.of(context).maybePop())),
          // share
          Positioned(
            left: 18,
            right: 18,
            bottom: (pad.bottom > 0 ? pad.bottom : 12) + 4,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: _busy ? .5 : 1,
              child: last
                  ? Row(children: [
                      _ChromeBtn(key: _shareKey, icon: 'share', fg: fg, size: 46, onTap: () => _send(all: false, save: false, origin: _shareKey)),
                      const SizedBox(width: 8),
                      Expanded(child: _Pill(key: _saveKey, label: s.t('rv_save_all'), icon: 'image', fg: fg, ground: ground, solid: false, onTap: () => _send(all: true, save: true, origin: _saveKey))),
                      const SizedBox(width: 8),
                      Expanded(child: _Pill(key: _allKey, label: s.t('rv_share_all'), icon: 'share', fg: fg, ground: ground, onTap: () => _send(all: true, save: false, origin: _allKey))),
                    ])
                  : Center(child: _Pill(key: _shareKey, label: s.t('share'), icon: 'share', fg: fg, ground: ground, wide: true, onTap: () => _send(all: false, save: false, origin: _shareKey))),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Round button of the viewer, see-through on the card's colour.
class _ChromeBtn extends StatelessWidget {
  const _ChromeBtn({super.key, required this.icon, required this.fg, required this.onTap, this.size = 38});
  final String icon;
  final Color fg;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: fg.withValues(alpha: .12)),
          alignment: Alignment.center,
          child: PixiIcon(icon, size: size * .47, stroke: 2.1, color: fg),
        ),
      );
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.label, required this.icon, required this.fg, required this.ground, required this.onTap, this.solid = true, this.wide = false});
  final String label, icon;
  final Color fg, ground;
  final VoidCallback onTap;
  final bool solid, wide;

  @override
  Widget build(BuildContext context) {
    final on = solid ? ground : fg;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 46,
        padding: EdgeInsets.symmetric(horizontal: wide ? 26 : 10),
        decoration: BoxDecoration(color: solid ? fg : fg.withValues(alpha: .12), borderRadius: BorderRadius.circular(23)),
        child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          PixiIcon(icon, size: 18, stroke: 2.1, color: on),
          const SizedBox(width: 7),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15.5, 700, color: on))),
        ]),
      ),
    );
  }
}

/// Share sheet with every picture, or all of them into Photos.
Future<bool> deliverReview(List<Uint8List> pngs, {required bool save, required int year, BuildContext? origin}) async {
  if (pngs.isEmpty) return false;
  if (save) {
    for (final png in pngs) {
      if (!await ShareService.saveToPhotos(png)) return false;
    }
    return true;
  }
  if (pngs.length == 1) return ShareService.sharePng(pngs.first, fileName: 'pixi_$year.png', origin: origin);
  final rect = ShareService.originOf(origin);
  try {
    final dir = await getTemporaryDirectory(), files = <XFile>[];
    for (var i = 0; i < pngs.length; i++) {
      final file = File('${dir.path}/pixi_${year}_${i + 1}.png');
      await file.writeAsBytes(pngs[i], flush: true);
      files.add(XFile(file.path, mimeType: 'image/png'));
    }
    await Share.shareXFiles(files, sharePositionOrigin: rect);
    return true;
  } catch (e) {
    debugPrint('Share failed: $e');
    return false;
  }
}

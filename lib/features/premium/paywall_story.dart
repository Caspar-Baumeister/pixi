import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/demo_data.dart';
import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../services/support_service.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import '../home/home_screen.dart' show HabitCard;

/// A complete demo year for the pictures of the paywall: the year before
/// [today]'s, so it looks the same in January as in December.
class StoryDemo {
  StoryDemo(DateTime today, {bool de = false})
      : year = today.year - 1,
        end = DateTime(today.year - 1, 12, 31),
        data = Demo.data(today: DateTime(today.year - 1, 12, 31), de: de);

  final int year;
  final DateTime end;
  final AppData data;

  List<int> states(int i) => yearStates(data.habits[i], data.doneOf(data.habits[i].id), year, today: end);
}

/// The scrollable part under the plan cards: three findings about habits,
/// each with its own small animation, what Pixi is like after this screen,
/// and who makes it.
///
/// Returned as a list and spread into the paywall's ListView. Every card
/// plays (and counts as seen for `paywall_section_viewed`) once it is really
/// on screen.
///
/// Sources (checked; keep the claims at this level of certainty):
///  * Harkin et al. 2016, Psychological Bulletin 142(2), "Does monitoring
///    goal progress promote goal attainment?": meta-analysis of 138 studies
///    (N = 19,951); monitoring progress promotes goal attainment, more so
///    when the progress is physically recorded.
///  * Lally et al. 2010, European Journal of Social Psychology 40(6), "How
///    are habits formed": 96 volunteers at University College London; median
///    66 days until a new behaviour was automatic, range 18 to 254; missing
///    one opportunity did not materially affect the process.
List<Widget> paywallStory(BuildContext context, {required StoryDemo demo}) {
  final s = S.of(context);
  return [
    const _StoryHeader(),
    _Reveal(
      section: 'tracking',
      builder: (t) => _StoryCard(
        color: PixiColors.habit[4],
        eyebrow: s.t('pw_track_eyebrow'),
        headline: s.t('pw_track_title'),
        art: _FillArt(t: t, demo: demo),
        body: s.t('pw_track_body'),
        source: s.t('pw_track_src'),
      ),
    ),
    _Reveal(
      section: 'time',
      builder: (t) => _StoryCard(
        color: PixiColors.habit[0],
        eyebrow: s.t('pw_time_eyebrow'),
        headline: s.t('pw_time_title'),
        art: _TimeArt(t: t),
        body: s.t('pw_time_body'),
        source: s.t('pw_time_src'),
      ),
    ),
    _Reveal(
      section: 'gaps',
      builder: (t) => _StoryCard(
        color: PixiColors.habit[6],
        eyebrow: s.t('pw_gap_eyebrow'),
        headline: s.t('pw_gap_title'),
        art: _GapArt(t: t),
        body: s.t('pw_gap_body'),
        source: s.t('pw_gap_src'),
      ),
    ),
    const SizedBox(height: 14),
    _Reveal(section: 'calm', ms: 900, builder: (t) => _CalmCard(demo: demo)),
    const SizedBox(height: 26),
    _Reveal(section: 'footer', ms: 900, builder: (t) => _Footer(demo: demo)),
  ];
}

// -----------------------------------------------------------------------------
// Scaffolding

class _StoryHeader extends StatelessWidget {
  const _StoryHeader();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 18),
      child: Column(children: [
        PixiIcon('down', size: 24, color: PixiColors.faint, stroke: 2),
        const SizedBox(height: 10),
        Text(s.t('pw_story_eyebrow').toUpperCase(), style: PixiText.caps()),
        const SizedBox(height: 8),
        Text(s.t('pw_story_title'), textAlign: TextAlign.center, style: PixiText.serif(27)),
        const SizedBox(height: 8),
        Text(s.t('pw_story_sub'), textAlign: TextAlign.center, style: PixiText.w(14.5, 500, color: PixiColors.inkSoft, height: 1.35)),
      ]),
    );
  }
}

/// Fades and lifts its child in once it is really on screen, and hands the
/// child a value that runs from 0 to 1 from that moment (for its picture).
class _Reveal extends StatefulWidget {
  const _Reveal({required this.section, required this.builder, this.ms = 2600});
  final String section;
  final int ms;
  final Widget Function(double t) builder;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms));
  ScrollPosition? _position;
  bool _seen = false, _queued = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _position) {
      _position?.removeListener(_check);
      _position = p?..addListener(_check);
    }
    _check();
  }

  /// The scroll position tells before the list is laid out again, so the
  /// look at where the card is waits for the end of the frame.
  void _check() {
    if (_seen || _queued || !mounted) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      _measure();
    });
  }

  void _measure() {
    if (_seen || !mounted) return;
    final box = context.findRenderObject(), view = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = view is RenderBox && view.hasSize ? view.localToGlobal(Offset(0, view.size.height)).dy : MediaQuery.sizeOf(context).height;
    // a piece of the card has to be on screen, above the sticky footer
    if (top > bottom - 96) return;
    _seen = true;
    _position?.removeListener(_check);
    Analytics.instance.trackOnce('pw_${widget.section}', 'paywall_section_viewed', {'section': widget.section});
    _c.forward();
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final v = Curves.easeOutCubic.transform((_c.value * widget.ms / 600).clamp(0.0, 1.0));
          return Opacity(
            opacity: v,
            child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: widget.builder(_c.value)),
          );
        },
      );
}

/// Progress of one part inside a longer animation, 0..1.
double _seg(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);

/// One finding: label, claim, picture, what Pixi does with it, source.
class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.color, required this.eyebrow, required this.headline, required this.art, required this.body, required this.source});
  final Color color;
  final String eyebrow, headline, body, source;
  final Widget art;

  @override
  Widget build(BuildContext context) {
    return PCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(eyebrow.toUpperCase(), style: PixiText.caps(color: color.mix(PixiColors.ink, .12))),
        const SizedBox(height: 8),
        Text(headline, style: PixiText.serif(23)),
        const SizedBox(height: 16),
        Container(
          height: 168,
          width: double.infinity,
          decoration: BoxDecoration(color: color.tint(.09), borderRadius: BorderRadius.circular(18)),
          clipBehavior: Clip.antiAlias,
          child: art,
        ),
        const SizedBox(height: 14),
        Text(body, style: PixiText.w(14.5, 500, color: PixiColors.inkSoft, height: 1.42)),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: PixiIcon('book', size: 14, color: PixiColors.muted, stroke: 1.8)),
          const SizedBox(width: 6),
          Expanded(child: Text(source, style: PixiText.label(size: 11.5))),
        ]),
      ]),
    );
  }
}

// -----------------------------------------------------------------------------
// 1. Keeping track: a year fills in, the days count up

class _FillArt extends StatelessWidget {
  const _FillArt({required this.t, required this.demo});
  final double t;
  final StoryDemo demo;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), full = demo.states(1), color = PixiColors.habit[4];
    final front = (Curves.easeInOut.transform(_seg(t, .12, .92)) * full.length).round();
    final states = [for (var i = 0; i < full.length; i++) i < front ? full[i] : -1];
    return Center(
      child: YearMosaic(
        year: demo.year,
        states: states,
        color: color,
        size: 146,
        r0: 50,
        ground: color.tint(.09),
        center: Text(s.t('pw_track_day', {'n': '${max(1, front)}'}), style: PixiText.w(13, 800, color: color.mix(PixiColors.ink, .25))),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 2. Patience: 18 to 254 days, 66 in the middle of the field

class _TimeArt extends StatelessWidget {
  const _TimeArt({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), color = PixiColors.habit[0];
    return LayoutBuilder(builder: (context, c) {
      const pad = 22.0, y = 104.0;
      final w = c.maxWidth - pad * 2;
      double x(int day) => pad + w * day / 270;
      final grow = Curves.easeOutCubic.transform(_seg(t, .1, .55));
      final drop = Curves.elasticOut.transform(_seg(t, .45, .95));
      final show = _seg(t, .45, .6);
      Widget label(String text, double at, double top, {bool strong = false}) => Positioned(
            left: at - 50,
            width: 100,
            top: top,
            child: Text(text, textAlign: TextAlign.center, style: strong ? PixiText.w(19, 800, spacing: -.3) : PixiText.label(size: 12)),
          );
      return Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _TimePainter(x0: x(0), x18: x(18), x66: x(66), x254: x(254), x1: x(270), y: y, grow: grow, drop: drop, color: color))),
        Opacity(opacity: _seg(t, .15, .3), child: Stack(children: [label('18', x(18), y + 16)])),
        Opacity(opacity: _seg(t, .5, .65), child: Stack(children: [label('254', x(254), y + 16)])),
        Opacity(
          opacity: show,
          child: Stack(children: [
            label(s.t('pw_time_days', {'n': '66'}), x(66) + 8, y - 70, strong: true),
            label(s.t('pw_time_median'), x(66) + 8, y - 46),
          ]),
        ),
      ]);
    });
  }
}

class _TimePainter extends CustomPainter {
  _TimePainter({required this.x0, required this.x18, required this.x66, required this.x254, required this.x1, required this.y, required this.grow, required this.drop, required this.color});
  final double x0, x18, x66, x254, x1, y, grow, drop;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // the year as a faint line of days
    final dot = Paint()..color = color.tint(.42);
    for (var x = x0; x <= x1; x += 6) {
      canvas.drawCircle(Offset(x, y), 1.1, dot);
    }
    // the range people needed
    if (grow > 0) {
      final right = x18 + (x254 - x18) * grow;
      canvas.drawRRect(RRect.fromLTRBR(x18 - 6, y - 6, right + 6, y + 6, const Radius.circular(6)), Paint()..color = color.tint(.5));
    }
    // the median lands on it
    if (drop > 0) {
      final cy = y - 22 * (1 - drop);
      canvas.drawCircle(Offset(x66, cy), 10.5, Paint()..color = PixiColors.card);
      canvas.drawCircle(Offset(x66, cy), 7.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _TimePainter old) => old.grow != grow || old.drop != drop || old.x1 != x1;
}

// -----------------------------------------------------------------------------
// 3. No pressure: two weeks of cells, one stays open, the rest go on

class _GapArt extends StatelessWidget {
  const _GapArt({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), color = PixiColors.habit[6];
    return LayoutBuilder(builder: (context, c) {
      const cols = 7, rows = 2, open = 9;
      final cell = min(34.0, (c.maxWidth - 44) / cols), w = cell * cols, left = (c.maxWidth - w) / 2;
      const top = 34.0;
      final filled = (_seg(t, .1, .85) * (cols * rows)).floor();
      final ox = left + (open % cols + .5) * cell, oy = top + (open ~/ cols + 1) * cell;
      return Stack(children: [
        Positioned.fill(
          child: CustomPaint(painter: _GapPainter(left: left, top: top, cell: cell, cols: cols, rows: rows, open: open, filled: filled, color: color, ground: color.tint(.09))),
        ),
        Positioned(
          left: ox - 40,
          width: 80,
          top: oy + 8,
          child: Opacity(
            opacity: _seg(t, .55, .7),
            child: Text(s.t('pw_gap_open'), textAlign: TextAlign.center, style: PixiText.w(12.5, 700, color: color.mix(PixiColors.ink, .3))),
          ),
        ),
      ]);
    });
  }
}

class _GapPainter extends CustomPainter {
  _GapPainter({required this.left, required this.top, required this.cell, required this.cols, required this.rows, required this.open, required this.filled, required this.color, required this.ground});
  final double left, top, cell;
  final int cols, rows, open, filled;
  final Color color, ground;

  @override
  void paint(Canvas canvas, Size size) {
    // uneven corners, shared between neighbours, like the cells of the circle
    final rnd = Random(5);
    final pts = [
      for (var r = 0; r <= rows; r++)
        [
          for (var c = 0; c <= cols; c++)
            Offset(left + c * cell + (rnd.nextDouble() - .5) * cell * .26, top + r * cell + (rnd.nextDouble() - .5) * cell * .26),
        ],
    ];
    for (var i = 0; i < cols * rows; i++) {
      final r = i ~/ cols, c = i % cols;
      final quad = [pts[r][c], pts[r][c + 1], pts[r + 1][c + 1], pts[r + 1][c]];
      final mid = quad.reduce((a, b) => a + b) / 4;
      final path = Path()..addPolygon([for (final p in quad) mid + (p - mid) * .86], true);
      final on = i < filled && i != open;
      canvas.drawPath(path, Paint()..color = on ? color : (i == open && i < filled ? color.tint(.3) : PixiColors.card));
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 1.6
            ..color = on ? color : (i == open && i < filled ? color.tint(.3) : PixiColors.card));
    }
  }

  @override
  bool shouldRepaint(covariant _GapPainter old) => old.filled != filled || old.cell != cell || old.left != left;
}

// -----------------------------------------------------------------------------
// After this screen

class _CalmCard extends StatelessWidget {
  const _CalmCard({required this.demo});
  final StoryDemo demo;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final gone = [for (final k in const ['ads', 'account', 'feeds', 'points', 'guilt']) s.t('pw_gone_$k')];
    return Column(children: [
      Text(s.t('pw_calm_eyebrow').toUpperCase(), style: PixiText.caps()),
      const SizedBox(height: 8),
      Text(s.t('pw_calm_title'), textAlign: TextAlign.center, style: PixiText.serif(27)),
      const SizedBox(height: 18),
      Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
        for (final g in gone)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(color: PixiColors.soft, borderRadius: BorderRadius.circular(14)),
            child: Text(
              g,
              style: PixiText.w(13.5, 600, color: PixiColors.muted).copyWith(decoration: TextDecoration.lineThrough, decorationColor: PixiColors.muted, decorationThickness: 1.6),
            ),
          ),
      ]),
      const SizedBox(height: 20),
      _MiniPhone(demo: demo),
      const SizedBox(height: 20),
      for (final k in const ['ads', 'data', 'free'])
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(color: PixiColors.habit[6], shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const PixiIcon('check', size: 12, stroke: 3, color: Colors.white),
            ),
            const SizedBox(width: 9),
            Flexible(child: Text(s.t('pw_promise_$k'), style: PixiText.w(14.5, 600))),
          ]),
        ),
    ]);
  }
}

/// The home screen with demo habits, small, in a phone outline.
class _MiniPhone extends StatelessWidget {
  const _MiniPhone({required this.demo});
  final StoryDemo demo;

  @override
  Widget build(BuildContext context) {
    final d = demo.data;
    return Container(
      width: 196,
      height: 232,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      decoration: BoxDecoration(
        color: PixiColors.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(color: PixiColors.ink, width: 2.4),
          left: BorderSide(color: PixiColors.ink, width: 2.4),
          right: BorderSide(color: PixiColors.ink, width: 2.4),
        ),
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: FittedBox(
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 358,
              child: IgnorePointer(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Center(
                    child: Container(width: 86, height: 24, decoration: BoxDecoration(color: PixiColors.ink, borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 18),
                  for (final i in const [0, 1, 4, 3])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: HabitCard(
                        habit: d.habits[i],
                        states: demo.states(i),
                        year: demo.year,
                        stats: habitStats(d.habits[i], d.doneOf(d.habits[i].id), today: demo.end),
                        done: d.isDone(d.habits[i].id, demo.end),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Who makes it

class _Footer extends StatelessWidget {
  const _Footer({required this.demo});
  final StoryDemo demo;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (final (i, c) in const [3, 0, 2, 4, 6].indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: YearMosaic(year: demo.year, states: demo.states(i), color: PixiColors.habit[c], size: 38, r0: 38, ground: PixiColors.paper),
          ),
      ]),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(s.t('pw_footer_note'), textAlign: TextAlign.center, style: PixiText.w(14.5, 500, color: PixiColors.inkSoft, height: 1.4)),
      ),
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => SupportService.openX(source: 'paywall').catchError((Object e) => debugPrint('Opening X failed: \$e')),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(s.t('pw_footer_hi', {'handle': '@casparbuilds'}), style: PixiText.w(14, 700).copyWith(decoration: TextDecoration.underline, decorationColor: PixiColors.faint)),
        ),
      ),
    ]);
  }
}

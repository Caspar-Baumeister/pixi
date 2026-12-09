import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/dates.dart';
import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/stats_more.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../models/habit.dart';
import '../../widgets/year_mosaic.dart';

/// The cards of the year in review. Each one is laid out at a fixed 360 x 640
/// and scaled by whoever shows it: the viewer to the screen, the export to
/// 1080 x 1920. Key content stays out of the top and bottom 84 points, where
/// story apps lay their own buttons over a picture.

const Size kReviewSize = Size(360, 640);

/// The warm yellow of Pixi's store pictures.
const Color kReviewYellow = Color(0xFFFFCB47);
const Color kReviewCream = PixiColors.paper;
const Color kReviewDark = PixiColors.ink;
const Color _light = Color(0xFFFFF8EC);

enum ReviewKind { open, total, top, streak, month, grid, close }

/// Which cards a year carries. A year with little in it gets fewer cards
/// instead of empty ones.
List<ReviewKind> reviewKinds(YearReview r) => [
      ReviewKind.open,
      ReviewKind.total,
      if (r.top != null) ReviewKind.top,
      if (r.streakOf != null) ReviewKind.streak,
      if (r.bestMonth != null) ReviewKind.month,
      if (r.habits.length >= 2) ReviewKind.grid,
      ReviewKind.close,
    ];

/// Background of a card: yellow to open and close, one dark card, the top
/// habit's own colour, the app's accent for the month, cream for the rest.
Color reviewGround(ReviewKind kind, YearReview r, Color accent) {
  final top = r.top == null ? null : Color(r.top!.habit.color);
  switch (kind) {
    case ReviewKind.open:
    case ReviewKind.close:
      return kReviewYellow;
    case ReviewKind.total:
      return kReviewDark;
    case ReviewKind.top:
      return top ?? accent;
    case ReviewKind.month:
      // never the same colour twice in a row of saturated cards
      if (top == null || _far(accent, top)) return accent;
      return PixiColors.habit.firstWhere((c) => _far(c, top) && _far(c, kReviewYellow), orElse: () => PixiColors.habit[3]);
    case ReviewKind.streak:
    case ReviewKind.grid:
      return kReviewCream;
  }
}

bool _far(Color a, Color b) => (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs() > .35;

/// Text colour that reads best on [ground]: ink, or a warm white on the dark ones.
Color reviewInk(Color ground) => ground.computeLuminance() > .24 ? PixiColors.ink : _light;

/// "1,109" / "1.109"
String groupDigits(int n, {required bool de}) => n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}${de ? '.' : ','}');

/// One card of the year in review. [t] runs from 0 to 1 while the card plays
/// (circles fill tile by tile, numbers count up, text slides in); 1 is the
/// finished picture that gets exported.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.kind, required this.review, required this.data, required this.accent, this.t = 1});

  final ReviewKind kind;
  final YearReview review;
  final AppData data;
  final Color accent;
  final double t;

  @override
  Widget build(BuildContext context) {
    final ground = reviewGround(kind, review, accent), fg = reviewInk(ground);
    final Widget body = switch (kind) {
      ReviewKind.open => _Open(review, data, t, fg),
      ReviewKind.total => _Total(review, t, fg),
      ReviewKind.top => _Top(review, data, t, fg, ground),
      ReviewKind.streak => _StreakCard(review, data, t, fg),
      ReviewKind.month => _Month(review, t, fg, ground),
      ReviewKind.grid => _Grid(review, data, t, fg),
      ReviewKind.close => _Close(review, data, t, fg),
    };
    return MediaQuery(
      // a picture: the system's text size must not move it
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: SizedBox(
        width: kReviewSize.width,
        height: kReviewSize.height,
        child: ColoredBox(
          color: ground,
          // also stands on its own, outside any page (the export)
          child: DefaultTextStyle(
            style: PixiText.w(15, 600, color: fg),
            child: Stack(children: [
              Positioned.fill(child: Padding(padding: const EdgeInsets.fromLTRB(24, 86, 24, 98), child: body)),
              if (kind != ReviewKind.close) Positioned(left: 0, right: 0, bottom: 62, child: Center(child: PixiMark(color: fg))),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The small name on every picture.
class PixiMark extends StatelessWidget {
  const PixiMark({super.key, required this.color, this.size = 15});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: size * .82,
          height: size * .82,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: size * .21)),
        ),
        SizedBox(width: size * .36),
        Text('pixi', style: PixiText.w(size, 800, color: color, spacing: -.3, height: 1.1)),
      ]);
}

// -----------------------------------------------------------------------------
// Building blocks

/// Fraunces for the big lines: the display cut from 40 points up.
TextStyle reviewSerif(double size, Color color, {int weight = 600, double height = 1.05, double? spacing}) => TextStyle(
      fontFamily: PixiText.display,
      fontSize: size,
      height: height,
      letterSpacing: spacing ?? -size * .02,
      color: color,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weight.toDouble()), FontVariation('opsz', size >= 40 ? 144 : (size >= 20 ? 48 : 14)), const FontVariation('WONK', 0)],
    );

TextStyle _caps(Color color) => PixiText.w(12, 800, color: color.withValues(alpha: .72), spacing: 1.7, height: 1.2);

/// 0..1 between [a] and [b] of the card's time, eased.
double _iv(double t, double a, double b, [Curve curve = Curves.easeOutCubic]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// Fades its child in and lifts it into place.
class _Rise extends StatelessWidget {
  const _Rise(this.t, this.from, {required this.child, this.span = .22, this.dy = 14});
  final double t, from, span, dy;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final v = _iv(t, from, from + span);
    if (v >= 1) return child;
    return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * dy), child: child));
  }
}

/// The first [f] of the year as it is, the rest not filled in yet.
List<int> _filled(List<int> states, double f) {
  if (f >= 1) return states;
  final cut = (states.length * f).floor();
  return [for (var i = 0; i < states.length; i++) i < cut ? states[i] : min(states[i], 0)];
}

/// A cream disc for a circle to lie on, so it reads on any card colour.
class _Plate extends StatelessWidget {
  const _Plate({required this.size, required this.child, this.color = kReviewCream});
  final double size;
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: child,
      );
}

/// A habit's circle in the mosaic look, filled up to [f].
class _HabitCircle extends StatelessWidget {
  const _HabitCircle(this.habit, this.data, this.review, {required this.size, this.f = 1, this.ground = kReviewCream});
  final Habit habit;
  final AppData data;
  final YearReview review;
  final double size, f;

  /// What the circle lies on. On white the days that do not count stay visible.
  final Color ground;

  @override
  Widget build(BuildContext context) {
    final done = data.doneOf(habit.id);
    return YearMosaic(
      year: review.year,
      states: _filled(yearStates(habit, done, review.year, today: review.end), f),
      strength: yearStrength(done, data.levelsOf(habit.id), review.year),
      color: Color(habit.color),
      size: size,
      r0: 42,
      ground: ground,
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, this.fg);
  final String text;
  final Color fg;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), textAlign: TextAlign.center, maxLines: 1, style: _caps(fg));
}

/// One line that shrinks instead of breaking (habit names, month names).
class _Fit extends StatelessWidget {
  const _Fit(this.text, this.style, {this.height});
  final String text;
  final TextStyle style;
  final double? height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, style: style)),
      );
}

// -----------------------------------------------------------------------------
// 1. Opening: the year as a number, every circle small

class _Open extends StatelessWidget {
  const _Open(this.r, this.data, this.t, this.fg);
  final YearReview r;
  final AppData data;
  final double t;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), shown = r.habits.take(6).toList(), n = shown.length;
    final plate = n <= 1 ? 172.0 : (n == 2 ? 140.0 : 98.0);
    final split = n <= 3 ? n : (n + 1) ~/ 2;
    final rows = [
      [for (var i = 0; i < split; i++) i],
      if (split < n) [for (var i = split; i < n; i++) i],
    ];
    Widget sticker(int i) {
      final from = .22 + i * .06, v = _iv(t, from, from + .22, Curves.easeOutBack);
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Opacity(
          opacity: _iv(t, from, from + .12),
          child: Transform.scale(
            scale: .7 + .3 * v,
            child: _Plate(size: plate, color: Colors.white, child: _HabitCircle(shown[i].habit, data, r, size: plate - 12, ground: Colors.white, f: _iv(t, from + .08, min(1, from + .6), Curves.easeInOut))),
          ),
        ),
      );
    }

    return Column(children: [
      _Rise(t, 0, child: _Eyebrow(s.t('rv_eyebrow'), fg)),
      const SizedBox(height: 2),
      _Rise(t, .04, span: .3, dy: 26, child: _Fit('${r.year}', reviewSerif(142, fg, weight: 640, height: 1.02), height: 150)),
      _Rise(t, .16, child: Text(s.t(n == 1 ? 'rv_open_single' : 'rv_open_line'), textAlign: TextAlign.center, style: reviewSerif(25, fg, weight: 560))),
      const Spacer(),
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final i in row) sticker(i),
          ]),
        ),
      const SizedBox(height: 4),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 2. Everything together, on the one dark card

class _Total extends StatelessWidget {
  const _Total(this.r, this.t, this.fg);
  final YearReview r;
  final double t;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), y = kReviewYellow, count = (r.total * _iv(t, .08, .7)).round();
    // on the dark card every day is a tile: nothing planned looks like nothing done
    final states = _filled([for (final l in r.all.levels) max(l, 0)], _iv(t, .1, .85, Curves.easeInOut));
    return Column(children: [
      _Rise(t, 0, child: Text(s.t('rv_total_pre'), style: reviewSerif(25, fg.withValues(alpha: .86), weight: 520))),
      _Rise(t, .04, span: .26, dy: 22, child: _Fit(groupDigits(count, de: s.isDe), reviewSerif(104, y, weight: 640, height: 1.04, spacing: 4), height: 108)),
      _Rise(t, .1, child: Text(s.n('rv_total_post', r.total), style: reviewSerif(25, fg.withValues(alpha: .86), weight: 520))),
      const SizedBox(height: 9),
      // only worth a line once the days add up
      SizedBox(
        height: 20,
        child: r.all.activeDays >= 7 ? _Rise(t, .2, child: Text(s.n('rv_total_days', r.all.activeDays), style: PixiText.w(14.5, 600, color: fg.withValues(alpha: .6)))) : null,
      ),
      const Spacer(),
      YearMosaic(
        year: r.year,
        states: states,
        color: y,
        levels: [y.tint(.3, kReviewDark), y.tint(.52, kReviewDark), y.tint(.76, kReviewDark), y],
        size: 224,
        r0: 40,
        ground: kReviewDark,
        center: _Rise(t, .3, child: Text('${r.year}', style: reviewSerif(21, fg.withValues(alpha: .9), weight: 560))),
      ),
      const Spacer(),
      _Rise(t, .55, child: Text(s.t('rv_total_note'), textAlign: TextAlign.center, style: PixiText.w(14.5, 600, color: fg.withValues(alpha: .78)))),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 3. The habit of the year, as the big poster wheel

class _Top extends StatelessWidget {
  const _Top(this.r, this.data, this.t, this.fg, this.ground);
  final YearReview r;
  final AppData data;
  final double t;
  final Color fg, ground;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), top = r.top!, h = top.habit, done = data.doneOf(h.id), c = Color(h.color);
    final days = (top.total * _iv(t, .15, .8)).round();
    return Column(children: [
      _Rise(t, 0, child: _Eyebrow(s.t(r.habits.length > 1 ? 'rv_top_eyebrow' : 'rv_top_eyebrow_single'), fg)),
      const SizedBox(height: 4),
      _Rise(t, .05, span: .26, dy: 20, child: _Fit(h.name, reviewSerif(46, fg, weight: 620), height: 56)),
      const Spacer(),
      _Rise(
        t,
        .1,
        span: .3,
        dy: 24,
        child: _Plate(
          size: 304,
          child: YearMosaic.poster(
            year: r.year,
            states: _filled(yearStates(h, done, r.year, today: r.end), _iv(t, .16, .9, Curves.easeInOut)),
            strength: yearStrength(done, data.levelsOf(h.id), r.year),
            color: c,
            months: s.monthsUpper,
            size: 292,
            numbers: false,
            ground: kReviewCream,
            core: kReviewCream,
            center: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$days', style: reviewSerif(34, PixiColors.ink, weight: 640, height: 1)),
              const SizedBox(height: 1),
              Text(s.n('unit_days', top.total), style: PixiText.label(size: 12, color: PixiColors.inkSoft)),
            ]),
          ),
        ),
      ),
      const Spacer(),
      // a low rate is nobody's headline: the days stand on their own then
      SizedBox(
        height: 22,
        child: top.rate >= .6 && top.total >= 14 ? _Rise(t, .5, child: Text(s.t(h.quit ? 'rv_top_rate_quit' : 'rv_top_rate', {'p': '${(top.rate * 100).round()}'}), style: PixiText.w(16, 700, color: fg))) : null,
      ),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 4. The longest streak, lit up inside its year

class _StreakCard extends StatelessWidget {
  const _StreakCard(this.r, this.data, this.t, this.fg);
  final YearReview r;
  final AppData data;
  final double t;
  final Color fg;

  String _day(S s, DateTime d) => s.isDe ? '${d.day}. ${s.monthsShort[d.month - 1]}' : '${d.day} ${s.monthsShort[d.month - 1]}';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), rh = r.streakOf!, h = rh.habit, run = rh.run!, c = Color(h.color), done = data.doneOf(h.id);
    final unit = run.period == GoalPeriod.day ? 'rv_streak_days' : (run.period == GoalPeriod.week ? 'rv_streak_weeks' : 'rv_streak_months');
    final states = yearStates(h, done, r.year, today: r.end);
    // the days of the streak in full colour, the rest of the year pale
    var strength = yearStrength(done, data.levelsOf(h.id), r.year);
    final a = run.start, b = run.end;
    if (a != null && b != null) {
      final lit = _iv(t, .3, .9, Curves.easeInOut), from = a.year < r.year ? 0 : Dates.dayOfYear(a), to = Dates.dayOfYear(b);
      final cut = from + ((to - from + 1) * lit).round();
      strength = [for (var i = 0; i < strength.length; i++) i >= from && i < cut ? 3 : 1];
    }
    return Column(children: [
      _Rise(t, 0, child: _Eyebrow(s.t('rv_streak_eyebrow'), fg)),
      _Rise(t, .04, span: .28, dy: 24, child: _Fit('${(run.length * _iv(t, .08, .62)).round()}', reviewSerif(124, c.mix(PixiColors.ink, .1), weight: 660, height: 1.04), height: 128)),
      _Rise(t, .12, child: Text(s.n(unit, run.length), style: reviewSerif(27, fg, weight: 560))),
      const SizedBox(height: 10),
      _Rise(
        t,
        .2,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          PixiIcon(h.icon, size: 17, stroke: 2, color: c.mix(PixiColors.ink, .15)),
          const SizedBox(width: 6),
          Flexible(child: Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14.5, 700, color: fg))),
          if (a != null && b != null) ...[
            const SizedBox(width: 8),
            Text(s.t('rv_range', {'from': _day(s, a), 'to': _day(s, b)}), style: PixiText.w(14.5, 600, color: PixiColors.muted)),
          ],
        ]),
      ),
      const Spacer(),
      YearMosaic(
        year: r.year,
        states: states,
        strength: strength,
        color: c,
        size: 222,
        r0: 40,
        ground: kReviewCream,
        center: PixiIcon(h.icon, size: 30, stroke: 1.7, color: c),
      ),
      const SizedBox(height: 2),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 5. The strongest month and the best weekday

class _Month extends StatelessWidget {
  const _Month(this.r, this.t, this.fg, this.ground);
  final YearReview r;
  final double t;
  final Color fg, ground;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), m = r.bestMonth!, count = r.all.months[m], wd = r.bestWeekday;
    final from = Dates.dayOfYear(DateTime(r.year, m + 1, 1)), to = Dates.dayOfYear(DateTime(r.year, m + 2, 0));
    final lit = _iv(t, .3, .85, Curves.easeInOut), cut = from + ((to - from + 1) * lit).round(), levels = r.all.levels;
    // the month in the card's colour, the other eleven in two pale shades
    final states = [
      for (var i = 0; i < levels.length; i++)
        levels[i] <= 0 ? levels[i] : (i >= from && i < cut ? (levels[i] >= 3 ? 4 : 3) : (levels[i] >= 3 ? 2 : 1)),
    ];
    return Column(children: [
      _Rise(t, 0, child: _Eyebrow(s.t('rv_month_eyebrow'), fg)),
      const SizedBox(height: 2),
      _Rise(t, .05, span: .26, dy: 20, child: _Fit(s.monthsLong[m], reviewSerif(58, fg, weight: 620), height: 68)),
      const Spacer(),
      _Rise(
        t,
        .1,
        span: .3,
        dy: 24,
        child: _Plate(
          size: 292,
          child: YearMosaic.poster(
            year: r.year,
            states: states,
            color: ground,
            levels: [ground.tint(.24, kReviewCream), ground.tint(.4, kReviewCream), ground.tint(.8, kReviewCream), ground],
            months: s.monthsUpper,
            size: 280,
            r0: 33,
            numbers: false,
            ground: kReviewCream,
            core: kReviewCream,
            center: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(groupDigits((count * _iv(t, .2, .8)).round(), de: s.isDe), style: reviewSerif(30, PixiColors.ink, weight: 640, height: 1)),
              const SizedBox(height: 1),
              Text(s.n('rv_checks', count), style: PixiText.label(size: 11, color: PixiColors.inkSoft)),
            ]),
          ),
        ),
      ),
      const Spacer(),
      SizedBox(
        height: 30,
        child: wd == null ? null : _Rise(t, .55, child: _Fit(s.t('rv_weekday', {'day': s.t('rv_wd_${wd + 1}')}), reviewSerif(22, fg, weight: 560))),
      ),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 6. All habits side by side

class _Grid extends StatelessWidget {
  const _Grid(this.r, this.data, this.t, this.fg);
  final YearReview r;
  final AppData data;
  final double t;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), shown = r.habits.take(12).toList(), n = shown.length, more = r.habits.length - n;
    final cols = n <= 4 ? 2 : (n <= 9 ? 3 : 4), gap = cols == 4 ? 8.0 : 12.0;
    final cell = min(cols == 2 ? 132.0 : 200.0, (312 - (cols - 1) * gap) / cols);
    return Column(children: [
      _Rise(t, 0, child: Text('${r.year}', style: _caps(fg))),
      const SizedBox(height: 6),
      _Rise(t, .04, span: .26, child: Text(s.t('rv_grid_title'), textAlign: TextAlign.center, style: reviewSerif(33, fg, weight: 600))),
      const Spacer(),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: gap,
        runSpacing: cols == 4 ? 10 : 18,
        children: [
          for (var i = 0; i < n; i++)
            _Rise(
              t,
              .14 + i * .04,
              child: SizedBox(
                width: cell,
                child: Column(children: [
                  _HabitCircle(shown[i].habit, data, r, size: cell - (cols == 2 ? 10 : 2), f: _iv(t, .2 + i * .04, min(1, .7 + i * .04), Curves.easeInOut)),
                  const SizedBox(height: 6),
                  Text(shown[i].habit.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: PixiText.w(cols == 4 ? 11.5 : 12.5, 700, color: fg)),
                  Text(s.n('days', shown[i].total), maxLines: 1, style: PixiText.w(cols == 4 ? 10.5 : 11.5, 600, color: PixiColors.muted)),
                ]),
              ),
            ),
        ],
      ),
      if (more > 0) Padding(padding: const EdgeInsets.only(top: 8), child: Text(s.n('rv_more', more), style: PixiText.w(12, 600, color: PixiColors.muted))),
      const Spacer(),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 7. Closing: every habit in one circle, and the name

class _Close extends StatelessWidget {
  const _Close(this.r, this.data, this.t, this.fg);
  final YearReview r;
  final AppData data;
  final double t;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(children: [
      _Rise(t, 0, span: .3, dy: 20, child: Text(s.t('rv_close_title'), textAlign: TextAlign.center, style: reviewSerif(35, fg, weight: 600, height: 1.1))),
      const SizedBox(height: 12),
      _Rise(t, .14, child: Text(s.t('rv_close_sub'), textAlign: TextAlign.center, style: PixiText.w(15.5, 600, color: fg.withValues(alpha: .78)))),
      const Spacer(),
      _Rise(t, .1, span: .3, dy: 24, child: _Plate(size: 236, child: MixedCircle(review: r, data: data, size: 224, f: _iv(t, .18, .9, Curves.easeInOut)))),
      const Spacer(),
      _Rise(
        t,
        .5,
        child: Column(children: [
          PixiMark(color: fg, size: 25),
          const SizedBox(height: 5),
          Text(s.t('rv_tagline'), style: PixiText.w(12.5, 600, color: fg.withValues(alpha: .7))),
        ]),
      ),
    ]);
  }
}

/// All habits of a year in one circle, every day in the colour of one of the
/// habits done on it. The emblem of the year in review.
class MixedCircle extends StatelessWidget {
  const MixedCircle({super.key, required this.review, required this.data, required this.size, this.f = 1, this.poster = true, this.ground = kReviewCream});
  final YearReview review;
  final AppData data;
  final double size, f;
  final bool poster;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), habits = [for (final h in review.habits) h.habit];
    final states = _filled(mixedStates(data, habits, review.year, review.end), f);
    final colors = habits.isEmpty ? [kReviewYellow] : [for (final h in habits) Color(h.color)];
    if (!poster) return YearMosaic(year: review.year, states: states, color: kReviewYellow, levels: colors, size: size, r0: 40, ground: ground);
    return YearMosaic.poster(
      year: review.year,
      states: states,
      color: kReviewYellow,
      levels: colors,
      months: s.monthsUpper,
      size: size,
      r0: 33,
      numbers: false,
      ground: ground,
      core: ground,
      center: Text('${review.year}', style: reviewSerif(size * .098, PixiColors.ink, weight: 600, height: 1)),
    );
  }
}

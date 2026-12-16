import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/dates.dart';
import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../models/habit.dart';
import '../../models/habit_templates.dart';
import '../../widgets/year_mosaic.dart';

/// The templates the widget demo shows: the chosen ones (at most four, as
/// many as the "Today" widget holds), filled up to three with gentle
/// all-round habits when fewer were picked.
List<HabitTemplate> widgetDemoTemplates(List<HabitTemplate> chosen) {
  final out = chosen.take(4).toList();
  for (final key in const ['walk', 'read', 'meditate', 'water']) {
    if (out.length >= 3) break;
    final t = templateByKey(key);
    if (t != null && !out.any((o) => o.key == key)) out.add(t);
  }
  return out;
}

/// A small film without a video file: a home screen, Pixi's two widgets drop
/// into place (the small "Habit" one, then the medium "Today" one) and the
/// habits get ticked one after the other. Then a rest, and it starts over.
///
/// The widgets are rebuilt after ios/PixiWidgets/WidgetViews.swift, in the
/// same points (158 x 158 and 338 x 158), and the whole scene is scaled to
/// the room it gets. With reduced motion it shows the ticked end state.
class WidgetDemo extends StatefulWidget {
  const WidgetDemo({super.key, required this.habits, required this.today});

  /// First one in the small widget, all of them (up to four) in "Today".
  final List<Habit> habits;
  final DateTime today;

  @override
  State<WidgetDemo> createState() => _WidgetDemoState();
}

/// What the widgets show of one habit, before and after today's tick.
class _DemoHabit {
  const _DemoHabit({required this.name, required this.short, required this.color, required this.open, required this.done, required this.streakOpen, required this.streakDone});
  final String name, short;
  final Color color;
  final List<int> open, done;
  final int streakOpen, streakDone;
}

/// The film's clock, in milliseconds from the start of a pass.
class _Clock {
  const _Clock(this.count);

  /// Habits to tick.
  final int count;

  static const double landSmall = 450, landMedium = 1050, land = 900;
  static const double firstTick = 2550, tickGap = 1150, hold = 2300, leave = 460, pause = 260;

  double tick(int i) => firstTick + i * tickGap;

  /// Everything is ticked and rests until here.
  double get rest => tick(count - 1) + hold;
  double get total => rest + leave + pause;
}

class _WidgetDemoState extends State<WidgetDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this)
    ..addListener(_haptics)
    ..addStatusListener((st) {
      if (st != AnimationStatus.completed || !mounted) return;
      _pass++;
      _c.forward(from: 0);
    });

  List<_DemoHabit> _habits = const [];
  _Clock _clock = const _Clock(1);
  int _year = 2000, _doy = 0;

  /// Finished passes, and the ticks of the first pass that were felt.
  int _pass = 0, _felt = 0;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant WidgetDemo old) {
    super.didUpdateWidget(old);
    String sig(WidgetDemo w) => '${w.today.year}|${w.habits.map((h) => '${h.name}:${h.color}').join('|')}';
    if (sig(old) == sig(widget)) return;
    _prepare();
    if (!_still) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// A made-up year so far for every habit, like the sample of the widget
  /// gallery: the day of the film is a Wednesday in late October of last
  /// year, so the circles look the same in January as in December.
  void _prepare() {
    _year = widget.today.year - 1;
    var day = DateTime(_year, 10, 20);
    while (day.weekday != DateTime.wednesday) {
      day = Dates.addDays(day, 1);
    }
    _doy = Dates.dayOfYear(day);
    final list = <_DemoHabit>[];
    for (var k = 0; k < widget.habits.length && k < 4; k++) {
      final h = widget.habits[k].copyWith(createdOn: Dates.key(DateTime(_year)));
      final rnd = Random(7 + k * 131), keep = const [.93, .86, .8, .88][k], back = const [.55, .45, .4, .5][k];
      final past = <String>{};
      var on = true;
      for (var i = 0; i < _doy; i++) {
        final d = Dates.fromDayOfYear(_year, i);
        if (h.period == GoalPeriod.day) {
          if (!h.scheduledOn(d)) continue;
          on = rnd.nextDouble() < (on ? keep : back) || i >= _doy - 9;
        } else {
          // so many times a week or month, on no fixed days
          on = rnd.nextDouble() < (h.period == GoalPeriod.week ? (h.times + .6) / 7 : (h.times + 1) / 30);
        }
        if (on) past.add(Dates.key(d));
      }
      final with1 = {...past, Dates.key(day)};
      list.add(_DemoHabit(
        name: h.name,
        short: _short(h.name),
        color: PixiColors.hue(h.color),
        open: _openToday(yearStates(h, past, _year, today: day)),
        done: yearStates(h, with1, _year, today: day),
        streakOpen: habitStats(h, past, today: day).current,
        streakDone: habitStats(h, with1, today: day).current,
      ));
    }
    _habits = list;
    _clock = _Clock(max(1, list.length));
    _c.duration = Duration(milliseconds: _clock.total.round());
    _pass = _felt = 0;
  }

  /// Today's cell shows as open before the tick, also for habits without
  /// fixed days, so every circle visibly gains a cell.
  List<int> _openToday(List<int> states) => [for (var i = 0; i < states.length; i++) i == _doy ? 0 : states[i]];

  /// A light tap for every tick, the first time through only.
  void _haptics() {
    if (_pass > 0 || _still) return;
    final ms = _c.value * _clock.total;
    while (_felt < _habits.length && ms >= _clock.tick(_felt)) {
      _felt++;
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_habits.isEmpty) return const SizedBox.shrink();
    final s = S.of(context);
    return LayoutBuilder(builder: (context, c) {
      final room = Size(c.hasBoundedWidth ? c.maxWidth : 340, c.hasBoundedHeight ? c.maxHeight : 440);
      final whole = _Plan.whole(room), plan = whole ?? _Plan.cut;
      // No room for a whole phone at a readable size (small phones): as wide
      // as possible, and the lower end runs out below the small widget.
      final k = whole != null
          ? min(1.15, min(room.width / plan.outer.width, room.height / plan.outer.height))
          : min(room.width / plan.outer.width, room.height / (_Plan.bezel + plan.small.bottom + 12));
      final size = plan.outer * k, shown = min(size.height, room.height);
      final phone = SizedBox.fromSize(
        size: size,
        child: FittedBox(
          child: ExcludeSemantics(
            child: MediaQuery.withNoTextScaling(
              child: SizedBox.fromSize(
                size: plan.outer,
                child: _Phone(
                  plan: plan,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) => _widgets(s, plan, _still ? _clock.rest : _c.value * _clock.total),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      if (shown >= size.height - .5) return Center(child: phone);
      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: size.width,
          height: shown,
          child: Stack(clipBehavior: Clip.none, children: [
            ClipRect(
              clipper: const _CutBelow(),
              child: OverflowBox(alignment: Alignment.topCenter, minHeight: size.height, maxHeight: size.height, child: phone),
            ),
            // fades into the paper it lies on
            Positioned(
              left: -40,
              right: -40,
              bottom: -1,
              height: min(shown, max(14.0, shown - (_Plan.bezel + plan.small.bottom + 4) * k)),
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [PixiColors.paper.withValues(alpha: 0), PixiColors.paper],
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
    });
  }

  /// The two widgets at [ms] of the film.
  Widget _widgets(S s, _Plan plan, double ms) {
    final n = _habits.length;
    final count = [for (var i = 0; i < n; i++) if (ms >= _clock.tick(i)) i].length;
    final last = count == 0 ? double.infinity : ms - _clock.tick(count - 1);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fromRect(
        rect: plan.medium,
        child: _Landing(
          ms: ms,
          from: _Clock.landMedium,
          clock: _clock,
          still: _still,
          lift: .24,
          tilt: .03,
          child: _TodayWidget(
            title: s.t('ob_widgets_today'),
            count: s.t('ob_widgets_count', {'n': '$count', 'm': '$n'}),
            // the number hops when it changes
            countPop: sin(pi * (last / 420).clamp(0.0, 1.0)),
            rings: [
              for (var i = 0; i < n; i++)
                _Ring(habit: _habits[i], year: _year, doy: _doy, size: 70, r0: 50, button: 30, since: ms - _clock.tick(i), touch: i > 0),
            ],
          ),
        ),
      ),
      Positioned.fromRect(
        rect: plan.small,
        child: _Landing(
          ms: ms,
          from: _Clock.landSmall,
          clock: _clock,
          still: _still,
          lift: .4,
          tilt: -.05,
          child: _HabitWidget(
            habit: _habits.first,
            done: count > 0,
            ring: _Ring(habit: _habits.first, year: _year, doy: _doy, size: 112, r0: 46, button: 44, since: ms - _clock.tick(0), touch: true),
          ),
        ),
      ),
    ]);
  }
}

/// What fits under a small circle, as in lib/services/widget_bridge.dart:
/// the name itself when it is short, else its last word.
String _short(String name) {
  final n = name.trim();
  if (n.runes.length <= 10) return n;
  final last = n.split(RegExp(r'\s+')).last;
  if (last == n || last.runes.length > 10 || last.runes.length < 3) return n;
  return last[0].toUpperCase() + last.substring(1);
}

// -----------------------------------------------------------------------------
// The home screen

/// Where everything sits, in iOS points on a screen 382 wide. Three sizes:
/// with status bar and a row of apps, without the row, and a tight one for
/// small phones (shown cut off below the widgets).
class _Plan {
  const _Plan._(this.status, this.rows, this.tight);

  final bool status, tight;

  /// Rows of four apps between the widgets and the dock.
  final int rows;

  static const double width = 382, bezel = 5, side = 22, icon = 60, pitch = (338 - icon) / 3;
  static const Size widgetS = Size(158, 158), widgetM = Size(338, 158);

  static const _Plan cut = _Plan._(false, 0, true);

  /// The fullest home screen that fits into [room] as a whole at a size
  /// that can still be read, or null.
  static _Plan? whole(Size room) {
    for (final p in const [_Plan._(true, 1, false), _Plan._(true, 0, false)]) {
      if (min(room.width / p.outer.width, room.height / p.outer.height) >= .8) return p;
    }
    return null;
  }

  double get _top => status ? 46 : 16;
  double get _gap => tight ? 18 : 24;
  double get _dockPad => tight ? 9 : 12;

  Rect get medium => Offset(side, _top) & widgetM;
  Rect get small => Offset(side, medium.bottom + _gap) & widgetS;
  double get dockTop => small.bottom + rows * (_gap + 5 + icon) + (tight ? 16 : 24);
  Rect get dock => Rect.fromLTWH(12, dockTop, width - 24, icon + 2 * _dockPad);
  Size get screen => Size(width, dock.bottom + (tight ? 10 : 12));
  Size get outer => Size(screen.width + 2 * bezel, screen.height + 2 * bezel);

  double column(int i) => side + i * pitch;

  /// The apps with their tone (an index into [PixiColors.habit]): two by
  /// two beside the small widget, the rows, the dock.
  List<(Offset, int)> get apps => [
        for (final (r, y) in [small.top + 5, small.bottom - 5 - icon].indexed)
          for (final i in const [2, 3]) (Offset(column(i), y), const [5, 8, 6, 9][r * 2 + i - 2]),
        for (var r = 0; r < rows; r++)
          for (var i = 0; i < 4; i++) (Offset(column(i), small.bottom + _gap + 5 + r * (_gap + 5 + icon)), const [1, 10, 11, 5][i]),
        for (var i = 0; i < 4; i++) (Offset(column(i), dock.top + _dockPad), const [4, 0, 2, 7][i]),
      ];
}

/// The frame, the wallpaper, plain apps and the dock. [child] lies on top.
class _Phone extends StatelessWidget {
  const _Phone({required this.plan, required this.child});
  final _Plan plan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final apps = plan.apps;
    return Container(
      padding: const EdgeInsets.all(_Plan.bezel),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50),
        boxShadow: const [
          BoxShadow(color: Color(0x1F3C2814), blurRadius: 26, offset: Offset(0, 12)),
          BoxShadow(color: Color(0x143C2814), blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(45),
        child: Stack(children: [
          const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Wallpaper()))),
          if (plan.status) const Positioned(left: 0, right: 0, top: 0, height: 46, child: CustomPaint(painter: _StatusBar())),
          Positioned.fromRect(
            rect: plan.dock,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: Colors.white.withValues(alpha: .34),
                shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(34)),
              ),
            ),
          ),
          for (final (at, tone) in apps)
            Positioned(left: at.dx, top: at.dy, width: _Plan.icon, height: _Plan.icon, child: _App(PixiColors.habit[tone])),
          Positioned.fill(child: child),
        ]),
      ),
    );
  }
}

/// A plain app: a soft rounded square in a muted tone.
class _App extends StatelessWidget {
  const _App(this.tone);
  final Color tone;

  @override
  Widget build(BuildContext context) {
    const milk = Color(0xFFFFFAF4);
    return DecoratedBox(
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.tint(.3, milk).withValues(alpha: .94), tone.tint(.44, milk).withValues(alpha: .94)],
        ),
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(16)),
        shadows: const [BoxShadow(color: Color(0x143C2814), blurRadius: 6, offset: Offset(0, 2))],
      ),
    );
  }
}

/// A calm wallpaper in the warm tones of the app: apricot to rose, with two
/// soft lights.
class _Wallpaper extends CustomPainter {
  const _Wallpaper();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment(-.7, -1),
            end: Alignment(.7, 1),
            colors: [Color(0xFFF6DDC0), Color(0xFFF0C2AC), Color(0xFFDFA6AE), Color(0xFFC39AB4)],
            stops: [0, .38, .72, 1],
          ).createShader(rect));
    void light(Offset at, double r, Color c) {
      final area = Rect.fromCircle(center: at, radius: r);
      canvas.drawRect(rect, Paint()..shader = RadialGradient(colors: [c, c.withValues(alpha: 0)]).createShader(area));
    }

    light(Offset(size.width * .92, size.height * .1), size.width * .75, const Color(0x66FFF3E0));
    light(Offset(size.width * .05, size.height * .78), size.width * .8, const Color(0x55F4B79A));
    light(Offset(size.width * .95, size.height * .98), size.width * .6, const Color(0x44A98BC0));
  }

  @override
  bool shouldRepaint(covariant _Wallpaper old) => false;
}

/// The time, the island and a battery, drawn roughly.
class _StatusBar extends CustomPainter {
  const _StatusBar();

  @override
  void paint(Canvas canvas, Size size) {
    const ink = Color(0xD92A2521);
    final mid = size.height / 2 + 2;
    final tp = TextPainter(text: TextSpan(text: '9:41', style: PixiText.w(15, 700, color: ink, spacing: -.2)), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(40, mid - tp.height / 2));
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(size.width / 2, mid), width: 92, height: 26), const Radius.circular(13)),
        Paint()..color = PixiLight.ink);
    final fill = Paint()..color = ink;
    // signal
    final right = size.width - 38;
    for (var i = 0; i < 4; i++) {
      final h = 4.0 + i * 2.4;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(right - 56 + i * 5, mid + 5.6 - h, 3.2, h), const Radius.circular(1)), fill);
    }
    // battery
    final body = Rect.fromLTWH(right - 26, mid - 6, 24, 12);
    canvas.drawRRect(
        RRect.fromRectAndRadius(body, const Radius.circular(4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = ink.withValues(alpha: .5));
    canvas.drawRRect(RRect.fromRectAndRadius(body.deflate(2.2), const Radius.circular(2.2)), fill);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(body.right + 1.4, mid - 2, 1.6, 4), const Radius.circular(.8)), Paint()..color = ink.withValues(alpha: .5));
  }

  @override
  bool shouldRepaint(covariant _StatusBar old) => false;
}

/// Cuts at the lower edge only, so the shadow of the frame stays at the sides.
class _CutBelow extends CustomClipper<Rect> {
  const _CutBelow();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-60, -60, size.width + 60, size.height);

  @override
  bool shouldReclip(covariant _CutBelow old) => false;
}

// -----------------------------------------------------------------------------
// Landing

/// Lets a widget fall onto the home screen: larger and above its place at
/// first, then a springy landing with a small squeeze. At the end of a pass
/// it fades away again.
class _Landing extends StatelessWidget {
  const _Landing({required this.ms, required this.from, required this.clock, required this.still, required this.lift, required this.tilt, required this.child});

  /// [lift]: how much larger it is in the air. [tilt]: its angle up there.
  final double ms, from, lift, tilt;
  final _Clock clock;
  final bool still;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final x = still ? 1.0 : ((ms - from) / _Clock.land).clamp(0.0, 1.0);
    if (x <= 0) return const SizedBox.shrink();
    // what is left of the way: 1 in the air, a little below 0 at the squeeze, 0 at rest
    final left = x >= 1 ? 0.0 : exp(-5 * x) * cos(7 * x);
    final air = left.clamp(0.0, 1.0);
    final out = still ? 0.0 : Curves.easeInCubic.transform(((ms - clock.rest) / _Clock.leave).clamp(0.0, 1.0));
    final opacity = (x / .1).clamp(0.0, 1.0) * (1 - out);
    return Opacity(
      opacity: opacity,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(0, -58 * left + 8 * out, 0, 1)
          ..rotateZ(tilt * left)
          ..scaleByDouble((1 + lift * left) * (1 - .05 * out), (1 + lift * left) * (1 - .05 * out), 1, 1),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: PixiColors.card,
            shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(27)),
            shadows: [
              BoxShadow(color: Color.fromRGBO(60, 40, 20, .09 + .13 * air), blurRadius: 12 + 34 * air, offset: Offset(0, 4 + 26 * air)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// The widgets

/// The small widget: one habit, its streak, its year circle.
class _HabitWidget extends StatelessWidget {
  const _HabitWidget({required this.habit, required this.done, required this.ring});
  final _DemoHabit habit;
  final bool done;
  final Widget ring;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 9),
      child: Column(children: [
        SizedBox(
          height: 18,
          child: Row(children: [
            Expanded(child: Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(12.5, 700, height: 1.2))),
            const SizedBox(width: 6),
            PixiIcon('flame', size: 12, stroke: 2.4, color: habit.color),
            const SizedBox(width: 2),
            Text('${done ? habit.streakDone : habit.streakOpen}', style: PixiText.w(12, 700, color: habit.color, height: 1.2)),
          ]),
        ),
        Expanded(child: Center(child: ring)),
      ]),
    );
  }
}

/// The medium widget: "Today", how many are done, and up to four circles
/// from the left with their names.
class _TodayWidget extends StatelessWidget {
  const _TodayWidget({required this.title, required this.count, required this.countPop, required this.rings});
  final String title, count;
  final double countPop;
  final List<_Ring> rings;

  @override
  Widget build(BuildContext context) {
    const ring = 70.0, space = (338 - 36 - 4 * ring) / 3;
    final label = PixiText.w(11.5, 600, color: PixiColors.muted, height: 1.2);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(
          height: 20,
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(title, style: PixiText.w(14, 800, height: 1.2)),
            const Spacer(),
            Transform.scale(
              scale: 1 + .14 * countPop,
              alignment: Alignment.centerRight,
              child: Text(count, style: PixiText.w(12.5, 700, color: PixiColors.muted, height: 1.2)),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < rings.length; i++) ...[
            if (i > 0) const SizedBox(width: space),
            SizedBox(
              width: ring,
              child: Column(children: [
                rings[i],
                const SizedBox(height: 5),
                // a little wider than the circle, like the widget
                SizedBox(
                  height: 15,
                  child: OverflowBox(
                    maxWidth: ring + space,
                    minWidth: ring + space,
                    child: _Fitted(rings[i].habit.short, style: label, width: ring + space),
                  ),
                ),
              ]),
            ),
          ],
        ]),
      ]),
    );
  }
}

/// One centred line that may shrink to 85 percent before it is cut.
class _Fitted extends StatelessWidget {
  const _Fitted(this.text, {required this.style, required this.width});
  final String text;
  final TextStyle style;
  final double width;

  @override
  Widget build(BuildContext context) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, maxLines: 1)..layout();
    final k = tp.width <= width ? 1.0 : (width / tp.width).clamp(.85, 1.0);
    tp.dispose();
    return Text(text, maxLines: 1, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: style.copyWith(fontSize: style.fontSize! * k));
  }
}

/// A year circle with the check button in its hole, at [since] milliseconds
/// after its tick (negative before). With [touch] a finger shows up first.
class _Ring extends StatelessWidget {
  const _Ring({required this.habit, required this.year, required this.doy, required this.size, required this.r0, required this.button, required this.since, required this.touch});
  final _DemoHabit habit;
  final int year, doy;
  final double size, r0, button, since;
  final bool touch;

  @override
  Widget build(BuildContext context) {
    final done = since >= 0;
    final fill = Curves.easeOutCubic.transform((since / 230).clamp(0.0, 1.0));
    // the finger: comes closer, presses, lets go
    final near = touch ? Curves.easeOut.transform(((since + 420) / 260).clamp(0.0, 1.0)) : 0.0;
    final press = !touch ? 0.0 : (since < 0 ? ((since + 140) / 140).clamp(0.0, 1.0) : (1 - since / 120).clamp(0.0, 1.0));
    final gone = ((since - 80) / 260).clamp(0.0, 1.0);
    final x = (since / 500).clamp(0.0, 1.0);
    final scale = 1 - .1 * press + .24 * sin(pi * x) * (1 - x);
    final geo = MosaicGeo.of(year, r0, 98, 1.7);
    final cell = (since / 560).clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
        YearMosaic(
          year: year,
          states: done ? habit.done : habit.open,
          color: habit.color,
          size: size,
          r0: r0,
          center: Transform.scale(
            scale: scale,
            child: CustomPaint(size: Size.square(button), painter: _Face(color: habit.color, fill: fill, small: button < 38)),
          ),
        ),
        if (cell > 0 && cell < 1 && doy < geo.cells.length)
          Positioned.fill(
            child: CustomPaint(painter: _CellPop(cell: geo.cells[doy], centre: geo.centres[doy], grow: 1 + (size < 90 ? 3.4 : 2.6) * sin(pi * cell), color: habit.color)),
          ),
        if (near > 0 && gone < 1)
          IgnorePointer(
            child: CustomPaint(
              size: Size.square(button),
              painter: _Finger(opacity: near * (1 - gone), radius: (button < 38 ? 15.0 : 17.0) * (1.5 - .5 * near) * (1 - .14 * press)),
            ),
          ),
      ]),
    );
  }
}

/// The round check button of the widgets: white with a coloured border and a
/// faint check, or (as [fill] goes to 1) filled with a white check.
class _Face extends CustomPainter {
  _Face({required this.color, required this.fill, required this.small});
  final Color color;
  final double fill;
  final bool small;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2;
    final border = size.width * (small ? 2 / 30 : 2.5 / 44);
    canvas.drawCircle(c, r, Paint()..color = PixiColors.card);
    canvas.drawCircle(
        c,
        r - border / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = border
          ..color = color);
    // grows from the middle, so the colour seems to pour in
    if (fill > 0) canvas.drawCircle(c, r * (.4 + .6 * fill), Paint()..color = color.withValues(alpha: (fill * 2.5).clamp(0.0, 1.0)));
    final icon = size.width * (small ? 13 / 30 : 18 / 44), k = icon / 24, o = c - Offset(icon / 2, icon / 2);
    canvas.drawPath(
        Path()
          ..moveTo(o.dx + 5 * k, o.dy + 12.6 * k)
          ..lineTo(o.dx + 9.6 * k, o.dy + 17.2 * k)
          ..lineTo(o.dx + 19 * k, o.dy + 7.6 * k),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = k * (small ? 3.2 : 2.8)
          ..color = fill >= .3 ? Colors.white : color.withValues(alpha: .35));
  }

  @override
  bool shouldRepaint(covariant _Face old) => old.fill != fill || old.color != color || old.small != small;
}

/// Today's cell jumps out of the circle for a moment, so the eye finds it.
class _CellPop extends CustomPainter {
  _CellPop({required this.cell, required this.centre, required this.grow, required this.color});
  final List<Offset> cell;
  final Offset centre;
  final double grow;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (cell.length < 3) return;
    final k = size.width / 200, mid = size.center(Offset.zero);
    final path = Path()..addPolygon([for (final v in cell) mid + (centre + (v - centre) * grow) * k], true);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.2
          ..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _CellPop old) => old.grow != grow || old.color != color || old.centre != centre;
}

/// The touch of a finger, as screen recordings show it.
class _Finger extends CustomPainter {
  _Finger({required this.opacity, required this.radius});
  final double opacity, radius;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, radius, Paint()..color = PixiColors.ink.withValues(alpha: .16 * opacity));
    canvas.drawCircle(
        c,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = PixiColors.ink.withValues(alpha: .3 * opacity));
  }

  @override
  bool shouldRepaint(covariant _Finger old) => old.opacity != opacity || old.radius != radius;
}

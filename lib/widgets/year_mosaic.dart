import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/dates.dart';
import '../core/theme.dart';

/// Geometry of the Pixi year circle: twelve month wedges, each a mosaic of
/// uneven, angular day cells (Voronoi cells around jittered seeds), day 1 at
/// the centre, January centred at the top.
///
/// All coordinates are in units: the circle has radius 100 around (0, 0).
/// The widget extension (ios/PixiWidgets/Mosaic.swift) builds the same
/// geometry, so keep the two in step.
class MosaicGeo {
  MosaicGeo._(this.year, this.r0, this.r1, this.gap) {
    _build();
  }

  static final Map<String, MosaicGeo> _cache = {};

  factory MosaicGeo.of(int year, double r0, double r1, double gap) =>
      _cache.putIfAbsent('$year|$r0|$r1|$gap', () => MosaicGeo._(year, r0, r1, gap));

  final int year;
  final double r0, r1, gap;

  /// One polygon per day of the year.
  final List<List<Offset>> cells = [];
  final List<Offset> seeds = [];
  final List<Offset> centres = [];

  /// Day of year each month starts at, plus the year's length at the end.
  final List<int> monthStart = [];

  static const double wedge = pi / 6;
  static const double startAngle = -pi / 2 - pi / 12;

  void _build() {
    final g = gap / 2;
    var doy = 0;
    for (var m = 1; m <= 12; m++) {
      monthStart.add(doy);
      final a0 = startAngle + (m - 1) * wedge, days = Dates.daysInMonth(year, m), rnd = _Rng(year * 31 + m * 7);
      final side = sqrt(wedge / 2 * (r1 * r1 - r0 * r0) / days);
      final rows = max(2, ((r1 - r0) / side).round()), rh = (r1 - r0) / rows;
      // days per row, in proportion to the row's radius
      final rad = <double>[], cnt = <int>[], frac = <List<double>>[];
      var sum = 0.0, left = days;
      for (var r = 0; r < rows; r++) {
        rad.add(r0 + rh * (r + .5));
        sum += rad[r];
      }
      for (var r = 0; r < rows; r++) {
        final v = days * rad[r] / sum;
        cnt.add(v.floor());
        frac.add([v - cnt[r], r.toDouble()]);
        left -= cnt[r];
      }
      // largest remainders first; ties go to the inner row
      frac.sort((x, y) => y[0] != x[0] ? y[0].compareTo(x[0]) : x[1].compareTo(y[1]));
      for (var k = 0; k < left; k++) {
        cnt[frac[k][1].toInt()]++;
      }
      final s = <Offset>[];
      for (var r = 0; r < rows; r++) {
        for (var k = 0; k < cnt[r]; k++) {
          final ang = a0 + wedge * (k + .5) / cnt[r];
          final jr = (rnd.next() - .5) * rh * .55, ja = (rnd.next() - .5) * wedge / cnt[r] * .55;
          s.add(Offset((rad[r] + jr) * cos(ang + ja), (rad[r] + jr) * sin(ang + ja)));
        }
      }
      const seg = 10;
      final ri = r0 + g, ro = r1 - g, w = <Offset>[];
      for (var i = 0; i <= seg; i++) {
        final a = a0 + g / ri + (wedge - 2 * g / ri) * i / seg;
        w.add(Offset(ri * cos(a), ri * sin(a)));
      }
      for (var i = seg; i >= 0; i--) {
        final a = a0 + g / ro + (wedge - 2 * g / ro) * i / seg;
        w.add(Offset(ro * cos(a), ro * sin(a)));
      }
      for (var i = 0; i < s.length; i++) {
        var poly = w;
        for (var j = 0; j < s.length && poly.length >= 3; j++) {
          if (j != i) poly = _clip(poly, s[i], s[j], g);
        }
        cells.add(poly);
        seeds.add(s[i]);
        centres.add(_centroid(poly));
      }
      doy += days;
    }
    monthStart.add(doy);
  }

  /// Keeps the part of [poly] closer to [a] than to [b], pulled back by [g].
  static List<Offset> _clip(List<Offset> poly, Offset a, Offset b, double g) {
    final mx = (a.dx + b.dx) / 2, my = (a.dy + b.dy) / 2, nx = b.dx - a.dx, ny = b.dy - a.dy;
    final nl = sqrt(nx * nx + ny * ny);
    double side(Offset p) => ((p.dx - mx) * nx + (p.dy - my) * ny) / nl + g;
    final out = <Offset>[];
    for (var i = 0; i < poly.length; i++) {
      final cur = poly[i], prev = poly[(i + poly.length - 1) % poly.length];
      final sc = side(cur), sp = side(prev);
      Offset cross() {
        final t = sp / (sp - sc);
        return Offset(prev.dx + (cur.dx - prev.dx) * t, prev.dy + (cur.dy - prev.dy) * t);
      }

      if (sc <= 0) {
        if (sp > 0) out.add(cross());
        out.add(cur);
      } else if (sp <= 0) {
        out.add(cross());
      }
    }
    return out;
  }

  static Offset _centroid(List<Offset> poly) {
    if (poly.isEmpty) return Offset.zero;
    var x = 0.0, y = 0.0, area = 0.0;
    for (var i = 0; i < poly.length; i++) {
      final p = poly[i], q = poly[(i + 1) % poly.length], c = p.dx * q.dy - q.dx * p.dy;
      area += c;
      x += (p.dx + q.dx) * c;
      y += (p.dy + q.dy) * c;
    }
    if (area.abs() < 1e-6) return poly.reduce((a, b) => a + b) / poly.length.toDouble();
    return Offset(x / (3 * area), y / (3 * area));
  }

  /// Day of the year under a point (unit coordinates), or null.
  int? hit(Offset p) {
    final d = p.distance;
    if (d < r0 || d > r1) return null;
    var ang = atan2(p.dy, p.dx) - startAngle;
    while (ang < 0) {
      ang += 2 * pi;
    }
    final m = (ang / wedge).floor() % 12;
    int? best;
    var bestD = double.infinity;
    for (var i = monthStart[m]; i < monthStart[m + 1]; i++) {
      final dd = (seeds[i] - p).distanceSquared;
      if (dd < bestD) {
        bestD = dd;
        best = i;
      }
    }
    return best;
  }
}

class _Rng {
  _Rng(int seed) : _s = seed & 0x7fffffff;
  int _s;
  double next() {
    _s = (_s * 1103515245 + 12345) & 0x7fffffff;
    return _s / 0x7fffffff;
  }
}

/// The year circle of one habit (or of all habits together).
///
/// Two looks: with gaps between the cells (cards, widgets), or [poster]: the
/// classic Pixi wheel with ink outlines, month band, dotted ring and day
/// numbers.
class YearMosaic extends StatelessWidget {
  const YearMosaic({
    super.key,
    required this.year,
    required this.states,
    required this.color,
    this.size = 100,
    this.r0 = 46,
    this.r1 = 98,
    this.poster = false,
    this.numbers = false,
    this.selected,
    this.onTapDay,
    this.center,
    this.levels,
    this.strength,
    this.ground,
    this.months,
    this.core,
  });

  /// Sizes of the poster look.
  const YearMosaic.poster({
    super.key,
    required this.year,
    required this.states,
    required this.color,
    required this.months,
    this.size = 322,
    this.r0 = 31,
    this.numbers = true,
    this.selected,
    this.onTapDay,
    this.center,
    this.levels,
    this.strength,
    this.ground,
    this.core,
  })  : r1 = 79,
        poster = true;

  final int year;

  /// Per day of the year: -1 neutral, 0 open, 1 and up done (level).
  final List<int> states;
  final Color color;
  final double size;
  final double r0, r1;
  final bool poster;
  final bool numbers;

  /// Highlighted day of the year.
  final int? selected;
  final ValueChanged<DateTime>? onTapDay;

  /// Sits in the hole.
  final Widget? center;

  /// Colours for the levels 1.. when there is more than one (overview).
  final List<Color>? levels;

  /// How strongly each done day of a habit was done, per day of the year:
  /// 1 light, 2 medium, anything else full (stats.dart, yearStrength). Light
  /// and medium days get a thinner shade of [color]. Without it every done
  /// day is full.
  final List<int>? strength;

  /// What the circle lies on; open days are the habit colour thinned on it.
  /// A card when null.
  final Color? ground;

  /// Upper-case month names for the poster band.
  final List<String>? months;

  /// Fill of the centre disc in the poster look.
  final Color? core;

  @override
  Widget build(BuildContext context) {
    final geo = MosaicGeo.of(year, r0, r1, poster ? 0 : 1.7);
    final ground = this.ground ?? PixiColors.card;
    // pictures to share keep their light paper, also when the app is dark
    final night = PixiColors.dark && ground.isDark && ground != PixiLight.ink;
    final ink = night ? PixiNight.ink : PixiLight.ink, still = night ? PixiNight.neutral : PixiLight.neutral;
    final off = color.tint(levels == null ? .17 : .1, ground);
    Widget paint = CustomPaint(
      size: Size.square(size),
      painter: _MosaicPainter(
        geo: geo,
        states: states,
        on: levels ?? [color],
        strength: levels == null ? strength : null,
        shades: [PixiColors.level(color, 1, off), PixiColors.level(color, 2, off)],
        off: off,
        neutral: poster ? ground.mix(still, .5) : still.mix(ground, ground == Colors.white || ground == PixiNight.card ? 0 : .35),
        poster: poster,
        numbers: numbers && poster && size >= 280,
        selected: selected,
        months: months,
        core: core ?? (night ? PixiNight.card : Colors.white),
        ink: ink,
        joint: night ? ground : null,
      ),
    );
    if (onTapDay != null) {
      paint = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final p = (d.localPosition - Offset(size / 2, size / 2)) * (200 / size);
          final i = geo.hit(p);
          if (i != null) onTapDay!(Dates.fromDayOfYear(year, i));
        },
        child: paint,
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        RepaintBoundary(child: paint),
        if (center != null)
          IgnorePointer(
            ignoring: onTapDay != null,
            child: SizedBox(width: size * r0 / 100, height: size * r0 / 100, child: Center(child: center)),
          ),
      ]),
    );
  }
}

class _MosaicPainter extends CustomPainter {
  _MosaicPainter({
    required this.geo,
    required this.states,
    required this.on,
    required this.strength,
    required this.shades,
    required this.off,
    required this.neutral,
    required this.poster,
    required this.numbers,
    required this.selected,
    required this.months,
    required this.core,
    required this.ink,
    required this.joint,
  });

  final MosaicGeo geo;
  final List<int> states;
  final List<Color> on;

  /// Per day 1 light, 2 medium: these done days take [shades] instead of [on].
  final List<int>? strength;
  final List<Color> shades;
  final Color off, neutral, core, ink;

  /// Dark look of the poster: tiles and months are parted by the ground,
  /// not by lines of ink.
  final Color? joint;
  final bool poster, numbers;
  final int? selected;
  final List<String>? months;

  Color _col(int i) {
    final s = i < states.length ? states[i] : -1;
    if (s < 0) return neutral;
    if (s == 0) return off;
    final l = _light(i);
    return l > 0 ? shades[l - 1] : on[min(s, on.length) - 1];
  }

  /// 1 or 2 when the done day [i] is a light or medium one, else 0.
  int _light(int i) {
    final st = strength;
    if (st == null || i >= st.length) return 0;
    return st[i] == 1 || st[i] == 2 ? st[i] : 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 200;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(k);

    final paths = <Color, Path>{};
    for (var i = 0; i < geo.cells.length; i++) {
      final p = geo.cells[i];
      if (p.length < 3) continue;
      paths.putIfAbsent(_col(i), Path.new).addPolygon(p, true);
    }
    final fill = Paint()..style = PaintingStyle.fill;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    paths.forEach((c, path) {
      canvas.drawPath(path, fill..color = c);
      if (poster) {
        canvas.drawPath(
            path,
            edge
              ..color = joint ?? ink.withValues(alpha: .6)
              ..strokeWidth = joint == null ? max(.42, .5 / k) : .75);
      } else {
        // a thin stroke in the same colour rounds the corners
        canvas.drawPath(
            path,
            edge
              ..color = c
              ..strokeWidth = .7);
      }
    });

    if (poster) _posterFrame(canvas, k);
    if (numbers) _numbers(canvas);

    final sel = selected;
    if (sel != null && sel < geo.cells.length && geo.cells[sel].length >= 3) {
      final c = geo.centres[sel];
      final big = [for (final v in geo.cells[sel]) c + (v - c) * 1.35];
      final path = Path()..addPolygon(big, true);
      canvas.drawPath(path, fill..color = _col(sel));
      canvas.drawPath(
          path,
          edge
            ..color = ink
            ..strokeWidth = 1.5);
    }
    canvas.restore();
  }

  void _posterFrame(Canvas canvas, double k) {
    final r0 = geo.r0, r1 = geo.r1, rb = r1 + 10, rd = r1 + 13.4, rx = r1 + 18;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink.withValues(alpha: joint == null ? .8 : .5)
      ..strokeWidth = max(.45, .5 / k);
    final dot = Paint()..color = ink.withValues(alpha: .75);
    final seam = joint == null
        ? line
        : (Paint()
          ..style = PaintingStyle.stroke
          ..color = joint!
          ..strokeWidth = 1.6);
    for (var m = 0; m < 12; m++) {
      final a = MosaicGeo.startAngle + m * MosaicGeo.wedge;
      canvas.drawLine(Offset(r0 * cos(a), r0 * sin(a)), Offset(r1 * cos(a), r1 * sin(a)), seam);
      canvas.drawCircle(Offset((r1 + 5) * cos(a), (r1 + 5) * sin(a)), .55, dot);
    }
    canvas.drawCircle(Offset.zero, r1, line);
    canvas.drawCircle(Offset.zero, rb, line..strokeWidth = max(.35, .4 / k));
    canvas.drawCircle(Offset.zero, rx, line..strokeWidth = max(.55, .6 / k));
    for (var i = 0; i < 144; i++) {
      final a = i * 2 * pi / 144;
      canvas.drawCircle(Offset(rd * cos(a), rd * sin(a)), .5, dot);
    }
    canvas.drawCircle(Offset.zero, r0, Paint()..color = core);
    canvas.drawCircle(Offset.zero, r0, line..strokeWidth = max(.5, .55 / k));
    final names = months;
    if (names != null && names.length == 12) {
      final style = TextStyle(
        fontFamily: PixiText.display,
        fontSize: 5.4,
        letterSpacing: .7,
        color: ink,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
      );
      for (var m = 0; m < 12; m++) {
        _arcText(canvas, names[m], r1 + 5, MosaicGeo.startAngle + (m + .5) * MosaicGeo.wedge, style);
      }
    }
  }

  void _numbers(Canvas canvas) {
    TextStyle st(Color c) => TextStyle(
          fontFamily: PixiText.body,
          fontSize: 3.1,
          height: 1,
          color: c,
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation('wght', 700)],
        );
    final dark = st(ink.withValues(alpha: .6)), light = st(Colors.white.withValues(alpha: .92));
    // on the light shade white gets lost: the habit colour, darkened
    final faint = st(on.first.mix(ink, .5));
    var day = 0, m = 0;
    for (var i = 0; i < geo.cells.length; i++) {
      if (i == geo.monthStart[m + 1]) {
        m++;
        day = 0;
      }
      day++;
      if (geo.cells[i].length < 3) continue;
      final onCell = i < states.length && states[i] > 0;
      final tp = TextPainter(text: TextSpan(text: '$day', style: onCell ? (_light(i) == 1 ? faint : light) : dark), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, geo.centres[i] - Offset(tp.width / 2, tp.height / 2));
    }
  }

  /// Text centred at [centerAngle] along a circle, tops facing outwards.
  void _arcText(Canvas canvas, String text, double r, double centerAngle, TextStyle style) {
    final painters = <TextPainter>[];
    var total = 0.0;
    for (final ch in text.characters) {
      final tp = TextPainter(text: TextSpan(text: ch, style: style), textDirection: TextDirection.ltr)..layout();
      painters.add(tp);
      total += tp.width;
    }
    var a = centerAngle - total / r / 2;
    for (final tp in painters) {
      final half = tp.width / 2 / r, mid = a + half;
      canvas.save();
      canvas.translate(r * cos(mid), r * sin(mid));
      canvas.rotate(mid + pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      a += half * 2;
    }
  }

  @override
  bool shouldRepaint(covariant _MosaicPainter old) =>
      old.geo != geo ||
      !listEquals(old.states, states) ||
      !listEquals(old.on, on) ||
      !listEquals(old.strength, strength) ||
      !listEquals(old.shades, shades) ||
      old.off != off ||
      old.ink != ink ||
      old.neutral != neutral ||
      old.poster != poster ||
      old.numbers != numbers ||
      old.selected != selected ||
      old.core != core ||
      !listEquals(old.months, months);
}

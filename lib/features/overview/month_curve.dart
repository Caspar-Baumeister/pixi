import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';

/// "Done per month": twelve points, a smooth line over a soft area in the
/// habit's colour. Draws itself in on the first build (and again when the
/// numbers change); a tap or a drag reads the value of a month.
class MonthCurve extends StatefulWidget {
  const MonthCurve({
    super.key,
    required this.title,
    required this.values,
    required this.color,
    required this.initials,
    required this.monthNames,
    required this.readout,
    this.lastMonth = 11,
    this.markMonth,
    this.height = 132,
  });

  final String title;

  /// One value per month, January first.
  final List<int> values;
  final Color color;

  /// One letter per month for the axis, and the full names for the readout.
  final List<String> initials, monthNames;

  /// What stands next to the month's name: "27 days", "143 check marks, 86%".
  final String Function(int month) readout;

  /// Last month that has happened (0..11); the line ends there.
  final int lastMonth;

  /// The running month, marked on the axis. Null in a year that is over.
  final int? markMonth;
  final double height;

  @override
  State<MonthCurve> createState() => _MonthCurveState();
}

class _MonthCurveState extends State<MonthCurve> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  /// Month picked by hand; without one the readout shows [_resting].
  int? _picked;

  /// The running month, or the best one of a year that is over.
  int get _resting {
    final mark = widget.markMonth;
    if (mark != null) return mark;
    var b = 0;
    for (var i = 1; i <= widget.lastMonth; i++) {
      if (widget.values[i] > widget.values[b]) b = i;
    }
    return b;
  }

  @override
  void didUpdateWidget(MonthCurve old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.values, widget.values) || old.lastMonth != widget.lastMonth) {
      _picked = null;
      _c.forward(from: .25);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _pick(double x, double width) {
    final m = ((x - _CurvePainter.padX) / ((width - 2 * _CurvePainter.padX) / 11)).round().clamp(0, widget.lastMonth);
    if (m == (_picked ?? _resting) && _picked != null) return;
    HapticFeedback.selectionClick();
    setState(() => _picked = m);
  }

  @override
  Widget build(BuildContext context) {
    final sel = (_picked ?? _resting).clamp(0, widget.lastMonth);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // side by side; on a narrow screen the month's value takes its own line
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 14, runSpacing: 3, children: [
        Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15, 700)),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Text(widget.monthNames[sel], style: PixiText.w(12.5, 700)),
          const SizedBox(width: 6),
          Text(widget.readout(sel), style: PixiText.label(size: 12.5)),
        ]),
      ]),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, box) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _pick(d.localPosition.dx, box.maxWidth),
          onHorizontalDragStart: (d) => _pick(d.localPosition.dx, box.maxWidth),
          onHorizontalDragUpdate: (d) => _pick(d.localPosition.dx, box.maxWidth),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              size: Size(box.maxWidth, widget.height),
              painter: _CurvePainter(
                values: widget.values,
                color: widget.color,
                initials: widget.initials,
                lastMonth: widget.lastMonth,
                markMonth: widget.markMonth,
                selected: sel,
                t: Curves.easeOutCubic.transform(_c.value),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter({required this.values, required this.color, required this.initials, required this.lastMonth, required this.markMonth, required this.selected, required this.t});

  final List<int> values;
  final Color color;
  final List<String> initials;
  final int lastMonth, selected;
  final int? markMonth;

  /// 0..1, how far the curve has drawn itself in.
  final double t;

  static const double padX = 12, padTop = 12, axis = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width - 2 * padX, bottom = size.height - axis, h = bottom - padTop, step = w / 11;
    var top = 1;
    for (var i = 0; i <= lastMonth; i++) {
      top = max(top, values[i]);
    }
    double x(int i) => padX + i * step;
    double y(int i) => bottom - h * values[i] / top;

    // ground: the base line and two quiet guides
    final guide = Paint()
      ..color = PixiColors.line
      ..strokeWidth = 1;
    canvas.drawLine(Offset(padX, bottom), Offset(size.width - padX, bottom), guide);
    for (final f in const [.5, 1.0]) {
      final gy = bottom - h * f;
      for (var gx = padX; gx < size.width - padX; gx += 7) {
        canvas.drawLine(Offset(gx, gy), Offset(min(gx + 2.5, size.width - padX), gy), guide);
      }
    }

    // months still to come
    final later = Paint()..color = PixiColors.dim;
    for (var i = lastMonth + 1; i < 12; i++) {
      canvas.drawCircle(Offset(x(i), bottom), 2, later);
    }

    // the curve, revealed from the left. The running month is not over:
    // its stretch is dashed and lighter, so a young month never reads as a drop.
    final pts = [for (var i = 0; i <= lastMonth; i++) Offset(x(i), y(i))];
    final open = markMonth == lastMonth && lastMonth > 0, segs = _smooth(pts), solid = open ? segs.length - 1 : segs.length;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    Path part(int from, int to, {bool closed = false}) {
      final path = Path()..moveTo(pts[from].dx, closed ? bottom : pts[from].dy);
      if (closed) path.lineTo(pts[from].dx, pts[from].dy);
      for (var i = from; i < to; i++) {
        path.cubicTo(segs[i][0].dx, segs[i][0].dy, segs[i][1].dx, segs[i][1].dy, pts[i + 1].dx, pts[i + 1].dy);
      }
      if (closed) {
        path
          ..lineTo(pts[to].dx, bottom)
          ..close();
      }
      return path;
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, padX + w * t + 1, size.height));
    if (solid > 0) {
      canvas.drawPath(part(0, solid, closed: true), Paint()..color = color.withValues(alpha: .16));
      canvas.drawPath(part(0, solid), stroke);
    }
    if (open) {
      canvas.drawPath(part(solid, solid + 1, closed: true), Paint()..color = color.withValues(alpha: .07));
      for (final m in part(solid, solid + 1).computeMetrics()) {
        for (var d = 5.0; d < m.length; d += 9) {
          canvas.drawPath(m.extractPath(d, min(d + 4, m.length)), stroke..color = color.withValues(alpha: .7));
        }
      }
    }
    canvas.restore();

    // the picked month: a hairline and a dot
    final shown = t >= .98 || x(selected) <= padX + w * t;
    if (shown) {
      final p = pts[selected];
      canvas.drawLine(Offset(p.dx, padTop - 6), Offset(p.dx, bottom), Paint()..color = color.withValues(alpha: .35)..strokeWidth = 1.2);
      canvas.drawCircle(p, 6.5, Paint()..color = PixiColors.card);
      canvas.drawCircle(p, 4.5, Paint()..color = color);
      // still open: a ring instead of a dot
      if (open && selected == lastMonth) canvas.drawCircle(p, 2.2, Paint()..color = PixiColors.card);
    }

    // axis: month initials, the running month in ink
    for (var i = 0; i < 12; i++) {
      final strong = i == selected, now = i == markMonth;
      final tp = TextPainter(
        text: TextSpan(text: initials[i], style: PixiText.w(11.5, strong || now ? 800 : 600, color: strong ? PixiColors.ink : (i > lastMonth ? PixiColors.faint : PixiColors.muted))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x(i) - tp.width / 2, bottom + 7));
      if (now) canvas.drawCircle(Offset(x(i), size.height - 1.5), 1.6, Paint()..color = color);
    }
  }

  /// A smooth line through [p] that never swings past its points (monotone
  /// cubic), so a month with nothing stays on the base line. Per stretch
  /// between two points: the two control points of its curve.
  static List<List<Offset>> _smooth(List<Offset> p) {
    final n = p.length;
    if (n < 2) return const [];
    final d = [for (var i = 0; i < n - 1; i++) (p[i + 1].dy - p[i].dy) / (p[i + 1].dx - p[i].dx)];
    final m = List<double>.filled(n, 0);
    m[0] = d[0];
    m[n - 1] = d[n - 2];
    for (var i = 1; i < n - 1; i++) {
      m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
    }
    for (var i = 0; i < n - 1; i++) {
      if (d[i] == 0) {
        m[i] = 0;
        m[i + 1] = 0;
        continue;
      }
      final a = m[i] / d[i], b = m[i + 1] / d[i], s = a * a + b * b;
      if (s > 9) {
        final k = 3 / sqrt(s);
        m[i] = k * a * d[i];
        m[i + 1] = k * b * d[i];
      }
    }
    return [
      for (var i = 0; i < n - 1; i++)
        [
          Offset(p[i].dx + (p[i + 1].dx - p[i].dx) / 3, p[i].dy + m[i] * (p[i + 1].dx - p[i].dx) / 3),
          Offset(p[i + 1].dx - (p[i + 1].dx - p[i].dx) / 3, p[i + 1].dy - m[i + 1] * (p[i + 1].dx - p[i].dx) / 3),
        ],
    ];
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) =>
      old.t != t || old.selected != selected || old.color != color || old.lastMonth != lastMonth || old.markMonth != markMonth || !listEquals(old.values, values) || !listEquals(old.initials, initials);
}

// Renders the app icon and the launch mark: flutter test tool/icon/render_icon_test.dart
// Output: build/icon/*.png (1024 px).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/widgets/year_mosaic.dart';

const _year = 2026;

List<int> _byMonth(int k) => [for (var i = 0; i < Dates.daysInYear(_year); i++) 1 + (Dates.fromDayOfYear(_year, i).month - 1) % k];

Widget _check(Color bg, Color fg, double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: CustomPaint(painter: _CheckPainter(fg)),
    );

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final p = Path()
      ..moveTo(w * .30, w * .52)
      ..lineTo(w * .44, w * .66)
      ..lineTo(w * .71, w * .37);
    canvas.drawPath(p, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = w * .1..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void main() {
  final key = GlobalKey();
  const pink = Color(0xFFD7739A), paper = PixiColors.paper;
  final warm = [PixiColors.habit[0], PixiColors.habit[1], PixiColors.habit[2], PixiColors.habit[3]];
  final variants = <String, Widget>{
    // the app icon: the months run through the warm habit colours, the tick sits in the middle
    'icon': ColoredBox(color: paper, child: Center(child: YearMosaic(year: _year, states: _byMonth(4), color: pink, levels: warm, size: 840, r0: 42, r1: 98, ground: paper, core: paper, center: _check(PixiColors.ink, Colors.white, 262)))),
    // launch screen mark: the same circle, transparent ground comes from the storyboard colour
    'launch': ColoredBox(color: paper, child: Center(child: YearMosaic(year: _year, states: _byMonth(4), color: pink, levels: warm, size: 560, r0: 42, r1: 98, ground: paper, core: paper))),
  };

  for (final e in variants.entries) {
    testWidgets('icon ${e.key}', (tester) async {
      tester.view.physicalSize = const Size(1024, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: RepaintBoundary(key: key, child: e.value)));
      await tester.runAsync(() async {
        final image = await (key.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/icon/${e.key}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    });
  }
}

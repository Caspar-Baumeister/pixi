import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/widgets/pixi_cat.dart';
import 'package:rive/rive.dart' as rive;

/// Every cat must ship as a Rive file that the runtime can decode and play,
/// plus a still and a wheel badge.
void main() {
  test('every cat has its three files', () {
    for (final a in CatAnims.all.values) {
      expect(a.isRive, isTrue, reason: '${a.id} is not a Rive cat');
      expect(io.File(a.file!).existsSync(), isTrue, reason: a.file);
      expect(io.File(a.still!).existsSync(), isTrue, reason: a.still);
      expect(io.File(a.badge).existsSync(), isTrue, reason: a.badge);
    }
  });

  testWidgets('every cat file decodes and advances', (tester) async {
    bool? ok;
    try {
      ok = await tester.runAsync(() => rive.RiveNative.init());
    } catch (_) {
      ok = false;
    }
    tester.takeException();
    if (ok != true) {
      markTestSkipped('rive_native library not available on this machine (dart run rive_native:setup --platform macos)');
      return;
    }
    for (final a in CatAnims.all.values) {
      final bytes = io.File(a.file!).readAsBytesSync();
      final file = await tester.runAsync(() => rive.File.decode(bytes, riveFactory: rive.Factory.flutter));
      expect(file, isNotNull, reason: '${a.id} did not decode');
      final controller = rive.RiveWidgetController(file!);
      expect(controller.artboard.width, 400);
      // three seconds of animation in steps of a frame
      for (var i = 0; i < 90; i++) {
        controller.advance(1 / 30);
      }
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: ValueKey(a.id),
            child: SizedBox(width: 200, height: 200, child: ColoredBox(color: const Color(0xFFFAF9F6), child: rive.RiveWidget(controller: controller, fit: rive.Fit.contain))),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 33));
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    }
  });
}

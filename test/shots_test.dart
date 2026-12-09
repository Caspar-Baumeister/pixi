// Renders the screens with demo data to build/shots/*.png. Not a real test:
// it only has to run through. Look at the pictures.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/stats.dart';
import 'package:pixi/core/strings.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/widgets/ui.dart';
import 'package:pixi/widgets/year_mosaic.dart';

import 'shot_util.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('circle', (tester) async {
    final data = Demo.data(today: kShotToday), h = data.habits[0];
    final st = yearStates(h, data.doneOf(h.id), 2026, today: kShotToday);
    await shot(
      tester,
      'circle',
      Builder(builder: (context) {
        return Scaffold(
          body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              YearMosaic.poster(year: 2026, states: st, color: Color(h.color), months: S.of(context).monthsUpper, ground: PixiColors.paper, center: Text('23', style: PixiText.heavy(36))),
              const SizedBox(height: 30),
              PCard(child: YearMosaic(year: 2026, states: st, color: Color(h.color), center: Tick(done: true, color: Color(h.color)))),
              const SizedBox(height: 20),
              const RoundBtn('sliders'),
              Text('${Dates.dayOfYear(kShotToday)}'),
            ]),
          ),
        );
      }),
    );
  });
}

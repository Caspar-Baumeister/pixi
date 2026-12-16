import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/icons.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../models/habit.dart';
import 'ui.dart';

/// The shade of a done day of [level] (1 light, 2 medium, 3 full) on [ground].
Color levelShade(Color color, int level, [Color? ground]) => PixiColors.level(color, level, color.tint(.15, ground));

/// "Less ▢▢▢ More": what the shades of a circle mean.
class LevelLegend extends StatelessWidget {
  const LevelLegend({super.key, required this.color, this.ground});
  final Color color;

  /// The screen behind the cards when null.
  final Color? ground;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), style = PixiText.label(size: 12);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(s.t('less'), style: style),
      const SizedBox(width: 7),
      for (var l = 1; l <= 3; l++)
        Container(
          width: 11,
          height: 11,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(color: levelShade(color, l, ground ?? PixiColors.paper), borderRadius: BorderRadius.circular(3.5)),
        ),
      const SizedBox(width: 7),
      Text(s.t('more'), style: style),
    ]);
  }
}

/// Three steps in a row, light to full, each with its shade. Picking one
/// marks the day done that strongly. [level] 0 (not done) selects none.
class LevelSteps extends StatelessWidget {
  const LevelSteps({super.key, required this.level, required this.color, required this.onChanged});
  final int level;
  final Color color;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Row(children: [
      for (var l = 1; l <= 3; l++) ...[
        if (l > 1) const SizedBox(width: 6),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(l),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              height: 38,
              decoration: BoxDecoration(
                color: PixiColors.card,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: l == level ? PixiColors.ink : PixiColors.line, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 13, height: 13, decoration: BoxDecoration(color: levelShade(color, l), borderRadius: BorderRadius.circular(4.5))),
                const SizedBox(width: 6),
                Flexible(child: Text(s.t('level_$l'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(13.5, 700, color: l == level ? PixiColors.ink : PixiColors.muted))),
              ]),
            ),
          ),
        ),
      ],
    ]);
  }
}

/// "How much?": opens on a long press on a check button. The three levels as
/// swatches in rising shade, and "Not done".
class LevelSheet extends StatelessWidget {
  const LevelSheet({super.key, required this.habit, required this.level});
  final Habit habit;

  /// What the day is now: 0 not done, 1 light, 2 medium, 3 full.
  final int level;

  /// Returns the level that was picked (0 for "Not done"), or null when the
  /// sheet was closed without a choice.
  static Future<int?> show(BuildContext context, {required Habit habit, required int level}) => showModalBottomSheet<int>(
        context: context,
        useSafeArea: true,
        backgroundColor: PixiColors.card,
        barrierColor: PixiColors.barrier,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        builder: (_) => LevelSheet(habit: habit, level: level),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), c = PixiColors.hue(habit.color), none = level == 0;
    void pick(int l) {
      l > 0 ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
      Navigator.of(context).pop(l);
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 12 + MediaQuery.of(context).padding.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SheetGrab(),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('level_q'), style: PixiText.w(20, 800, spacing: -.3)),
              Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 13.5)),
            ]),
          ),
          PixiIcon(habit.icon, size: 22, color: c),
        ]),
        const SizedBox(height: 18),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var l = 1; l <= 3; l++) ...[
            if (l > 1) const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => pick(l),
                child: Column(children: [
                  Container(
                    height: 64,
                    decoration: BoxDecoration(
                      color: levelShade(c, l),
                      borderRadius: BorderRadius.circular(20),
                      // the same ring as the selected day of the calendar
                      boxShadow: l == level ? [BoxShadow(color: PixiColors.ink, spreadRadius: 4), BoxShadow(color: PixiColors.card, spreadRadius: 2)] : null,
                    ),
                    alignment: Alignment.center,
                    child: l == level ? PixiIcon('check', size: 22, stroke: 2.8, color: l == 1 ? c : Colors.white) : null,
                  ),
                  const SizedBox(height: 9),
                  Text(s.t('level_$l'), style: PixiText.w(14.5, 700, color: l == level ? PixiColors.ink : PixiColors.inkSoft)),
                ]),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 16),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => pick(0),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: PixiColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: none ? PixiColors.ink : PixiColors.line, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(s.t('not_done'), style: PixiText.w(15, 700, color: none ? PixiColors.ink : PixiColors.muted)),
          ),
        ),
      ]),
    );
  }
}

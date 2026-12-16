import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/icons.dart';
import '../core/theme.dart';
import 'week_grid.dart';

/// The check button as a rounded square, for the cards and the table. A tap
/// sets or removes the check mark, a long press asks how strongly.
class TickTile extends StatelessWidget {
  const TickTile({super.key, required this.look, required this.color, this.size = 42, this.today = false, this.slip = false, this.quit = false, this.hint = true, this.label, this.onTap, this.onLongPress});

  final DayLook look;
  final Color color;
  final double size;

  /// Draws the ink outline that marks today in the table.
  final bool today;

  /// A quit habit's day with a slip: a small cross instead of the check.
  final bool slip, quit;

  /// Shows the pale check on an open day.
  final bool hint;

  /// For the screen reader.
  final String? label;
  final VoidCallback? onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final done = look.index >= DayLook.light.index;
    return Semantics(
      button: onTap != null,
      checked: done,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null
            ? null
            : () {
                // a slip is noted softly, without the thump of a check mark
                done ? HapticFeedback.selectionClick() : (quit ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact());
                onTap!();
              },
        onLongPress: onLongPress == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onLongPress!();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(color: slip ? PixiColors.soft : dayColor(look, color), borderRadius: BorderRadius.circular(size * .3)),
          foregroundDecoration: today ? BoxDecoration(border: Border.all(color: PixiColors.ink, width: 1.8), borderRadius: BorderRadius.circular(size * .3)) : null,
          alignment: Alignment.center,
          child: slip
              ? PixiIcon('x', size: size * .4, stroke: 2.6, color: PixiColors.muted)
              : (done || hint)
                  // on the light shade a white check would get lost
                  ? PixiIcon('check', size: size * .5, stroke: 2.8, color: !done ? color.withValues(alpha: .4) : (look == DayLook.light ? color : Colors.white))
                  : null,
        ),
      ),
    );
  }
}

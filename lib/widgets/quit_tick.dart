import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/icons.dart';
import '../core/theme.dart';

/// The button in the middle of a quit habit's circle. Today is clean until
/// something else is said: filled in the habit colour, like a done day. A
/// tap notes a slip, a quiet outlined button with a small cross and no
/// warning colour; another tap takes it back.
class QuitTick extends StatelessWidget {
  const QuitTick({super.key, required this.clean, required this.color, this.size = 40, this.onTap, this.border = 2.5});

  final bool clean;
  final Color color;
  final double size, border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null
          ? null
          : () {
              // a slip is noted softly, without the thump of a check mark
              clean ? HapticFeedback.lightImpact() : HapticFeedback.selectionClick();
              onTap!();
            },
      child: Padding(
        // a larger touch target than the visible button
        padding: EdgeInsets.all(onTap == null ? 0 : 6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: clean ? color : PixiColors.card,
            border: Border.all(color: clean ? color : PixiColors.faint, width: border),
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: clean
                ? PixiIcon('check', key: const ValueKey('clean'), size: size * .45, stroke: 2.8, color: Colors.white)
                : PixiIcon('x', key: const ValueKey('slip'), size: size * .36, stroke: 2.6, color: PixiColors.muted),
          ),
        ),
      ),
    );
  }
}

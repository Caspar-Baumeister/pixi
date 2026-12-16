import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/icons.dart';
import '../core/theme.dart';

/// Round white button with a line icon (top bars).
class RoundBtn extends StatelessWidget {
  const RoundBtn(this.icon, {super.key, this.onTap, this.dark = false, this.size = 40, this.stroke = 2, this.iconSize = 20, this.soft = false});

  final String icon;
  final VoidCallback? onTap;
  final bool dark;
  final bool soft;
  final double size, stroke, iconSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? PixiColors.ink : (soft ? PixiColors.soft : PixiColors.card),
          boxShadow: dark || soft ? null : kCardShadow,
        ),
        alignment: Alignment.center,
        child: PixiIcon(icon, size: iconSize, stroke: stroke, color: dark ? PixiColors.onInk : (soft ? PixiColors.muted : PixiColors.ink)),
      ),
    );
  }
}

/// White card with the soft shadow.
class PCard extends StatelessWidget {
  const PCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.radius = 24, this.margin, this.color, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  /// A plain card when null.
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(color: color ?? PixiColors.card, borderRadius: BorderRadius.circular(radius), boxShadow: kCardShadow),
      child: child,
    );
    return onTap == null ? box : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: box);
  }
}

/// The check button in the middle of a year circle. A tap sets or removes
/// the check mark, a long press asks how strongly the day was done.
class Tick extends StatelessWidget {
  const Tick({super.key, required this.done, required this.color, this.size = 40, this.onTap, this.onLongPress, this.border = 2.5, this.level});

  final bool done;
  final Color color;
  final double size, border;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// How strongly the day was done: 1 light, 2 medium, anything else full.
  /// The button is filled in that shade.
  final int? level;

  @override
  Widget build(BuildContext context) {
    final l = !done ? 0 : (level == 1 || level == 2 ? level! : 3);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null
          ? null
          : () {
              done ? HapticFeedback.selectionClick() : HapticFeedback.mediumImpact();
              onTap!();
            },
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: Padding(
        // a larger touch target than the visible button
        padding: EdgeInsets.all(onTap == null ? 0 : 6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? PixiColors.level(color, l, color.tint(.15)) : PixiColors.card,
            border: Border.all(color: color, width: border),
          ),
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: done ? 1 : .85,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            // on the light shade a white check would get lost
            child: PixiIcon('check', size: size * .45, stroke: size > 40 ? size * .07 : 2.8, color: done ? (l == 1 ? color : Colors.white) : color.withValues(alpha: .35)),
          ),
        ),
      ),
    );
  }
}

/// Segmented control.
class Seg extends StatelessWidget {
  const Seg({super.key, required this.options, required this.index, required this.onChanged, this.icons, this.padding = 10});

  final List<String> options;

  /// One icon per option, in front of its text.
  final List<String>? icons;
  final double padding;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: PixiColors.line, borderRadius: BorderRadius.circular(15)),
      child: Row(children: [
        for (var i = 0; i < options.length; i++)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(i);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: EdgeInsets.symmetric(vertical: padding),
                decoration: BoxDecoration(color: i == index ? PixiColors.raised : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icons != null) ...[PixiIcon(icons![i], size: 16, stroke: 2, color: i == index ? PixiColors.ink : PixiColors.muted), const SizedBox(width: 7)],
                  Flexible(child: Text(options[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14.5, 600, color: i == index ? PixiColors.ink : PixiColors.muted))),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

class PToggle extends StatelessWidget {
  const PToggle({super.key, required this.value, required this.color, this.onChanged});

  final bool value;
  final Color color;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onChanged!(!value);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 48,
        height: 29,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: value ? color : PixiColors.faint.withValues(alpha: .6), borderRadius: BorderRadius.circular(15)),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(width: 23, height: 23, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
        ),
      ),
    );
  }
}

/// Large filled button.
class PrimaryBtn extends StatelessWidget {
  const PrimaryBtn({super.key, required this.label, required this.color, this.onTap, this.icon, this.ghost = false, this.height = 56});

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final String? icon;

  /// White with dark text instead of filled.
  final bool ghost;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fg = ghost ? PixiColors.ink : (color == PixiColors.ink ? PixiColors.onInk : Colors.white);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.lightImpact();
              onTap!();
            },
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Container(
          height: height,
          decoration: BoxDecoration(color: ghost ? PixiColors.card : color, borderRadius: BorderRadius.circular(20), boxShadow: ghost ? kCardShadow : null),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[PixiIcon(icon!, size: 19, stroke: 2, color: fg), const SizedBox(width: 8)],
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.button(color: fg))),
          ]),
        ),
      ),
    );
  }
}

/// Top bar of a pushed screen: back, centred title, optional action.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, this.leading, this.trailing, this.close = false});

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final bool close;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(children: [
          leading ?? RoundBtn(close ? 'x' : 'back', stroke: close ? 2 : 2.2, onTap: () => Navigator.of(context).maybePop()),
          Expanded(child: Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title())),
          trailing ?? const SizedBox(width: 40),
        ]),
      ),
    );
  }
}

/// Three (or two) number tiles in a row.
class StatTiles extends StatelessWidget {
  const StatTiles(this.items, {super.key});

  /// value, label
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: PCard(
              radius: 20,
              padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(items[i].$1, style: PixiText.heavy(24))),
                const SizedBox(height: 3),
                Text(items[i].$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}

class SheetGrab extends StatelessWidget {
  const SheetGrab({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 40,
          height: 5,
          margin: const EdgeInsets.only(top: 10, bottom: 10),
          decoration: BoxDecoration(color: PixiColors.dark ? PixiColors.faint : const Color(0xFFD9D0C4), borderRadius: BorderRadius.circular(3)),
        ),
      );
}

/// Small square with an icon on a soft ground (settings rows, form rows).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.color, this.ground, this.size = 36, this.radius = 12, this.iconSize = 18});

  final String icon;
  final Color? color, ground;
  final double size, radius, iconSize;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: ground ?? PixiColors.soft, borderRadius: BorderRadius.circular(radius)),
        alignment: Alignment.center,
        child: PixiIcon(icon, size: iconSize, stroke: 1.7, color: color),
      );
}

/// Uppercase section label of forms.
class CapsLabel extends StatelessWidget {
  const CapsLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
        child: Text(text.toUpperCase(), style: PixiText.caps()),
      );
}

void showPixiSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text, style: PixiText.body1(color: PixiColors.onInk, size: 14)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: PixiColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      duration: const Duration(seconds: 2),
    ));
}

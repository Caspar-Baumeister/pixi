import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../services/analytics.dart';
import '../../services/review_service.dart';
import '../../services/support_service.dart';
import '../../widgets/ui.dart';

enum FeedbackKind { streak }

/// Small, friendly question, shown once after the first three-day streak.
/// "Good" leads to Apple's rating sheet, anything else to a short mail to the
/// developer.
class FeedbackSheet extends ConsumerStatefulWidget {
  const FeedbackSheet({super.key, required this.kind});
  final FeedbackKind kind;

  static Future<void> show(BuildContext context, {required FeedbackKind kind}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PixiColors.paper,
      builder: (_) => FeedbackSheet(kind: kind),
    );
  }

  @override
  ConsumerState<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<FeedbackSheet> {
  /// 0 not really, 1 so-so, 2 good.
  int? _rating;
  String _choice = 'dismissed';

  @override
  void initState() {
    super.initState();
    Analytics.instance.track('review_ask_shown', {'kind': widget.kind.name});
  }

  @override
  void dispose() {
    Analytics.instance.track('review_ask_answered', {'choice': _choice});
    super.dispose();
  }

  void _act() {
    final r = _rating;
    if (r == null) return;
    _choice = const ['bad', 'meh', 'good'][r];
    final s = S.of(context), messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop();
    if (r == 2) {
      ReviewService.ask();
      return;
    }
    SupportService.sendFeedback(source: 'review_ask', body: 'How Pixi is going: ${r == 0 ? 'not really' : 'so-so'}\n\n');
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(s.t('fb_thanks'), style: PixiText.body1(color: Colors.white, size: 14)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: PixiColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), accent = ref.watch(accentProvider), r = _rating;
    const colors = [3, 0, 4]; // plum, amber, teal
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 10 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SheetGrab(),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(s.t('fb_${widget.kind.name}_title'), style: PixiText.serif(26)),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(s.t('fb_${widget.kind.name}_sub'), style: PixiText.w(15, 500, color: PixiColors.inkSoft, height: 1.38)),
        ),
        const SizedBox(height: 20),
        Row(children: [
          for (final (i, key) in const ['fb_bad', 'fb_meh', 'fb_good'].indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _Choice(
                mood: i,
                label: s.t(key),
                color: PixiColors.habit[colors[i]],
                selected: r == i,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _rating = i);
                },
              ),
            ),
          ],
        ]),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          // nothing to press before there is an answer
          child: r == null
              ? const SizedBox(width: double.infinity, height: 8)
              : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 16, 6, 18),
                    child: Text(s.t(r == 2 ? 'fb_good_note' : 'fb_tell'), textAlign: TextAlign.center, style: PixiText.label(size: 14, color: PixiColors.inkSoft)),
                  ),
                  PrimaryBtn(label: s.t(r == 2 ? 'fb_rate' : 'fb_send'), color: accent, onTap: _act),
                ]),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            _choice = 'later';
            Navigator.of(context).pop();
          },
          child: Container(
            height: 46,
            alignment: Alignment.center,
            child: Text(s.t('fb_later'), style: PixiText.w(15.5, 700, color: PixiColors.inkSoft)),
          ),
        ),
      ]),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.mood, required this.label, required this.color, required this.selected, required this.onTap});
  final int mood;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        height: 96,
        decoration: BoxDecoration(
          color: selected ? color.tint(.11) : PixiColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? color : Colors.transparent, width: 1.8),
          boxShadow: selected ? null : kCardShadow,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedScale(
            scale: selected ? 1.12 : 1,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: CustomPaint(size: const Size.square(36), painter: _FacePainter(mood, color, selected)),
          ),
          const SizedBox(height: 9),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14, 700, color: selected ? PixiColors.ink : PixiColors.inkSoft)),
        ]),
      ),
    );
  }
}

/// A drawn face: mouth down, straight or up.
class _FacePainter extends CustomPainter {
  _FacePainter(this.mood, this.color, this.filled);
  final int mood;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2 - 1.2, u = size.width / 36;
    canvas.drawCircle(c, r, Paint()..color = filled ? color : color.tint(.16));
    final ink = filled ? Colors.white : color;
    final dot = Paint()..color = ink;
    canvas.drawCircle(c + Offset(-5.6 * u, -3.4 * u), 1.7 * u, dot);
    canvas.drawCircle(c + Offset(5.6 * u, -3.4 * u), 1.7 * u, dot);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3 * u
      ..strokeCap = StrokeCap.round;
    final y = c.dy + 6.2 * u;
    switch (mood) {
      case 0:
        canvas.drawArc(Rect.fromCenter(center: Offset(c.dx, y + 4.2 * u), width: 13 * u, height: 9 * u), pi * 1.14, pi * .72, false, line);
      case 1:
        canvas.drawLine(Offset(c.dx - 5.4 * u, y), Offset(c.dx + 5.4 * u, y), line);
      default:
        canvas.drawArc(Rect.fromCenter(center: Offset(c.dx, y - 3.6 * u), width: 14 * u, height: 10 * u), pi * .14, pi * .72, false, line);
    }
  }

  @override
  bool shouldRepaint(covariant _FacePainter old) => old.mood != mood || old.color != color || old.filled != filled;
}

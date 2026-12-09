import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/stats_more.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../widgets/ui.dart';
import 'review_cards.dart';
import 'review_story.dart';

/// The way into the year in review: "Your 2026 in Pixi". A yellow card on
/// the statistics screen, a slim row ([compact]) on the share screen. Shows
/// nothing for a year without a single check mark.
class ReviewEntry extends ConsumerWidget {
  const ReviewEntry({super.key, required this.year, this.compact = false, this.margin = EdgeInsets.zero});

  final int year;
  final bool compact;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), data = ref.watch(appProvider), today = ref.watch(todayProvider);
    final review = yearReview(data, year, today: today);
    if (!review.hasData) return const SizedBox.shrink();
    void open() {
      HapticFeedback.lightImpact();
      ReviewStory.open(context, year);
    }

    final title = s.t('rv_title', {'year': '$year'});
    if (compact) {
      return PCard(
        margin: margin,
        radius: 18,
        padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
        onTap: open,
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: kReviewYellow, borderRadius: BorderRadius.circular(13)),
            alignment: Alignment.center,
            child: MixedCircle(review: review, data: data, size: 30, poster: false, ground: kReviewYellow),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15, 600)),
              Text(s.t('rv_eyebrow'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5)),
            ]),
          ),
          const PixiIcon('fwd', size: 15, stroke: 2.2, color: PixiColors.faint),
        ]),
      );
    }
    return PCard(
      margin: margin,
      color: kReviewYellow,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      onTap: open,
      child: Row(children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(color: kReviewCream, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: MixedCircle(review: review, data: data, size: 55, poster: false),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: reviewSerif(21, PixiColors.ink, weight: 640, height: 1.12)),
            const SizedBox(height: 3),
            Text(s.t('rv_entry_sub'), maxLines: 2, overflow: TextOverflow.ellipsis, style: PixiText.w(13, 600, color: PixiColors.ink.withValues(alpha: .72), height: 1.25)),
          ]),
        ),
        const SizedBox(width: 10),
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(color: PixiColors.ink, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: const PixiIcon('fwd', size: 18, stroke: 2.4, color: Colors.white),
        ),
      ]),
    );
  }
}

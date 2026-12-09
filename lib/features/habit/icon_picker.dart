import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/icons.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/ui.dart';

/// Emoji that fit a habit, offered below the emoji field.
const List<String> kEmojiIdeas = [
  '🧘', '🏃‍♀️', '🚶‍♀️', '🏋️‍♀️', '🚴‍♀️', '🏊‍♀️', '💃', '🤸‍♀️', //
  '💧', '🥗', '🍎', '🥑', '🍵', '☕', '💊', '🦷', //
  '😴', '🛏️', '🌙', '☀️', '🌿', '🌸', '🙏', '✨', '🧠', //
  '📚', '✍️', '📝', '🎨', '🎹', '🎧', '💻', '🎯', //
  '🧹', '🧺', '🪴', '💰', '🛒', '💖', '🐶', '🐱', //
  '🧴', '💅', '🛁', '📵', '🚭', '🍷', '🍬', '🍫',
];

/// The icon of a habit in the habit sheet: the current icon, a few
/// suggestions and "More", which opens the [IconPicker].
class IconRow extends StatefulWidget {
  const IconRow({super.key, required this.icon, required this.color, required this.onChanged});

  final String icon;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  State<IconRow> createState() => _IconRowState();
}

class _IconRowState extends State<IconRow> {
  static const double _tile = 43, _gap = 8, _moreMin = 72;

  /// The habit's own icon leads the row, so the selection is in view.
  late List<String> _order = _leadBy(widget.icon);

  static List<String> _leadBy(String icon) => [icon, ...kHabitIcons.where((i) => i != icon)];

  Future<void> _more() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await IconPicker.show(context, icon: widget.icon, color: widget.color);
    if (picked != null && mounted) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    return LayoutBuilder(builder: (context, box) {
      final n = ((box.maxWidth - _moreMin) / (_tile + _gap)).floor().clamp(1, kHabitIcons.length);
      // an icon from the picker that is not among the suggestions takes the lead
      if (!_order.take(n).contains(widget.icon)) _order = _leadBy(widget.icon);
      return SizedBox(
        height: _tile,
        child: Row(children: [
          for (final name in _order.take(n)) ...[
            GestureDetector(
              onTap: () => widget.onChanged(name),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: _tile,
                height: _tile,
                decoration: BoxDecoration(color: name == widget.icon ? c : Colors.white, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: PixiIcon(name, size: 21, color: name == widget.icon ? Colors.white : PixiColors.inkSoft),
              ),
            ),
            const SizedBox(width: _gap),
          ],
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _more,
              child: Container(
                height: _tile,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(child: Text(S.of(context).t('icon_more'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14, 700, color: PixiColors.inkSoft))),
                  const SizedBox(width: 3),
                  const PixiIcon('fwd', size: 13, stroke: 2.4, color: PixiColors.faint),
                ]),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

/// Bottom sheet with all habit icons (search, groups) and the emoji field.
/// Pops with the chosen `Habit.icon` value: an icon key or `emoji:…`.
class IconPicker extends StatefulWidget {
  const IconPicker({super.key, required this.icon, required this.color});

  /// The current choice.
  final String icon;

  /// The habit colour, for the highlight.
  final Color color;

  static Future<String?> show(BuildContext context, {required String icon, required Color color}) => showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        barrierColor: PixiColors.ink.withValues(alpha: .18),
        builder: (_) => IconPicker(icon: icon, color: color),
      );

  @override
  State<IconPicker> createState() => _IconPickerState();
}

class _IconPickerState extends State<IconPicker> {
  late int _tab = isEmojiIcon(widget.icon) ? 1 : 0;
  final _search = TextEditingController();
  late final _emoji = TextEditingController(text: emojiOfIcon(widget.icon) ?? '');
  final _emojiFocus = FocusNode();
  final _scroll = ScrollController();

  /// Empty: all groups.
  String _group = '';

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _emoji.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    _emoji.dispose();
    _emojiFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _pick(String icon) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(icon);
  }

  void _setTab(int i) {
    setState(() => _tab = i);
    if (i == 1) {
      // the keyboard comes up with the tab; the emoji key is one tap away
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _emojiFocus.requestFocus();
      });
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  void _setGroup(String id) {
    HapticFeedback.selectionClick();
    _search.clear();
    setState(() => _group = id);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), mq = MediaQuery.of(context);
    final room = mq.size.height - mq.viewPadding.top - mq.viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: SizedBox(
        height: math.min(mq.size.height * .86, room),
        child: Column(children: [
          const SheetGrab(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 40,
              child: Stack(alignment: Alignment.center, children: [
                Text(s.t('icon_pick_title'), style: PixiText.title()),
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9), child: Text(s.t('cancel'), style: PixiText.w(16, 600, color: PixiColors.muted))),
                  ),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Seg(options: [s.t('icon_tab_icons'), s.t('icon_tab_emoji')], index: _tab, onChanged: _setTab),
          ),
          Expanded(child: _tab == 0 ? _icons(s, mq) : _emojiTab(s, mq)),
        ]),
      ),
    );
  }

  // ---------------------------------------------------------------- icons

  Widget _icons(S s, MediaQueryData mq) {
    final query = _search.text.trim(), searching = query.isNotEmpty;
    final bottom = 20 + mq.padding.bottom;
    final List<Widget> slivers;
    if (searching) {
      final found = searchIcons(query);
      slivers = [
        if (found.isEmpty)
          SliverToBoxAdapter(child: _nothing(s, query))
        else
          SliverPadding(padding: EdgeInsets.fromLTRB(20, 4, 20, bottom), sliver: _grid(found)),
      ];
    } else if (_group.isNotEmpty) {
      final keys = kIconGroups.firstWhere((g) => g.$1 == _group).$2;
      slivers = [SliverPadding(padding: EdgeInsets.fromLTRB(20, 4, 20, bottom), sliver: _grid(keys))];
    } else {
      slivers = [
        for (final g in kIconGroups) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, g == kIconGroups.first ? 2 : 18, 24, 8),
              child: Text(s.t('icon_group_${g.$1}').toUpperCase(), style: PixiText.caps()),
            ),
          ),
          SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: _grid(g.$2)),
        ],
        SliverToBoxAdapter(child: SizedBox(height: bottom)),
      ];
    }
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          height: 46,
          padding: const EdgeInsets.only(left: 14, right: 6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: kCardShadow),
          child: Row(children: [
            const PixiIcon('search', size: 18, stroke: 2, color: PixiColors.muted),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                inputFormatters: [LengthLimitingTextInputFormatter(30)],
                style: PixiText.w(15.5, 600),
                decoration: InputDecoration(isCollapsed: true, border: InputBorder.none, hintText: s.t('icon_search_hint'), hintStyle: PixiText.w(15.5, 500, color: PixiColors.muted)),
              ),
            ),
            if (searching)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _search.clear,
                child: const Padding(padding: EdgeInsets.all(8), child: PixiIcon('x', size: 15, stroke: 2.4, color: PixiColors.muted)),
              ),
          ]),
        ),
      ),
      SizedBox(
        height: 56,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          itemCount: kIconGroups.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 7),
          itemBuilder: (_, i) {
            final id = i == 0 ? '' : kIconGroups[i - 1].$1, on = !searching && id == _group;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _setGroup(id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: on ? PixiColors.ink : Colors.white, borderRadius: BorderRadius.circular(18)),
                alignment: Alignment.center,
                child: Text(s.t(i == 0 ? 'icon_group_all' : 'icon_group_$id'), style: PixiText.w(13.5, 700, color: on ? Colors.white : PixiColors.inkSoft)),
              ),
            );
          },
        ),
      ),
      Expanded(
        child: CustomScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: slivers,
        ),
      ),
    ]);
  }

  Widget _grid(List<String> keys) => SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 46, mainAxisSpacing: 8, crossAxisSpacing: 8),
        delegate: SliverChildBuilderDelegate(
          (_, i) {
            final key = keys[i], on = key == widget.icon;
            return GestureDetector(
              key: ValueKey(key),
              onTap: () => _pick(key),
              child: Container(
                decoration: BoxDecoration(color: on ? widget.color : Colors.white, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: PixiIcon(key, size: 22, color: on ? Colors.white : PixiColors.inkSoft),
              ),
            );
          },
          childCount: keys.length,
        ),
      );

  Widget _nothing(S s, String query) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 36, 32, 20),
        child: Column(children: [
          Text(s.t('icon_none_found', {'q': query}), textAlign: TextAlign.center, style: PixiText.title(size: 16)),
          const SizedBox(height: 6),
          Text(s.t('icon_none_hint'), textAlign: TextAlign.center, style: PixiText.label(size: 14)),
          const SizedBox(height: 18),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _setTab(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: kCardShadow),
              child: Text(s.t('icon_use_emoji'), style: PixiText.w(14.5, 700)),
            ),
          ),
        ]),
      );

  // ---------------------------------------------------------------- emoji

  Widget _emojiTab(S s, MediaQueryData mq) {
    final typed = parseEmoji(_emoji.text), current = emojiOfIcon(widget.icon);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + mq.padding.bottom),
      children: [
        PCard(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(children: [
            GestureDetector(
              onTap: _emojiFocus.requestFocus,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: widget.color.tint(.15), borderRadius: BorderRadius.circular(20)),
                alignment: Alignment.center,
                child: Stack(alignment: Alignment.center, children: [
                  if (typed == null) PixiIcon('smile_plus', size: 26, color: widget.color.withValues(alpha: .55)),
                  TextField(
                    controller: _emoji,
                    focusNode: _emojiFocus,
                    textAlign: TextAlign.center,
                    autocorrect: false,
                    enableSuggestions: false,
                    showCursor: typed == null,
                    cursorColor: widget.color,
                    inputFormatters: [OneEmojiFormatter()],
                    onSubmitted: (_) => typed == null ? null : _pick(emojiIcon(typed)),
                    style: const TextStyle(fontSize: 32, height: 1.2, color: Colors.black, fontFamilyFallback: ['Apple Color Emoji', 'Noto Color Emoji']),
                    decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none),
                  ),
                ]),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('emoji_title'), style: PixiText.w(16, 700)),
                const SizedBox(height: 4),
                Text(s.t('emoji_help'), style: PixiText.label(size: 13.5)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        PrimaryBtn(label: s.t('emoji_use'), color: widget.color, height: 52, onTap: typed == null ? null : () => _pick(emojiIcon(typed))),
        CapsLabel(s.t('emoji_ideas')),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 46, mainAxisSpacing: 8, crossAxisSpacing: 8),
          itemCount: kEmojiIdeas.length,
          itemBuilder: (_, i) {
            final e = kEmojiIdeas[i], on = e == current;
            return GestureDetector(
              onTap: () => _pick(emojiIcon(e)),
              child: Container(
                decoration: BoxDecoration(color: on ? widget.color : Colors.white, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: PixiIcon(emojiIcon(e), size: 24),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Keeps exactly one emoji in a text field: letters and other text are
/// dropped, a newly typed emoji replaces the one before.
class OneEmojiFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final old = parseEmoji(oldValue.text);
    String? keep;
    for (final c in newValue.text.characters) {
      final e = parseEmoji(c);
      // the last emoji that is not the old one; the old one if nothing new came
      if (e != null && (e != old || keep == null)) keep = e;
    }
    final text = keep ?? '';
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

// The habit icon set, the emoji parser and the icon picker. The picture tests
// write build/shots/icons_*.png: look at them, above all the contact sheet.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/icons.dart';
import 'package:pixi/core/strings.dart';
import 'package:pixi/core/strings_icons.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/features/habit/habit_sheet.dart';
import 'package:pixi/features/habit/icon_picker.dart';
import 'package:pixi/features/home/home_screen.dart';
import 'package:pixi/models/habit_templates.dart';

import 'shot_util.dart';

/// The keys of the icons before the Lucide set came in. Habits, templates and
/// the screens of the app reference them.
const _oldKeys = [
  'sun', 'book', 'drop', 'leaf', 'pen', 'moon', 'heart', 'apple', 'lotus', 'smile', 'spark', 'dumbbell', 'check', 'plus', 'x', //
  'sliders', 'gear', 'back', 'fwd', 'down', 'share', 'bell', 'cal', 'flame', 'chart', 'ring', 'list', 'dots', 'edit', 'home', //
  'lock', 'archive', 'import', 'shield', 'star', 'image', 'print', 'clock', 'repeat', 'grid', 'user', 'palette', 'run', 'bike', //
  'cup', 'music', 'brush', 'phone', 'tooth', 'pill', 'coin', 'broom', 'plant', 'bed',
];

/// Icons of the interface that are no habit icons.
const _uiKeys = ['archive', 'import', 'shield', 'share', 'check', 'plus', 'x', 'sliders', 'gear', 'back', 'fwd', 'down', 'dots', 'edit', 'lock', 'list', 'grid', 'print', 'image', 'chart', 'ring', 'repeat', 'search'];

const _pink = Color(0xFFD7739A), _teal = Color(0xFF2A9D94);

/// Opens the picker as a bottom sheet over an empty page, like the habit sheet does.
class _PickerHost extends StatefulWidget {
  const _PickerHost({required this.icon, required this.color, this.sheet});
  final String icon;
  final Color color;
  final Widget? sheet;

  @override
  State<_PickerHost> createState() => _PickerHostState();
}

class _PickerHostState extends State<_PickerHost> {
  String? result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.sheet != null) {
        await showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, barrierColor: PixiColors.ink.withValues(alpha: .18), builder: (_) => widget.sheet!);
        return;
      }
      final r = await IconPicker.show(context, icon: widget.icon, color: widget.color);
      if (mounted) setState(() => result = r);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('result: $result')));
}

/// Lets the vector icons decode (off the fake clock), then writes the picture.
Future<void> settleAndCapture(WidgetTester t, String name, {int rounds = 4}) async {
  debugDisableShadows = false;
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 400));
  }
  await capture(t, name);
  debugDisableShadows = true;
}

/// All icons on one page, group after group, each with its key.
class _ContactSheet extends StatelessWidget {
  const _ContactSheet();

  static const double cellW = 86, cellH = 64, width = 13 * cellW + 48;

  static double get height {
    var h = 70.0;
    for (final g in [...kIconGroups, ('ui', _rest)]) {
      h += 44 + (g.$2.length / 13).ceil() * cellH;
    }
    return h + 20;
  }

  /// What the picker does not show.
  static List<String> get _rest => [for (final k in kIconPaths.keys) if (!kPickerIcons.contains(k)) k];

  @override
  Widget build(BuildContext context) {
    final hand = kHandIconPaths.keys.toSet();
    return Material(
      color: PixiColors.paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pixi habit icons: ${kPickerIcons.length} in ${kIconGroups.length} groups. Dark ground: hand drawn before, white: Lucide.', style: PixiText.title(size: 18)),
          for (final g in [...kIconGroups, ('ui', _rest)]) ...[
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 8),
              child: Text(g.$1 == 'ui' ? 'NOT IN THE PICKER (${g.$2.length})' : '${S(const Locale('en')).t('icon_group_${g.$1}').toUpperCase()}  /  ${S(const Locale('de')).t('icon_group_${g.$1}').toUpperCase()}  (${g.$2.length})', style: PixiText.caps()),
            ),
            Wrap(children: [
              for (final k in g.$2)
                SizedBox(
                  width: cellW,
                  height: cellH,
                  child: Column(children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: hand.contains(k) ? PixiColors.dim : Colors.white, borderRadius: BorderRadius.circular(14)),
                      alignment: Alignment.center,
                      child: PixiIcon(k, size: 28, color: PixiColors.ink),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(k, maxLines: 1, softWrap: false, style: PixiText.w(8.5, 600, color: PixiColors.muted))),
                  ]),
                ),
            ]),
          ],
        ]),
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    await loadFonts();
    // emoji have no glyphs in the app fonts; in the app the system brings them
    final emoji = File('/System/Library/Fonts/Apple Color Emoji.ttc');
    if (emoji.existsSync()) {
      final loader = FontLoader('Apple Color Emoji')..addFont(Future.value(ByteData.view(emoji.readAsBytesSync().buffer)));
      await loader.load();
    }
  });

  group('icon set', () {
    test('is large and in groups', () {
      expect(kPickerIcons.length, greaterThanOrEqualTo(250));
      expect(kIconGroups.length, greaterThanOrEqualTo(12));
      for (final g in kIconGroups) {
        expect(g.$2.length, greaterThanOrEqualTo(20), reason: g.$1);
      }
    });

    test('every icon of the picker has path data', () {
      const shape = r'<(path|circle|ellipse|rect|line|polyline|polygon) [^<>]+/>';
      for (final k in kPickerIcons) {
        final data = kIconPaths[k];
        expect(data, isNotNull, reason: k);
        expect(RegExp('^($shape)+\$').hasMatch(data!), isTrue, reason: k);
      }
      for (final e in kMoreIconPaths.entries) {
        expect(RegExp('^($shape)+\$').hasMatch(e.value), isTrue, reason: e.key);
        expect(e.value.contains('fill') || e.value.contains('stroke'), isFalse, reason: e.key);
      }
    });

    test('all old keys still resolve, with their old drawing', () {
      for (final k in _oldKeys) {
        expect(kIconPaths[k], isNotNull, reason: k);
        expect(kIconPaths[k], kHandIconPaths[k], reason: k);
      }
      expect(kHandIconPaths.length, _oldKeys.length);
      for (final k in kHabitIcons) {
        expect(_oldKeys, contains(k));
        expect(kPickerIcons, contains(k));
      }
      for (final t in kHabitTemplates) {
        expect(kPickerIcons, contains(t.icon), reason: t.key);
      }
      for (final h in Demo.habits()) {
        expect(kPickerIcons, contains(h.icon), reason: h.name);
      }
    });

    test('no key twice', () {
      expect(kPickerIcons.toSet().length, kPickerIcons.length);
      expect(kHandIconPaths.keys.toSet().intersection(kMoreIconPaths.keys.toSet()), isEmpty);
      expect(kIconPaths.length, kHandIconPaths.length + kMoreIconPaths.length);
      final ids = [for (final g in kIconGroups) g.$1];
      expect(ids.toSet().length, ids.length);
    });

    test('interface icons stay out of the picker', () {
      for (final k in _uiKeys) {
        expect(kIconPaths.containsKey(k), isTrue, reason: k);
        expect(kPickerIcons, isNot(contains(k)), reason: k);
      }
    });

    test('every icon has English and German search words', () {
      for (final k in kPickerIcons) {
        final w = kIconWords[k];
        expect(w, isNotNull, reason: k);
        expect(w!.$1.trim(), isNotEmpty, reason: k);
        expect(w.$2.trim(), isNotEmpty, reason: k);
      }
    });

    test('every group has a name in both languages', () {
      for (final id in ['all', for (final g in kIconGroups) g.$1]) {
        expect(iconsEn.containsKey('icon_group_$id'), isTrue, reason: id);
        expect(iconsDe.containsKey('icon_group_$id'), isTrue, reason: id);
      }
    });

    test('the licence of the Lucide icons is among the licences', () async {
      expect(kLucideLicense, contains('ISC License'));
      expect(kLucideLicense, contains('Lucide Icons and Contributors'));
      registerIconLicences();
      final all = await LicenseRegistry.licenses.toList();
      final lucide = all.where((l) => l.packages.contains('Lucide icons')).toList();
      expect(lucide, hasLength(1));
      expect(lucide.single.paragraphs.map((p) => p.text).join('\n'), contains('Permission to use, copy, modify'));
    });
  });

  group('search', () {
    test('finds icons in English and in German', () {
      expect(searchIcons('run').first, 'run');
      expect(searchIcons('laufen').first, 'run');
      expect(searchIcons('wasser').take(3), containsAll(['drop', 'glass_water']));
      expect(searchIcons('water').take(3), containsAll(['drop', 'glass_water']));
      expect(searchIcons('sleep').take(6), containsAll(['moon', 'bed']));
      expect(searchIcons('schlafen').take(6), containsAll(['moon', 'bed']));
      expect(searchIcons('Yoga'), contains('lotus'));
      expect(searchIcons('kaffee').first, 'coffee');
      expect(searchIcons('rauchen').take(2), containsAll(['cigarette', 'cigarette_off']));
      expect(searchIcons('lesen').first, 'book');
      expect(searchIcons('geld').first, 'coin');
      expect(searchIcons('hund').first, 'dog');
    });

    test('folds umlauts, takes beginnings of words and several words', () {
      expect(searchIcons('zähne'), contains('tooth'));
      expect(searchIcons('zahne'), contains('tooth'));
      expect(searchIcons('ZÄHNE'), contains('tooth'));
      expect(searchIcons('medi'), contains('lotus'));
      expect(searchIcons('zähne putzen').first, 'toothbrush');
      expect(searchIcons('  '), kPickerIcons);
      expect(searchIcons('qqqxyz'), isEmpty);
      expect(searchIcons('archive'), isNot(contains('archive')));
    });

    test('every result is an icon of the picker', () {
      for (final q in ['a', 'e', 's', 'wa', 'no', 'be']) {
        for (final k in searchIcons(q)) {
          expect(kPickerIcons, contains(k));
        }
      }
    });
  });

  group('emoji', () {
    test('one emoji is accepted', () {
      for (final e in ['🧘', '🏃‍♀️', '❤️', '☀️', '☕', '✨', '🇩🇪', '👨‍👩‍👧', '👍🏽', '1️⃣', '🛏️', '✍️']) {
        expect(parseEmoji(e), e, reason: e);
        expect(e.characters.length, 1, reason: e);
      }
    });

    test('text is rejected or ignored', () {
      for (final t in ['', ' ', 'abc', 'Yoga', '12', 'ä', '-', '!?', '1', '#', '©', '♥', ':)']) {
        expect(parseEmoji(t), isNull, reason: t);
      }
      expect(parseEmoji('yoga 🧘 time'), '🧘');
      expect(parseEmoji('🧘🏃'), '🏃');
      expect(parseEmoji('a💧b'), '💧');
    });

    test('is stored in the icon value with a prefix', () {
      expect(emojiIcon('🧘'), 'emoji:🧘');
      expect(isEmojiIcon('emoji:🧘'), isTrue);
      expect(emojiOfIcon('emoji:🧘'), '🧘');
      expect(isEmojiIcon('sun'), isFalse);
      expect(isEmojiIcon('emoji:'), isFalse);
      expect(emojiOfIcon('moon_star'), isNull);
      expect(kIconPaths.keys.where((k) => k.startsWith('emoji')), isEmpty);
    });

    test('the ideas are single emoji, none twice', () {
      expect(kEmojiIdeas.toSet().length, kEmojiIdeas.length);
      for (final e in kEmojiIdeas) {
        expect(parseEmoji(e), e, reason: e);
        expect(e.characters.length, 1, reason: e);
      }
    });

    test('the field keeps exactly one emoji', () {
      final f = OneEmojiFormatter();
      TextEditingValue v(String s) => TextEditingValue(text: s);
      expect(f.formatEditUpdate(v(''), v('a')).text, '');
      expect(f.formatEditUpdate(v(''), v('🧘')).text, '🧘');
      expect(f.formatEditUpdate(v('🧘'), v('🧘x')).text, '🧘');
      expect(f.formatEditUpdate(v('🧘'), v('🧘🏃')).text, '🏃');
      expect(f.formatEditUpdate(v('🧘'), v('🏃🧘')).text, '🏃');
      expect(f.formatEditUpdate(v('🧘'), v('🧘🧘')).text, '🧘');
      expect(f.formatEditUpdate(v('🧘'), v('')).text, '');
    });
  });

  group('texts', () {
    test('both languages have the same keys', () {
      expect(iconsEn.keys.toSet().difference(iconsDe.keys.toSet()), isEmpty);
      expect(iconsDe.keys.toSet().difference(iconsEn.keys.toSet()), isEmpty);
      expect(S.keysEn, containsAll(iconsEn.keys));
      expect(S.keysDe, containsAll(iconsDe.keys));
    });

    test('no dashes as punctuation', () {
      for (final v in [...iconsEn.values, ...iconsDe.values]) {
        expect(v.contains('–') || v.contains('—') || v.contains(' - '), isFalse, reason: v);
      }
    });
  });

  group('widgets', () {
    testWidgets('an emoji is drawn as text in the square of the icon', (t) async {
      await t.pumpWidget(const Directionality(textDirection: TextDirection.ltr, child: Center(child: PixiIcon('emoji:🧘', size: 30))));
      expect(find.text('🧘'), findsOneWidget);
      expect(t.getSize(find.byType(PixiIcon)), const Size(30, 30));
      await t.pumpWidget(const Directionality(textDirection: TextDirection.ltr, child: Center(child: PixiIcon('moon_star', size: 30))));
      expect(find.byType(Text), findsNothing);
      expect(t.getSize(find.byType(PixiIcon)), const Size(30, 30));
    });

    testWidgets('picking an icon returns its key', (t) async {
      await t.pumpWidget(MaterialApp(theme: buildPixiTheme(), home: const _PickerHost(icon: 'sun', color: _pink)));
      await t.pumpAndSettle();
      expect(find.text('Choose an icon'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'laufen');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('run')));
      await t.pumpAndSettle();
      expect(find.text('result: run'), findsOneWidget);
    });

    testWidgets('a group chip shows its icons only', (t) async {
      await t.pumpWidget(MaterialApp(theme: buildPixiTheme(), home: const _PickerHost(icon: 'sun', color: _pink)));
      await t.pumpAndSettle();
      await t.tap(find.text('Health'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('heart_pulse')), findsOneWidget);
      expect(find.byKey(const ValueKey('run')), findsNothing);
    });

    testWidgets('typing an emoji returns it with the prefix', (t) async {
      await t.pumpWidget(MaterialApp(theme: buildPixiTheme(), home: const _PickerHost(icon: 'sun', color: _pink)));
      await t.pumpAndSettle();
      await t.tap(find.text('Emoji'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'ok 💧');
      await t.pumpAndSettle();
      expect(t.widget<TextField>(find.byType(TextField)).controller!.text, '💧');
      await t.tap(find.text('Use this emoji'));
      await t.pumpAndSettle();
      expect(find.text('result: emoji:💧'), findsOneWidget);
    });

    testWidgets('the row offers the icon, suggestions and More', (t) async {
      var icon = 'cigarette_off';
      await t.pumpWidget(MaterialApp(
        theme: buildPixiTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 350,
              child: StatefulBuilder(builder: (_, set) => IconRow(icon: icon, color: _pink, onChanged: (v) => set(() => icon = v))),
            ),
          ),
        ),
      ));
      await t.pumpAndSettle();
      // the habit's own icon leads, the first suggestions follow
      final row = t.widgetList<PixiIcon>(find.descendant(of: find.byType(IconRow), matching: find.byType(PixiIcon))).map((i) => i.name).toList();
      expect(row, ['cigarette_off', 'sun', 'moon', 'book', 'drop', 'fwd']);
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      await t.tap(find.text('Emoji'));
      await t.pumpAndSettle();
      await t.tap(find.text(kEmojiIdeas.first).last);
      await t.pumpAndSettle();
      expect(icon, emojiIcon(kEmojiIdeas.first));
      final after = t.widgetList<PixiIcon>(find.descendant(of: find.byType(IconRow), matching: find.byType(PixiIcon))).map((i) => i.name).toList();
      expect(after.first, emojiIcon(kEmojiIdeas.first));
    });
  });

  group('pictures', () {
    const small = Size(375, 667), de = Locale('de');

    testWidgets('picker', (t) async {
      await shot(t, 'icons_picker', const _PickerHost(icon: 'lotus', color: _pink));
      await shot(t, 'icons_picker_de', const _PickerHost(icon: 'drop', color: _teal), locale: de);
      await shot(t, 'icons_picker_small', const _PickerHost(icon: 'sun', color: _pink), size: small);
    });

    testWidgets('picker, one group', (t) async {
      await shot(t, 'icons_picker_group_de', const _PickerHost(icon: 'candy_off', color: _teal), locale: de);
      await t.scrollUntilVisible(find.text('Aufhören'), 150, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
      await t.tap(find.text('Aufhören'));
      await settleAndCapture(t, 'icons_picker_group_de');
    });

    testWidgets('picker, search', (t) async {
      await shot(t, 'icons_picker_search', const _PickerHost(icon: 'sun', color: _pink));
      await t.enterText(find.byType(TextField), 'water');
      await settleAndCapture(t, 'icons_picker_search');

      await shot(t, 'icons_picker_search_de', const _PickerHost(icon: 'drop', color: _teal), locale: de);
      await t.enterText(find.byType(TextField), 'wasser');
      await settleAndCapture(t, 'icons_picker_search_de');

      await shot(t, 'icons_picker_search_small', const _PickerHost(icon: 'sun', color: _pink), size: small, locale: de);
      await t.enterText(find.byType(TextField), 'schlaf');
      await settleAndCapture(t, 'icons_picker_search_small');

      await shot(t, 'icons_picker_none_de', const _PickerHost(icon: 'sun', color: _pink), locale: de);
      await t.enterText(find.byType(TextField), 'einhorn');
      await settleAndCapture(t, 'icons_picker_none_de');
    });

    testWidgets('picker, emoji', (t) async {
      await shot(t, 'icons_picker_emoji', const _PickerHost(icon: 'emoji:🧘', color: _pink));
      await shot(t, 'icons_picker_emoji_de', const _PickerHost(icon: 'sun', color: _teal), locale: de);
      await t.tap(find.text('Emoji'));
      await settleAndCapture(t, 'icons_picker_emoji_de');
      await shot(t, 'icons_picker_emoji_small', const _PickerHost(icon: 'emoji:💧', color: _teal), size: small);
    });

    testWidgets('habit sheet with the icon row', (t) async {
      final demo = Demo.data(today: kShotToday);
      await shot(t, 'icons_sheet_new', const _PickerHost(icon: '', color: _pink, sheet: HabitSheet()));
      await shot(t, 'icons_sheet_edit_de', _PickerHost(icon: '', color: _pink, sheet: HabitSheet(habit: demo.habits[2].copyWith(icon: 'person_arms_spread'))), locale: de);
      await shot(t, 'icons_sheet_emoji_small', _PickerHost(icon: '', color: _pink, sheet: HabitSheet(habit: demo.habits[0].copyWith(icon: 'emoji:🚶‍♀️'))), size: small);
    });

    testWidgets('home with new icons and emoji', (t) async {
      final demo = Demo.data(today: kShotToday);
      const icons = ['emoji:🚶‍♀️', 'book_marked', 'emoji:🧘', 'notebook_pen', 'wind', 'candy_off'];
      expect(kPickerIcons, containsAll(icons.where((i) => !isEmojiIcon(i))));
      final data = demo.copyWith(habits: [for (var i = 0; i < demo.habits.length; i++) demo.habits[i].copyWith(icon: icons[i % icons.length])]);
      await shot(t, 'icons_home', const HomeScreen(), data: data);
    });

    testWidgets('contact sheet of all icons', (t) async {
      await shot(t, 'icons_contact_sheet', const _ContactSheet(), size: Size(_ContactSheet.width, _ContactSheet.height));
      await settleAndCapture(t, 'icons_contact_sheet', rounds: 10);
    });
  });
}

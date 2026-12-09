import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/notification_service.dart';
import '../../widgets/ui.dart';

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children, this.empty});
  final String title;
  final List<Widget> children;
  final String? empty;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            TopBar(title: title),
            Expanded(
              child: children.isEmpty && empty != null
                  ? Center(child: Padding(padding: const EdgeInsets.fromLTRB(40, 0, 40, 80), child: Text(empty!, textAlign: TextAlign.center, style: PixiText.label(size: 15))))
                  : ListView(padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + MediaQuery.of(context).padding.bottom), children: children),
            ),
          ]),
        ),
      );
}

class _HabitRow extends StatelessWidget {
  const _HabitRow(this.h, {this.sub, this.trailing = const []});
  final Habit h;
  final String? sub;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final c = Color(h.color);
    return PCard(
      radius: 18,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(children: [
        IconTile(h.icon, color: c, ground: c.tint(.15)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15.5, 600)),
            if (sub != null) Text(sub!, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5)),
          ]),
        ),
        ...trailing,
      ]),
    );
  }
}

/// Every habit with its reminder time and a switch.
class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), habits = ref.watch(habitsProvider), notifier = ref.read(appProvider.notifier);
    return _Page(title: s.t('reminders'), empty: s.t('no_habits'), children: [
      for (final h in habits)
        _HabitRow(h, sub: s.rhythm(h), trailing: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: h.remHour, minute: h.remMinute));
              if (t != null) notifier.updateHabit(h.copyWith(remHour: t.hour, remMinute: t.minute));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(s.time(h.remHour, h.remMinute), style: PixiText.w(15.5, 700, color: h.reminder ? PixiColors.ink : PixiColors.muted)),
            ),
          ),
          PToggle(
            value: h.reminder,
            color: Color(h.color),
            onChanged: (v) async {
              if (v && !await NotificationService.instance.requestPermission()) {
                if (context.mounted) showPixiSnack(context, s.t('notif_denied'));
                return;
              }
              notifier.updateHabit(h.copyWith(reminder: v));
            },
          ),
        ]),
    ]);
  }
}

class ReorderPage extends ConsumerWidget {
  const ReorderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), habits = ref.watch(habitsProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(title: s.t('reorder')),
          Expanded(
            child: ReorderableListView.builder(
              padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + MediaQuery.of(context).padding.bottom),
              buildDefaultDragHandles: false,
              proxyDecorator: (child, _, __) => Material(color: Colors.transparent, child: child),
              itemCount: habits.length,
              onReorderItem: ref.read(appProvider.notifier).reorder,
              itemBuilder: (context, i) => ReorderableDelayedDragStartListener(
                key: ValueKey(habits[i].id),
                index: i,
                child: _HabitRow(habits[i], trailing: [
                  ReorderableDragStartListener(index: i, child: const Padding(padding: EdgeInsets.all(8), child: PixiIcon('list', size: 20, color: PixiColors.faint))),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class ArchivePage extends ConsumerWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), data = ref.watch(appProvider), notifier = ref.read(appProvider.notifier);
    return _Page(title: s.t('archive_title'), empty: s.t('archive_empty'), children: [
      for (final h in data.archived)
        _HabitRow(h, sub: s.n('days_done_n', data.doneOf(h.id).length), trailing: [
          _TextBtn(s.t('restore_habit'), onTap: () {
            if (!notifier.canAddHabit) {
              showPixiSnack(context, s.t('limit_snack'));
              return;
            }
            notifier.archive(h.id, false);
          }),
          _TextBtn(s.t('delete'), color: PixiColors.danger, onTap: () => notifier.deleteHabit(h.id)),
        ]),
    ]);
  }
}

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  Future<void> _rename(BuildContext context, WidgetRef ref, String cat) async {
    final s = S.of(context), ctrl = TextEditingController(text: cat);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('rename'), style: PixiText.title(size: 18)),
        content: TextField(controller: ctrl, autofocus: true, maxLength: 18, style: PixiText.w(16, 600), decoration: const InputDecoration(counterText: '')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(s.t('cancel'), style: PixiText.w(15, 700, color: PixiColors.muted))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()), child: Text(s.t('save'), style: PixiText.w(15, 700))),
        ],
      ),
    );
    if (name != null && name.isNotEmpty && name != cat) ref.read(appProvider.notifier).renameCategory(cat, name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), data = ref.watch(appProvider);
    return _Page(title: s.t('categories'), empty: s.t('categories_empty'), children: [
      for (final c in data.categories)
        PCard(
          radius: 18,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c, style: PixiText.w(15.5, 600)),
                Text(s.n('habits', data.active.where((h) => h.category == c).length), style: PixiText.label(size: 12.5)),
              ]),
            ),
            _TextBtn(s.t('rename'), onTap: () => _rename(context, ref, c)),
            _TextBtn(s.t('remove'), color: PixiColors.danger, onTap: () => ref.read(appProvider.notifier).renameCategory(c, '')),
          ]),
        ),
    ]);
  }
}

class _TextBtn extends StatelessWidget {
  const _TextBtn(this.label, {required this.onTap, this.color = PixiColors.ink});
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10), child: Text(label, style: PixiText.w(14, 700, color: color))),
      );
}

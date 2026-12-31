import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/services/notification_service.dart';
import 'package:todo_app/services/task_store.dart';
import 'package:todo_app/theme/app_theme.dart';
import 'package:todo_app/widgets/add_todo_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String filter = 'All';

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<TodoTask>>(
    valueListenable: TaskStore.instance.tasks,
    builder: (context, tasks, _) => Scaffold(
      body: SafeArea(
        child: IndexedStack(index: tab, children: [
          _dashboard(tasks),
          _calendar(tasks),
          _insights(tasks),
          _profile(),
        ]),
      ),
      floatingActionButton: tab == 0
          ? FloatingActionButton(
              onPressed: () => showTodoSheet(context),
              backgroundColor: AppTheme.violet,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.add, size: 30),
            )
          : null,
      bottomNavigationBar: _navigation(),
    ),
  );

  Widget _dashboard(List<TodoTask> tasks) {
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good morning' : now.hour < 17 ? 'Good afternoon' : 'Good evening';
    final completed = tasks.where((t) => t.completed).length;
    final visible = tasks.where((t) {
      if (filter == 'Completed') return t.completed;
      if (filter == 'Today') return !t.completed && t.dueAt != null && DateUtils.isSameDay(t.dueAt, now);
      if (filter == 'Upcoming') return !t.completed && t.dueAt != null && t.dueAt!.isAfter(now);
      if (filter == 'All') return true;
      return !t.completed;
    }).toList();

    return ListView(padding: const EdgeInsets.fromLTRB(22, 18, 22, 110), children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(greeting, style: TextStyle(color: Theme.of(context).hintColor)),
          const Text('Let’s get things done', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        ])),
        IconButton(
          tooltip: 'Notification permission',
          onPressed: () async {
            final granted = await NotificationService.instance.requestPermission();
            if (granted) await TaskStore.instance.rescheduleReminders();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(granted ? 'Notifications are enabled.' : 'Enable notifications in Android settings to receive reminders.'),
            ));
          },
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        const CircleAvatar(
          backgroundColor: AppTheme.lavender,
          child: Icon(Icons.check_rounded, color: Color(0xFF4C2D91)),
        ),
      ]),
      const SizedBox(height: 26),
      Text('My Tasks', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.2)),
      const SizedBox(height: 5),
      Text(DateFormat('EEEE, d MMMM').format(now), style: TextStyle(color: Theme.of(context).hintColor)),
      const SizedBox(height: 5),
      const Text('Small steps make big things happen.'),
      const SizedBox(height: 20),
      _progress(tasks.length, completed),
      const SizedBox(height: 22),
      SizedBox(height: 42, child: ListView(
        scrollDirection: Axis.horizontal,
        children: ['All', 'Today', 'Upcoming', 'Completed'].map((v) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(v), selected: filter == v, selectedColor: AppTheme.lavender,
            onSelected: (_) => setState(() => filter = v),
          ),
        )).toList(),
      )),
      const SizedBox(height: 15),
      Row(children: [
        Text(filter == 'All' ? 'Your tasks' : '$filter tasks', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const Spacer(),
        Text('${visible.length} items', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
      ]),
      const SizedBox(height: 10),
      if (visible.isEmpty) _empty()
      else ...visible.map((t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _taskCard(t),
      )),
    ]);
  }

  Widget _progress(int total, int completed) {
    final value = total == 0 ? 0.0 : completed / total;
    return Card(child: Padding(padding: const EdgeInsets.all(19), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Progress overview', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
          Text('${(value * 100).round()}%', style: const TextStyle(color: AppTheme.violet, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 15),
        Row(children: [_stat('Total', total), _stat('Completed', completed), _stat('Pending', total - completed)]),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value), duration: const Duration(milliseconds: 650),
          builder: (_, v, __) => LinearProgressIndicator(
            value: v, minHeight: 8, color: AppTheme.violet,
            backgroundColor: AppTheme.lavender.withValues(alpha: .3),
          ),
        )),
      ],
    )));
  }

  Widget _stat(String label, int value) => Expanded(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
    ],
  ));

  Widget _taskCard(TodoTask task) {
    final color = task.priority == 'High' ? Colors.redAccent : task.priority == 'Low' ? Colors.teal : Colors.orange;
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(23)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => TaskStore.instance.delete(task.id),
      child: Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12), child: Row(children: [
        Checkbox(
          value: task.completed, activeColor: AppTheme.violet,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          onChanged: (value) => TaskStore.instance.update(task.copyWith(completed: value ?? false)),
        ),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(task.title, style: TextStyle(fontWeight: FontWeight.w700, decoration: task.completed ? TextDecoration.lineThrough : null)),
          if (task.description.isNotEmpty) Text(task.description, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
          const SizedBox(height: 7),
          Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            _tag(task.priority, color), _tag(task.category, AppTheme.violet),
            if (task.dueAt != null) Text(DateFormat('d MMM, h:mm a').format(task.dueAt!),
              style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
            if (task.reminder) const Icon(Icons.notifications_active_outlined, size: 13, color: AppTheme.violet),
          ]),
        ])),
        PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') showTodoSheet(context, task: task);
            if (v == 'delete') TaskStore.instance.delete(task.id);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ]))),
    );
  }

  Widget _tag(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: .11), borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
  );

  Widget _empty() => Padding(padding: const EdgeInsets.symmetric(vertical: 42), child: Column(children: [
    const Icon(Icons.task_alt_rounded, size: 48, color: AppTheme.lavender),
    const SizedBox(height: 10),
    const Text('Nothing on your list yet', style: TextStyle(fontWeight: FontWeight.w700)),
    Text('Tap + to add your first task.', style: TextStyle(color: Theme.of(context).hintColor)),
  ]));

  Widget _calendar(List<TodoTask> tasks) {
    final scheduled = tasks.where((t) => t.dueAt != null).toList()
      ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
    return ListView(padding: const EdgeInsets.fromLTRB(22, 28, 22, 110), children: [
      Text('Calendar', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('Your tasks with due dates', style: TextStyle(color: Theme.of(context).hintColor)),
      const SizedBox(height: 20),
      if (scheduled.isEmpty) _empty()
      else ...scheduled.map((t) => Card(child: ListTile(
        leading: const Icon(Icons.event_available, color: AppTheme.violet),
        title: Text(t.title),
        subtitle: Text(DateFormat('EEEE, d MMM • h:mm a').format(t.dueAt!)),
        trailing: Icon(t.completed ? Icons.check_circle : Icons.circle_outlined,
          color: t.completed ? AppTheme.violet : Theme.of(context).hintColor),
      ))),
    ]);
  }

  Widget _insights(List<TodoTask> tasks) {
    final done = tasks.where((t) => t.completed).length;
    return ListView(padding: const EdgeInsets.fromLTRB(22, 28, 22, 110), children: [
      Text('Insights', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('A snapshot of your productivity.', style: TextStyle(color: Theme.of(context).hintColor)),
      const SizedBox(height: 22),
      _progress(tasks.length, done),
      const SizedBox(height: 14),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Category breakdown', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 15),
          ...['Work', 'Personal', 'Health', 'Study', 'Other'].map((category) {
            final count = tasks.where((t) => t.category == category).length;
            final ratio = tasks.isEmpty ? 0.0 : count / tasks.length;
            return Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [
              SizedBox(width: 72, child: Text(category, style: const TextStyle(fontSize: 12))),
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(value: ratio, minHeight: 7, color: AppTheme.violet))),
              const SizedBox(width: 10), Text(count.toString()),
            ]));
          }),
        ],
      ))),
      Card(child: ListTile(
        leading: const Icon(Icons.local_fire_department, color: Colors.orange),
        title: const Text('Keep your momentum'),
        subtitle: Text('$done tasks completed so far.'),
      )),
    ]);
  }

  Widget _profile() => ListView(padding: const EdgeInsets.fromLTRB(22, 28, 22, 110), children: [
    Text('Profile', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800)),
    const SizedBox(height: 20),
    const Card(child: ListTile(
      contentPadding: EdgeInsets.all(16),
      leading: CircleAvatar(radius: 27, backgroundColor: AppTheme.lavender,
        child: Icon(Icons.phone_android_rounded, color: Color(0xFF4C2D91))),
      title: Text('On-device workspace', style: TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text('Your tasks stay on this phone. No account or server required.'),
    )),
    const SizedBox(height: 14),
    Card(child: SwitchListTile(
      value: appThemeMode.value == ThemeMode.dark,
      activeColor: AppTheme.violet,
      secondary: const Icon(Icons.dark_mode_outlined),
      title: const Text('Dark mode'),
      subtitle: const Text('Switch the app appearance'),
      onChanged: (v) => appThemeMode.value = v ? ThemeMode.dark : ThemeMode.light,
    )),
    Card(child: ListTile(
      leading: const Icon(Icons.notifications_active_outlined),
      title: const Text('Allow notifications'),
      subtitle: const Text('Enable task reminder notifications'),
      onTap: () async {
        final granted = await NotificationService.instance.requestPermission();
        if (granted) await TaskStore.instance.rescheduleReminders();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(granted ? 'Notifications are enabled.' : 'Allow notifications in Android settings.'),
        ));
      },
    )),
    Card(child: ListTile(
      leading: const Icon(Icons.archive_outlined),
      title: const Text('Remove completed tasks'),
      onTap: () async {
        await TaskStore.instance.clearCompleted();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Completed tasks removed.')));
      },
    )),
  ]);

  Widget _navigation() => Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: ClipRRect(
    borderRadius: BorderRadius.circular(27),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(children: [
          _navItem(0, Icons.home_rounded, 'Home'),
          _navItem(1, Icons.calendar_month_rounded, 'Calendar'),
          _navItem(2, Icons.insights_rounded, 'Insights'),
          _navItem(3, Icons.person_rounded, 'Settings'),
        ]),
      ),
    ),
  ));

  Widget _navItem(int index, IconData icon, String label) => Expanded(child: InkWell(
    onTap: () => setState(() => tab = index),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: tab == index ? AppTheme.violet.withValues(alpha: .13) : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 21, color: tab == index ? AppTheme.violet : Theme.of(context).hintColor),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
          color: tab == index ? AppTheme.violet : Theme.of(context).hintColor)),
      ]),
    ),
  ));
}

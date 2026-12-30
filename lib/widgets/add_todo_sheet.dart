import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/services/task_store.dart';
import 'package:todo_app/services/notification_service.dart';
import 'package:todo_app/theme/app_theme.dart';

Future<void> showTodoSheet(BuildContext context, {TodoTask? task}) =>
  showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => _TodoSheet(task: task));

class _TodoSheet extends StatefulWidget {
  final TodoTask? task;
  const _TodoSheet({this.task});
  @override State<_TodoSheet> createState() => _TodoSheetState();
}

class _TodoSheetState extends State<_TodoSheet> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.task?.title ?? '');
  late final description = TextEditingController(text: widget.task?.description ?? '');
  late String priority = widget.task?.priority ?? 'Medium';
  late String category = widget.task?.category ?? 'Personal';
  DateTime? due;
  TimeOfDay? time;
  bool reminder = false, saving = false;

  @override
  void initState() {
    super.initState();
    due = widget.task?.dueAt;
    if (due != null) time = TimeOfDay.fromDateTime(due!);
    reminder = widget.task?.reminder ?? false;
  }

  @override
  void dispose() { title.dispose(); description.dispose(); super.dispose(); }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      DateTime? dueAt = due;
      if (dueAt != null && time != null) {
        dueAt = DateTime(dueAt.year, dueAt.month, dueAt.day, time!.hour, time!.minute);
      }
      final saved = TodoTask(
        id: widget.task?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.text.trim(),
        description: description.text.trim(),
        createdAt: widget.task?.createdAt ?? DateTime.now(),
        dueAt: dueAt,
        priority: priority,
        category: category,
        completed: widget.task?.completed ?? false,
        reminder: reminder,
      );
      if (reminder && dueAt != null && dueAt.isAfter(DateTime.now())) {
        await NotificationService.instance.requestPermission();
      }
      if (widget.task == null) {
        await TaskStore.instance.add(saved);
      } else {
        await TaskStore.instance.update(saved);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to save task on this device. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(22, 16, 22, MediaQuery.of(context).viewInsets.bottom + 22),
    child: SingleChildScrollView(child: Form(key: form, child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(child: Container(width: 42, height: 5, decoration: BoxDecoration(
        color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(8)))),
      const SizedBox(height: 22),
      Text(widget.task == null ? 'Create a task' : 'Edit task',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 20),
      TextFormField(controller: title,
        decoration: const InputDecoration(labelText: 'Title', hintText: 'What needs to get done?'),
        validator: (v) => v == null || v.trim().isEmpty ? 'Enter a task title.' : null),
      const SizedBox(height: 12),
      TextFormField(controller: description, minLines: 2, maxLines: 4,
        decoration: const InputDecoration(labelText: 'Description')),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: OutlinedButton.icon(
          onPressed: () async {
            final d = await showDatePicker(context: context, initialDate: due ?? DateTime.now(),
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime(2100));
            if (d != null) setState(() => due = d);
          },
          icon: const Icon(Icons.calendar_today),
          label: Text(due == null ? 'Due date' : '${due!.day}/${due!.month}/${due!.year}'))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton.icon(
          onPressed: () async {
            final t = await showTimePicker(context: context, initialTime: time ?? TimeOfDay.now());
            if (t != null) setState(() => time = t);
          },
          icon: const Icon(Icons.schedule), label: Text(time?.format(context) ?? 'Due time'))),
      ]),
      const SizedBox(height: 16),
      const Text('Priority', style: TextStyle(fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, children: ['Low', 'Medium', 'High'].map((v) =>
        ChoiceChip(label: Text(v), selected: priority == v,
          onSelected: (_) => setState(() => priority = v), selectedColor: AppTheme.lavender)).toList()),
      const SizedBox(height: 12),
      const Text('Category', style: TextStyle(fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, children: ['Work', 'Personal', 'Health', 'Study', 'Other'].map((v) =>
        ChoiceChip(label: Text(v), selected: category == v,
          onSelected: (_) => setState(() => category = v), selectedColor: AppTheme.lavender)).toList()),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: reminder, activeColor: AppTheme.violet,
        title: const Text('Schedule a notification'),
        subtitle: const Text('Requires a due date and notification permission.'),
        onChanged: (v) => setState(() => reminder = v)),
      const SizedBox(height: 10),
      ElevatedButton(onPressed: saving ? null : save,
        child: saving ? const CircularProgressIndicator(color: Colors.white)
          : Text(widget.task == null ? 'Save Task' : 'Update Task')),
    ]))),
  );
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/services/notification_service.dart';

class TaskStore {
  TaskStore._();
  static final TaskStore instance = TaskStore._();
  static const _storageKey = 'todo_tasks_v1';

  final ValueNotifier<List<TodoTask>> tasks = ValueNotifier<List<TodoTask>>([]);
  SharedPreferences? _preferences;

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
    final raw = _preferences!.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      tasks.value = decoded
          .whereType<Map<String, dynamic>>()
          .map(TodoTask.fromMap)
          .toList()
        ..sort(_sortTasks);
    } catch (_) {
      tasks.value = [];
    }
  }

  Future<void> rescheduleReminders() async {\n    for (final task in tasks.value) {\n      await _syncReminder(task);\n    }\n  }\n\n  Future<void> rescheduleReminders() async {
    for (final task in tasks.value) {
      await _syncReminder(task);
    }
  }

  Future<void> add(TodoTask task) async {
    tasks.value = [...tasks.value, task]..sort(_sortTasks);
    await _persist();
    await _syncReminder(task);
  }

  Future<void> update(TodoTask task) async {
    tasks.value = tasks.value.map((item) => item.id == task.id ? task : item).toList()
      ..sort(_sortTasks);
    await _persist();
    await _syncReminder(task);
  }

  Future<void> delete(String id) async {
    tasks.value = tasks.value.where((task) => task.id != id).toList();
    await _persist();
    await NotificationService.instance.cancel(_notificationId(id));
  }

  Future<void> clearCompleted() async {
    final removed = tasks.value.where((task) => task.completed).toList();
    tasks.value = tasks.value.where((task) => !task.completed).toList();
    await _persist();
    for (final task in removed) {
      await NotificationService.instance.cancel(_notificationId(task.id));
    }
  }

  Future<void> _syncReminder(TodoTask task) async {
    final id = _notificationId(task.id);
    if (!task.reminder || task.completed || task.dueAt == null ||
        !task.dueAt!.isAfter(DateTime.now())) {
      await NotificationService.instance.cancel(id);
      return;
    }
    final allowed = await NotificationService.instance.requestPermission();
    if (!allowed) return;
    await NotificationService.instance.schedule(
      id: id,
      title: task.title,
      body: task.description.isEmpty ? 'Your task is due now.' : task.description,
      at: task.dueAt!,
    );
  }

  int _notificationId(String id) {\n    var hash = 0x811c9dc5;\n    for (final unit in id.codeUnits) {\n      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;\n    }\n    return hash;\n  }

  Future<void> _persist() async {
    await _preferences?.setString(
      _storageKey,
      jsonEncode(tasks.value.map((task) => task.toMap()).toList()),
    );
  }

  static int _sortTasks(TodoTask a, TodoTask b) {
    if (a.dueAt == null && b.dueAt == null) return b.createdAt.compareTo(a.createdAt);
    if (a.dueAt == null) return 1;
    if (b.dueAt == null) return -1;
    return a.dueAt!.compareTo(b.dueAt!);
  }
}

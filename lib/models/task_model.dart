import 'package:cloud_firestore/cloud_firestore.dart';

class TodoTask {
  final String id, title, description, priority, category;
  final DateTime createdAt;
  final DateTime? dueAt;
  final bool completed, reminder;

  const TodoTask({
    required this.id, required this.title, required this.description,
    required this.createdAt, this.dueAt, this.priority = 'Medium',
    this.category = 'Personal', this.completed = false, this.reminder = false,
  });

  factory TodoTask.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    DateTime parse(dynamic v, DateTime fallback) {
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? fallback;
      return fallback;
    }
    final created = parse(d['time'], DateTime.now());
    return TodoTask(
      id: doc.id, title: (d['title'] ?? '').toString(),
      description: (d['description'] ?? '').toString(),
      createdAt: created,
      dueAt: d['dueAt'] == null ? null : parse(d['dueAt'], created),
      priority: (d['priority'] ?? 'Medium').toString(),
      category: (d['category'] ?? 'Personal').toString(),
      completed: d['completed'] == true, reminder: d['reminder'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title, 'description': description, 'time': createdAt.toIso8601String(),
    'dueAt': dueAt == null ? null : Timestamp.fromDate(dueAt!),
    'priority': priority, 'category': category,
    'completed': completed, 'reminder': reminder,
  };
}

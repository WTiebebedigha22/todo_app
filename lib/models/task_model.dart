class TodoTask {
  final String id;
  final String title;
  final String description;
  final String priority;
  final String category;
  final DateTime createdAt;
  final DateTime? dueAt;
  final bool completed;
  final bool reminder;

  const TodoTask({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.dueAt,
    this.priority = 'Medium',
    this.category = 'Personal',
    this.completed = false,
    this.reminder = false,
  });

  factory TodoTask.fromMap(Map<String, dynamic> map) => TodoTask(
    id: map['id'] as String,
    title: (map['title'] ?? '').toString(),
    description: (map['description'] ?? '').toString(),
    createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? DateTime.now(),
    dueAt: map['dueAt'] == null ? null : DateTime.tryParse(map['dueAt'].toString()),
    priority: (map['priority'] ?? 'Medium').toString(),
    category: (map['category'] ?? 'Personal').toString(),
    completed: map['completed'] == true,
    reminder: map['reminder'] == true,
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'description': description,
    'createdAt': createdAt.toIso8601String(), 'dueAt': dueAt?.toIso8601String(),
    'priority': priority, 'category': category, 'completed': completed, 'reminder': reminder,
  };

  TodoTask copyWith({
    String? title, String? description, DateTime? dueAt, bool clearDueAt = false,
    String? priority, String? category, bool? completed, bool? reminder,
  }) => TodoTask(
    id: id, title: title ?? this.title, description: description ?? this.description,
    createdAt: createdAt, dueAt: clearDueAt ? null : dueAt ?? this.dueAt,
    priority: priority ?? this.priority, category: category ?? this.category,
    completed: completed ?? this.completed, reminder: reminder ?? this.reminder,
  );
}

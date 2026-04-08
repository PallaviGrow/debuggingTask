class Task {
  final String id;
  final String title;
  final bool completed;
  final DateTime createdAt;
  final int priority;

  Task({
    required this.id,
    required this.title,
    required this.completed,
    required this.createdAt,
    required this.priority,
  });
}

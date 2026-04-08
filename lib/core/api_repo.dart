import '../models.dart';

class ApiService {
  static Future<List<Task>> fetchTasks(int page) async {
    await Future.delayed(const Duration(milliseconds: 800));

    return List.generate(20, (index) {
      return Task(
        id: 'task_${page}_$index',
        title: 'Task $index from page $page',
        completed: index % 2 == 0,
        createdAt: DateTime.now().subtract(Duration(minutes: index * 3)),
        priority: index % 3,
      );
    });
  }

  static Future<Task> addTask(String title, int priority) async {
    await Future.delayed(const Duration(seconds: 1));

    return Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      completed: false,
      createdAt: DateTime.now(),
      priority: priority,
    );
  }

  static Future<bool> toggleTask(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return true;
  }
}

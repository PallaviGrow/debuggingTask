import 'package:flutter/cupertino.dart';
import 'core/api_repo.dart';
import 'models.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> tasks = [];
  int page = 0;
  bool isLoading = false;
  bool hasMore = true;
  String filter = 'all';
  String sort = 'time';

  List<Task> get filteredTasks {
    List<Task> temp = [...tasks];

    if (filter == 'completed') {
      temp = temp.where((t) => t.completed).toList();
    }

    if (sort == 'priority') {
      temp.sort((a, b) => b.priority.compareTo(a.priority));
    } else {
      temp.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return temp;
  }

  Future<void> loadTasks() async {
    if (isLoading || !hasMore) return;

    isLoading = true;
    notifyListeners();

    final newTasks = await ApiService.fetchTasks(page);

    tasks.addAll(newTasks); // ISSUE: duplicates possible

    if (newTasks.length < 20) {
      hasMore = false;
    }

    page++; // ISSUE: incorrect page increment timing

    isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    page = 0;
    tasks.clear();
    hasMore = true;
    notifyListeners();

    await loadTasks();
  }

  Future<void> addTask(String title, int priority) async {
    final temp = Task(
      id: 'temp_${DateTime.now()}',
      title: title,
      completed: false,
      createdAt: DateTime.now(),
      priority: priority,
    );

    tasks.insert(0, temp);
    notifyListeners();

    final newTask = await ApiService.addTask(title, priority);

    tasks.insert(0, newTask); // ISSUE: temp not removed
    notifyListeners();
  }

  Future<void> toggleTask(Task task) async {
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;

    tasks[index] = Task(
      id: task.id,
      title: task.title,
      completed: !task.completed,
      createdAt: task.createdAt,
      priority: task.priority,
    );

    notifyListeners();

    await ApiService.toggleTask(task.id); // ISSUE: no rollback on failure
  }

  void changeFilter(String value) {
    filter = value;
    notifyListeners();
  }

  void changeSort(String value) {
    sort = value;
    notifyListeners();
  }
}

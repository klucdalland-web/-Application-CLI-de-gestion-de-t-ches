import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/models/priority.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/repositories/repository.dart';

enum SortMode { priority, date }

/// Service métier pour la gestion des tâches.
class TaskService {
  final Repository<Task> _repository;
  int _idCounter = 0;

  TaskService(this._repository);

  Future<Task> addTask({
    required String title,
    Priority priority = Priority.medium,
    DateTime? dueDate,
    bool urgent = false,
  }) async {
    _validateTitle(title);

    final id = _generateId();
    final task = urgent
        ? UrgentTask(id: id, title: title.trim(), dueDate: dueDate)
        : StandardTask(
            id: id,
            title: title.trim(),
            priority: priority,
            dueDate: dueDate,
          );

    await _repository.save(task);
    return task;
  }

  Future<List<Task>> listTasks({SortMode sort = SortMode.priority}) async {
    final tasks = await _repository.getAll();
    tasks.sort((a, b) => _compareTasks(a, b, sort));
    return tasks;
  }

  Future<Task> completeTask(String id) async {
    final task = await _findOrThrow(id);
    task.markCompleted();
    await _repository.save(task);
    return task;
  }

  Future<void> deleteTask(String id) async {
    await _repository.delete(id);
  }

  Future<Task> _findOrThrow(String id) async {
    final task = await _repository.findById(id);
    if (task == null) throw TaskNotFoundException(id);
    return task;
  }

  void _validateTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw InvalidTaskException('Le titre ne peut pas être vide.');
    }
  }

  String _generateId() {
    _idCounter++;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'task_${timestamp}_$_idCounter';
  }

  int _compareTasks(Task a, Task b, SortMode sort) {
    return switch (sort) {
      SortMode.priority => _compareByPriority(a, b),
      SortMode.date => _compareByDate(a, b),
    };
  }

  int _compareByPriority(Task a, Task b) {
    final priorityCmp = a.priority.sortOrder.compareTo(b.priority.sortOrder);
    if (priorityCmp != 0) return priorityCmp;
    return a.createdAt.compareTo(b.createdAt);
  }

  int _compareByDate(Task a, Task b) {
    if (a.dueDate == null && b.dueDate == null) {
      return a.createdAt.compareTo(b.createdAt);
    }
    if (a.dueDate == null) return 1;
    if (b.dueDate == null) return -1;
    return a.dueDate!.compareTo(b.dueDate!);
  }
}

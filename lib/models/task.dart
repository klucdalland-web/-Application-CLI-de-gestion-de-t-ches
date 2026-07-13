import 'package:dart1/interfaces/completable.dart';
import 'package:dart1/interfaces/identifiable.dart';
import 'package:dart1/models/priority.dart';

/// Classe abstraite représentant une tâche.
abstract class Task implements Identifiable, Completable {
  @override
  final String id;
  final String title;
  final Priority priority;
  final DateTime? dueDate;
  final DateTime createdAt;
  bool _completed;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.dueDate,
    DateTime? createdAt,
    bool completed = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        _completed = completed;

  @override
  bool get isCompleted => _completed;

  @override
  void markCompleted() => _completed = true;

  @override
  void markPending() => _completed = false;

  /// Indique si la tâche est en retard par rapport à sa date limite.
  bool get isOverdue {
    if (dueDate == null || _completed) return false;
    final today = DateTime.now();
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final now = DateTime(today.year, today.month, today.day);
    return now.isAfter(due);
  }

  /// Description courte de la tâche pour l'affichage CLI.
  String get displayLabel;

  Map<String, dynamic> toJson();

  factory Task.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'task';
    switch (type) {
      case 'urgent':
        return UrgentTask.fromJson(json);
      default:
        return StandardTask.fromJson(json);
    }
  }
}

/// Tâche standard avec priorité configurable.
class StandardTask extends Task {
  StandardTask({
    required super.id,
    required super.title,
    required super.priority,
    super.dueDate,
    super.createdAt,
    super.completed,
  });

  factory StandardTask.fromJson(Map<String, dynamic> json) {
    return StandardTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: Priority.fromString(json['priority'] as String),
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completed: json['completed'] as bool? ?? false,
    );
  }

  @override
  String get displayLabel => title;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'task',
        'id': id,
        'title': title,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'completed': isCompleted,
      };
}

/// Tâche urgente : priorité haute forcée, signalée visuellement.
class UrgentTask extends Task {
  UrgentTask({
    required super.id,
    required super.title,
    super.dueDate,
    super.createdAt,
    super.completed,
  }) : super(priority: Priority.high);

  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completed: json['completed'] as bool? ?? false,
    );
  }

  @override
  String get displayLabel => '[URGENT] $title';

  @override
  bool get isOverdue {
    if (isCompleted) return false;
    if (dueDate != null) return super.isOverdue;
    // Sans date limite, une tâche urgente non terminée est considérée critique.
    return true;
  }

  @override
  Map<String, dynamic> toJson() => {
        'type': 'urgent',
        'id': id,
        'title': title,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'completed': isCompleted,
      };
}

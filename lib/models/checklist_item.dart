import 'package:dart1/interfaces/completable.dart';
import 'package:dart1/interfaces/identifiable.dart';

/// Élément de checklist implémentant les interfaces sans hériter de Task.
class ChecklistItem implements Identifiable, Completable {
  @override
  final String id;
  final String label;
  bool _completed;

  ChecklistItem({
    required this.id,
    required this.label,
    bool completed = false,
  }) : _completed = completed;

  @override
  bool get isCompleted => _completed;

  @override
  void markCompleted() => _completed = true;

  @override
  void markPending() => _completed = false;
}

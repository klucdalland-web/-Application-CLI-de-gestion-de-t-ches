import 'package:dart1/models/priority.dart';
import 'package:dart1/models/task.dart';
import 'package:test/test.dart';

void main() {
  group('Task — sérialisation JSON', () {
    test('sérialise et désérialise une StandardTask', () {
      final original = StandardTask(
        id: 'task_1',
        title: 'Test JSON',
        priority: Priority.medium,
        dueDate: DateTime(2026, 7, 15),
        createdAt: DateTime(2026, 7, 1),
      );

      final restored = Task.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.priority, original.priority);
    });

    test('UrgentTask est en retard sans date limite si non terminée', () {
      final task = UrgentTask(id: 'u1', title: 'Critique');
      expect(task.isOverdue, isTrue);

      task.markCompleted();
      expect(task.isOverdue, isFalse);
    });

    test("StandardTask n'est pas en retard sans date limite", () {
      final task = StandardTask(
        id: 's1',
        title: 'Sans échéance',
        priority: Priority.medium,
      );

      expect(task.isOverdue, isFalse);
    });
  });
}

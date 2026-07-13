import 'package:dart1/interfaces/completable.dart';
import 'package:dart1/interfaces/identifiable.dart';
import 'package:dart1/models/checklist_item.dart';
import 'package:dart1/models/priority.dart';
import 'package:dart1/models/tag.dart';
import 'package:dart1/models/task.dart';
import 'package:test/test.dart';

/// Vérifie que [Identifiable] est implémentée en dehors de Task.
void main() {
  group('Identifiable', () {
    test('Tag expose un identifiant unique', () {
      const tag = Tag(id: 'tag-1', name: 'Urgent');
      expect(tag, isA<Identifiable>());
      expect(tag.id, 'tag-1');
    });

    test('ChecklistItem expose un identifiant unique', () {
      final item = ChecklistItem(id: 'chk-1', label: 'Vérifier les tests');
      expect(item, isA<Identifiable>());
      expect(item.id, 'chk-1');
    });

    test('Task implémente Identifiable via son id', () {
      final task = StandardTask(
        id: 'task-1',
        title: 'Démo interface',
        priority: Priority.medium,
      );
      expect(task, isA<Identifiable>());
      expect(task.id, 'task-1');
    });
  });

  group('Completable', () {
    test('ChecklistItem peut être marquée terminée puis en attente', () {
      final item = ChecklistItem(id: 'chk-2', label: 'Relire le README');
      expect(item.isCompleted, isFalse);

      item.markCompleted();
      expect(item.isCompleted, isTrue);

      item.markPending();
      expect(item.isCompleted, isFalse);
    });

    test('Task implémente Completable indépendamment de ChecklistItem', () {
      final task = UrgentTask(id: 'urgent-1', title: 'Incident');
      expect(task, isA<Completable>());

      task.markCompleted();
      expect(task.isCompleted, isTrue);
    });
  });
}

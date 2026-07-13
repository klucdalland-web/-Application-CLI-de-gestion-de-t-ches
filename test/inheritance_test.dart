import 'package:dart1/models/priority.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/utils/task_formatter.dart';
import 'package:test/test.dart';

/// Vérifie l'héritage Task → StandardTask / UrgentTask et le polymorphisme.
void main() {
  group('Héritage et polymorphisme', () {
    test('StandardTask et UrgentTask sont des sous-classes de Task', () {
      final standard = StandardTask(
        id: 's1',
        title: 'Standard',
        priority: Priority.low,
      );
      final urgent = UrgentTask(id: 'u1', title: 'Urgent');

      expect(standard, isA<Task>());
      expect(urgent, isA<Task>());
    });

    test('displayLabel est polymorphique selon le type concret', () {
      final tasks = <Task>[
        StandardTask(id: 's1', title: 'Réunion', priority: Priority.medium),
        UrgentTask(id: 'u1', title: 'Panne serveur'),
      ];

      final labels = formatTaskLabels(tasks);

      expect(labels[0], 'Réunion');
      expect(labels[1], '[URGENT] Panne serveur');
    });

    test('UrgentTask force la priorité haute via le constructeur parent', () {
      final urgent = UrgentTask(id: 'u2', title: 'Alerte');
      expect(urgent.priority, Priority.high);
    });

    test('isOverdue utilise la surcharge de UrgentTask', () {
      final standard = StandardTask(
        id: 's2',
        title: 'Sans date',
        priority: Priority.medium,
      );
      final urgent = UrgentTask(id: 'u3', title: 'Critique');

      expect(standard.isOverdue, isFalse);
      expect(urgent.isOverdue, isTrue);
    });

    test('Task.fromJson restaure le bon sous-type', () {
      final standardJson = StandardTask(
        id: 's3',
        title: 'JSON standard',
        priority: Priority.low,
      ).toJson();
      final urgentJson = UrgentTask(id: 'u4', title: 'JSON urgent').toJson();

      expect(Task.fromJson(standardJson), isA<StandardTask>());
      expect(Task.fromJson(urgentJson), isA<UrgentTask>());
    });
  });
}

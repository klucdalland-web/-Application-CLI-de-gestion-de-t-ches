import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/models/priority.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/repositories/in_memory_repository.dart';
import 'package:dart1/services/task_service.dart';
import 'package:test/test.dart';

void main() {
  late InMemoryRepository<Task> repository;
  late TaskService service;

  setUp(() {
    repository = InMemoryRepository<Task>();
    service = TaskService(repository);
  });

  group('TaskService — ajout', () {
    test('ajoute une tâche standard avec priorité', () async {
      final task = await service.addTask(
        title: 'Apprendre Dart',
        priority: Priority.high,
      );

      expect(task.title, 'Apprendre Dart');
      expect(task.priority, Priority.high);
      expect(task.isCompleted, isFalse);
      expect(await repository.getAll(), hasLength(1));
    });

    test('ajoute une tâche urgente avec priorité haute forcée', () async {
      final task = await service.addTask(
        title: 'Incident production',
        urgent: true,
      );

      expect(task, isA<UrgentTask>());
      expect(task.priority, Priority.high);
      expect(task.displayLabel, contains('URGENT'));
    });

    test('rejette un titre vide', () async {
      expect(
        () => service.addTask(title: '   '),
        throwsA(isA<InvalidTaskException>()),
      );
    });
  });

  group('TaskService — complétion et suppression', () {
    test('marque une tâche comme terminée', () async {
      final task = await service.addTask(title: 'Tâche test');
      final completed = await service.completeTask(task.id);

      expect(completed.isCompleted, isTrue);
    });

    test('lève TaskNotFoundException pour complete sur id inconnu', () async {
      expect(
        () => service.completeTask('inexistant'),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('lève TaskNotFoundException pour delete sur id inconnu', () async {
      expect(
        () => service.deleteTask('inexistant'),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('supprime une tâche existante', () async {
      final task = await service.addTask(title: 'À supprimer');
      await service.deleteTask(task.id);

      expect(await repository.getAll(), isEmpty);
    });
  });

  group('TaskService — tri', () {
    test('trie les tâches par priorité', () async {
      await service.addTask(title: 'Basse', priority: Priority.low);
      await service.addTask(title: 'Haute', priority: Priority.high);
      await service.addTask(title: 'Moyenne', priority: Priority.medium);

      final tasks = await service.listTasks(sort: SortMode.priority);

      expect(tasks[0].priority, Priority.high);
      expect(tasks[1].priority, Priority.medium);
      expect(tasks[2].priority, Priority.low);
    });

    test('trie les tâches par date limite', () async {
      await service.addTask(
        title: 'Plus tard',
        dueDate: DateTime(2026, 12, 31),
      );
      await service.addTask(
        title: 'Plus tôt',
        dueDate: DateTime(2026, 1, 1),
      );

      final tasks = await service.listTasks(sort: SortMode.date);

      expect(tasks.first.title, 'Plus tôt');
      expect(tasks.last.title, 'Plus tard');
    });
  });
}

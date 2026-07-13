import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/models/priority.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/repositories/repository.dart';
import 'package:dart1/services/task_service.dart';
import 'package:test/test.dart';

/// Repository en mémoire pour les tests.
class InMemoryTaskRepository implements Repository<Task> {
  final Map<String, Task> _store = {};

  @override
  Future<void> delete(String id) async {
    if (!_store.containsKey(id)) throw TaskNotFoundException(id);
    _store.remove(id);
  }

  @override
  Future<Task?> findById(String id) async => _store[id];

  @override
  Future<List<Task>> getAll() async => _store.values.toList();

  @override
  Future<void> save(Task item) async => _store[item.id] = item;

  @override
  Future<void> saveAll(List<Task> items) async {
    _store.clear();
    for (final item in items) {
      _store[item.id] = item;
    }
  }
}

void main() {
  late InMemoryTaskRepository repository;
  late TaskService service;

  setUp(() {
    repository = InMemoryTaskRepository();
    service = TaskService(repository);
  });

  group('TaskService', () {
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

    test('marque une tâche comme terminée', () async {
      final task = await service.addTask(title: 'Tâche test');
      final completed = await service.completeTask(task.id);

      expect(completed.isCompleted, isTrue);
    });

    test('lève TaskNotFoundException pour un id inconnu', () async {
      expect(
        () => service.completeTask('inexistant'),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('supprime une tâche existante', () async {
      final task = await service.addTask(title: 'À supprimer');
      await service.deleteTask(task.id);

      expect(await repository.getAll(), isEmpty);
    });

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

  group('Task', () {
    test('sérialise et désérialise une StandardTask en JSON', () {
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
  });
}

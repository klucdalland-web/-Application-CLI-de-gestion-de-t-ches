import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/interfaces/identifiable.dart';
import 'package:dart1/models/priority.dart';
import 'package:dart1/models/tag.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/repositories/in_memory_repository.dart';
import 'package:dart1/repositories/repository.dart';
import 'package:test/test.dart';

/// Démontre l'usage des génériques via `Repository<T extends Identifiable>`.
void main() {
  group('Repository<T> générique', () {
    test('InMemoryRepository<Task> persiste des tâches', () async {
      final Repository<Task> repository = InMemoryRepository<Task>();
      final task = StandardTask(
        id: 'task-1',
        title: 'Générique Task',
        priority: Priority.medium,
      );

      await repository.save(task);
      final found = await repository.findById('task-1');

      expect(found, isNotNull);
      expect(found!.title, 'Générique Task');
    });

    test('InMemoryRepository<Tag> persiste des étiquettes', () async {
      final Repository<Tag> repository = InMemoryRepository<Tag>();
      const tag = Tag(id: 'tag-1', name: 'Backend');

      await repository.save(tag);
      final all = await repository.getAll();

      expect(all, hasLength(1));
      expect(all.first.name, 'Backend');
    });

    test('le même code générique gère des types différents', () async {
      final taskRepo = InMemoryRepository<Task>();
      final tagRepo = InMemoryRepository<Tag>();

      await saveById(taskRepo, StandardTask(
        id: 't1',
        title: 'Tâche',
        priority: Priority.high,
      ));
      await saveById(tagRepo, const Tag(id: 'g1', name: 'DevOps'));

      expect(await taskRepo.getAll(), hasLength(1));
      expect(await tagRepo.getAll(), hasLength(1));
    });

    test('delete lève TaskNotFoundException pour tout type', () async {
      final tagRepo = InMemoryRepository<Tag>();

      expect(
        () => tagRepo.delete('absent'),
        throwsA(isA<TaskNotFoundException>()),
      );
    });
  });
}

Future<void> saveById<T extends Identifiable>(
  Repository<T> repository,
  T item,
) async {
  await repository.save(item);
}
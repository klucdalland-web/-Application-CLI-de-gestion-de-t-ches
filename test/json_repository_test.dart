import 'dart:io';

import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/models/priority.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/repositories/json_task_repository.dart';
import 'package:test/test.dart';

void main() {
  late Directory tempDir;
  late File jsonFile;
  late JsonTaskRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('dart1_json_test_');
    jsonFile = File('${tempDir.path}/tasks.json');
    repository = JsonTaskRepository(jsonFile);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('JsonTaskRepository — persistance JSON', () {
    test('retourne une liste vide si le fichier est absent', () async {
      expect(await repository.getAll(), isEmpty);
    });

    test('sauvegarde et relit des tâches depuis le disque', () async {
      final task = StandardTask(
        id: 'persist-1',
        title: 'Persister',
        priority: Priority.high,
        dueDate: DateTime(2026, 8, 1),
      );

      await repository.save(task);
      final reloaded = await repository.getAll();

      expect(reloaded, hasLength(1));
      expect(reloaded.first.title, 'Persister');
      expect(reloaded.first.priority, Priority.high);
    });

    test('met à jour une tâche existante', () async {
      final task = StandardTask(
        id: 'persist-2',
        title: 'Avant',
        priority: Priority.low,
      );
      await repository.save(task);

      task.markCompleted();
      await repository.save(task);

      final found = await repository.findById('persist-2');
      expect(found?.isCompleted, isTrue);
    });

    test('supprime une tâche du fichier JSON', () async {
      final task = StandardTask(
        id: 'persist-3',
        title: 'À effacer',
        priority: Priority.medium,
      );
      await repository.save(task);
      await repository.delete('persist-3');

      expect(await repository.getAll(), isEmpty);
    });

    test('lève StorageException pour un JSON corrompu', () async {
      await jsonFile.writeAsString('{ invalid json');

      expect(
        () => repository.getAll(),
        throwsA(isA<StorageException>()),
      );
    });

    test('restaure StandardTask et UrgentTask depuis le JSON', () async {
      await repository.saveAll([
        StandardTask(id: 's1', title: 'Standard', priority: Priority.low),
        UrgentTask(id: 'u1', title: 'Urgent'),
      ]);

      final tasks = await repository.getAll();
      expect(tasks[0], isA<StandardTask>());
      expect(tasks[1], isA<UrgentTask>());
    });
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/repositories/repository.dart';

/// Persistance des tâches dans un fichier JSON local.
class JsonTaskRepository implements Repository<Task> {
  final File _file;

  JsonTaskRepository(this._file);

  @override
  Future<List<Task>> getAll() async {
    if (!await _file.exists()) return [];

    try {
      final content = await _file.readAsString();
      if (content.trim().isEmpty) return [];

      final decoded = jsonDecode(content);
      if (decoded is! List) {
        throw StorageException('Format JSON invalide : tableau attendu.');
      }

      return decoded
          .cast<Map<String, dynamic>>()
          .map(Task.fromJson)
          .toList();
    } on TaskAppException {
      rethrow;
    } on FormatException catch (e) {
      throw StorageException('Fichier JSON corrompu : ${e.message}');
    } catch (e) {
      throw StorageException('Erreur de lecture : $e');
    }
  }

  @override
  Future<Task?> findById(String id) async {
    final tasks = await getAll();
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<void> save(Task item) async {
    final tasks = await getAll();
    final index = tasks.indexWhere((t) => t.id == item.id);
    if (index >= 0) {
      tasks[index] = item;
    } else {
      tasks.add(item);
    }
    await saveAll(tasks);
  }

  @override
  Future<void> delete(String id) async {
    final tasks = await getAll();
    final removed = tasks.length;
    tasks.removeWhere((t) => t.id == id);
    if (tasks.length == removed) {
      throw TaskNotFoundException(id);
    }
    await saveAll(tasks);
  }

  @override
  Future<void> saveAll(List<Task> items) async {
    try {
      await _file.parent.create(recursive: true);
      final encoder = const JsonEncoder.withIndent('  ');
      final json = encoder.convert(items.map((t) => t.toJson()).toList());
      await _file.writeAsString(json);
    } catch (e) {
      throw StorageException('Erreur d\'écriture : $e');
    }
  }
}

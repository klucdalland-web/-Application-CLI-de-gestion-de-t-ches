import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/interfaces/identifiable.dart';
import 'package:dart1/repositories/repository.dart';

/// Implémentation générique en mémoire pour tout [Identifiable].
class InMemoryRepository<T extends Identifiable> implements Repository<T> {
  final Map<String, T> _store = {};

  @override
  Future<void> delete(String id) async {
    if (!_store.containsKey(id)) {
      throw TaskNotFoundException(id);
    }
    _store.remove(id);
  }

  @override
  Future<T?> findById(String id) async => _store[id];

  @override
  Future<List<T>> getAll() async => _store.values.toList();

  @override
  Future<void> save(T item) async => _store[item.id] = item;

  @override
  Future<void> saveAll(List<T> items) async {
    _store
      ..clear()
      ..addEntries(items.map((item) => MapEntry(item.id, item)));
  }
}

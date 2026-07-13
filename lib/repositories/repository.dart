import 'package:dart1/interfaces/identifiable.dart';

/// Contrat générique pour la persistance d'entités identifiables.
abstract class Repository<T extends Identifiable> {
  Future<List<T>> getAll();

  Future<T?> findById(String id);

  Future<void> save(T item);

  Future<void> delete(String id);

  Future<void> saveAll(List<T> items);
}

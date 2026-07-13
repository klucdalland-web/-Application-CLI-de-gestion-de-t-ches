/// Exception de base pour l'application de gestion de tâches.
class TaskAppException implements Exception {
  final String message;

  const TaskAppException(this.message);

  @override
  String toString() => message;
}

/// Levée lorsqu'une tâche est introuvable.
class TaskNotFoundException extends TaskAppException {
  TaskNotFoundException(String id)
      : super('Tâche introuvable : $id');
}

/// Levée lorsque les données d'une tâche sont invalides.
class InvalidTaskException extends TaskAppException {
  InvalidTaskException(super.message);
}

/// Levée lors d'une erreur de lecture/écriture du stockage.
class StorageException extends TaskAppException {
  StorageException(super.message);
}

/// Levée lorsqu'une commande CLI est invalide.
class CliException extends TaskAppException {
  CliException(super.message);
}

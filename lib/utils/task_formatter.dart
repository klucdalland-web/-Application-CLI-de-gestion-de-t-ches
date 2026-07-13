import 'package:dart1/models/task.dart';

/// Utilise le polymorphisme sur la classe abstraite [Task].
String formatTaskLabel(Task task) => task.displayLabel;

/// Traite une liste hétérogène de sous-classes [Task].
List<String> formatTaskLabels(List<Task> tasks) =>
    tasks.map(formatTaskLabel).toList();

library;

export 'cli/cli_runner.dart';
export 'exceptions/task_exceptions.dart';
export 'interfaces/completable.dart';
export 'interfaces/identifiable.dart';
export 'models/checklist_item.dart';
export 'models/priority.dart';
export 'models/tag.dart';
export 'models/task.dart';
export 'repositories/in_memory_repository.dart';
export 'repositories/json_task_repository.dart';
export 'repositories/repository.dart';
export 'services/task_service.dart';
export 'utils/task_formatter.dart';

import 'dart:io';

import 'package:dart1/cli/cli_runner.dart';
import 'package:dart1/repositories/json_task_repository.dart';
import 'package:dart1/services/task_service.dart';
import 'package:path/path.dart' as p;

/// Lance l'application CLI avec le fichier de données par défaut.
Future<int> runApp(List<String> args, {String? dataFilePath}) async {
  final path = dataFilePath ?? _defaultDataPath();
  final repository = JsonTaskRepository(File(path));
  final service = TaskService(repository);
  final cli = CliRunner(service);
  return cli.run(args);
}

String _defaultDataPath() {
  final home = Platform.environment['HOME'] ?? '.';
  return p.join(home, '.dart1', 'tasks.json');
}

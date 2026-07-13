import 'dart:io';

import 'package:dart1/exceptions/task_exceptions.dart';
import 'package:dart1/models/priority.dart';
import 'package:dart1/models/task.dart';
import 'package:dart1/services/task_service.dart';

/// Point d'entrée CLI : parse les arguments et délègue au service.
class CliRunner {
  final TaskService _service;

  CliRunner(this._service);

  Future<int> run(List<String> args) async {
    if (args.isEmpty) {
      _printHelp();
      return 0;
    }

    try {
      return await _dispatch(args);
    } on TaskAppException catch (e) {
      stderr.writeln('Erreur : $e');
      return 1;
    } catch (e) {
      stderr.writeln('Erreur inattendue : $e');
      return 1;
    }
  }

  Future<int> _dispatch(List<String> args) async {
    final command = args.first.toLowerCase();

    return switch (command) {
      'add' || 'a' => await _handleAdd(args.sublist(1)),
      'list' || 'l' => await _handleList(args.sublist(1)),
      'complete' || 'c' => await _handleComplete(args.sublist(1)),
      'delete' || 'd' => await _handleDelete(args.sublist(1)),
      'help' || 'h' || '--help' || '-h' => _printHelpReturn(),
      _ => throw CliException(
          'Commande inconnue : $command. Tapez "help" pour l\'aide.'),
    };
  }

  Future<int> _handleAdd(List<String> args) async {
    if (args.isEmpty) {
      throw CliException(
        'Usage : add <titre> [--priority low|medium|high] [--due AAAA-MM-JJ] [--urgent]',
      );
    }

    var priority = Priority.medium;
    DateTime? dueDate;
    var urgent = false;
    final titleParts = <String>[];

    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (arg == '--priority' || arg == '-p') {
        if (i + 1 >= args.length) {
          throw CliException('Option --priority requiert une valeur.');
        }
        priority = Priority.fromString(args[++i]);
      } else if (arg == '--due' || arg == '-d') {
        if (i + 1 >= args.length) {
          throw CliException('Option --due requiert une date (AAAA-MM-JJ).');
        }
        dueDate = _parseDate(args[++i]);
      } else if (arg == '--urgent' || arg == '-u') {
        urgent = true;
      } else {
        titleParts.add(arg);
      }
    }

    final title = titleParts.join(' ');
    final task = await _service.addTask(
      title: title,
      priority: priority,
      dueDate: dueDate,
      urgent: urgent,
    );

    stdout.writeln('Tâche ajoutée : [${task.id}] ${task.displayLabel}');
    return 0;
  }

  Future<int> _handleList(List<String> args) async {
    var sort = SortMode.priority;

    for (var i = 0; i < args.length; i++) {
      if (args[i] == '--sort' || args[i] == '-s') {
        if (i + 1 < args.length) {
          sort = args[i + 1] == 'date' ? SortMode.date : SortMode.priority;
          i++;
        }
      } else if (args[i].startsWith('--sort=')) {
        final value = args[i].split('=').last;
        sort = value == 'date' ? SortMode.date : SortMode.priority;
      }
    }

    final tasks = await _service.listTasks(sort: sort);
    if (tasks.isEmpty) {
      stdout.writeln('Aucune tâche.');
      return 0;
    }

    stdout.writeln('Tâches (tri : ${sort.name}) :');
    stdout.writeln('─' * 60);
    for (final task in tasks) {
      stdout.writeln(_formatTask(task));
    }
    return 0;
  }

  Future<int> _handleComplete(List<String> args) async {
    if (args.isEmpty) {
      throw CliException('Usage : complete <id>');
    }
    final task = await _service.completeTask(args.first);
    stdout.writeln('Tâche terminée : [${task.id}] ${task.displayLabel}');
    return 0;
  }

  Future<int> _handleDelete(List<String> args) async {
    if (args.isEmpty) {
      throw CliException('Usage : delete <id>');
    }
    await _service.deleteTask(args.first);
    stdout.writeln('Tâche supprimée : ${args.first}');
    return 0;
  }

  int _printHelpReturn() {
    _printHelp();
    return 0;
  }

  void _printHelp() {
    stdout.writeln('''
Gestionnaire de tâches CLI

Usage :
  dart run bin/dart1.dart <commande> [options]

Commandes :
  add <titre>     Ajouter une tâche
    -p, --priority  Priorité : low, medium, high (défaut : medium)
    -d, --due       Date limite (AAAA-MM-JJ)
    -u, --urgent    Créer une tâche urgente (priorité haute forcée)

  list            Lister toutes les tâches
    -s, --sort      Tri : priority (défaut) ou date

  complete <id>   Marquer une tâche comme terminée
  delete <id>     Supprimer une tâche
  help            Afficher cette aide

Exemples :
  dart run bin/dart1.dart add "Réviser Dart" --priority high --due 2026-07-20
  dart run bin/dart1.dart add "Bug critique" --urgent --due 2026-07-14
  dart run bin/dart1.dart list --sort date
  dart run bin/dart1.dart complete task_123_1
''');
  }

  String _formatTask(Task task) {
    final status = task.isCompleted ? '✓' : '○';
    final priority = task.priority.label.padRight(7);
    final due = task.dueDate != null
        ? task.dueDate!.toIso8601String().substring(0, 10)
        : '—';
    final overdue = task.isOverdue ? ' [EN RETARD]' : '';
    return '$status [${task.id}] $priority | échéance: $due | ${task.displayLabel}$overdue';
  }

  DateTime _parseDate(String value) {
    try {
      final parts = value.split('-');
      if (parts.length != 3) throw const FormatException('format invalide');
      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    } catch (_) {
      throw CliException('Date invalide : $value (format attendu : AAAA-MM-JJ)');
    }
  }
}

# Gestionnaire de tâches CLI — Dart

Application en ligne de commande de gestion de tâches écrite en **Dart pur** (sans Flutter).

## Prérequis

- [Dart SDK](https://dart.dev/get-dart) >= 3.11

## Installation

```bash
git clone git@github.com:klucdalland-web/-Application-CLI-de-gestion-de-t-ches.git
cd -Application-CLI-de-gestion-de-t-ches
dart pub get
```

## Lancer l'application

```bash
dart run bin/main.dart help
```

Les tâches sont persistées dans `~/.dart1/tasks.json`.

### Commandes

| Commande | Description |
|----------|-------------|
| `add <titre>` | Ajouter une tâche |
| `list` | Lister toutes les tâches |
| `complete <id>` | Marquer une tâche comme terminée |
| `delete <id>` | Supprimer une tâche |
| `help` | Afficher l'aide |

### Options

**add**
- `-p, --priority` : `low`, `medium`, `high` (défaut : `medium`)
- `-d, --due` : date limite au format `AAAA-MM-JJ`
- `-u, --urgent` : créer une [UrgentTask](lib/models/task.dart) (priorité haute forcée)

**list**
- `-s, --sort` : `priority` (défaut) ou `date`

### Exemples

```bash
dart run bin/main.dart add "Réviser Dart" --priority high --due 2026-07-20
dart run bin/main.dart add "Bug critique" --urgent --due 2026-07-14
dart run bin/main.dart list
dart run bin/main.dart list --sort date
dart run bin/main.dart complete task_1234567890_1
dart run bin/main.dart delete task_1234567890_1
```

## Lancer les tests

```bash
dart test
```

10 tests unitaires couvrent le service, les modèles et la sérialisation JSON.

## Architecture

```
lib/
├── cli/cli_runner.dart          # Interface CLI
├── exceptions/                  # Exceptions personnalisées
├── interfaces/                  # Identifiable, Completable
├── models/
│   ├── task.dart                # Task (abstraite) → StandardTask, UrgentTask
│   └── priority.dart
├── repositories/
│   ├── repository.dart          # Repository<T> générique
│   └── json_task_repository.dart  # Persistance JSON
└── services/task_service.dart   # Logique métier
```

### Concepts Dart utilisés

- **Classes abstraites et héritage** : `Task` → `StandardTask`, `UrgentTask`
- **Interfaces** : `Identifiable`, `Completable`
- **Génériques** : `Repository<T extends Identifiable>`
- **Exceptions personnalisées** : `TaskNotFoundException`, `InvalidTaskException`, etc.

## Licence

Voir [LICENSE](LICENSE).

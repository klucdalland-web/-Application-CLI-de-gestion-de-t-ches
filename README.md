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

**30+ tests unitaires** répartis par domaine :

| Fichier | Couverture |
|---------|------------|
| `test/interfaces_test.dart` | Interfaces `Identifiable` et `Completable` |
| `test/inheritance_test.dart` | Héritage `Task` → `StandardTask` / `UrgentTask` |
| `test/repository_test.dart` | Génériques `Repository<T extends Identifiable>` |
| `test/task_service_test.dart` | Logique métier (CRUD, tri, erreurs) |
| `test/json_repository_test.dart` | Persistance JSON sur disque |
| `test/priority_test.dart` | Parsing et validation des priorités |
| `test/task_test.dart` | Sérialisation et comportement des modèles |

## Architecture

```mermaid
flowchart TB
    CLI[bin/main.dart] --> Runner[CliRunner]
    Runner --> Service[TaskService]
    Service --> Repo[Repository Task]
    Repo --> JSON[JsonTaskRepository]
    Repo --> Memory[InMemoryRepository T]
    JSON --> File[(tasks.json)]

    subgraph Models
        Task[Task abstract]
        Standard[StandardTask]
        Urgent[UrgentTask]
        Tag[Tag]
        Checklist[ChecklistItem]
        Task --> Standard
        Task --> Urgent
    end

    subgraph Interfaces
        Identifiable
        Completable
    end

    Task -.-> Identifiable
    Task -.-> Completable
    Tag -.-> Identifiable
    Checklist -.-> Identifiable
    Checklist -.-> Completable
```

```
lib/
├── cli/cli_runner.dart              # Interface CLI
├── exceptions/                      # Exceptions personnalisées
├── interfaces/
│   ├── identifiable.dart            # Interface Identifiable
│   └── completable.dart             # Interface Completable
├── models/
│   ├── task.dart                    # Task (abstraite) → StandardTask, UrgentTask
│   ├── priority.dart
│   ├── tag.dart                     # Implémente Identifiable (hors hiérarchie Task)
│   └── checklist_item.dart          # Implémente Identifiable + Completable
├── repositories/
│   ├── repository.dart              # Repository<T> générique
│   ├── in_memory_repository.dart    # Implémentation générique en mémoire
│   └── json_task_repository.dart    # Persistance JSON
├── services/task_service.dart       # Logique métier
└── utils/task_formatter.dart        # Polymorphisme sur Task
```

### Concepts Dart utilisés

- **Classes abstraites et héritage** : `Task` (abstraite) → `StandardTask`, `UrgentTask` avec polymorphisme via `displayLabel`
- **Interfaces** : `Identifiable` (`Tag`, `ChecklistItem`, `Task`) et `Completable` (`ChecklistItem`, `Task`)
- **Génériques** : `Repository<T extends Identifiable>` avec `InMemoryRepository<Task>` et `InMemoryRepository<Tag>`
- **Exceptions personnalisées** : `TaskNotFoundException`, `InvalidTaskException`, `StorageException`, `CliException`

## CI/CD

Un pipeline GitHub Actions (`.github/workflows/ci.yml`) exécute automatiquement :

1. `dart pub get`
2. `dart analyze --fatal-infos`
3. `dart test`

## Évolutions possibles

- Support des sous-commandes interactives
- Filtrage des tâches par statut ou priorité
- Export CSV des tâches

## Licence

Voir [LICENSE](LICENSE).

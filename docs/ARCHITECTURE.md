# Architecture Documentation

This document describes the architecture and design decisions for the Todo App.

## Clean Architecture Overview

The application follows **Clean Architecture** principles, separating code into distinct layers with clear responsibilities and dependencies that flow inward.

```
┌─────────────────────────────────────────────────┐
│                 Presentation                     │
│         (Screens, Widgets, Providers)           │
├─────────────────────────────────────────────────┤
│                   Domain                         │
│           (Entities, Repositories)              │
├─────────────────────────────────────────────────┤
│                    Data                          │
│    (Models, DataSources, Repository Impl)       │
└─────────────────────────────────────────────────┘
```

## Layer Responsibilities

### Domain Layer (`lib/domain/`)

The innermost layer containing business logic and entities. It has **no dependencies** on other layers or external packages.

#### Entities (`entities/`)
- **Todo**: Immutable value object representing a todo item
- Uses `Equatable` for value equality
- Contains `copyWith` for immutable updates

#### Repositories (`repositories/`)
- Abstract interfaces defining data operations
- `TodoRepository`: CRUD operations, filtering, sorting

### Data Layer (`lib/data/`)

Implements the domain layer interfaces. Depends on the domain layer.

#### Models (`models/`)
- **TodoModel**: Hive-annotated data class
- Maps between domain entities and storage format
- Contains `toDomain()` and `fromDomain()` converters

#### Data Sources (`datasources/`)
- **TodoLocalDataSource**: Hive box operations
- Abstract interface + implementation for testability

#### Repositories (`repositories/`)
- **TodoRepositoryImpl**: Implements `TodoRepository`
- Handles filtering, sorting, search logic
- Wraps exceptions in custom `TodoRepositoryException`

### Presentation Layer (`lib/presentation/`)

Contains all UI code. Depends on the domain layer via repository interfaces.

#### Providers (`providers/`)
- **TodoProvider**: Riverpod providers for todo state
- **ThemeProvider**: Theme mode state (light/dark/system)
- Uses `StateNotifier` for complex CRUD operations

#### Screens (`screens/`)
- **HomeScreen**: Main list view with filtering
- **TodoDetailScreen**: Create/edit form

#### Widgets (`widgets/`)
- **TodoCard**: Single todo item display
- **FilterWidgets**: Filter chips, sort dropdown, search bar
- **States**: Empty, loading, error states

### Core Layer (`lib/core/`)

Shared code used across all layers.

#### Theme (`theme/`)
- Material Design 3 configuration
- Light and dark theme definitions
- Priority color palette

#### Constants (`constants/`)
- `AppStrings`: UI text for localization

#### Utils (`utils/`)
- `Extensions`: DateTime and String extensions
- `Validators`: Input validation and sanitization

## State Management

### Riverpod Architecture

```
┌─────────────────────────────────────────┐
│              UI (Widgets)               │
│         ref.watch(todosProvider)        │
├─────────────────────────────────────────┤
│            Providers (State)            │
│   todoFilterProvider, todosProvider     │
├─────────────────────────────────────────┤
│           TodoNotifier (Logic)          │
│        CRUD operations, refresh         │
├─────────────────────────────────────────┤
│          TodoRepository (Data)          │
│         Filtering, persistence          │
└─────────────────────────────────────────┘
```

### Key Providers

| Provider | Type | Purpose |
|----------|------|---------|
| `todosProvider` | FutureProvider | Fetches filtered todo list |
| `todoFilterProvider` | StateProvider | Current filter (all/active/completed) |
| `todoSortProvider` | StateProvider | Current sort order |
| `todoNotifierProvider` | StateNotifier | CRUD operations |
| `themeModeProvider` | StateProvider | Theme mode selection |

## Data Flow

### Creating a Todo

```
1. User fills form → TodoDetailScreen
2. Form validation → TodoValidators
3. Create Todo entity
4. todoNotifierProvider.createTodo()
5. Repository creates TodoModel
6. Hive saves to local storage
7. Providers invalidated → UI refreshes
```

### Reading Todos

```
1. HomeScreen builds → ref.watch(todosProvider)
2. todosProvider → Repository.getTodos()
3. LocalDataSource fetches from Hive
4. Repository applies filters/sort
5. Models converted to entities
6. UI renders TodoCard list
```

## Dependency Injection

Uses Riverpod for DI. Core providers in `lib/core/di/providers.dart`:

```dart
// Box provider (overridden in main)
final todoBoxProvider = Provider<Box<TodoModel>>();

// Data source depends on box
final todoLocalDataSourceProvider = Provider((ref) {
  final box = ref.watch(todoBoxProvider);
  return TodoLocalDataSourceImpl(box);
});

// Repository depends on data source
final todoRepositoryProvider = Provider((ref) {
  final localDataSource = ref.watch(todoLocalDataSourceProvider);
  return TodoRepositoryImpl(localDataSource);
});
```

## Error Handling

- **Repository Layer**: Wraps exceptions in `TodoRepositoryException`
- **Providers**: Use `AsyncValue` for loading/error states
- **UI**: `ErrorState` widget with retry button

## Testing Strategy

| Layer | Test Type | Location |
|-------|-----------|----------|
| Domain | Unit tests | `test/domain/` |
| Data | Unit tests | `test/data/` |
| Presentation | Widget tests | `test/presentation/` |
| Integration | E2E tests | `integration_test/` |

## Future Improvements

- [ ] Remote sync with REST API
- [ ] Offline queue for sync conflicts
- [ ] Todo sharing/collaboration
- [ ] Recurring todos
- [ ] Notifications for due dates

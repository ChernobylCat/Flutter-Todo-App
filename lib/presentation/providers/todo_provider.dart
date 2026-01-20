/// Todo state management providers.
///
/// This file contains all Riverpod providers related to todo state,
/// including the list of todos, filters, and CRUD operations.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:todo_app/core/di/providers.dart';
import 'package:todo_app/domain/entities/todo.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

const _uuid = Uuid();

/// Provider for the current filter setting.
final todoFilterProvider = StateProvider<TodoFilter>((ref) => TodoFilter.all);

/// Provider for the current sort setting.
final todoSortProvider = StateProvider<TodoSort>((ref) => TodoSort.createdAtDesc);

/// Provider for the current search query.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Provider for the currently selected category filter.
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

/// Provider for the list of todos based on current filters.
final todosProvider = FutureProvider<List<Todo>>((ref) async {
  final repository = ref.watch(todoRepositoryProvider);
  final filter = ref.watch(todoFilterProvider);
  final sort = ref.watch(todoSortProvider);
  final searchQuery = ref.watch(searchQueryProvider);
  final category = ref.watch(selectedCategoryProvider);

  return repository.getTodos(
    filter: filter,
    sort: sort,
    searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
    category: category,
  );
});

/// Provider for available categories.
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final repository = ref.watch(todoRepositoryProvider);
  return repository.getCategories();
});

/// Provider for todo statistics.
final todoStatsProvider = Provider<AsyncValue<TodoStats>>((ref) {
  final todosAsync = ref.watch(todosProvider);
  
  return todosAsync.when(
    data: (todos) {
      final total = todos.length;
      final completed = todos.where((t) => t.isCompleted).length;
      final active = total - completed;
      final overdue = todos.where((t) => t.isOverdue).length;
      
      return AsyncValue.data(TodoStats(
        total: total,
        completed: completed,
        active: active,
        overdue: overdue,
      ));
    },
    loading: AsyncValue.loading,
    error: AsyncValue.error,
  );
});

/// Statistics about todos.
class TodoStats {
  const TodoStats({
    required this.total,
    required this.completed,
    required this.active,
    required this.overdue,
  });

  final int total;
  final int completed;
  final int active;
  final int overdue;

  double get completionPercentage => total == 0 ? 0 : (completed / total) * 100;
}

/// Notifier for todo CRUD operations.
class TodoNotifier extends StateNotifier<AsyncValue<void>> {
  TodoNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  final TodoRepository _repository;
  final Ref _ref;

  /// Creates a new todo.
  Future<bool> createTodo({
    required String title,
    String description = '',
    Priority priority = Priority.medium,
    String? category,
    DateTime? dueDate,
  }) async {
    state = const AsyncValue.loading();
    
    try {
      final todo = Todo(
        id: _uuid.v4(),
        title: title,
        description: description,
        priority: priority,
        category: category,
        dueDate: dueDate,
        createdAt: DateTime.now(),
      );
      
      await _repository.createTodo(todo);
      _invalidateTodos();
      state = const AsyncValue.data(null);
      return true;
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Updates an existing todo.
  Future<bool> updateTodo(Todo todo) async {
    state = const AsyncValue.loading();
    
    try {
      await _repository.updateTodo(todo);
      _invalidateTodos();
      state = const AsyncValue.data(null);
      return true;
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Toggles the completion status of a todo.
  Future<bool> toggleCompletion(String id) async {
    try {
      await _repository.toggleTodoCompletion(id);
      _invalidateTodos();
      return true;
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Deletes a todo.
  Future<bool> deleteTodo(String id) async {
    try {
      await _repository.deleteTodo(id);
      _invalidateTodos();
      return true;
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Deletes all completed todos.
  Future<int> deleteCompletedTodos() async {
    try {
      final count = await _repository.deleteCompletedTodos();
      _invalidateTodos();
      return count;
    } on Exception {
      return 0;
    }
  }

  void _invalidateTodos() {
    _ref.invalidate(todosProvider);
    _ref.invalidate(categoriesProvider);
  }
}

/// Provider for the todo notifier.
final todoNotifierProvider =
    StateNotifierProvider<TodoNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(todoRepositoryProvider);
  return TodoNotifier(repository, ref);
});

/// Provider for getting a single todo by ID.
final todoByIdProvider = FutureProvider.family<Todo?, String>((ref, id) async {
  final repository = ref.watch(todoRepositoryProvider);
  return repository.getTodoById(id);
});

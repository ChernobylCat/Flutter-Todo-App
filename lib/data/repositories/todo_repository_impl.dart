/// Repository implementation for todo operations.
///
/// This class implements the [TodoRepository] interface using
/// local data sources for persistence.
library;

import 'package:todo_app/data/datasources/local/todo_local_datasource.dart';
import 'package:todo_app/data/models/todo_model.dart';
import 'package:todo_app/domain/entities/todo.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Implementation of [TodoRepository] using local storage.
class TodoRepositoryImpl implements TodoRepository {
  /// Creates a new [TodoRepositoryImpl].
  TodoRepositoryImpl(this._localDataSource);

  final TodoLocalDataSource _localDataSource;

  @override
  Future<List<Todo>> getTodos({
    TodoFilter filter = TodoFilter.all,
    TodoSort sort = TodoSort.createdAtDesc,
    String? searchQuery,
    String? category,
  }) async {
    try {
      final models = await _localDataSource.getAllTodos();
      var todos = models.map((model) => model.toDomain()).toList();

      // Apply filter
      todos = _applyFilter(todos, filter);

      // Apply category filter
      if (category != null && category.isNotEmpty) {
        todos = todos.where((todo) => todo.category == category).toList();
      }

      // Apply search
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        todos = todos
            .where(
              (todo) =>
                  todo.title.toLowerCase().contains(query) ||
                  todo.description.toLowerCase().contains(query),
            )
            .toList();
      }

      // Apply sort
      todos = _applySort(todos, sort);

      return todos;
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to get todos', e);
    }
  }

  @override
  Future<Todo?> getTodoById(String id) async {
    try {
      final model = await _localDataSource.getTodoById(id);
      return model?.toDomain();
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to get todo by id', e);
    }
  }

  @override
  Future<Todo> createTodo(Todo todo) async {
    try {
      final model = TodoModel.fromDomain(todo);
      await _localDataSource.saveTodo(model);
      return todo;
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to create todo', e);
    }
  }

  @override
  Future<Todo> updateTodo(Todo todo) async {
    try {
      final updatedTodo = todo.copyWith(updatedAt: DateTime.now());
      final model = TodoModel.fromDomain(updatedTodo);
      await _localDataSource.saveTodo(model);
      return updatedTodo;
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to update todo', e);
    }
  }

  @override
  Future<bool> deleteTodo(String id) async {
    try {
      return _localDataSource.deleteTodo(id);
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to delete todo', e);
    }
  }

  @override
  Future<int> deleteCompletedTodos() async {
    try {
      return _localDataSource.deleteCompletedTodos();
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to delete completed todos', e);
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      return _localDataSource.getCategories();
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to get categories', e);
    }
  }

  @override
  Future<Todo> toggleTodoCompletion(String id) async {
    try {
      final todo = await getTodoById(id);
      if (todo == null) {
        throw const TodoRepositoryException('Todo not found');
      }
      return updateTodo(todo.copyWith(isCompleted: !todo.isCompleted));
    } on TodoRepositoryException {
      rethrow;
    } on Exception catch (e) {
      throw TodoRepositoryException('Failed to toggle todo completion', e);
    }
  }

  List<Todo> _applyFilter(List<Todo> todos, TodoFilter filter) {
    switch (filter) {
      case TodoFilter.all:
        return todos;
      case TodoFilter.active:
        return todos.where((todo) => !todo.isCompleted).toList();
      case TodoFilter.completed:
        return todos.where((todo) => todo.isCompleted).toList();
    }
  }

  List<Todo> _applySort(List<Todo> todos, TodoSort sort) {
    switch (sort) {
      case TodoSort.createdAtDesc:
        return todos..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case TodoSort.createdAtAsc:
        return todos..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case TodoSort.dueDateAsc:
        return todos
          ..sort((a, b) {
            if (a.dueDate == null && b.dueDate == null) return 0;
            if (a.dueDate == null) return 1;
            if (b.dueDate == null) return -1;
            return a.dueDate!.compareTo(b.dueDate!);
          });
      case TodoSort.dueDateDesc:
        return todos
          ..sort((a, b) {
            if (a.dueDate == null && b.dueDate == null) return 0;
            if (a.dueDate == null) return 1;
            if (b.dueDate == null) return -1;
            return b.dueDate!.compareTo(a.dueDate!);
          });
      case TodoSort.priorityDesc:
        return todos
          ..sort((a, b) => b.priority.sortOrder.compareTo(a.priority.sortOrder));
      case TodoSort.priorityAsc:
        return todos
          ..sort((a, b) => a.priority.sortOrder.compareTo(b.priority.sortOrder));
      case TodoSort.titleAsc:
        return todos
          ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case TodoSort.titleDesc:
        return todos
          ..sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
    }
  }
}

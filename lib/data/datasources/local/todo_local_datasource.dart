/// Local data source for todo operations using Hive.
///
/// This class handles all direct interactions with the Hive database
/// for todo storage and retrieval.
library;

import 'package:hive/hive.dart';

import 'package:todo_app/data/models/todo_model.dart';

/// The name of the Hive box for storing todos.
const String todoBoxName = 'todos';

/// Local data source interface for todo operations.
abstract class TodoLocalDataSource {
  /// Gets all todos from local storage.
  Future<List<TodoModel>> getAllTodos();

  /// Gets a todo by ID.
  Future<TodoModel?> getTodoById(String id);

  /// Saves a todo to local storage.
  Future<void> saveTodo(TodoModel todo);

  /// Deletes a todo by ID.
  Future<bool> deleteTodo(String id);

  /// Deletes all completed todos.
  Future<int> deleteCompletedTodos();

  /// Gets all unique categories.
  Future<List<String>> getCategories();
}

/// Hive implementation of [TodoLocalDataSource].
class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  /// Creates a new [TodoLocalDataSourceImpl].
  TodoLocalDataSourceImpl(this._box);

  final Box<TodoModel> _box;

  @override
  Future<List<TodoModel>> getAllTodos() async => _box.values.toList();

  @override
  Future<TodoModel?> getTodoById(String id) async {
    try {
      return _box.values.firstWhere((todo) => todo.id == id);
    } on StateError {
      return null;
    }
  }

  @override
  Future<void> saveTodo(TodoModel todo) async {
    await _box.put(todo.id, todo);
  }

  @override
  Future<bool> deleteTodo(String id) async {
    final exists = _box.containsKey(id);
    if (exists) {
      await _box.delete(id);
      return true;
    }
    return false;
  }

  @override
  Future<int> deleteCompletedTodos() async {
    final completedIds =
        _box.values.where((todo) => todo.isCompleted).map((todo) => todo.id).toList();

    for (final id in completedIds) {
      await _box.delete(id);
    }

    return completedIds.length;
  }

  @override
  Future<List<String>> getCategories() async {
    final categories = _box.values
        .map((todo) => todo.category)
        .where((category) => category != null && category.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList();

    categories.sort();
    return categories;
  }
}

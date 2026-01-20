/// Repository interface for todo operations.
///
/// This abstract class defines the contract for data access operations
/// related to todos. It follows the Repository pattern to abstract
/// the data layer from the rest of the application.
library;

import 'package:todo_app/domain/entities/todo.dart';

/// Filter options for querying todos.
enum TodoFilter {
  /// Show all todos.
  all,

  /// Show only active (incomplete) todos.
  active,

  /// Show only completed todos.
  completed,
}

/// Sort options for ordering todos.
enum TodoSort {
  /// Sort by creation date (newest first).
  createdAtDesc,

  /// Sort by creation date (oldest first).
  createdAtAsc,

  /// Sort by due date (earliest first).
  dueDateAsc,

  /// Sort by due date (latest first).
  dueDateDesc,

  /// Sort by priority (highest first).
  priorityDesc,

  /// Sort by priority (lowest first).
  priorityAsc,

  /// Sort alphabetically by title (A-Z).
  titleAsc,

  /// Sort alphabetically by title (Z-A).
  titleDesc,
}

/// Abstract repository interface for todo operations.
///
/// Implementations of this interface handle the actual data storage
/// and retrieval logic (e.g., local database, remote API).
abstract class TodoRepository {
  /// Retrieves all todos, optionally filtered and sorted.
  ///
  /// [filter] - Optional filter to apply (all, active, completed).
  /// [sort] - Optional sort order to apply.
  /// [searchQuery] - Optional search query to filter by title/description.
  /// [category] - Optional category to filter by.
  Future<List<Todo>> getTodos({
    TodoFilter filter = TodoFilter.all,
    TodoSort sort = TodoSort.createdAtDesc,
    String? searchQuery,
    String? category,
  });

  /// Retrieves a single todo by its ID.
  ///
  /// Returns `null` if no todo with the given ID exists.
  Future<Todo?> getTodoById(String id);

  /// Creates a new todo and returns the created entity.
  ///
  /// Throws [TodoRepositoryException] if the operation fails.
  Future<Todo> createTodo(Todo todo);

  /// Updates an existing todo and returns the updated entity.
  ///
  /// Throws [TodoRepositoryException] if the todo doesn't exist
  /// or the operation fails.
  Future<Todo> updateTodo(Todo todo);

  /// Deletes a todo by its ID.
  ///
  /// Returns `true` if the todo was deleted, `false` if it didn't exist.
  Future<bool> deleteTodo(String id);

  /// Deletes all completed todos.
  ///
  /// Returns the number of todos deleted.
  Future<int> deleteCompletedTodos();

  /// Retrieves all unique categories from existing todos.
  Future<List<String>> getCategories();

  /// Marks a todo as completed or incomplete.
  ///
  /// This is a convenience method that updates only the completion status.
  Future<Todo> toggleTodoCompletion(String id);
}

/// Exception thrown when a repository operation fails.
class TodoRepositoryException implements Exception {
  /// Creates a new [TodoRepositoryException].
  const TodoRepositoryException(this.message, [this.cause]);

  /// Human-readable error message.
  final String message;

  /// The underlying cause of the exception, if any.
  final Object? cause;

  @override
  String toString() =>
      'TodoRepositoryException: $message${cause != null ? ' (caused by: $cause)' : ''}';
}

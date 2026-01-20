/// Todo entity representing a task item in the domain layer.
///
/// This is an immutable class that represents the core business entity
/// for todo items. It is independent of any data storage or UI concerns.
library;

import 'package:equatable/equatable.dart';

/// Priority levels for todo items.
enum Priority {
  /// Low priority task
  low,

  /// Medium priority task
  medium,

  /// High priority task
  high,
}

/// Extension to get display properties for [Priority].
extension PriorityExtension on Priority {
  /// Returns the display name for the priority.
  String get displayName {
    switch (this) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
    }
  }

  /// Returns the sort order (higher priority = higher value).
  int get sortOrder {
    switch (this) {
      case Priority.low:
        return 0;
      case Priority.medium:
        return 1;
      case Priority.high:
        return 2;
    }
  }
}

/// Represents a todo item in the application.
///
/// This is an immutable value object that contains all the data
/// associated with a single todo task.
class Todo extends Equatable {
  /// Creates a new [Todo] instance.
  const Todo({
    required this.id,
    required this.title,
    required this.createdAt,
    this.description = '',
    this.isCompleted = false,
    this.category,
    this.priority = Priority.medium,
    this.dueDate,
    this.updatedAt,
  });

  /// Unique identifier for the todo.
  final String id;

  /// Title of the todo item.
  final String title;

  /// Optional description providing more details.
  final String description;

  /// Whether the todo has been completed.
  final bool isCompleted;

  /// Optional category for organizing todos.
  final String? category;

  /// Priority level of the todo.
  final Priority priority;

  /// Optional due date for the todo.
  final DateTime? dueDate;

  /// Timestamp when the todo was created.
  final DateTime createdAt;

  /// Timestamp when the todo was last updated.
  final DateTime? updatedAt;

  /// Creates a copy of this todo with the given fields replaced.
  Todo copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? category,
    Priority? priority,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Todo(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        isCompleted: isCompleted ?? this.isCompleted,
        category: category ?? this.category,
        priority: priority ?? this.priority,
        dueDate: dueDate ?? this.dueDate,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  /// Returns true if the todo is overdue.
  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return dueDate!.isBefore(DateTime.now());
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        isCompleted,
        category,
        priority,
        dueDate,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() => 'Todo(id: $id, title: $title, isCompleted: $isCompleted)';
}

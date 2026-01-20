/// Hive-compatible todo model for local persistence.
///
/// This model is used by Hive for serialization and deserialization.
/// It maps to and from the domain [Todo] entity.
library;

import 'package:hive/hive.dart';

import 'package:todo_app/domain/entities/todo.dart';

part 'todo_model.g.dart';

/// Hive type adapter ID for [TodoModel].
const int todoModelTypeId = 0;

/// Hive type adapter ID for [PriorityModel].
const int priorityModelTypeId = 1;

/// Hive-compatible priority enum.
@HiveType(typeId: priorityModelTypeId)
enum PriorityModel {
  /// Low priority.
  @HiveField(0)
  low,

  /// Medium priority.
  @HiveField(1)
  medium,

  /// High priority.
  @HiveField(2)
  high,
}

/// Extension to convert between [PriorityModel] and domain [Priority].
extension PriorityModelExtension on PriorityModel {
  /// Converts this model to a domain [Priority].
  Priority toDomain() {
    switch (this) {
      case PriorityModel.low:
        return Priority.low;
      case PriorityModel.medium:
        return Priority.medium;
      case PriorityModel.high:
        return Priority.high;
    }
  }

  /// Creates a [PriorityModel] from a domain [Priority].
  static PriorityModel fromDomain(Priority priority) {
    switch (priority) {
      case Priority.low:
        return PriorityModel.low;
      case Priority.medium:
        return PriorityModel.medium;
      case Priority.high:
        return PriorityModel.high;
    }
  }
}

/// Hive-compatible todo model.
///
/// This model is annotated with Hive type information for automatic
/// serialization. Use [toDomain] and [fromDomain] to convert between
/// this model and the domain [Todo] entity.
@HiveType(typeId: todoModelTypeId)
class TodoModel extends HiveObject {
  /// Creates a new [TodoModel] instance.
  TodoModel({
    required this.id,
    required this.title,
    required this.createdAt,
    this.description = '',
    this.isCompleted = false,
    this.category,
    this.priority = PriorityModel.medium,
    this.dueDate,
    this.updatedAt,
  });

  /// Creates a [TodoModel] from a domain [Todo].
  factory TodoModel.fromDomain(Todo todo) => TodoModel(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        isCompleted: todo.isCompleted,
        category: todo.category,
        priority: PriorityModelExtension.fromDomain(todo.priority),
        dueDate: todo.dueDate,
        createdAt: todo.createdAt,
        updatedAt: todo.updatedAt,
      );

  /// Unique identifier.
  @HiveField(0)
  String id;

  /// Todo title.
  @HiveField(1)
  String title;

  /// Todo description.
  @HiveField(2)
  String description;

  /// Completion status.
  @HiveField(3)
  bool isCompleted;

  /// Optional category.
  @HiveField(4)
  String? category;

  /// Priority level.
  @HiveField(5)
  PriorityModel priority;

  /// Optional due date.
  @HiveField(6)
  DateTime? dueDate;

  /// Creation timestamp.
  @HiveField(7)
  DateTime createdAt;

  /// Last update timestamp.
  @HiveField(8)
  DateTime? updatedAt;

  /// Converts this model to a domain [Todo].
  Todo toDomain() => Todo(
        id: id,
        title: title,
        description: description,
        isCompleted: isCompleted,
        category: category,
        priority: priority.toDomain(),
        dueDate: dueDate,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

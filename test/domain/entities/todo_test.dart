/// Unit tests for the Todo entity.
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:todo_app/domain/entities/todo.dart';

void main() {
  group('Todo Entity', () {
    late Todo todo;

    setUp(() {
      todo = Todo(
        id: 'test-id',
        title: 'Test Todo',
        description: 'Test Description',
        isCompleted: false,
        category: 'Work',
        priority: Priority.medium,
        dueDate: DateTime(2026, 1, 15),
        createdAt: DateTime(2026, 1, 8),
      );
    });

    test('should create a valid Todo instance', () {
      expect(todo.id, 'test-id');
      expect(todo.title, 'Test Todo');
      expect(todo.description, 'Test Description');
      expect(todo.isCompleted, false);
      expect(todo.category, 'Work');
      expect(todo.priority, Priority.medium);
      expect(todo.dueDate, DateTime(2026, 1, 15));
    });

    test('copyWith should create a new instance with updated values', () {
      final updatedTodo = todo.copyWith(
        title: 'Updated Title',
        isCompleted: true,
      );

      expect(updatedTodo.title, 'Updated Title');
      expect(updatedTodo.isCompleted, true);
      // Other values should remain unchanged
      expect(updatedTodo.id, todo.id);
      expect(updatedTodo.description, todo.description);
      expect(updatedTodo.category, todo.category);
    });

    test('isOverdue should return true for past due dates on incomplete todos', () {
      final overdueTodo = todo.copyWith(
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        isCompleted: false,
      );

      expect(overdueTodo.isOverdue, true);
    });

    test('isOverdue should return false for completed todos', () {
      final completedTodo = todo.copyWith(
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        isCompleted: true,
      );

      expect(completedTodo.isOverdue, false);
    });

    test('isOverdue should return false for todos without due date', () {
      final noDueDateTodo = Todo(
        id: 'test-id',
        title: 'Test',
        createdAt: DateTime.now(),
      );

      expect(noDueDateTodo.isOverdue, false);
    });

    test('should be equal when all properties match', () {
      final todo1 = todo;
      final todo2 = Todo(
        id: 'test-id',
        title: 'Test Todo',
        description: 'Test Description',
        isCompleted: false,
        category: 'Work',
        priority: Priority.medium,
        dueDate: DateTime(2026, 1, 15),
        createdAt: DateTime(2026, 1, 8),
      );

      expect(todo1, equals(todo2));
    });
  });

  group('Priority', () {
    test('displayName should return correct values', () {
      expect(Priority.low.displayName, 'Low');
      expect(Priority.medium.displayName, 'Medium');
      expect(Priority.high.displayName, 'High');
    });

    test('sortOrder should return correct values', () {
      expect(Priority.low.sortOrder, 0);
      expect(Priority.medium.sortOrder, 1);
      expect(Priority.high.sortOrder, 2);
    });
  });
}

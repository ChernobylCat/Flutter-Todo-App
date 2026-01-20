/// Application dependency injection and provider configuration.
///
/// This file sets up all Riverpod providers for the application,
/// including the data layer dependencies.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:todo_app/data/datasources/local/todo_local_datasource.dart';
import 'package:todo_app/data/models/todo_model.dart';
import 'package:todo_app/data/repositories/todo_repository_impl.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';

/// Provider for the Hive box containing todos.
///
/// This must be overridden in main.dart after Hive initialization.
final todoBoxProvider = Provider<Box<TodoModel>>((ref) {
  throw UnimplementedError('todoBoxProvider must be overridden');
});

/// Provider for the local data source.
final todoLocalDataSourceProvider = Provider<TodoLocalDataSource>((ref) {
  final box = ref.watch(todoBoxProvider);
  return TodoLocalDataSourceImpl(box);
});

/// Provider for the todo repository.
final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final localDataSource = ref.watch(todoLocalDataSourceProvider);
  return TodoRepositoryImpl(localDataSource);
});

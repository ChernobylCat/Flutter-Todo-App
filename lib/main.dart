/// Main entry point for the Todo application.
///
/// This file initializes Hive for local storage and sets up the
/// Riverpod provider scope with all necessary dependencies.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:todo_app/core/di/providers.dart';
import 'package:todo_app/core/router/app_router.dart';
import 'package:todo_app/core/theme/app_theme.dart';
import 'package:todo_app/data/datasources/local/todo_local_datasource.dart';
import 'package:todo_app/data/models/todo_model.dart';
import 'package:todo_app/presentation/providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(TodoModelAdapter());
  Hive.registerAdapter(PriorityModelAdapter());

  // Open the todos box
  final todoBox = await Hive.openBox<TodoModel>(todoBoxName);

  runApp(
    ProviderScope(
      overrides: [
        // Override the todoBox provider with the initialized box
        todoBoxProvider.overrideWithValue(todoBox),
      ],
      child: const TodoApp(),
    ),
  );
}

/// The root widget of the application.
class TodoApp extends ConsumerWidget {
  /// Creates a [TodoApp].
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}

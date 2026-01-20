/// Application routing configuration using GoRouter.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:todo_app/presentation/screens/home_screen.dart';
import 'package:todo_app/presentation/screens/todo_detail_screen.dart';

/// The main router configuration for the app.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/todo/:id',
      name: 'todoDetail',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return TodoDetailScreen(
          todoId: id == 'new' ? null : id,
        );
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            'Page not found',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(state.uri.toString()),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Go Home'),
          ),
        ],
      ),
    ),
  ),
);

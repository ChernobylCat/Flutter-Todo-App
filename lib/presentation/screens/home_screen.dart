/// Home screen displaying the list of todos.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:todo_app/core/constants/app_strings.dart';
import 'package:todo_app/core/theme/app_theme.dart';
import 'package:todo_app/domain/entities/todo.dart';
import 'package:todo_app/presentation/providers/todo_provider.dart';
import 'package:todo_app/presentation/providers/theme_provider.dart';
import 'package:todo_app/presentation/widgets/filter_widgets.dart';
import 'package:todo_app/presentation/widgets/states.dart';
import 'package:todo_app/presentation/widgets/todo_card.dart';

/// Main home screen showing the todo list.
class HomeScreen extends ConsumerWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todosProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.todos),
        actions: [
          const TodoSearchBar(),
          const SortDropdown(),
          _ThemeToggle(),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Priority Bar Chart
          const _PriorityBarChart(),

          // Stats card
          const _StatsCard(),

          // Status filter chips (All/Active/Completed)
          const Padding(
            padding: EdgeInsets.only(top: 8, bottom: 4),
            child: FilterChips(),
          ),

          // Category filter chips
          const _CategoryFilterChips(),

          const SizedBox(height: 8),

          // Todo list
          Expanded(
            child: todosAsync.when(
              data: (todos) {
                if (todos.isEmpty) {
                  return const EmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(todosProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];
                      return TodoCard(
                        todo: todo,
                        onToggle: () {
                          ref
                              .read(todoNotifierProvider.notifier)
                              .toggleCompletion(todo.id);
                        },
                        onTap: () => context.push('/todo/${todo.id}'),
                        onDelete: () {
                          ref
                              .read(todoNotifierProvider.notifier)
                              .deleteTodo(todo.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(AppStrings.todoDeleted),
                              action: SnackBarAction(
                                label: AppStrings.undo,
                                onPressed: () {
                                  // TODO: Implement undo functionality
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(
                message: error.toString(),
                onRetry: () => ref.invalidate(todosProvider),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/todo/new'),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addTodo),
      ),
    );
  }
}

class _StatsCard extends ConsumerWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(todoStatsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return statsAsync.when(
      data: (stats) {
        if (stats.total == 0) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorScheme.primary.withAlpha(30),
                colorScheme.secondary.withAlpha(30),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outline.withAlpha(50)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Total',
                value: stats.total.toString(),
                color: colorScheme.primary,
              ),
              _StatItem(
                label: 'Active',
                value: stats.active.toString(),
                color: colorScheme.secondary,
              ),
              _StatItem(
                label: 'Done',
                value: stats.completed.toString(),
                color: Colors.green,
              ),
              if (stats.overdue > 0)
                _StatItem(
                  label: 'Overdue',
                  value: stats.overdue.toString(),
                  color: colorScheme.error,
                ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ThemeToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return IconButton(
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: () {
        ref.read(themeModeProvider.notifier).state =
            isDark ? ThemeMode.light : ThemeMode.dark;
      },
      tooltip: isDark ? AppStrings.lightMode : AppStrings.darkMode,
    );
  }
}

/// Priority bar chart showing distribution of todos by priority.
class _PriorityBarChart extends ConsumerWidget {
  const _PriorityBarChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todosProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return todosAsync.when(
      data: (todos) {
        if (todos.isEmpty) return const SizedBox.shrink();

        // Count by priority
        final lowCount = todos.where((t) => t.priority == Priority.low).length;
        final mediumCount = todos.where((t) => t.priority == Priority.medium).length;
        final highCount = todos.where((t) => t.priority == Priority.high).length;
        final total = todos.length;

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outline.withAlpha(50)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Priority Distribution',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              // Bar chart
              Row(
                children: [
                  _PriorityBar(
                    label: 'Low',
                    count: lowCount,
                    total: total,
                    color: AppTheme.priorityLow,
                  ),
                  const SizedBox(width: 8),
                  _PriorityBar(
                    label: 'Medium',
                    count: mediumCount,
                    total: total,
                    color: AppTheme.priorityMedium,
                  ),
                  const SizedBox(width: 8),
                  _PriorityBar(
                    label: 'High',
                    count: highCount,
                    total: total,
                    color: AppTheme.priorityHigh,
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _PriorityBar extends StatelessWidget {
  const _PriorityBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (count / total) : 0.0;

    return Expanded(
      child: Column(
        children: [
          // Bar
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  height: 60 * percentage,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Positioned(
                  top: 4,
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: percentage > 0.5 ? Colors.white : color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Category filter chips for filtering todos by category.
class _CategoryFilterChips extends ConsumerWidget {
  const _CategoryFilterChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              // "All Categories" chip
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('All Categories'),
                  selected: selectedCategory == null,
                  onSelected: (_) {
                    ref.read(selectedCategoryProvider.notifier).state = null;
                  },
                  selectedColor: colorScheme.primaryContainer,
                  avatar: selectedCategory == null
                      ? Icon(Icons.check, size: 16, color: colorScheme.primary)
                      : null,
                ),
              ),
              // Category chips
              ...categories.map((category) {
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      ref.read(selectedCategoryProvider.notifier).state =
                          isSelected ? null : category;
                    },
                    selectedColor: colorScheme.secondaryContainer,
                    avatar: Icon(
                      Icons.folder_outlined,
                      size: 16,
                      color: isSelected
                          ? colorScheme.secondary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

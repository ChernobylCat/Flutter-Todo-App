/// Filter chips widget for filtering todos.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:todo_app/core/constants/app_strings.dart';
import 'package:todo_app/domain/repositories/todo_repository.dart';
import 'package:todo_app/presentation/providers/todo_provider.dart';

/// Filter chips for filtering todos by status.
class FilterChips extends ConsumerWidget {
  /// Creates [FilterChips].
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(todoFilterProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: TodoFilter.values.map((filter) {
          final isSelected = currentFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(_getFilterLabel(filter)),
              selected: isSelected,
              onSelected: (_) => ref.read(todoFilterProvider.notifier).state = filter,
              selectedColor: colorScheme.primaryContainer,
              checkmarkColor: colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _getFilterLabel(TodoFilter filter) {
    switch (filter) {
      case TodoFilter.all:
        return AppStrings.all;
      case TodoFilter.active:
        return AppStrings.active;
      case TodoFilter.completed:
        return AppStrings.completed;
    }
  }
}

/// Sort options dropdown.
class SortDropdown extends ConsumerWidget {
  /// Creates a [SortDropdown].
  const SortDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSort = ref.watch(todoSortProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return PopupMenuButton<TodoSort>(
      initialValue: currentSort,
      onSelected: (sort) => ref.read(todoSortProvider.notifier).state = sort,
      icon: Icon(Icons.sort, color: colorScheme.onSurfaceVariant),
      tooltip: AppStrings.sortBy,
      itemBuilder: (context) => TodoSort.values.map((sort) {
        return PopupMenuItem<TodoSort>(
          value: sort,
          child: Row(
            children: [
              if (currentSort == sort)
                Icon(Icons.check, size: 18, color: colorScheme.primary)
              else
                const SizedBox(width: 18),
              const SizedBox(width: 12),
              Text(_getSortLabel(sort)),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _getSortLabel(TodoSort sort) {
    switch (sort) {
      case TodoSort.createdAtDesc:
        return AppStrings.newestFirst;
      case TodoSort.createdAtAsc:
        return AppStrings.oldestFirst;
      case TodoSort.dueDateAsc:
        return AppStrings.dueDateEarliest;
      case TodoSort.dueDateDesc:
        return AppStrings.dueDateLatest;
      case TodoSort.priorityDesc:
        return AppStrings.priorityHighest;
      case TodoSort.priorityAsc:
        return AppStrings.priorityLowest;
      case TodoSort.titleAsc:
        return AppStrings.titleAZ;
      case TodoSort.titleDesc:
        return AppStrings.titleZA;
    }
  }
}

/// Search bar for searching todos.
class TodoSearchBar extends ConsumerStatefulWidget {
  /// Creates a [TodoSearchBar].
  const TodoSearchBar({super.key});

  @override
  ConsumerState<TodoSearchBar> createState() => _TodoSearchBarState();
}

class _TodoSearchBarState extends ConsumerState<TodoSearchBar> {
  late final TextEditingController _controller;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (!_isExpanded) {
      return IconButton(
        icon: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
        onPressed: () => setState(() => _isExpanded = true),
        tooltip: AppStrings.search,
      );
    }

    return SizedBox(
      width: 200,
      child: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: AppStrings.searchTodos,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              _controller.clear();
              ref.read(searchQueryProvider.notifier).state = '';
              setState(() => _isExpanded = false);
            },
          ),
        ),
        onChanged: (value) {
          ref.read(searchQueryProvider.notifier).state = value;
        },
      ),
    );
  }
}

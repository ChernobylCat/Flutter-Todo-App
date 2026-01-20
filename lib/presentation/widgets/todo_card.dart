/// Todo card widget for displaying a single todo item.
library;

import 'package:flutter/material.dart';

import 'package:todo_app/core/theme/app_theme.dart';
import 'package:todo_app/core/utils/extensions.dart';
import 'package:todo_app/domain/entities/todo.dart';

/// A card widget that displays a single todo item.
class TodoCard extends StatelessWidget {
  /// Creates a [TodoCard].
  const TodoCard({
    required this.todo,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  /// The todo to display.
  final Todo todo;

  /// Called when the completion checkbox is toggled.
  final VoidCallback onToggle;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  /// Called when the delete action is triggered.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.delete_outline,
          color: colorScheme.onError,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox
                _CheckboxButton(
                  isCompleted: todo.isCompleted,
                  onTap: onToggle,
                ),
                const SizedBox(width: 12),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and priority
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              todo.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                decoration: todo.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.isCompleted
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.onSurface,
                              ),
                            ),
                          ),
                          _PriorityIndicator(priority: todo.priority),
                        ],
                      ),

                      // Description
                      if (todo.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      // Meta info
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Category
                          if (todo.category != null &&
                              todo.category!.isNotEmpty) ...[
                            _MetaChip(
                              icon: Icons.folder_outlined,
                              label: todo.category!,
                            ),
                            const SizedBox(width: 8),
                          ],

                          // Due date
                          if (todo.dueDate != null)
                            _MetaChip(
                              icon: Icons.event_outlined,
                              label: todo.dueDate!.relativeDate,
                              isOverdue: todo.isOverdue,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckboxButton extends StatelessWidget {
  const _CheckboxButton({
    required this.isCompleted,
    required this.onTap,
  });

  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: isCompleted ? AppTheme.priorityLow : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCompleted ? AppTheme.priorityLow : colorScheme.outline,
            width: 2,
          ),
        ),
        child: isCompleted
            ? const Icon(
                Icons.check,
                size: 18,
                color: Colors.white,
              )
            : null,
      ),
    );
  }
}

class _PriorityIndicator extends StatelessWidget {
  const _PriorityIndicator({required this.priority});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getPriorityColor(priority.sortOrder);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.displayName,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.isOverdue = false,
  });

  final IconData icon;
  final String label;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isOverdue ? colorScheme.error : colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

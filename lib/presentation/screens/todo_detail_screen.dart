/// Todo detail screen for creating and editing todos.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:todo_app/core/constants/app_strings.dart';
import 'package:todo_app/core/theme/app_theme.dart';
import 'package:todo_app/core/utils/extensions.dart';
import 'package:todo_app/core/utils/validators.dart';
import 'package:todo_app/domain/entities/todo.dart';
import 'package:todo_app/presentation/providers/todo_provider.dart';
import 'package:todo_app/presentation/widgets/states.dart';

/// Screen for creating or editing a todo.
class TodoDetailScreen extends ConsumerStatefulWidget {
  /// Creates a [TodoDetailScreen].
  const TodoDetailScreen({
    this.todoId,
    super.key,
  });

  /// The ID of the todo to edit, or null to create a new todo.
  final String? todoId;

  /// Whether this is a new todo.
  bool get isNewTodo => todoId == null || todoId == 'new';

  @override
  ConsumerState<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends ConsumerState<TodoDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;

  Priority _priority = Priority.medium;
  DateTime? _dueDate;
  bool _isLoading = false;
  Todo? _existingTodo;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _categoryController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _initializeFromTodo(Todo todo) {
    if (_existingTodo != null) return; // Already initialized

    _existingTodo = todo;
    _titleController.text = todo.title;
    _descriptionController.text = todo.description;
    _categoryController.text = todo.category ?? '';
    _priority = todo.priority;
    _dueDate = todo.dueDate;
  }

  Future<void> _saveTodo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final notifier = ref.read(todoNotifierProvider.notifier);
    bool success;

    if (widget.isNewTodo) {
      success = await notifier.createTodo(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _priority,
        category:
            _categoryController.text.trim().isNotEmpty ? _categoryController.text.trim() : null,
        dueDate: _dueDate,
      );
    } else {
      final updatedTodo = _existingTodo!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _priority,
        category:
            _categoryController.text.trim().isNotEmpty ? _categoryController.text.trim() : null,
        dueDate: _dueDate,
      );
      success = await notifier.updateTodo(updatedTodo);
    }

    setState(() => _isLoading = false);

    if (success && mounted) {
      context.pop();
    }
  }

  Future<void> _selectDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Load existing todo if editing
    final Widget body;
    if (!widget.isNewTodo) {
      final todoAsync = ref.watch(todoByIdProvider(widget.todoId!));
      body = todoAsync.when(
        data: (todo) {
          if (todo == null) {
            return const ErrorState(message: 'Todo not found');
          }
          _initializeFromTodo(todo);
          return _buildForm(theme, colorScheme);
        },
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(message: error.toString()),
      );
    } else {
      body = _buildForm(theme, colorScheme);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNewTodo ? AppStrings.addTodo : AppStrings.editTodo),
        actions: [
          if (!widget.isNewTodo)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _isLoading ? null : _confirmDelete,
              tooltip: AppStrings.delete,
            ),
        ],
      ),
      body: body,
    );
  }

  Widget _buildForm(ThemeData theme, ColorScheme colorScheme) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Title field
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: AppStrings.todoTitle,
              hintText: AppStrings.enterTitle,
              prefixIcon: Icon(Icons.title),
            ),
            validator: TodoValidators.titleValidator,
            textInputAction: TextInputAction.next,
            autofocus: widget.isNewTodo,
          ),
          const SizedBox(height: 16),

          // Description field
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: AppStrings.todoDescription,
              hintText: AppStrings.enterDescription,
              prefixIcon: Icon(Icons.description_outlined),
              alignLabelWithHint: true,
            ),
            validator: TodoValidators.descriptionValidator,
            maxLines: 3,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 24),

          // Priority selector
          Text(
            AppStrings.todoPriority,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          _PrioritySelector(
            value: _priority,
            onChanged: (priority) => setState(() => _priority = priority),
          ),
          const SizedBox(height: 24),

          // Category field with autocomplete
          _CategoryAutocomplete(
            controller: _categoryController,
            ref: ref,
          ),
          const SizedBox(height: 16),

          // Due date picker
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.event_outlined,
                color: colorScheme.primary,
              ),
            ),
            title: const Text(AppStrings.todoDueDate),
            subtitle: Text(
              _dueDate?.formattedDate ?? AppStrings.selectDate,
              style: TextStyle(
                color: _dueDate != null ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: _dueDate != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _dueDate = null),
                  )
                : null,
            onTap: _selectDueDate,
          ),
          const SizedBox(height: 32),

          // Save button
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveTodo,
              child: _isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(colorScheme.onPrimary),
                      ),
                    )
                  : const Text(AppStrings.save),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteTodo),
        content: const Text('Are you sure you want to delete this todo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              AppStrings.delete,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(todoNotifierProvider.notifier).deleteTodo(widget.todoId!);
      if (mounted) context.pop();
    }
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({
    required this.value,
    required this.onChanged,
  });

  final Priority value;
  final ValueChanged<Priority> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: Priority.values.map((priority) {
        final isSelected = value == priority;
        final color = AppTheme.getPriorityColor(priority.sortOrder);

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: priority != Priority.high ? 12 : 0,
            ),
            child: GestureDetector(
              onTap: () => onChanged(priority),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected ? color.withAlpha(30) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : Theme.of(context).colorScheme.outline,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      priority.displayName,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? color : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Autocomplete widget for selecting or creating a category.
class _CategoryAutocomplete extends StatelessWidget {
  const _CategoryAutocomplete({
    required this.controller,
    required this.ref,
  });

  final TextEditingController controller;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return categoriesAsync.when(
      data: (categories) => Autocomplete<String>(
        initialValue: TextEditingValue(text: controller.text),
        optionsBuilder: (textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return categories;
          }
          return categories.where(
            (category) => category.toLowerCase().contains(
                  textEditingValue.text.toLowerCase(),
                ),
          );
        },
        onSelected: (selection) {
          controller.text = selection;
        },
        fieldViewBuilder: (context, textController, focusNode, onSubmitted) {
          // Sync with our controller
          textController.addListener(() {
            if (controller.text != textController.text) {
              controller.text = textController.text;
            }
          });

          return TextFormField(
            controller: textController,
            focusNode: focusNode,
            decoration: InputDecoration(
              labelText: AppStrings.todoCategory,
              hintText: categories.isEmpty
                  ? 'Enter new category'
                  : 'Select or enter category',
              prefixIcon: const Icon(Icons.folder_outlined),
              suffixIcon: categories.isNotEmpty
                  ? const Icon(Icons.arrow_drop_down)
                  : null,
            ),
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) => onSubmitted(),
          );
        },
        optionsViewBuilder: (context, onSelected, options) {
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200, maxWidth: 300),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options.elementAt(index);
                    return ListTile(
                      leading: Icon(
                        Icons.folder_outlined,
                        color: colorScheme.primary,
                      ),
                      title: Text(option),
                      onTap: () => onSelected(option),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
      loading: () => TextFormField(
        controller: controller,
        decoration: const InputDecoration(
          labelText: AppStrings.todoCategory,
          hintText: 'Loading categories...',
          prefixIcon: Icon(Icons.folder_outlined),
        ),
        enabled: false,
      ),
      error: (_, __) => TextFormField(
        controller: controller,
        decoration: const InputDecoration(
          labelText: AppStrings.todoCategory,
          hintText: 'Enter category',
          prefixIcon: Icon(Icons.folder_outlined),
        ),
      ),
    );
  }
}

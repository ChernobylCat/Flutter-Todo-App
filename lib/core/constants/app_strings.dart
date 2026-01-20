/// Application string constants.
///
/// Centralized strings for UI text, making localization easier.
library;

/// Application-wide string constants.
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Todo App';

  // Navigation
  static const String home = 'Home';
  static const String settings = 'Settings';

  // Todos
  static const String todos = 'Todos';
  static const String addTodo = 'Add Todo';
  static const String editTodo = 'Edit Todo';
  static const String deleteTodo = 'Delete Todo';
  static const String todoTitle = 'Title';
  static const String todoDescription = 'Description';
  static const String todoPriority = 'Priority';
  static const String todoCategory = 'Category';
  static const String todoDueDate = 'Due Date';
  static const String todoCreatedAt = 'Created';

  // Filters
  static const String all = 'All';
  static const String active = 'Active';
  static const String completed = 'Completed';

  // Sorting
  static const String sortBy = 'Sort by';
  static const String newestFirst = 'Newest first';
  static const String oldestFirst = 'Oldest first';
  static const String dueDateEarliest = 'Due date (earliest)';
  static const String dueDateLatest = 'Due date (latest)';
  static const String priorityHighest = 'Priority (highest)';
  static const String priorityLowest = 'Priority (lowest)';
  static const String titleAZ = 'Title (A-Z)';
  static const String titleZA = 'Title (Z-A)';

  // Priority
  static const String low = 'Low';
  static const String medium = 'Medium';
  static const String high = 'High';

  // Actions
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String done = 'Done';
  static const String undo = 'Undo';
  static const String clearCompleted = 'Clear completed';
  static const String search = 'Search';

  // Messages
  static const String noTodos = 'No todos yet';
  static const String noTodosDescription = 'Tap the + button to add your first todo';
  static const String todoDeleted = 'Todo deleted';
  static const String todoCompleted = 'Todo completed';
  static const String todoUncompleted = 'Todo marked as active';
  static const String errorLoadingTodos = 'Error loading todos';
  static const String errorSavingTodo = 'Error saving todo';

  // Validation
  static const String titleRequired = 'Title is required';
  static const String titleTooLong = 'Title must be less than 100 characters';

  // Theme
  static const String theme = 'Theme';
  static const String lightMode = 'Light';
  static const String darkMode = 'Dark';
  static const String systemMode = 'System';

  // Placeholders
  static const String enterTitle = 'Enter todo title...';
  static const String enterDescription = 'Enter description (optional)...';
  static const String searchTodos = 'Search todos...';
  static const String selectCategory = 'Select category';
  static const String selectDate = 'Select date';
}

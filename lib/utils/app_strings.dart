// lib/utils/app_strings.dart
class AppStrings {
  // App
  static const String appName = 'TaskFlow';
  static const String appTagline = 'Get things done, beautifully.';

  // Auth
  static const String login = 'Login';
  static const String signUp = 'Sign Up';
  static const String logout = 'Logout';
  static const String email = 'Email address';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm password';
  static const String fullName = 'Full name';
  static const String forgotPassword = 'Forgot password?';
  static const String noAccount = "Don't have an account? ";
  static const String hasAccount = 'Already have an account? ';
  static const String loginSuccess = 'Welcome back!';
  static const String signUpSuccess = 'Account created successfully!';
  static const String logoutSuccess = 'Logged out successfully.';

  // Tasks
  static const String tasks = 'Tasks';
  static const String addTask = 'Add Task';
  static const String editTask = 'Edit Task';
  static const String deleteTask = 'Delete Task';
  static const String taskTitle = 'Task title';
  static const String taskDescription = 'Description (optional)';
  static const String dueDate = 'Due date';
  static const String dueTime = 'Due time';
  static const String saveTask = 'Save Task';
  static const String updateTask = 'Update Task';
  static const String taskAdded = 'Task added successfully!';
  static const String taskUpdated = 'Task updated!';
  static const String taskDeleted = 'Task deleted.';
  static const String taskCompleted = 'Task marked as completed!';
  static const String taskReopened = 'Task reopened.';
  static const String deleteConfirmTitle = 'Delete task?';
  static const String deleteConfirmBody =
      'This action cannot be undone.';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String confirm = 'Confirm';

  // Home
  static const String goodMorning = 'Good morning';
  static const String goodAfternoon = 'Good afternoon';
  static const String goodEvening = 'Good evening';
  static const String todaysTasks = "Today's focus";
  static const String allTasks = 'All Tasks';
  static const String noTasksYet = 'No tasks yet!';
  static const String noTasksBody = 'Tap + to add your first task.';
  static const String noPendingTasks = 'All caught up!';
  static const String motivationCard = 'Daily Motivation';
  static const String refreshQuote = 'New quote';

  // Errors
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError = 'No internet connection.';
  static const String quoteError = 'Could not load quote.';
  static const String emailInUse = 'Email already in use.';
  static const String wrongPassword = 'Incorrect password.';
  static const String userNotFound = 'No account found with this email.';
  static const String weakPassword = 'Password is too weak (min 6 characters).';
}

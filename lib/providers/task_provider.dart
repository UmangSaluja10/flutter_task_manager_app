// lib/providers/task_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/api_service.dart';

class TaskProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final AuthService _authService;
  final ApiService _apiService;

  TaskProvider({
    required FirestoreService firestoreService,
    required AuthService authService,
    required ApiService apiService,
  })  : _firestoreService = firestoreService,
        _authService = authService,
        _apiService = apiService;


  List<TaskModel> _tasks = [];
  StreamSubscription<List<TaskModel>>? _taskSubscription;
  bool _isLoading = false;
  String? _errorMessage;
  QuoteModel? _quote;
  bool _isQuoteLoading = false;


  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  QuoteModel? get quote => _quote;
  bool get isQuoteLoading => _isQuoteLoading;

  List<TaskModel> get pendingTasks =>
      _tasks.where((t) => !t.isCompleted).toList();

  List<TaskModel> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList();

  List<TaskModel> get todaysTasks =>
      _tasks.where((t) => t.isDueToday).toList();

  List<TaskModel> get overdueTasks =>
      _tasks.where((t) => t.isOverdue).toList();

  int get totalCount => _tasks.length;
  int get completedCount => completedTasks.length;
  int get pendingCount => pendingTasks.length;
  double get completionRate =>
      totalCount == 0 ? 0 : completedCount / totalCount;


  void startListening() {
    final uid = _authService.currentUid;
    if (uid == null) return;
    _taskSubscription?.cancel();
    _taskSubscription = _firestoreService.getTasks(uid).listen(
      (tasks) {
        _tasks = tasks;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load tasks.';
        notifyListeners();
      },
    );
  }

  void stopListening() {
    _taskSubscription?.cancel();
    _tasks = [];
    _errorMessage = null;
  }


  Future<String?> addTask(TaskModel task) async {
    final uid = _authService.currentUid;
    if (uid == null) return 'Not authenticated.';
    try {
      await _firestoreService.addTask(uid, task);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateTask(TaskModel task) async {
    final uid = _authService.currentUid;
    if (uid == null) return 'Not authenticated.';
    try {
      await _firestoreService.updateTask(uid, task);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteTask(String taskId) async {
    final uid = _authService.currentUid;
    if (uid == null) return 'Not authenticated.';
    try {
      await _firestoreService.deleteTask(uid, taskId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> toggleComplete(String taskId, bool isCompleted) async {
    final uid = _authService.currentUid;
    if (uid == null) return 'Not authenticated.';
    try {
      await _firestoreService.toggleComplete(uid, taskId, isCompleted);
      return null;
    } catch (e) {
      return e.toString();
    }
  }


  Future<void> fetchQuote() async {
    _isQuoteLoading = true;
    notifyListeners();
    _quote = await _apiService.fetchRandomQuote();
    _isQuoteLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _taskSubscription?.cancel();
    super.dispose();
  }
}

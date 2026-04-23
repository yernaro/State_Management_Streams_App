import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_event_service.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider(this._taskEventService);

  final TaskEventService _taskEventService;

  final List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDarkMode = false;
  String _selectedCategory = 'All';

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDarkMode => _isDarkMode;
  String get selectedCategory => _selectedCategory;

  List<String> get categories => ['All', 'Study', 'Work', 'Personal'];

  Future<void> initialize({bool shouldFail = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    if (shouldFail) {
      _isLoading = false;
      _errorMessage = 'Failed to load tasks. Please try again.';
      notifyListeners();
      return;
    }

    if (_tasks.isEmpty) {
      _tasks.addAll([
        Task(id: '1', title: 'Finish Flutter homework', category: 'Study'),
        Task(id: '2', title: 'Prepare practice report', category: 'Work', isFavorite: true),
        Task(id: '3', title: 'Read about StreamBuilder', category: 'Study', isCompleted: true),
        Task(id: '4', title: 'Plan tomorrow tasks', category: 'Personal'),
      ]);
      _taskEventService.emit('Initial data loaded successfully.');
    }

    _isLoading = false;
    notifyListeners();
  }

  List<Task> get filteredTasks {
    if (_selectedCategory == 'All') {
      return tasks;
    }
    return _tasks.where((task) => task.category == _selectedCategory).toList();
  }

  int get completedCount => _tasks.where((task) => task.isCompleted).length;
  int get favoriteCount => _tasks.where((task) => task.isFavorite).length;
  int get pendingCount => _tasks.where((task) => !task.isCompleted).length;

  void addTask(String title, String category) {
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      category: category,
    );
    _tasks.insert(0, task);
    _taskEventService.emit('New task added: $title');
    notifyListeners();
  }

  void toggleTaskStatus(String id) {
    final task = _tasks.firstWhere((item) => item.id == id);
    task.isCompleted = !task.isCompleted;
    _taskEventService.emit(
      task.isCompleted
          ? 'Task completed: ${task.title}'
          : 'Task moved back to pending: ${task.title}',
    );
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final task = _tasks.firstWhere((item) => item.id == id);
    task.isFavorite = !task.isFavorite;
    _taskEventService.emit(
      task.isFavorite
          ? 'Task added to favorites: ${task.title}'
          : 'Task removed from favorites: ${task.title}',
    );
    notifyListeners();
  }

  void changeCategory(String category) {
    _selectedCategory = category;
    _taskEventService.emit('Filter changed to $category');
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _taskEventService.emit(_isDarkMode ? 'Dark mode enabled' : 'Light mode enabled');
    notifyListeners();
  }

  Future<void> simulateLoadError() async {
    await initialize(shouldFail: true);
  }

  Future<void> retryLoading() async {
    await initialize();
  }

  void simulateStreamError() {
    _taskEventService.emitError();
  }
}

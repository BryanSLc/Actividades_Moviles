import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._repository);

  final TaskRepository _repository;
  List<Task> _tasks = [];
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;

  String query = '';
  bool onlyPending = false;

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isEmpty => !isLoading && errorMessage == null && _tasks.isEmpty;

  List<Task> get visibleTasks => tasks.where((task) {
    final matchesText = task.title.toLowerCase().contains(
      query.trim().toLowerCase(),
    );
    final matchesState = !onlyPending || !task.isCompleted;
    return matchesText && matchesState;
  }).toList();

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setOnlyPending(bool value) {
    onlyPending = value;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    onlyPending = false;
    notifyListeners();
  }

  Future<void> loadTasks() async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getTasks();
    } on TaskFailure catch (failure) {
      _tasks = [];
      errorMessage = failure.message;
    } catch (error) {
      _tasks = [];
      errorMessage = 'Ocurrió un problema inesperado.';
      debugPrint('Error inesperado: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Task? findTask(int? id) {
    if (id == null) return null;
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  void toggleCompleted(int id) {
    final current = findTask(id);
    if (current == null) return;

    final updated = current.copyWith(isCompleted: !current.isCompleted);
    _repository.save(updated);
    _tasks = [
      for (final task in _tasks)
        if (task.id == id) updated else task,
    ];
    notifyListeners();
  }

  Future<void> createTask(
    String title,
    String description,
    String priority,
  ) async {
    if (isSaving) return;
    isSaving = true;
    notifyListeners();
    try {
      final created = await _repository.createTask(
        title,
        description,
        priority,
      );
      _tasks = [created, ..._tasks];
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> updateTask(Task task) async {
    if (isSaving) return;
    isSaving = true;
    notifyListeners();
    try {
      await _repository.updateTask(task);
      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    if (isSaving) return;
    isSaving = true;
    notifyListeners();
    try {
      await _repository.deleteTask(id);
      _tasks = _tasks.where((task) => task.id != id).toList();
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}

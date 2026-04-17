import 'package:flutter/material.dart';
import 'package:flutter_ui_class/models/task_model.dart';
import 'package:flutter_ui_class/repositories/task_repository.dart';

class TaskManagementProvider with ChangeNotifier {
  final TaskRepository _repository = TaskRepository();

  /// Real-time stream of tasks from Firestore
  Stream<List<TaskModel>> get tasksStream => _repository.getTasksStream();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Add a new task to Firestore
  Future<void> addTask({
    required String title,
    required String description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.addTask(title: title, description: description);
    } catch (e) {
      _errorMessage = 'Failed to add task: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete a task from Firestore
  Future<void> deleteTask(String taskId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteTask(taskId);
    } catch (e) {
      _errorMessage = 'Failed to delete task: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
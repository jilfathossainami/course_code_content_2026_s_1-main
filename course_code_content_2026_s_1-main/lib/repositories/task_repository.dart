import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_ui_class/models/task_model.dart';

class TaskRepository {
  // Singleton pattern
  static final TaskRepository _instance = TaskRepository._internal();
  factory TaskRepository() => _instance;
  TaskRepository._internal();

  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: FirebaseDatabase.instance.app,
    databaseURL:
        'https://adions-7aca9dd1-default-rtdb.asia-southeast1.firebasedatabase.app/',
  );

  DatabaseReference get _tasksRef => _database.ref('tasks');

  // ─── CREATE ────────────────────────────────────────────────────────────────

  /// Add a new task to Realtime Database
  Future<void> addTask({
    required String title,
    required String description,
  }) async {
    final newRef = _tasksRef.push();
    final task = TaskModel(
      id: newRef.key ?? '',
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );
    await newRef.set(task.toMap());
  }

  // ─── DELETE ────────────────────────────────────────────────────────────────

  /// Delete a task from Realtime Database by its key
  Future<void> deleteTask(String taskId) async {
    await _tasksRef.child(taskId).remove();
  }

  // ─── READ (Stream) ─────────────────────────────────────────────────────────

  /// Returns a real-time stream of all tasks ordered by creation date
  Stream<List<TaskModel>> getTasksStream() {
    return _tasksRef
        .orderByChild('createdAt')
        .onValue
        .map((event) {
      final data = event.snapshot.value;
      if (data == null) return [];

      final map = Map<dynamic, dynamic>.from(data as Map);
      final tasks = map.entries
          .map((e) => TaskModel.fromMap(
                e.key as String,
                Map<dynamic, dynamic>.from(e.value as Map),
              ))
          .toList();

      // Sort descending (newest first)
      tasks.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });

      return tasks;
    });
  }
}

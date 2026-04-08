/*
 * Author: Your Name
 * Description: Handles all remote task operations. Currently uses a mock in‑memory store.
 *              Replace with real HTTP calls when backend is ready.
 */

import 'package:smart_task_manager/domain/entities/task_entity.dart';

class TaskApi {
  //static const String _baseUrl = ''; 

  // For simplicity, we'll simulate a server by storing tasks in memory.
  static final Map<String, Map<String, dynamic>> _serverTasks = {};

  // Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<List<TaskEntity>> fetchTasks() async {
    await _simulateDelay();
    // Return tasks from our mock server
    return _serverTasks.values.map((json) => _fromJson(json)).toList();
  }

  Future<void> createTask(TaskEntity task) async {
    await _simulateDelay();
    _serverTasks[task.id] = _toJson(task);
  }

  Future<void> updateTask(TaskEntity task) async {
    await _simulateDelay();
    if (_serverTasks.containsKey(task.id)) {
      _serverTasks[task.id] = _toJson(task);
    } else {
      throw Exception('Task not found on server');
    }
  }

  Future<void> deleteTask(String id) async {
    await _simulateDelay();
    _serverTasks.remove(id);
  }

  Map<String, dynamic> _toJson(TaskEntity task) {
    return {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'isCompleted': task.isCompleted,
      'createdAt': task.createdAt.toIso8601String(),
      'updatedAt': task.updatedAt.toIso8601String(),
    };
  }

  TaskEntity _fromJson(Map<String, dynamic> json) {
    return TaskEntity(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isCompleted: json['isCompleted'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
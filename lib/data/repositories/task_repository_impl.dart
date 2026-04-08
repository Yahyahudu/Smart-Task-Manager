import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:smart_task_manager/core/services/connectivity_service.dart';
import 'package:smart_task_manager/data/datasources/remote/task_api.dart';
import 'package:smart_task_manager/data/datasources/sync_service.dart';
import 'package:smart_task_manager/data/models/sync_operation.dart';
import 'package:smart_task_manager/data/models/task_model.dart';
import 'package:smart_task_manager/domain/entities/task_entity.dart';
import 'package:smart_task_manager/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final Box<TaskModel> _taskBox;
  final TaskApi _taskApi;
  final SyncService _syncService;
  final ConnectivityService _connectivityService;

  TaskRepositoryImpl(
    this._taskBox,
    this._taskApi,
    this._syncService,
    this._connectivityService,
  );

  @override
  Future<List<TaskEntity>> getTasks() async {
    // Always return local data. Optionally, we could trigger a background sync.
    return _taskBox.values.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> addTask(TaskEntity task) async {
    // Save locally first
    final model = TaskModel.fromEntity(task);
    await _taskBox.put(model.id, model);

    // Check connectivity
    final isOnline = await _connectivityService.isConnected();
    if (isOnline) {
      try {
        await _taskApi.createTask(task);
      } catch (e) {
        // If API fails, queue it for later
        _syncService.queueOperation(SyncOperation.add(task));
      }
    } else {
      // Offline, queue for later
      _syncService.queueOperation(SyncOperation.add(task));
    }
  }

  @override
  Future<void> updateTask(TaskEntity task) async {
    final model = TaskModel.fromEntity(task);
    await _taskBox.put(model.id, model);

    final isOnline = await _connectivityService.isConnected();
    if (isOnline) {
      try {
        await _taskApi.updateTask(task);
      } catch (e) {
        _syncService.queueOperation(SyncOperation.update(task));
      }
    } else {
      _syncService.queueOperation(SyncOperation.update(task));
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    await _taskBox.delete(id);

    final isOnline = await _connectivityService.isConnected();
    if (isOnline) {
      try {
        await _taskApi.deleteTask(id);
      } catch (e) {
        _syncService.queueOperation(SyncOperation.delete(id));
      }
    } else {
      _syncService.queueOperation(SyncOperation.delete(id));
    }
  }

  @override
  Future<void> syncWithRemote() async {
    // First, push pending operations
    await _syncService.syncPendingOperations();

    // Then, pull latest from remote and merge (optional)
    final remoteTasks = await _taskApi.fetchTasks();
    for (final remoteTask in remoteTasks) {
      final localModel = _taskBox.get(remoteTask.id);
      if (localModel == null) {
        // Remote has a task we don't have locally: add it
        await _taskBox.put(remoteTask.id, TaskModel.fromEntity(remoteTask));
      } else {
        final localTask = localModel.toEntity();
        // Conflict resolution: keep the one with newer updatedAt
        if (remoteTask.updatedAt.isAfter(localTask.updatedAt)) {
          await _taskBox.put(remoteTask.id, TaskModel.fromEntity(remoteTask));
        }
      }
    }
  }
}
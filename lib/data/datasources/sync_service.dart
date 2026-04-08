import 'dart:async';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:smart_task_manager/data/datasources/remote/task_api.dart';
import 'package:smart_task_manager/data/models/sync_operation.dart';

import '../../presentation/providers/sync_provider.dart';

class SyncService {
  final Box<SyncOperation> _syncBox;
  final TaskApi _taskApi;

  final StreamController<SyncStatus> _statusController =
      StreamController.broadcast();
  Stream<SyncStatus> get statusStream => _statusController.stream;

  SyncService(this._syncBox, this._taskApi);

  // Queue an operation when offline
  void queueOperation(SyncOperation operation) {
    _syncBox.put(operation.id, operation);
  }

  // Process all pending operations (call when online)
  Future<void> syncPendingOperations() async {
    _statusController.add(SyncStatus.inProgress);

    final pending = _syncBox.values.toList();
    pending.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    bool hasError = false;

    for (final op in pending) {
      try {
        switch (op.type) {
          case 'add':
            final task = op.toTaskEntity();
            if (task != null) {
              await _taskApi.createTask(task);
            }
            break;
          case 'update':
            final task = op.toTaskEntity();
            if (task != null) {
              await _taskApi.updateTask(task);
            }
            break;
          case 'delete':
            if (op.taskId != null) {
              await _taskApi.deleteTask(op.taskId!);
            }
            break;
        }
        // Operation succeeded: remove it from the queue
        await op.delete();
      } catch (e) {
        // Log error if needed
        hasError = true;
        // Continue with next operation – do not stop
      }
    }

    // Emit final status once
    if (hasError) {
      _statusController.add(SyncStatus.error);
    } else {
      _statusController.add(SyncStatus.success);
    }
  }

  void dispose() {
    _statusController.close();
  }
}

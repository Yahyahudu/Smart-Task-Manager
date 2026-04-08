import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../domain/entities/task_entity.dart';
part 'sync_operation.g.dart';

@HiveType(typeId: 1)
class SyncOperation extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type; // 'add', 'update', 'delete'

  @HiveField(2)
  final Map<String, dynamic>? data; // for add/update, store the task data

  @HiveField(3)
  final String? taskId; // for delete

  @HiveField(4)
  final DateTime createdAt;

  SyncOperation({
    required this.id,
    required this.type,
    this.data,
    this.taskId,
    required this.createdAt,
  });

  factory SyncOperation.add(TaskEntity task) {
    return SyncOperation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'add',
      data: {
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'isCompleted': task.isCompleted,
        'createdAt': task.createdAt.toIso8601String(),
        'updatedAt': task.updatedAt.toIso8601String(),
      },
      createdAt: DateTime.now(),
    );
  }

  factory SyncOperation.update(TaskEntity task) {
    return SyncOperation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'update',
      data: {
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'isCompleted': task.isCompleted,
        'createdAt': task.createdAt.toIso8601String(),
        'updatedAt': task.updatedAt.toIso8601String(),
      },
      createdAt: DateTime.now(),
    );
  }

  factory SyncOperation.delete(String taskId) {
    return SyncOperation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'delete',
      taskId: taskId,
      createdAt: DateTime.now(),
    );
  }

  TaskEntity? toTaskEntity() {
    if (data == null) return null;
    return TaskEntity(
      id: data!['id'],
      title: data!['title'],
      description: data!['description'],
      isCompleted: data!['isCompleted'],
      createdAt: DateTime.parse(data!['createdAt']),
      updatedAt: DateTime.parse(data!['updatedAt']),
    );
  }
}
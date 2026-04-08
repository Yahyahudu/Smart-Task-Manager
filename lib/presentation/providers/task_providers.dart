import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:smart_task_manager/core/constants/app_constants.dart';
import 'package:smart_task_manager/data/models/task_model.dart';
import 'package:smart_task_manager/data/repositories/task_repository_impl.dart';
import 'package:smart_task_manager/domain/repositories/task_repository.dart';

import '../../core/services/connectivity_service.dart';
import '../../data/datasources/remote/task_api.dart';
import '../../data/datasources/sync_service.dart';
import '../../data/models/sync_operation.dart';

final taskApiProvider = Provider<TaskApi>((ref) => TaskApi());

final syncBoxProvider = Provider<Box<SyncOperation>>((ref) {
  return Hive.box<SyncOperation>(AppConstants.syncQueueBoxName);
});

final taskBoxProvider = Provider<Box<TaskModel>>((ref) {
  return Hive.box<TaskModel>(AppConstants.taskBoxName);
});

final syncServiceProvider = Provider<SyncService>((ref) {
  final box = ref.watch(syncBoxProvider);
  final api = ref.watch(taskApiProvider);
  return SyncService(box, api);
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final box = ref.watch(taskBoxProvider);
  final api = ref.watch(taskApiProvider);
  final syncService = ref.watch(syncServiceProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);
  return TaskRepositoryImpl(box, api, syncService, connectivityService);
});
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_task_manager/data/datasources/remote/task_api.dart';
import 'package:smart_task_manager/data/datasources/sync_service.dart';
import 'package:smart_task_manager/core/services/connectivity_service.dart';
import 'package:smart_task_manager/data/models/sync_operation.dart';
import 'package:smart_task_manager/data/models/task_model.dart';
import 'package:smart_task_manager/data/repositories/task_repository_impl.dart';
import 'package:smart_task_manager/domain/entities/task_entity.dart';

// Mocks
class MockBox extends Mock implements Box<TaskModel> {}
class MockTaskApi extends Mock implements TaskApi {}
class MockSyncService extends Mock implements SyncService {}
class MockConnectivityService extends Mock implements ConnectivityService {}

// Fakes for fallback values (required for any() matcher)
class FakeSyncOperation extends Fake implements SyncOperation {}
class FakeTaskModel extends Fake implements TaskModel {}

void main() {
  late MockBox mockBox;
  late MockTaskApi mockApi;
  late MockSyncService mockSync;
  late MockConnectivityService mockConnectivity;
  late TaskRepositoryImpl repository;

  setUpAll(() {
    // Register fallbacks so that any() can be used on these types
    registerFallbackValue(FakeSyncOperation());
    registerFallbackValue(FakeTaskModel());
  });

  setUp(() {
    mockBox = MockBox();
    mockApi = MockTaskApi();
    mockSync = MockSyncService();
    mockConnectivity = MockConnectivityService();

    // Stub connectivity to return false (offline) so sync is queued
    when(() => mockConnectivity.isConnected()).thenAnswer((_) async => false);
    // Stub sync service queue operation (does nothing in these tests)
    when(() => mockSync.queueOperation(any())).thenAnswer((_) async {});
    // Stub box put operation
    when(() => mockBox.put(any(), any())).thenAnswer((_) async {});

    repository = TaskRepositoryImpl(mockBox, mockApi, mockSync, mockConnectivity);
  });

  group('TaskRepositoryImpl (local only)', () {
    test('addTask puts model in box', () async {
      final task = TaskEntity.create(title: 'Test');
      await repository.addTask(task);
      verify(() => mockBox.put(task.id, any<TaskModel>())).called(1);
      // Also verify that queueOperation was called (because we are offline)
      verify(() => mockSync.queueOperation(any())).called(1);
    });

    test('getTasks returns list of entities', () async {
      final task = TaskEntity.create(title: 'Test');
      final model = TaskModel.fromEntity(task);
      when(() => mockBox.values).thenReturn([model]);

      final tasks = await repository.getTasks();
      expect(tasks.length, 1);
      expect(tasks.first.title, 'Test');
    });
  });
}
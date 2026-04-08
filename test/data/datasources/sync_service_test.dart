import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_task_manager/data/datasources/remote/task_api.dart';
import 'package:smart_task_manager/data/datasources/sync_service.dart';
import 'package:smart_task_manager/data/models/sync_operation.dart';
import 'package:smart_task_manager/domain/entities/task_entity.dart';

class MockTaskApi extends Mock implements TaskApi {}
class MockSyncBox extends Mock implements Box<SyncOperation> {}

void main() {
  late MockTaskApi mockApi;
  late MockSyncBox mockBox;
  late SyncService syncService;

  setUp(() {
    mockApi = MockTaskApi();
    mockBox = MockSyncBox();
    syncService = SyncService(mockBox, mockApi);
  });

  test('queueOperation adds operation to box', () {
    final task = TaskEntity.create(title: 'Test');
    final op = SyncOperation.add(task);
    when(() => mockBox.put(op.id, op)).thenAnswer((_) async {});
    syncService.queueOperation(op);
    verify(() => mockBox.put(op.id, op)).called(1);
  });
}
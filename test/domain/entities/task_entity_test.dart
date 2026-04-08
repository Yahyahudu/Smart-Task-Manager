import 'package:flutter_test/flutter_test.dart';
import 'package:smart_task_manager/domain/entities/task_entity.dart';

void main() {
  group('TaskEntity', () {
    test('create() generates id and timestamps', () {
      final task = TaskEntity.create(title: 'Test');
      expect(task.id.isNotEmpty, true);
      expect(task.title, 'Test');
      expect(task.description, null);
      expect(task.isCompleted, false);
      expect(task.createdAt, isNotNull);
      expect(task.updatedAt, isNotNull);
    });

    test('copyWith updates fields correctly', () async {
      final task = TaskEntity.create(title: 'Original');
      // Wait a few ms so the new timestamp will be strictly greater
      await Future.delayed(const Duration(milliseconds: 10));
      final updated = task.copyWith(title: 'Updated', isCompleted: true);

      expect(updated.title, 'Updated');
      expect(updated.isCompleted, true);
      expect(updated.createdAt, task.createdAt);
      // Check that updatedAt is later (not just different)
      expect(updated.updatedAt.isAfter(task.updatedAt), true);
    });
  });
}
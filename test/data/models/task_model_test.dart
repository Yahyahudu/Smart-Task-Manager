import 'package:flutter_test/flutter_test.dart';
import 'package:smart_task_manager/data/models/task_model.dart';
import 'package:smart_task_manager/domain/entities/task_entity.dart';

void main() {
  group('TaskModel', () {
    test('fromEntity and toEntity are inverse', () {
      final entity = TaskEntity.create(title: 'Test');
      final model = TaskModel.fromEntity(entity);
      final converted = model.toEntity();
      expect(converted.id, entity.id);
      expect(converted.title, entity.title);
      expect(converted.isCompleted, entity.isCompleted);
    });
  });
}
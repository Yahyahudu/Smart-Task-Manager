import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/domain/entities/task_entity.dart';
import 'package:smart_task_manager/domain/repositories/task_repository.dart';
import 'task_providers.dart';
import 'task_state.dart';

class TaskNotifier extends AsyncNotifier<TaskState> {

  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  // Initial load (replaces constructor)
  @override
  Future<TaskState> build() async {
    final tasks = await _repository.getTasks();

    return TaskState(
      tasks: tasks,
      filter: null,
      sortBy: 'date',
    );
  }

  Future<TaskState> _fetchTasks() async {
    final tasks = await _repository.getTasks();

    final currentState = state.value;

    return TaskState(
      tasks: tasks,
      filter: currentState?.filter,
      sortBy: currentState?.sortBy ?? 'date',
    );
  }

  Future<void> loadTasks() async {
    state = await AsyncValue.guard(() => _fetchTasks());
  }

  Future<void> addTask(TaskEntity task) async {
    state = await AsyncValue.guard(() async {
      await _repository.addTask(task);
      return _fetchTasks();
    });
  }

  Future<void> updateTask(TaskEntity task) async {
    state = await AsyncValue.guard(() async {
      await _repository.updateTask(task);
      return _fetchTasks();
    });
  }

  Future<void> deleteTask(String id) async {
    state = await AsyncValue.guard(() async {
      await _repository.deleteTask(id);
      return _fetchTasks();
    });
  }

  void setFilter(String? filter) {
    if (state.hasValue) {
      state = AsyncValue.data(
        state.value!.copyWith(filter: filter),
      );
    }
  }

  void setSortBy(String sortBy) {
    
    if (state.hasValue) {
      state = AsyncValue.data(
        state.value!.copyWith(sortBy: sortBy),
      );
    }
  }
}

// Provider
final taskNotifierProvider =
    AsyncNotifierProvider<TaskNotifier, TaskState>(
  TaskNotifier.new,
);
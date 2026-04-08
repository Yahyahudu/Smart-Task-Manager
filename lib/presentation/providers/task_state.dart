import '../../domain/entities/task_entity.dart';

class TaskState {
  final List<TaskEntity> tasks;
  final String? filter; // e.g., 'all', 'completed', 'pending'
  final String sortBy; // 'date', 'title', 'status'

  TaskState({required this.tasks, this.filter, this.sortBy = 'date'});

  List<TaskEntity> get filteredTasks {
    var filtered = tasks;
    if (filter != null && filter != 'all') {
      filtered = tasks.where((t) => t.isCompleted == (filter == 'completed')).toList();
    }
    // Apply sorting
    switch (sortBy) {
      case 'title':
        filtered = [...filtered]..sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'status':
        filtered = [...filtered]..sort((a, b) => a.isCompleted == b.isCompleted ? 0 : a.isCompleted ? 1 : -1);
        break;
      default: // date
        filtered = [...filtered]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return filtered;
  }

  TaskState copyWith({List<TaskEntity>? tasks, String? filter, String? sortBy}) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}
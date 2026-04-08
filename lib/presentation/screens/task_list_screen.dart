import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/presentation/providers/task_notifier.dart';

import '../../core/providers/theme_provider.dart';

import '../providers/task_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/sync_status_listener.dart';
import '../widgets/task_loading_shimmer.dart';
import '../widgets/task_tile.dart' show TaskTile;
import 'add_edit_task_screen.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(taskNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Task Manager'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main content
          tasksAsync.when(
            loading: () => const TaskLoadingShimmer(),
            error: (error, stack) => Center(child: Text('Error: $error')),
            data: (taskState) {
              final tasks = taskState.filteredTasks;
              if (tasks.isEmpty) {
                return const EmptyState(
                  message: 'No tasks yet',
                  subMessage: 'Tap + to add your first task',
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  final repo = ref.read(taskRepositoryProvider);
                  await repo.syncWithRemote();
                  await ref.read(taskNotifierProvider.notifier).loadTasks();
                },
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Dismissible(
                      key: Key(task.id),
                      background: Container(color: Colors.red),
                      onDismissed: (direction) {
                        HapticFeedback.mediumImpact();
                        ref
                            .read(taskNotifierProvider.notifier)
                            .deleteTask(task.id);
                      },
                      child: TaskTile(
                        task: task,
                        onToggle: () {
                          HapticFeedback.lightImpact();
                          final updatedTask = task.copyWith(
                            isCompleted: !task.isCompleted,
                          );
                          ref
                              .read(taskNotifierProvider.notifier)
                              .updateTask(updatedTask);
                        },
                        onTap: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (_, _, _) =>
                                  AddEditTaskScreen(task: task),
                              transitionsBuilder: (_, animation, __, child) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
          // Invisible sync status listener
          const SyncStatusListener(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final notifier = ref.read(taskNotifierProvider.notifier);
    final currentState = ref.read(taskNotifierProvider).value;
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Filter & Sort',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('All'),
                    leading: Radio<String?>(
                      value: null,
                      groupValue: currentState?.filter,
                      onChanged: (value) {
                        notifier.setFilter(value);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Completed'),
                    leading: Radio<String?>(
                      value: 'completed',
                      groupValue: currentState?.filter,
                      onChanged: (value) {
                        notifier.setFilter(value);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Pending'),
                    leading: Radio<String?>(
                      value: 'pending',
                      groupValue: currentState?.filter,
                      onChanged: (value) {
                        notifier.setFilter(value);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Sort by date (newest first)'),
                    leading: Radio<String>(
                      value: 'date',
                      groupValue: currentState?.sortBy,
                      onChanged: (value) {
                        notifier.setSortBy(value!);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Sort by title'),
                    leading: Radio<String>(
                      value: 'title',
                      groupValue: currentState?.sortBy,
                      onChanged: (value) {
                        notifier.setSortBy(value!);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Sort by status'),
                    leading: Radio<String>(
                      value: 'status',
                      groupValue: currentState?.sortBy,
                      onChanged: (value) {
                        notifier.setSortBy(value!);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

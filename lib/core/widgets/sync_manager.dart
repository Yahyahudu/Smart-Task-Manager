import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/core/services/connectivity_service.dart';
import 'package:smart_task_manager/presentation/providers/task_providers.dart';

class SyncManager extends ConsumerWidget {
  final Widget child;
  const SyncManager({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityAsync = ref.watch(connectivityProvider);
    final repository = ref.watch(taskRepositoryProvider);

    // Listen for connectivity changes
    ref.listen(connectivityProvider, (previous, next) {
      next.whenData((isOnline) {
        if (isOnline) {
          repository.syncWithRemote();
        }
      });
    });

    // Trigger initial sync if online
    WidgetsBinding.instance.addPostFrameCallback((_) {
      connectivityAsync.whenData((isOnline) {
        if (isOnline) {
          repository.syncWithRemote();
        }
      });
    });

    return child;
  }
}
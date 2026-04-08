import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/presentation/providers/sync_provider.dart';

import '../providers/task_providers.dart';

class SyncStatusListener extends ConsumerWidget {
  const SyncStatusListener({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final syncService = ref.watch(syncServiceProvider);
    
    ref.listen(syncServiceProvider, (previous, next) {
      // Not needed, but we'll listen to the status stream using a StreamProvider
    });

    // Alternatively, use StreamProvider
    final syncStatus = ref.watch(syncStatusStreamProvider);
    syncStatus.whenData((status) {
      if (status == SyncStatus.inProgress) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Syncing...'),
            duration: Duration(seconds: 1),
          ),
        );
      } else if (status == SyncStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sync completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (status == SyncStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sync failed. Retrying later.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return const SizedBox.shrink();
  }
}

final syncStatusStreamProvider = StreamProvider<SyncStatus>((ref) {
  final syncService = ref.watch(syncServiceProvider);
  return syncService.statusStream;
});
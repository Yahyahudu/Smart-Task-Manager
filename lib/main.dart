import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/providers/theme_provider.dart';
import 'core/themes/app_theme.dart';
import 'core/widgets/sync_manager.dart';
import 'data/models/sync_operation.dart';
import 'data/models/task_model.dart';
import 'presentation/providers/sync_provider.dart';
import 'presentation/providers/task_providers.dart';
import 'presentation/screens/task_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters (will be created later)
  Hive.registerAdapter(TaskModelAdapter());
  Hive.registerAdapter(SyncOperationAdapter());

  // Open the box where tasks will be stored
  await Hive.openBox<TaskModel>(AppConstants.taskBoxName);
  await Hive.openBox<SyncOperation>(AppConstants.syncQueueBoxName);

  runApp(const ProviderScope(child: SyncManager(child: MyApp())));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Smart Task Manager',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode, // or manual later
      home: const TaskListScreen(),
    );
  }

  void setupSyncStatusListener(WidgetRef ref) {
    final syncService = ref.watch(syncServiceProvider);
    final statusNotifier = ref.read(syncCurrentStatusProvider.notifier);

    syncService.statusStream.listen((status) {
      statusNotifier.update(status); // ✅ Use method

      // Auto-reset after a few seconds for success/error
      if (status == SyncStatus.success || status == SyncStatus.error) {
        Future.delayed(const Duration(seconds: 3), () {
          if (ref.read(syncCurrentStatusProvider) == status) {
            statusNotifier.update(SyncStatus.idle);
          }
        });
      }
    });
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the sync status
enum SyncStatus { idle, inProgress, success, error }

/// Main notifier for handling sync logic
class SyncNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() => SyncStatus.idle;

  /// Start syncing
  void startSync() => state = SyncStatus.inProgress;

  /// Mark sync as successful
  void syncSuccess() => state = SyncStatus.success;

  /// Mark sync as failed
  void syncError() => state = SyncStatus.error;

  /// Reset status to idle
  void reset() => state = SyncStatus.idle;
}

/// Provider for the sync notifier
final syncStatusProvider = NotifierProvider<SyncNotifier, SyncStatus>(
  SyncNotifier.new,
);

/// a separate notifier if you want a simple single-value status
class SyncCurrentStatusNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() => SyncStatus.idle;

  /// Update the current status
  void update(SyncStatus status) => state = status;
}

/// Provider for the current status
final syncCurrentStatusProvider = NotifierProvider<SyncCurrentStatusNotifier, SyncStatus>(
  SyncCurrentStatusNotifier.new,
);
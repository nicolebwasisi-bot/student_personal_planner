import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'task_provider.dart';

bool _offline(List<ConnectivityResult> results) {
  return results.isEmpty || results.every((r) => r == ConnectivityResult.none);
}

/// Reads the device's real connectivity, same signal the eventual
/// Firestore offline queue would react to. When the app comes back
/// online, anything written while offline gets marked synced.
class ConnectivityNotifier extends StateNotifier<bool> {
  ConnectivityNotifier(this._ref) : super(false) {
    _start();
  }

  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> _start() async {
    final initial = await Connectivity().checkConnectivity();
    state = _offline(initial);

    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final nowOffline = _offline(results);
      final wasOffline = state;
      state = nowOffline;
      if (wasOffline && !nowOffline) {
        _ref.read(taskListProvider.notifier).syncPendingTasks();
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final isOfflineProvider = StateNotifierProvider<ConnectivityNotifier, bool>((ref) {
  return ConnectivityNotifier(ref);
});

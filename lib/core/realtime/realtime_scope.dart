import 'package:errantconnect_mobile/core/realtime/realtime_service.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final service = RealtimeService();
  ref.onDispose(service.dispose);
  return service;
});

final realtimeConnectionProvider =
    StreamProvider<RealtimeConnectionStatus>((ref) {
  final service = ref.watch(realtimeServiceProvider);
  return service.connectionStatus;
});

class RealtimeScope extends ConsumerStatefulWidget {
  const RealtimeScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RealtimeScope> createState() => _RealtimeScopeState();
}

class _RealtimeScopeState extends ConsumerState<RealtimeScope> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_syncSocket);
  }

  Future<void> _syncSocket() async {
    final auth = ref.read(authProvider);
    final realtime = ref.read(realtimeServiceProvider);
    if (auth.status != AuthStatus.authenticated) {
      realtime.disconnect();
      return;
    }

    final token = await ref.read(secureStorageProvider).getAccessToken();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      realtime.disconnect();
      return;
    }
    realtime.connect(token);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (_, __) => _syncSocket());
    return widget.child;
  }
}

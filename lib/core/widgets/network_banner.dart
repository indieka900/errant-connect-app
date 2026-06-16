import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:errantconnect_mobile/core/network/network_info.dart';

final connectivityProvider = StreamProvider<bool>((ref) {
  return ref.watch(networkInfoProvider).onStatusChange;
});

class NetworkBanner extends ConsumerWidget {
  const NetworkBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityProvider);
    final online = connectivity.value ?? true;

    return Column(
      children: [
        if (!online)
          Material(
            color: Colors.red.shade700,
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Center(
                  child: Text(
                    'No internet connection',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
        Expanded(child: child),
      ],
    );
  }
}

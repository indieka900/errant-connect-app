import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/admin_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminRiskFlagsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(adminRemoteDatasourceProvider).listRaw('/admin/risk-flags');
});

class AdminRiskFlagsScreen extends ConsumerWidget {
  const AdminRiskFlagsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(adminRiskFlagsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Risk Flags')),
      body: flags.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(adminRiskFlagsProvider)),
        data: (items) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final flag = items[i];
            return Card(
              child: ListTile(
                title: Text(flag['userId'] as String? ?? 'User'),
                subtitle: Text(
                    'Score ${flag['score']} · ${(flag['reasons'] as List?)?.join(', ') ?? ''}'),
              ),
            );
          },
        ),
      ),
    );
  }
}

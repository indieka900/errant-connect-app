import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final requesterReviewsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(sharedRemoteDatasourceProvider).getReviewsGiven();
});

class RequesterReviewsScreen extends ConsumerWidget {
  const RequesterReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(requesterReviewsProvider);
    return RequesterShell(
      title: 'Reviews Given',
      child: reviews.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(requesterReviewsProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
                title: 'No reviews yet',
                message: 'Reviews appear after completed tasks.');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final review = items[i];
              return Card(
                child: ListTile(
                  title: Row(
                    children: List.generate(
                        5,
                        (n) => Icon(
                              n < ((review['rating'] as num?)?.toInt() ?? 0)
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.amber,
                              size: 18,
                            )),
                  ),
                  subtitle: Text(review['comment'] as String? ?? 'No comment'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

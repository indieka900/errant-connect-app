import 'package:errantconnect_mobile/core/widgets/empty_state.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/admin_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AdminItemBuilder = Widget Function(
    BuildContext context, Map<String, dynamic> item, WidgetRef ref);

class AdminListScreen extends ConsumerWidget {
  const AdminListScreen({
    super.key,
    required this.title,
    required this.endpoint,
    required this.itemBuilder,
    this.useRawList = false,
    this.query,
  });

  final String title;
  final String endpoint;
  final AdminItemBuilder itemBuilder;
  final bool useRawList;
  final Map<String, dynamic>? query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_adminListProvider(
        (endpoint: endpoint, useRawList: useRawList, query: query)));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: data.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(_adminListProvider(
                (endpoint: endpoint, useRawList: useRawList, query: query)))),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
                title: 'No $title', message: 'Nothing to show right now.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_adminListProvider(
                (endpoint: endpoint, useRawList: useRawList, query: query))),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => itemBuilder(ctx, items[i], ref),
            ),
          );
        },
      ),
    );
  }
}

typedef _AdminListKey = ({
  String endpoint,
  bool useRawList,
  Map<String, dynamic>? query
});

final _adminListProvider =
    FutureProvider.family<List<Map<String, dynamic>>, _AdminListKey>(
        (ref, key) async {
  final ds = ref.watch(adminRemoteDatasourceProvider);
  if (key.useRawList) return ds.listRaw(key.endpoint);
  return ds.list(key.endpoint, query: key.query);
});

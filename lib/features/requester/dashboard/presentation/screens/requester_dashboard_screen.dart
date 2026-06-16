import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/app_card.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final requesterAnalyticsProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response =
      await dio.get<Map<String, dynamic>>('/requester-analytics/overview');
  return response.data ?? {};
});

class RequesterDashboardScreen extends ConsumerWidget {
  const RequesterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(requesterAnalyticsProvider);

    return RoleShell(
      title: 'Requester',
      items: requesterNavItems,
      alternateModeRoute: RouteNames.helperDashboard,
      alternateModeLabel: 'Helper mode',
      actions: [
        IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.push(RouteNames.requesterCreateTask)),
        IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(RouteNames.notifications)),
      ],
      child: analytics.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(requesterAnalyticsProvider)),
        data: (data) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(requesterAnalyticsProvider),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Overview',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          title: 'Active tasks',
                          value: '${data['activeTasks'] ?? 0}')),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _StatCard(
                          title: 'Completed',
                          value: '${data['completedTasks'] ?? 0}')),
                ],
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Spent',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      Formatters.currency((data['totalSpent'] as num?) ?? 0),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.add_task),
                title: const Text('Post a new task'),
                onTap: () => context.push(RouteNames.requesterCreateTask),
              ),
              ListTile(
                leading: const Icon(Icons.chat_outlined),
                title: const Text('Messages'),
                onTap: () => context.push(RouteNames.chat),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}

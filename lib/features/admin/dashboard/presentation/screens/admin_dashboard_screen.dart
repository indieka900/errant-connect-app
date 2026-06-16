import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/widgets/app_card.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/core/widgets/root_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final adminDashboardProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final dash = await dio.get<Map<String, dynamic>>('/admin/dashboard');
  return dash.data ?? {};
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(adminDashboardProvider);

    return RootPopScope(
      homeRoute: RouteNames.adminDashboard,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin'),
          actions: [
            IconButton(
                icon: const Icon(Icons.flag_outlined),
                onPressed: () => context.push(RouteNames.adminRiskFlags)),
          ],
        ),
        drawer: Drawer(
          child: ListView(
            children: [
              const DrawerHeader(
                  child: Text('Admin Console',
                      style: TextStyle(color: Colors.white, fontSize: 20))),
              ..._adminLinks.map(
                (link) => ListTile(
                  leading: Icon(link.icon),
                  title: Text(link.label),
                  onTap: () {
                    Navigator.pop(context);
                    context.push(link.route);
                  },
                ),
              ),
            ],
          ),
        ),
        body: dash.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
              message: e.toString(),
              onRetry: () => ref.invalidate(adminDashboardProvider)),
          data: (data) => RefreshIndicator(
            onRefresh: () async => ref.invalidate(adminDashboardProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Platform overview',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _StatCard(
                            title: 'Users',
                            value: '${data['totalUsers'] ?? 0}')),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _StatCard(
                            title: 'Tasks',
                            value: '${data['totalTasks'] ?? 0}')),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Text(
                    'Revenue: ${Formatters.currency((data['totalRevenue'] as num?) ?? 0)}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminLink {
  const _AdminLink(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

const _adminLinks = [
  _AdminLink('Users', Icons.people_outline, RouteNames.adminUsers),
  _AdminLink('Helpers', Icons.badge_outlined, RouteNames.adminHelpers),
  _AdminLink('Tasks', Icons.assignment_outlined, RouteNames.adminTasks),
  _AdminLink('Payments', Icons.payments_outlined, RouteNames.adminPayments),
  _AdminLink('Withdrawals', Icons.account_balance_outlined,
      RouteNames.adminWithdrawals),
  _AdminLink('Subscriptions', Icons.workspace_premium_outlined,
      RouteNames.adminSubscriptions),
  _AdminLink('Verifications', Icons.verified_user_outlined,
      RouteNames.adminVerifications),
  _AdminLink('Disputes', Icons.gavel_outlined, RouteNames.adminDisputes),
  _AdminLink('Reports', Icons.flag_outlined, RouteNames.adminReports),
  _AdminLink('Templates', Icons.mail_outline, RouteNames.adminTemplates),
  _AdminLink('Badges', Icons.military_tech_outlined, RouteNames.adminBadges),
  _AdminLink('Locations', Icons.map_outlined, RouteNames.adminLocations),
  _AdminLink('Audit Logs', Icons.history, RouteNames.adminAuditLogs),
];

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

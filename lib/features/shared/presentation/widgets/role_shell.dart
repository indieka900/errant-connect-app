import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/core/widgets/root_pop_scope.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/chat/data/chat_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ShellNavItem {
  const ShellNavItem(
      {required this.label, required this.icon, required this.route});

  final String label;
  final IconData icon;
  final String route;
}

/// Single source of truth for each role's bottom-navigation tabs. Every tab
/// screen is wrapped in the matching shell so the bottom nav, drawer and back
/// handling stay consistent across the whole section.
const List<ShellNavItem> requesterNavItems = [
  ShellNavItem(
      label: 'Home',
      icon: Icons.dashboard_outlined,
      route: RouteNames.requesterDashboard),
  ShellNavItem(
      label: 'Tasks',
      icon: Icons.assignment_outlined,
      route: RouteNames.requesterTasks),
  ShellNavItem(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      route: RouteNames.requesterWallet),
  ShellNavItem(
      label: 'Payments',
      icon: Icons.payments_outlined,
      route: RouteNames.requesterPayments),
  ShellNavItem(
      label: 'Reviews',
      icon: Icons.star_outline,
      route: RouteNames.requesterReviews),
];

const List<ShellNavItem> helperNavItems = [
  ShellNavItem(
      label: 'Home',
      icon: Icons.dashboard_outlined,
      route: RouteNames.helperDashboard),
  ShellNavItem(
      label: 'Browse', icon: Icons.search, route: RouteNames.helperBrowse),
  ShellNavItem(
      label: 'Applied',
      icon: Icons.description_outlined,
      route: RouteNames.helperApplications),
  ShellNavItem(
      label: 'Assigned',
      icon: Icons.assignment_turned_in_outlined,
      route: RouteNames.helperAssigned),
  ShellNavItem(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      route: RouteNames.helperWallet),
];

/// Wraps a requester tab screen body with the shared bottom nav + drawer.
class RequesterShell extends StatelessWidget {
  const RequesterShell(
      {super.key, required this.title, required this.child, this.actions});

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: title,
      items: requesterNavItems,
      alternateModeRoute: RouteNames.helperDashboard,
      alternateModeLabel: 'Helper mode',
      actions: actions ??
          [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'New task',
              onPressed: () => context.push(RouteNames.requesterCreateTask),
            ),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              onPressed: () => context.push(RouteNames.notifications),
            ),
          ],
      child: child,
    );
  }
}

/// Wraps a helper tab screen body with the shared bottom nav + drawer.
class HelperShell extends StatelessWidget {
  const HelperShell(
      {super.key, required this.title, required this.child, this.actions});

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: title,
      items: helperNavItems,
      alternateModeRoute: RouteNames.requesterDashboard,
      alternateModeLabel: 'Requester mode',
      actions: actions ??
          [
            IconButton(
              icon: const Icon(Icons.workspace_premium_outlined),
              tooltip: 'Plans',
              onPressed: () => context.push(RouteNames.helperSubscription),
            ),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              onPressed: () => context.push(RouteNames.notifications),
            ),
          ],
      child: child,
    );
  }
}

class RoleShell extends ConsumerWidget {
  const RoleShell({
    super.key,
    required this.title,
    required this.items,
    required this.child,
    this.actions,
    this.onLogout,
    this.alternateModeRoute,
    this.alternateModeLabel,
  });

  final String title;
  final List<ShellNavItem> items;
  final Widget child;
  final List<Widget>? actions;
  final VoidCallback? onLogout;
  final String? alternateModeRoute;
  final String? alternateModeLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex =
        items.indexWhere((item) => location.startsWith(item.route));
    final index = currentIndex < 0 ? 0 : currentIndex;
    final user = ref.watch(authProvider).user;
    final canSwitch =
        user != null && user.role != 'ADMIN' && user.canRequest && user.canHelp;
    final theme = Theme.of(context);

    return RootPopScope(
      homeRoute: items.isNotEmpty ? items.first.route : RouteNames.splash,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            ...?actions,
            if (onLogout != null)
              IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: onLogout,
                  tooltip: 'Logout'),
          ],
        ),
        drawer: NavigationDrawer(
          selectedIndex: index,
          onDestinationSelected: (i) {
            Navigator.pop(context);
            context.go(items[i].route);
          },
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    child: Text(
                      (user?.firstName.isNotEmpty == true
                              ? user!.firstName[0]
                              : title[0])
                          .toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user == null ? title : '${user.firstName} ${user.lastName}',
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user?.email ?? title,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Divider(),
            ...items.map(
              (item) => NavigationDrawerDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.icon),
                label: Text(item.label),
              ),
            ),
            const Divider(),
            if (canSwitch && alternateModeRoute != null)
              ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: Text(alternateModeLabel ?? 'Switch mode'),
                onTap: () {
                  Navigator.pop(context);
                  context.go(alternateModeRoute!);
                },
              ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                context.push(RouteNames.profile);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                context.push(RouteNames.settings);
              },
            ),
          ],
        ),
        body: SafeArea(top: false, child: child),
        floatingActionButton: const _FloatingChatButton(),
        bottomNavigationBar: items.length <= 5
            ? NavigationBar(
                selectedIndex: index.clamp(0, items.length - 1),
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                onDestinationSelected: (i) => context.go(items[i].route),
                destinations: items
                    .map(
                      (item) => NavigationDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.icon),
                        label: item.label,
                      ),
                    )
                    .toList(),
              )
            : null,
      ),
    );
  }
}

class _FloatingChatButton extends ConsumerWidget {
  const _FloatingChatButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(chatRoomsProvider).valueOrNull ?? const [];
    final unread = unreadChatCount(rooms);
    final theme = Theme.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        FloatingActionButton(
          heroTag: 'global-chat-fab',
          tooltip: 'Messages',
          onPressed: () => context.push(RouteNames.chat),
          child: const Icon(Icons.chat_bubble_outline),
        ),
        if (unread > 0)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              height: 22,
              constraints: const BoxConstraints(minWidth: 22),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.error,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: theme.colorScheme.surface, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                unread > 9 ? '9+' : '$unread',
                style: TextStyle(
                  color: theme.colorScheme.onError,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

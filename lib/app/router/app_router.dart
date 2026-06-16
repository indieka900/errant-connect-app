import 'package:errantconnect_mobile/app/router/route_guards.dart';
import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/features/admin/audit_logs/presentation/screens/admin_audit_logs_screen.dart';
import 'package:errantconnect_mobile/features/admin/badges/presentation/screens/admin_badges_screen.dart';
import 'package:errantconnect_mobile/features/admin/dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:errantconnect_mobile/features/admin/dashboard/presentation/screens/admin_risk_flags_screen.dart';
import 'package:errantconnect_mobile/features/admin/disputes/presentation/screens/admin_disputes_screen.dart';
import 'package:errantconnect_mobile/features/admin/locations/presentation/screens/admin_locations_screen.dart';
import 'package:errantconnect_mobile/features/admin/payments/presentation/screens/admin_payments_screen.dart';
import 'package:errantconnect_mobile/features/admin/reports/presentation/screens/admin_reports_screen.dart';
import 'package:errantconnect_mobile/features/admin/subscriptions/presentation/screens/admin_subscriptions_screen.dart';
import 'package:errantconnect_mobile/features/admin/subscriptions/presentation/screens/admin_templates_screen.dart';
import 'package:errantconnect_mobile/features/admin/tasks/presentation/screens/admin_tasks_screen.dart';
import 'package:errantconnect_mobile/features/admin/users/presentation/screens/admin_helpers_screen.dart';
import 'package:errantconnect_mobile/features/admin/users/presentation/screens/admin_users_screen.dart';
import 'package:errantconnect_mobile/features/admin/verifications/presentation/screens/admin_verifications_screen.dart';
import 'package:errantconnect_mobile/features/admin/withdrawals/presentation/screens/admin_withdrawals_screen.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:errantconnect_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:errantconnect_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:errantconnect_mobile/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:errantconnect_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:errantconnect_mobile/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:errantconnect_mobile/features/auth/presentation/screens/splash_screen.dart';
import 'package:errantconnect_mobile/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:errantconnect_mobile/features/chat/presentation/screens/chat_room_screen.dart';
import 'package:errantconnect_mobile/features/helper/applications/presentation/screens/helper_applications_screen.dart';
import 'package:errantconnect_mobile/features/helper/assigned_tasks/presentation/screens/assigned_tasks_screen.dart';
import 'package:errantconnect_mobile/features/helper/browse_tasks/presentation/screens/browse_tasks_screen.dart';
import 'package:errantconnect_mobile/features/helper/dashboard/presentation/screens/helper_dashboard_screen.dart';
import 'package:errantconnect_mobile/features/helper/profile/presentation/screens/helper_profile_screen.dart';
import 'package:errantconnect_mobile/features/helper/subscriptions/presentation/screens/helper_subscription_screen.dart';
import 'package:errantconnect_mobile/features/helper/wallet/presentation/screens/helper_wallet_screen.dart';
import 'package:errantconnect_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:errantconnect_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:errantconnect_mobile/features/profile/presentation/screens/settings_screen.dart';
import 'package:errantconnect_mobile/features/requester/dashboard/presentation/screens/requester_dashboard_screen.dart';
import 'package:errantconnect_mobile/features/requester/payments/presentation/screens/requester_payments_screen.dart';
import 'package:errantconnect_mobile/features/requester/reviews/presentation/screens/requester_reviews_screen.dart';
import 'package:errantconnect_mobile/features/requester/tasks/presentation/screens/create_task_screen.dart';
import 'package:errantconnect_mobile/features/requester/tasks/presentation/screens/requester_tasks_screen.dart';
import 'package:errantconnect_mobile/features/requester/tasks/presentation/screens/task_detail_screen.dart';
import 'package:errantconnect_mobile/features/requester/tasks/presentation/screens/task_dispute_screen.dart';
import 'package:errantconnect_mobile/features/requester/wallet/presentation/screens/requester_wallet_screen.dart';
import 'package:errantconnect_mobile/features/shared/presentation/screens/help_screen.dart';
import 'package:errantconnect_mobile/features/shared/presentation/screens/pricing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) => authRedirect(context, state, auth),
    routes: [
      GoRoute(
          path: RouteNames.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(
          path: RouteNames.onboarding,
          builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
          path: RouteNames.register,
          builder: (_, __) => const RegisterScreen()),
      GoRoute(
          path: RouteNames.forgotPassword,
          builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(
        path: RouteNames.resetPassword,
        builder: (_, state) =>
            ResetPasswordScreen(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
          path: RouteNames.completeProfile,
          builder: (_, __) => const CompleteProfileScreen()),
      GoRoute(
          path: RouteNames.pricing, builder: (_, __) => const PricingScreen()),
      GoRoute(path: RouteNames.help, builder: (_, __) => const HelpScreen()),
      GoRoute(
          path: RouteNames.notifications,
          builder: (_, __) => const NotificationsScreen()),
      GoRoute(
          path: RouteNames.chat, builder: (_, __) => const ChatListScreen()),
      GoRoute(
        path: RouteNames.chatRoom,
        builder: (_, state) =>
            ChatRoomScreen(roomId: state.pathParameters['roomId']!),
      ),
      GoRoute(
          path: RouteNames.profile, builder: (_, __) => const ProfileScreen()),
      GoRoute(
          path: RouteNames.settings,
          builder: (_, __) => const SettingsScreen()),
      GoRoute(
        path: RouteNames.taskDetail,
        builder: (_, state) =>
            TaskDetailScreen(taskId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: RouteNames.taskDispute,
        builder: (_, state) =>
            TaskDisputeScreen(taskId: state.pathParameters['id']!),
      ),
      GoRoute(
          path: RouteNames.requesterDashboard,
          builder: (_, __) => const RequesterDashboardScreen()),
      GoRoute(
          path: RouteNames.requesterCreateTask,
          builder: (_, __) => const CreateTaskScreen()),
      GoRoute(
          path: RouteNames.requesterTasks,
          builder: (_, __) => const RequesterTasksScreen()),
      GoRoute(
          path: RouteNames.requesterPayments,
          builder: (_, __) => const RequesterPaymentsScreen()),
      GoRoute(
          path: RouteNames.requesterWallet,
          builder: (_, __) => const RequesterWalletScreen()),
      GoRoute(
          path: RouteNames.requesterReviews,
          builder: (_, __) => const RequesterReviewsScreen()),
      GoRoute(
          path: RouteNames.helperDashboard,
          builder: (_, __) => const HelperDashboardScreen()),
      GoRoute(
          path: RouteNames.helperBrowse,
          builder: (_, __) => const BrowseTasksScreen()),
      GoRoute(
          path: RouteNames.helperApplications,
          builder: (_, __) => const HelperApplicationsScreen()),
      GoRoute(
          path: RouteNames.helperAssigned,
          builder: (_, __) => const AssignedTasksScreen()),
      GoRoute(
          path: RouteNames.helperWallet,
          builder: (_, __) => const HelperWalletScreen()),
      GoRoute(
          path: RouteNames.helperSubscription,
          builder: (_, __) => const HelperSubscriptionScreen()),
      GoRoute(
          path: RouteNames.helperProfile,
          builder: (_, __) => const HelperProfileScreen()),
      GoRoute(
          path: RouteNames.adminDashboard,
          builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(
          path: RouteNames.adminUsers,
          builder: (_, __) => const AdminUsersScreen()),
      GoRoute(
          path: RouteNames.adminHelpers,
          builder: (_, __) => const AdminHelpersScreen()),
      GoRoute(
          path: RouteNames.adminTasks,
          builder: (_, __) => const AdminTasksScreen()),
      GoRoute(
          path: RouteNames.adminPayments,
          builder: (_, __) => const AdminPaymentsScreen()),
      GoRoute(
          path: RouteNames.adminWithdrawals,
          builder: (_, __) => const AdminWithdrawalsScreen()),
      GoRoute(
          path: RouteNames.adminSubscriptions,
          builder: (_, __) => const AdminSubscriptionsScreen()),
      GoRoute(
          path: RouteNames.adminVerifications,
          builder: (_, __) => const AdminVerificationsScreen()),
      GoRoute(
          path: RouteNames.adminDisputes,
          builder: (_, __) => const AdminDisputesScreen()),
      GoRoute(
          path: RouteNames.adminReports,
          builder: (_, __) => const AdminReportsScreen()),
      GoRoute(
          path: RouteNames.adminTemplates,
          builder: (_, __) => const AdminTemplatesScreen()),
      GoRoute(
          path: RouteNames.adminBadges,
          builder: (_, __) => const AdminBadgesScreen()),
      GoRoute(
          path: RouteNames.adminLocations,
          builder: (_, __) => const AdminLocationsScreen()),
      GoRoute(
          path: RouteNames.adminAuditLogs,
          builder: (_, __) => const AdminAuditLogsScreen()),
      GoRoute(
          path: RouteNames.adminRiskFlags,
          builder: (_, __) => const AdminRiskFlagsScreen()),
    ],
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }

  final Ref ref;
}

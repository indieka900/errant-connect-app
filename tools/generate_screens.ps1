$screens = @(
  @{path='lib/features/requester/tasks/presentation/screens/requester_tasks_screen.dart'; class='RequesterTasksScreen'; title='My Tasks'; subtitle='Tasks you posted as a requester.'; todo=$true},
  @{path='lib/features/requester/tasks/presentation/screens/create_task_screen.dart'; class='CreateTaskScreen'; title='Create Task'; subtitle='Post a verification or errand task.'; todo=$false},
  @{path='lib/features/requester/payments/presentation/screens/requester_payments_screen.dart'; class='RequesterPaymentsScreen'; title='Payments'; subtitle='M-Pesa escrow payment history.'; todo=$true},
  @{path='lib/features/requester/wallet/presentation/screens/requester_wallet_screen.dart'; class='RequesterWalletScreen'; title='Wallet'; subtitle='Top up, withdraw, and view balance.'; todo=$true},
  @{path='lib/features/requester/reviews/presentation/screens/requester_reviews_screen.dart'; class='RequesterReviewsScreen'; title='Reviews'; subtitle='Reviews you gave to helpers.'; todo=$true},
  @{path='lib/features/helper/dashboard/presentation/screens/helper_dashboard_screen.dart'; class='HelperDashboardScreen'; title='Helper Dashboard'; subtitle='Earnings, assigned work, and opportunities.'; todo=$false},
  @{path='lib/features/helper/browse_tasks/presentation/screens/browse_tasks_screen.dart'; class='BrowseTasksScreen'; title='Browse Tasks'; subtitle='Find tasks by location, category, and budget.'; todo=$false},
  @{path='lib/features/helper/applications/presentation/screens/helper_applications_screen.dart'; class='HelperApplicationsScreen'; title='My Applications'; subtitle='Track pending and accepted applications.'; todo=$true},
  @{path='lib/features/helper/assigned_tasks/presentation/screens/assigned_tasks_screen.dart'; class='AssignedTasksScreen'; title='Assigned Tasks'; subtitle='Start tasks and submit proof.'; todo=$false},
  @{path='lib/features/helper/wallet/presentation/screens/helper_wallet_screen.dart'; class='HelperWalletScreen'; title='Wallet'; subtitle='Earnings, withdrawals, and top-ups.'; todo=$true},
  @{path='lib/features/helper/subscriptions/presentation/screens/helper_subscription_screen.dart'; class='HelperSubscriptionScreen'; title='Subscription'; subtitle='Upgrade helper plan via M-Pesa or wallet.'; todo=$true},
  @{path='lib/features/helper/profile/presentation/screens/helper_profile_screen.dart'; class='HelperProfileScreen'; title='Helper Profile'; subtitle='Skills, service locations, badges, trust score.'; todo=$true},
  @{path='lib/features/admin/dashboard/presentation/screens/admin_dashboard_screen.dart'; class='AdminDashboardScreen'; title='Admin Overview'; subtitle='Platform stats and analytics.'; todo=$false},
  @{path='lib/features/admin/users/presentation/screens/admin_users_screen.dart'; class='AdminUsersScreen'; title='Users'; subtitle='Manage all users.'; todo=$true},
  @{path='lib/features/admin/users/presentation/screens/admin_helpers_screen.dart'; class='AdminHelpersScreen'; title='Helpers'; subtitle='Manage helper accounts.'; todo=$true},
  @{path='lib/features/admin/tasks/presentation/screens/admin_tasks_screen.dart'; class='AdminTasksScreen'; title='Tasks'; subtitle='Manage all tasks.'; todo=$true},
  @{path='lib/features/admin/payments/presentation/screens/admin_payments_screen.dart'; class='AdminPaymentsScreen'; title='Payments'; subtitle='Manage payment records.'; todo=$true},
  @{path='lib/features/admin/withdrawals/presentation/screens/admin_withdrawals_screen.dart'; class='AdminWithdrawalsScreen'; title='Withdrawals'; subtitle='Approve or reject withdrawals.'; todo=$true},
  @{path='lib/features/admin/subscriptions/presentation/screens/admin_subscriptions_screen.dart'; class='AdminSubscriptionsScreen'; title='Subscription Plans'; subtitle='Manage helper subscription tiers.'; todo=$true},
  @{path='lib/features/admin/verifications/presentation/screens/admin_verifications_screen.dart'; class='AdminVerificationsScreen'; title='Verifications'; subtitle='Approve or reject ID verification requests.'; todo=$true},
  @{path='lib/features/admin/disputes/presentation/screens/admin_disputes_screen.dart'; class='AdminDisputesScreen'; title='Disputes'; subtitle='Resolve task disputes.'; todo=$true},
  @{path='lib/features/admin/reports/presentation/screens/admin_reports_screen.dart'; class='AdminReportsScreen'; title='Reports'; subtitle='Review user/task/message reports.'; todo=$true},
  @{path='lib/features/admin/badges/presentation/screens/admin_badges_screen.dart'; class='AdminBadgesScreen'; title='Badges'; subtitle='Manage badge definitions.'; todo=$true},
  @{path='lib/features/admin/locations/presentation/screens/admin_locations_screen.dart'; class='AdminLocationsScreen'; title='Locations'; subtitle='Manage Kenya location hierarchy.'; todo=$true},
  @{path='lib/features/admin/audit_logs/presentation/screens/admin_audit_logs_screen.dart'; class='AdminAuditLogsScreen'; title='Audit Logs'; subtitle='Platform audit trail.'; todo=$true},
  @{path='lib/features/admin/dashboard/presentation/screens/admin_risk_flags_screen.dart'; class='AdminRiskFlagsScreen'; title='Risk Flags'; subtitle='Algorithm risk warnings.'; todo=$true},
  @{path='lib/features/admin/subscriptions/presentation/screens/admin_templates_screen.dart'; class='AdminTemplatesScreen'; title='Notification Templates'; subtitle='Edit notification templates.'; todo=$true},
  @{path='lib/features/chat/presentation/screens/chat_list_screen.dart'; class='ChatListScreen'; title='Messages'; subtitle='Chat with requesters and helpers.'; todo=$false},
  @{path='lib/features/chat/presentation/screens/chat_room_screen.dart'; class='ChatRoomScreen'; title='Chat'; subtitle='Conversation thread.'; todo=$true},
  @{path='lib/features/notifications/presentation/screens/notifications_screen.dart'; class='NotificationsScreen'; title='Notifications'; subtitle='In-app alerts and updates.'; todo=$false},
  @{path='lib/features/profile/presentation/screens/profile_screen.dart'; class='ProfileScreen'; title='Profile'; subtitle='Account details and photo.'; todo=$true},
  @{path='lib/features/profile/presentation/screens/settings_screen.dart'; class='SettingsScreen'; title='Settings'; subtitle='Password, verification, and preferences.'; todo=$true},
  @{path='lib/features/shared/presentation/screens/help_screen.dart'; class='HelpScreen'; title='Help & Support'; subtitle='FAQ and support links.'; todo=$true},
  @{path='lib/features/shared/presentation/screens/pricing_screen.dart'; class='PricingScreen'; title='Pricing'; subtitle='Helper subscription plans.'; todo=$true},
  @{path='lib/features/requester/tasks/presentation/screens/task_detail_screen.dart'; class='TaskDetailScreen'; title='Task Details'; subtitle='Applications, escrow, proofs, and actions.'; todo=$false},
  @{path='lib/features/requester/tasks/presentation/screens/task_dispute_screen.dart'; class='TaskDisputeScreen'; title='Open Dispute'; subtitle='Raise a dispute for this task.'; todo=$true}
)

foreach ($s in $screens) {
  $dir = Split-Path $s.path
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $todoStr = if ($s.todo) { 'true' } else { 'false' }
  $content = @"
import 'package:errantconnect_mobile/features/shared/presentation/widgets/feature_scaffold.dart';
import 'package:flutter/material.dart';

class $($s.class) extends StatelessWidget {
  const $($s.class)({super.key});

  @override
  Widget build(BuildContext context) {
    return FeatureScaffold(
      title: '$($s.title)',
      subtitle: '$($s.subtitle)',
      isTodo: $todoStr,
      child: const SizedBox.shrink(),
    );
  }
}
"@
  Set-Content -Path $s.path -Value $content -Encoding utf8
}
Write-Output "Created $($screens.Count) screens"
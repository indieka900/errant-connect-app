import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminSubscriptionsScreen extends StatelessWidget {
  const AdminSubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Subscription Plans',
      endpoint: '/admin/subscription-plans',
      useRawList: true,
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text(item['name'] as String? ?? 'Plan'),
          subtitle:
              Text(Formatters.currency((item['monthlyPrice'] as num?) ?? 0)),
        ),
      ),
    );
  }
}

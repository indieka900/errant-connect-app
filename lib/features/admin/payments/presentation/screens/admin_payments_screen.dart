import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminPaymentsScreen extends StatelessWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Payments',
      endpoint: '/admin/payments',
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text(Formatters.currency((item['amount'] as num?) ?? 0)),
          subtitle: Text(item['status'] as String? ?? ''),
        ),
      ),
    );
  }
}

import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminDisputesScreen extends StatelessWidget {
  const AdminDisputesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Disputes',
      endpoint: '/admin/disputes',
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text(item['reason'] as String? ?? 'Dispute'),
          subtitle: Text('${item['status']} · Task ${item['taskId']}'),
        ),
      ),
    );
  }
}

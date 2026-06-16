import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminAuditLogsScreen extends StatelessWidget {
  const AdminAuditLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Audit Logs',
      endpoint: '/admin/audit-logs',
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text(item['action'] as String? ?? 'Action'),
          subtitle: Text('${item['entityType']} · ${item['createdAt']}'),
        ),
      ),
    );
  }
}

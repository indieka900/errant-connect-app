import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminTemplatesScreen extends StatelessWidget {
  const AdminTemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Notification Templates',
      endpoint: '/admin/notification-templates',
      useRawList: true,
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text(
              item['name'] as String? ?? item['key'] as String? ?? 'Template'),
          subtitle: Text(item['channel'] as String? ?? ''),
        ),
      ),
    );
  }
}

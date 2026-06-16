import 'package:errantconnect_mobile/features/shared/data/datasources/admin_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Reports',
      endpoint: '/admin/reports',
      itemBuilder: (ctx, item, ref) => Card(
        child: ListTile(
          title: Text(item['reason'] as String? ?? 'Report'),
          subtitle: Text('${item['targetType']} · ${item['status']}'),
          trailing: item['status'] != 'RESOLVED'
              ? TextButton(
                  onPressed: () => ref
                      .read(adminRemoteDatasourceProvider)
                      .patch('/admin/reports/${item['id']}',
                          {'status': 'RESOLVED'}),
                  child: const Text('Resolve'),
                )
              : null,
        ),
      ),
    );
  }
}

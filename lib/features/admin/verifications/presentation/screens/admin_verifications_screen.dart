import 'package:errantconnect_mobile/features/shared/data/datasources/admin_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminVerificationsScreen extends StatelessWidget {
  const AdminVerificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Verifications',
      endpoint: '/admin/verification-requests',
      itemBuilder: (ctx, item, ref) => Card(
        child: ListTile(
          title: Text('User ${item['userId']}'),
          subtitle: Text(item['status'] as String? ?? ''),
          trailing: item['status'] == 'PENDING'
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      onPressed: () => ref
                          .read(adminRemoteDatasourceProvider)
                          .post('/admin/verification/${item['id']}/approve'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => ref
                          .read(adminRemoteDatasourceProvider)
                          .post('/admin/verification/${item['id']}/reject',
                              {'reason': 'Documents unclear'}),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}

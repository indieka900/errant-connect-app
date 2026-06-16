import 'package:errantconnect_mobile/features/shared/data/datasources/admin_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Users',
      endpoint: '/admin/users',
      itemBuilder: (ctx, item, ref) => Card(
        child: ListTile(
          title: Text('${item['firstName']} ${item['lastName']}'),
          subtitle: Text('${item['email']} · ${item['role']}'),
          trailing: item['active'] == false ? const Text('Suspended') : null,
          onTap: () => _showActions(ctx, ref, item),
        ),
      ),
    );
  }

  void _showActions(
      BuildContext context, WidgetRef ref, Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Suspend user'),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(adminRemoteDatasourceProvider).post(
                    '/admin/users/${user['id']}/suspend',
                    {'reason': 'Policy violation'});
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User suspended')));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

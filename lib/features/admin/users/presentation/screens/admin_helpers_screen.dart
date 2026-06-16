import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminHelpersScreen extends StatelessWidget {
  const AdminHelpersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Helpers',
      endpoint: '/admin/users',
      query: {'role': 'HELPER'},
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text('${item['firstName']} ${item['lastName']}'),
          subtitle: Text(item['email'] as String? ?? ''),
        ),
      ),
    );
  }
}

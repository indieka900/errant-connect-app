import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminTasksScreen extends StatelessWidget {
  const AdminTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Tasks',
      endpoint: '/admin/tasks',
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text(item['title'] as String? ?? 'Task'),
          subtitle: Text(
              '${item['status']} · ${Formatters.currency((item['budget'] as num?) ?? 0)}'),
        ),
      ),
    );
  }
}

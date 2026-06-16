import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminBadgesScreen extends StatelessWidget {
  const AdminBadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Badges',
      endpoint: '/admin/badges',
      useRawList: true,
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text(item['name'] as String? ?? 'Badge'),
          subtitle: Text(item['description'] as String? ?? ''),
        ),
      ),
    );
  }
}

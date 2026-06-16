import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';

class AdminLocationsScreen extends StatelessWidget {
  const AdminLocationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Locations',
      endpoint: '/admin/locations',
      useRawList: true,
      itemBuilder: (_, item, __) => Card(
        child: ListTile(
          title: Text('${item['county']} · ${item['ward'] ?? item['town']}'),
          subtitle: Text(item['area'] as String? ?? ''),
        ),
      ),
    );
  }
}

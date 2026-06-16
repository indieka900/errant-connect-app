import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/admin_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/admin_list_screen.dart';
import 'package:flutter/material.dart';
class AdminWithdrawalsScreen extends StatelessWidget {
  const AdminWithdrawalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminListScreen(
      title: 'Withdrawals',
      endpoint: '/admin/withdrawals',
      itemBuilder: (ctx, item, ref) => Card(
        child: ListTile(
          title: Text(Formatters.currency((item['amount'] as num?) ?? 0)),
          subtitle: Text(item['status'] as String? ?? ''),
          trailing: item['status'] == 'PENDING'
              ? TextButton(
                  onPressed: () async {
                    await ref.read(adminRemoteDatasourceProvider).patch('/admin/withdrawals/${item['id']}', {'status': 'APPROVED'});
                    if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Withdrawal approved')));
                  },
                  child: const Text('Approve'),
                )
              : null,
        ),
      ),
    );
  }
}
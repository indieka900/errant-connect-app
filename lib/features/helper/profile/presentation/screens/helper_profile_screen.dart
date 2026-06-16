import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final helperProfileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(sharedRemoteDatasourceProvider).getHelperProfile();
});

class HelperProfileScreen extends ConsumerWidget {
  const HelperProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final profile = ref.watch(helperProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Helper Profile'),
        actions: [
          IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push(RouteNames.settings)),
        ],
      ),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(user?.fullName ?? '',
                style: Theme.of(context).textTheme.headlineSmall),
            Text(
                'Trust score: ${data['trustScore'] ?? data['averageRating'] ?? '—'}'),
            Text('Verification: ${data['verificationStatus'] ?? 'UNVERIFIED'}'),
            const SizedBox(height: 16),
            if (user?.idVerified != true)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Get verified'),
                  subtitle: const Text(
                      'Submit ID in settings to unlock higher-value tasks'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RouteNames.settings),
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Service locations'),
                subtitle: Text(
                    '${(data['serviceLocations'] as List?)?.length ?? 0} configured'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.emoji_events_outlined),
                title: const Text('Badges'),
                subtitle:
                    Text('${(data['badges'] as List?)?.length ?? 0} earned'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

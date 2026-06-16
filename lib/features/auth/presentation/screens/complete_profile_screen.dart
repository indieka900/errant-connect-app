import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  String? _locationId;
  bool _loading = false;
  bool _bootstrapping = true;
  List<Map<String, dynamic>> _locations = [];

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      final data =
          await ref.read(sharedRemoteDatasourceProvider).getLocations();
      if (!mounted) return;
      setState(() {
        _locations = data;
        _bootstrapping = false;
      });
    } catch (_) {
      if (mounted) setState(() => _bootstrapping = false);
    }
  }

  Future<void> _submit() async {
    if (_locationId == null) return;
    setState(() => _loading = true);
    try {
      final user = await ref
          .read(sharedRemoteDatasourceProvider)
          .completeOnboarding(locationId: _locationId!);
      ref.read(authProvider.notifier).setUser(user);
      if (!mounted) return;
      AppToast.success('Profile completed');
      context.go(user.homeRoute);
    } catch (e) {
      if (!mounted) return;
      AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Almost there',
      subtitle: 'Set your primary location to finish setting up your account.',
      child: _bootstrapping
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _locationId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                  ),
                  items: _locations
                      .map((loc) => DropdownMenuItem<String>(
                            value: loc['id'] as String,
                            child: Text(
                                '${loc['county'] ?? ''} · ${loc['town'] ?? ''}'),
                          ))
                      .toList(),
                  onChanged:
                      _loading ? null : (v) => setState(() => _locationId = v),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Continue',
                  loading: _loading,
                  onPressed: _locationId == null ? null : _submit,
                ),
              ],
            ),
    );
  }
}

import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/validators.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_card.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _bio = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(sharedRemoteDatasourceProvider).updateProfile({
        'firstName': _firstName.text.trim(),
        'lastName': _lastName.text.trim(),
        'bio': _bio.text.trim(),
      });
      await ref.read(authProvider.notifier).refreshUser();
      if (mounted) AppToast.success('Profile updated');
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    if (user != null && !_loaded) {
      _firstName.text = user.firstName;
      _lastName.text = user.lastName;
      _bio.text = user.bio ?? '';
      _loaded = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push(RouteNames.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            _ProfileHeader(user: user),
            const SizedBox(height: 18),
            AppCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Personal details',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _firstName,
                      label: 'First name',
                      prefixIcon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.required(v, field: 'First name'),
                      enabled: !_saving,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _lastName,
                      label: 'Last name',
                      prefixIcon: Icons.badge_outlined,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.required(v, field: 'Last name'),
                      enabled: !_saving,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _bio,
                      label: 'Bio',
                      hint: 'Tell people what you do best.',
                      prefixIcon: Icons.notes_outlined,
                      maxLines: 4,
                      enabled: !_saving,
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      label: 'Save profile',
                      icon: Icons.check_outlined,
                      loading: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = user?.firstName.isNotEmpty == true
        ? user!.firstName[0].toUpperCase()
        : '?';
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            child: Text(initial,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Your profile',
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  user?.email ?? '',
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

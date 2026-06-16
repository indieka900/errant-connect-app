import 'dart:io';

import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/upload_helper.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_card.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _phoneCode = TextEditingController();
  final _emailToken = TextEditingController();
  final _adminCode = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _phoneCode.dispose();
    _emailToken.dispose();
    _adminCode.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      await ref.read(authProvider.notifier).refreshUser();
      if (mounted) AppToast.success(success);
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyPhone(SharedRemoteDatasource ds) async {
    final code = _phoneCode.text.trim();
    if (code.isEmpty) {
      AppToast.error('Enter the phone OTP');
      return;
    }
    await _run(() => ds.verifyPhoneOtp(code), 'Phone verified');
  }

  Future<void> _verifyEmail(SharedRemoteDatasource ds) async {
    final token = _emailToken.text.trim();
    if (token.isEmpty) {
      AppToast.error('Enter the email verification token');
      return;
    }
    await _run(() => ds.verifyEmail(token), 'Email verified');
  }

  Future<void> _enableAdminTwoFactor(SharedRemoteDatasource ds) async {
    final code = _adminCode.text.trim();
    if (code.isEmpty) {
      AppToast.error('Enter the 2FA code');
      return;
    }
    await _run(() => ds.enableAdminTwoFactor(code), '2FA enabled');
  }

  Future<void> _submitIdVerification() async {
    final picker = ImagePicker();
    final idDoc = await picker.pickImage(source: ImageSource.gallery);
    if (idDoc == null) return;
    final selfie = await picker.pickImage(source: ImageSource.camera);
    if (selfie == null) return;
    setState(() => _busy = true);
    try {
      final ds = ref.read(sharedRemoteDatasourceProvider);
      final idUrl = await uploadPrivateFile(ref, File(idDoc.path));
      final selfieUrl = await uploadPrivateFile(ref, File(selfie.path));
      await ds.submitVerification(idDocumentUrl: idUrl, selfieUrl: selfieUrl);
      await ref.read(authProvider.notifier).refreshUser();
      if (mounted) AppToast.success('ID verification submitted');
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final ds = ref.read(sharedRemoteDatasourceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text('Trust & verification',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Keep your account trusted for posting tasks, applying, and receiving payments.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 18),
            _VerificationCard(
              icon: Icons.phone_android_outlined,
              title: 'Phone verification',
              subtitle: user?.phoneVerified == true
                  ? 'Verified'
                  : 'Required to post or apply',
              verified: user?.phoneVerified == true,
              child: user?.phoneVerified == true
                  ? null
                  : Column(
                      children: [
                        AppTextField(
                          controller: _phoneCode,
                          label: 'OTP code',
                          prefixIcon: Icons.password_outlined,
                          keyboardType: TextInputType.number,
                          enabled: !_busy,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Send OTP',
                                variant: AppButtonVariant.secondary,
                                loading: _busy,
                                onPressed: () =>
                                    _run(ds.requestPhoneOtp, 'OTP sent'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppButton(
                                label: 'Verify',
                                loading: _busy,
                                onPressed: () => _verifyPhone(ds),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            _VerificationCard(
              icon: Icons.mark_email_read_outlined,
              title: 'Email verification',
              subtitle: user?.emailVerified == true
                  ? 'Verified'
                  : 'Required for payments',
              verified: user?.emailVerified == true,
              child: user?.emailVerified == true
                  ? null
                  : Column(
                      children: [
                        AppTextField(
                          controller: _emailToken,
                          label: 'Verification token',
                          prefixIcon: Icons.key_outlined,
                          enabled: !_busy,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Send',
                                variant: AppButtonVariant.secondary,
                                loading: _busy,
                                onPressed: () => _run(
                                    ds.requestEmailVerification,
                                    'Verification sent'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppButton(
                                label: 'Verify',
                                loading: _busy,
                                onPressed: () => _verifyEmail(ds),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            _VerificationCard(
              icon: Icons.badge_outlined,
              title: 'ID verification',
              subtitle: user?.idVerified == true
                  ? 'Verified'
                  : 'Submit government ID and selfie',
              verified: user?.idVerified == true,
              child: user?.idVerified == true
                  ? null
                  : AppButton(
                      label: 'Submit documents',
                      icon: Icons.upload_file_outlined,
                      loading: _busy,
                      onPressed: _submitIdVerification,
                    ),
            ),
            if (user?.role == 'ADMIN') ...[
              const SizedBox(height: 14),
              _VerificationCard(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Admin 2FA',
                subtitle: user?.adminTwoFactorEnabled == true
                    ? 'Enabled'
                    : 'Optional extra security',
                verified: user?.adminTwoFactorEnabled == true,
                child: user?.adminTwoFactorEnabled == true
                    ? AppButton(
                        label: 'Disable 2FA',
                        variant: AppButtonVariant.destructive,
                        loading: _busy,
                        onPressed: () =>
                            _run(ds.disableAdminTwoFactor, '2FA disabled'),
                      )
                    : Column(
                        children: [
                          AppTextField(
                            controller: _adminCode,
                            label: '2FA code',
                            prefixIcon: Icons.lock_outline,
                            keyboardType: TextInputType.number,
                            enabled: !_busy,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: 'Send code',
                                  variant: AppButtonVariant.secondary,
                                  loading: _busy,
                                  onPressed: () => _run(
                                      ds.requestAdminTwoFactor, 'Code sent'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppButton(
                                  label: 'Enable',
                                  loading: _busy,
                                  onPressed: () => _enableAdminTwoFactor(ds),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.verified,
    this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool verified;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (verified)
                const Icon(Icons.verified, color: Colors.green)
              else
                Icon(Icons.pending_outlined,
                    color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
          if (child != null) ...[
            const SizedBox(height: 16),
            child!,
          ],
        ],
      ),
    );
  }
}

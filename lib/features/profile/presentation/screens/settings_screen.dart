import 'dart:io';

import 'package:errantconnect_mobile/core/utils/upload_helper.dart';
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
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitIdVerification() async {
    final picker = ImagePicker();
    final idDoc = await picker.pickImage(source: ImageSource.gallery);
    final selfie = await picker.pickImage(source: ImageSource.camera);
    if (idDoc == null || selfie == null) return;
    setState(() => _busy = true);
    try {
      final ds = ref.read(sharedRemoteDatasourceProvider);
      final idUrl = await uploadPrivateFile(ref, File(idDoc.path));
      final selfieUrl = await uploadPrivateFile(ref, File(selfie.path));
      await ds.submitVerification(idDocumentUrl: idUrl, selfieUrl: selfieUrl);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ID verification submitted')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Trust & verification', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Phone verification'),
                  subtitle: Text(user?.phoneVerified == true ? 'Verified' : 'Required to post or apply'),
                  trailing: user?.phoneVerified == true
                      ? const Icon(Icons.verified, color: Colors.green)
                      : SizedBox(
                          width: 120,
                          child: TextField(controller: _phoneCode, decoration: const InputDecoration(hintText: 'OTP')),
                        ),
                ),
                if (user?.phoneVerified != true)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        OutlinedButton(
                          onPressed: _busy ? null : () => _run(ds.requestPhoneOtp, 'OTP sent'),
                          child: const Text('Send OTP'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _busy ? null : () => _run(() => ds.verifyPhoneOtp(_phoneCode.text.trim()), 'Phone verified'),
                          child: const Text('Verify'),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Email verification'),
                  subtitle: Text(user?.emailVerified == true ? 'Verified' : 'Required for payments'),
                  trailing: user?.emailVerified == true
                      ? const Icon(Icons.verified, color: Colors.green)
                      : SizedBox(
                          width: 120,
                          child: TextField(controller: _emailToken, decoration: const InputDecoration(hintText: 'Token')),
                        ),
                ),
                if (user?.emailVerified != true)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        OutlinedButton(
                          onPressed: _busy ? null : () => _run(ds.requestEmailVerification, 'Verification sent'),
                          child: const Text('Send'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _busy ? null : () => _run(() => ds.verifyEmail(_emailToken.text.trim()), 'Email verified'),
                          child: const Text('Verify'),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('ID verification'),
                  subtitle: Text(user?.idVerified == true ? 'Verified' : 'Submit government ID + selfie'),
                  trailing: user?.idVerified == true
                      ? const Icon(Icons.verified, color: Colors.green)
                      : FilledButton(onPressed: _busy ? null : _submitIdVerification, child: const Text('Submit')),
                ),
                if (user?.role == 'ADMIN') ...[
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Admin 2FA'),
                    subtitle: Text(user?.adminTwoFactorEnabled == true ? 'Enabled' : 'Optional extra security'),
                  ),
                  if (user?.adminTwoFactorEnabled != true)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        children: [
                          Expanded(child: TextField(controller: _adminCode, decoration: const InputDecoration(hintText: '2FA code'))),
                          const SizedBox(width: 8),
                          OutlinedButton(onPressed: _busy ? null : () => _run(ds.requestAdminTwoFactor, 'Code sent'), child: const Text('Send')),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: _busy ? null : () => _run(() => ds.enableAdminTwoFactor(_adminCode.text.trim()), '2FA enabled'),
                            child: const Text('Enable'),
                          ),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: OutlinedButton(
                        onPressed: _busy ? null : () => _run(ds.disableAdminTwoFactor, '2FA disabled'),
                        child: const Text('Disable 2FA'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
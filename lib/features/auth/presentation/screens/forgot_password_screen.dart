import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:errantconnect_mobile/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _identifier = TextEditingController();
  String _channel = 'EMAIL';
  String? _resetId;
  final _otp = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _identifier.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _startReset() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.passwordResetOptions(_identifier.text.trim());
      final result = await repo.startPasswordReset(
        identifier: _identifier.text.trim(),
        channel: _channel,
      );
      setState(() => _resetId = result['resetId'] as String?);
      if (!mounted) return;
      AppToast.success(result['message'] as String? ?? 'Reset started');
    } catch (e) {
      if (!mounted) return;
      AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_resetId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final result = await repo.verifyPasswordResetOtp(
          resetId: _resetId!, code: _otp.text.trim());
      final token = result['resetToken'] as String?;
      if (!mounted || token == null) return;
      AppToast.success('Code verified');
      context.push('${RouteNames.resetPassword}?token=$token');
    } catch (e) {
      if (!mounted) return;
      AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showOtp = _channel == 'PHONE' && _resetId != null;
    return AuthScaffold(
      title: 'Reset your password',
      subtitle: 'Enter your email or phone and we\'ll send reset instructions.',
      onBack: _loading ? null : () => context.pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _identifier,
            label: 'Email or phone',
            prefixIcon: Icons.alternate_email,
            enabled: !_loading,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _channel,
            decoration: const InputDecoration(
              labelText: 'Reset channel',
              prefixIcon: Icon(Icons.send_outlined, size: 20),
            ),
            items: const [
              DropdownMenuItem(value: 'EMAIL', child: Text('Email link')),
              DropdownMenuItem(value: 'PHONE', child: Text('Phone OTP')),
            ],
            onChanged: _loading
                ? null
                : (v) => setState(() => _channel = v ?? 'EMAIL'),
          ),
          const SizedBox(height: 20),
          AppButton(
              label: 'Send reset',
              loading: _loading && !showOtp,
              onPressed: _startReset),
          if (showOtp) ...[
            const SizedBox(height: 24),
            AppTextField(
              controller: _otp,
              label: 'OTP code',
              prefixIcon: Icons.password_outlined,
              keyboardType: TextInputType.number,
              enabled: !_loading,
            ),
            const SizedBox(height: 12),
            AppButton(
                label: 'Verify OTP', loading: _loading, onPressed: _verifyOtp),
          ],
        ],
      ),
    );
  }
}

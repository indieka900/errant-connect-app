import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/validators.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _password = TextEditingController();
  String _role = 'REQUESTER';
  bool _canHelp = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _firstName.dispose();
    _lastName.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);
    try {
      final user = await ref.read(authProvider.notifier).register(
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            password: _password.text,
            role: _role,
            canHelp: _role == 'HELPER' ? true : _canHelp,
          );
      if (!mounted) return;
      ref.read(authProvider.notifier).setUser(user);
      AppToast.success('Account created');
      context.go(RouteNames.completeProfile);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(authProvider).isLoading;
    final theme = Theme.of(context);

    return AuthScaffold(
      title: 'Create your account',
      subtitle: 'Join thousands getting tasks done across Kenya',
      onBack: busy ? null : () => context.go(RouteNames.login),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Already have an account? ',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          GestureDetector(
            onTap: busy ? null : () => context.go(RouteNames.login),
            child: Text('Sign in',
                style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('I want to', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'REQUESTER',
                    label: Text('Post tasks'),
                    icon: Icon(Icons.assignment_outlined)),
                ButtonSegment(
                    value: 'HELPER',
                    label: Text('Earn helping'),
                    icon: Icon(Icons.handshake_outlined)),
              ],
              selected: {_role},
              onSelectionChanged:
                  busy ? null : (s) => setState(() => _role = s.first),
              showSelectedIcon: false,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _firstName,
                    label: 'First name',
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        Validators.required(v, field: 'First name'),
                    enabled: !busy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _lastName,
                    label: 'Last name',
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        Validators.required(v, field: 'Last name'),
                    enabled: !busy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _email,
              label: 'Email address',
              hint: 'you@example.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
              enabled: !busy,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _phone,
              label: 'Phone number',
              hint: '+254...',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: Validators.phoneKenya,
              enabled: !busy,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _password,
              label: 'Password',
              hint: 'At least 8 characters',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: Validators.password,
              enabled: !busy,
              onSubmitted: (_) => _submit(),
            ),
            if (_role == 'REQUESTER')
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Also help on tasks'),
                subtitle: const Text(
                    'You can switch this on later from your profile'),
                value: _canHelp,
                onChanged: busy ? null : (v) => setState(() => _canHelp = v),
              ),
            if (_error != null && _error!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _RegisterError(message: _error!),
            ],
            const SizedBox(height: 20),
            AppButton(
                label: 'Create account', loading: busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

class _RegisterError extends StatelessWidget {
  const _RegisterError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.error, size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text(message,
                  style: TextStyle(color: scheme.error, fontSize: 13))),
        ],
      ),
    );
  }
}

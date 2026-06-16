import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/validators.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:errantconnect_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:errantconnect_mobile/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    // Pre-fill the last signed-in email so returning users only type a password.
    ref.read(authRepositoryProvider).lastEmail().then((email) {
      if (mounted && email != null && _email.text.isEmpty) _email.text = email;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);
    try {
      final user = await ref.read(authProvider.notifier).login(
            _email.text.trim(),
            _password.text,
          );
      if (!mounted) return;
      AppToast.success('Signed in successfully');
      context.go(
          user.needsOnboarding ? RouteNames.completeProfile : user.homeRoute);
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
      title: 'Welcome back',
      subtitle: 'Sign in to your ErrandConnect account',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Don't have an account? ",
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          GestureDetector(
            onTap: busy ? null : () => context.go(RouteNames.register),
            child: Text('Create one free',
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
            AppTextField(
              controller: _email,
              label: 'Email address',
              hint: 'you@example.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email
              ],
              validator: Validators.email,
              enabled: !busy,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _password,
              label: 'Password',
              hint: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: Validators.password,
              enabled: !busy,
              onSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed:
                    busy ? null : () => context.push(RouteNames.forgotPassword),
                child: const Text('Forgot password?'),
              ),
            ),
            if (_error != null && _error!.isNotEmpty) ...[
              const SizedBox(height: 4),
              _ErrorBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            AppButton(label: 'Sign In', loading: busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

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
                style: TextStyle(color: scheme.error, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

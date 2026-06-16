import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/app/theme/app_colors.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  static const _pages = [
    _OnboardContent(
      icon: Icons.assignment_outlined,
      title: 'Post errands with clear proof',
      body: 'Create local tasks, set payment expectations, and request photos, '
          'receipts, GPS, or written reports.',
      accent: AppColors.primary,
    ),
    _OnboardContent(
      icon: Icons.verified_user_outlined,
      title: 'Work with trusted helpers',
      body:
          'Helpers apply, chat with you, and submit verifiable updates before a '
          'task is marked complete.',
      accent: AppColors.primaryLight,
    ),
    _OnboardContent(
      icon: Icons.account_balance_wallet_outlined,
      title: 'Pay with confidence',
      body:
          'Track payments, disputes, notifications, and task activity from one '
          'mobile workspace.',
      accent: AppColors.accent,
    ),
  ];

  bool get _isLastPage => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish(String route) async {
    await ref.read(authProvider.notifier).markOnboardingSeen();
    if (!mounted) return;
    context.go(route);
  }

  void _next() {
    if (_isLastPage) {
      _finish(RouteNames.register);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _finish(RouteNames.login),
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (_, i) => _OnboardPage(content: _pages[i]),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: i == _index ? 26 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: i == _index
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              AppButton(
                label: _isLastPage ? 'Get started' : 'Next',
                icon: _isLastPage ? Icons.arrow_forward : null,
                onPressed: _next,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'I already have an account',
                variant: AppButtonVariant.ghost,
                onPressed: () => _finish(RouteNames.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({required this.content});

  final _OnboardContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final visualSize = constraints.maxWidth.clamp(220.0, 300.0);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: visualSize,
              height: visualSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: content.accent.withValues(alpha: 0.12),
              ),
              child: Center(
                child: Container(
                  width: visualSize * 0.62,
                  height: visualSize * 0.62,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: LinearGradient(
                      colors: [
                        content.accent,
                        Color.lerp(content.accent, Colors.black, 0.2)!
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: content.accent.withValues(alpha: 0.35),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Icon(content.icon,
                      size: visualSize * 0.26, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 44),
            Text(
              content.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Text(
                content.body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OnboardContent {
  const _OnboardContent({
    required this.icon,
    required this.title,
    required this.body,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color accent;
}

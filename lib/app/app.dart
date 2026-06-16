import 'package:errantconnect_mobile/app/router/app_router.dart';
import 'package:errantconnect_mobile/app/theme/app_theme.dart';
import 'package:errantconnect_mobile/core/realtime/realtime_scope.dart';
import 'package:errantconnect_mobile/core/widgets/network_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ErrandConnectApp extends ConsumerWidget {
  const ErrandConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'ErrandConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
      builder: (context, child) => RealtimeScope(
        child: NetworkBanner(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

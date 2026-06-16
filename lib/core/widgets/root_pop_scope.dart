import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Wraps a top-level (tab/dashboard) screen so the Android system back button
/// behaves predictably instead of abruptly closing the app:
///
/// 1. If there is something to pop on the navigator, pop normally.
/// 2. Else, if not already on [homeRoute], jump to it (e.g. back to the Home tab).
/// 3. Else, require a second back press within 2s to actually exit the app.
class RootPopScope extends StatefulWidget {
  const RootPopScope({super.key, required this.child, required this.homeRoute});

  final Widget child;
  final String homeRoute;

  @override
  State<RootPopScope> createState() => _RootPopScopeState();
}

class _RootPopScopeState extends State<RootPopScope> {
  DateTime? _lastBackPress;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        // A pushed page sits above us — let the navigator handle the pop.
        if (context.canPop()) {
          context.pop();
          return;
        }

        final location = GoRouterState.of(context).matchedLocation;
        final atHome = location == widget.homeRoute ||
            location.startsWith(widget.homeRoute);
        if (!atHome) {
          context.go(widget.homeRoute);
          return;
        }

        // On the home tab: double-back-to-exit.
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          AppToast.info('Press back again to exit');
          return;
        }
        SystemNavigator.pop();
      },
      child: widget.child,
    );
  }
}

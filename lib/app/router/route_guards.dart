import 'package:errantconnect_mobile/app/router/route_names.dart';
import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:errantconnect_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

String? authRedirect(
    BuildContext context, GoRouterState state, AuthState auth) {
  final path = state.matchedLocation;
  final isAuthRoute = _isPublicAuthRoute(path);
  final isSplash = path == RouteNames.splash;
  final isOnboarding = path == RouteNames.onboarding;

  if (auth.status == AuthStatus.unknown) {
    return isSplash ? null : RouteNames.splash;
  }

  if (auth.status == AuthStatus.unauthenticated) {
    if (isAuthRoute || path == RouteNames.pricing) return null;
    // First launch: walk the user through onboarding before the login screen.
    if (!auth.onboardingSeen) {
      return isOnboarding ? null : RouteNames.onboarding;
    }
    // Onboarding already seen — the carousel is no longer a destination.
    return RouteNames.login;
  }

  final user = auth.user!;
  if (user.needsOnboarding && path != RouteNames.completeProfile) {
    return RouteNames.completeProfile;
  }

  if (isAuthRoute || isSplash || isOnboarding) {
    return user.homeRoute;
  }

  if (path.startsWith('/admin') && user.role != 'ADMIN') {
    return user.homeRoute;
  }
  if (path.startsWith('/requester') &&
      !(user.canRequest || user.role == 'REQUESTER')) {
    return user.homeRoute;
  }
  if (path.startsWith('/helper') && !(user.canHelp || user.role == 'HELPER')) {
    return user.homeRoute;
  }

  return null;
}

bool _isPublicAuthRoute(String path) {
  return {
    RouteNames.login,
    RouteNames.register,
    RouteNames.forgotPassword,
    RouteNames.resetPassword,
    RouteNames.verifyEmail,
  }.contains(path);
}

class RoleGuard {
  static bool canAccess(UserModel user, String path) {
    if (path.startsWith('/admin')) return user.role == 'ADMIN';
    if (path.startsWith('/requester')) {
      return user.role == 'REQUESTER' || user.canRequest;
    }
    if (path.startsWith('/helper')) {
      return user.role == 'HELPER' || user.canHelp;
    }
    return true;
  }
}

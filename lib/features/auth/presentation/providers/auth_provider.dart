import 'package:errantconnect_mobile/features/auth/data/models/user_model.dart';
import 'package:errantconnect_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.isLoading = false,
    this.error,
    this.onboardingSeen = false,
  });

  final AuthStatus status;
  final UserModel? user;
  final bool isLoading;
  final String? error;

  /// Whether the user has already walked through the intro onboarding carousel.
  final bool onboardingSeen;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool? onboardingSeen,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repository)
      : super(const AuthState(status: AuthStatus.unknown));

  final AuthRepository _repository;

  Future<void> bootstrap() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final seen = await _repository.hasSeenOnboarding();
    try {
      final user = await _repository.restoreSession();
      if (user != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          onboardingSeen: true,
        );
      } else {
        state =
            AuthState(status: AuthStatus.unauthenticated, onboardingSeen: seen);
      }
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.toString(),
        onboardingSeen: seen,
      );
    }
  }

  Future<void> markOnboardingSeen() async {
    await _repository.markOnboardingSeen();
    state = state.copyWith(onboardingSeen: true);
  }

  Future<UserModel> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.login(email: email, password: password);
      state = AuthState(
          status: AuthStatus.authenticated, user: user, onboardingSeen: true);
      return user;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<UserModel> register({
    required String email,
    required String phone,
    required String firstName,
    required String lastName,
    required String password,
    required String role,
    bool? canHelp,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.register(
        email: email,
        phone: phone,
        firstName: firstName,
        lastName: lastName,
        password: password,
        role: role,
        canHelp: canHelp,
      );
      state = AuthState(
          status: AuthStatus.authenticated, user: user, onboardingSeen: true);
      return user;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(
        status: AuthStatus.unauthenticated, onboardingSeen: true);
  }

  void setUser(UserModel user) {
    state = AuthState(
        status: AuthStatus.authenticated, user: user, onboardingSeen: true);
  }

  Future<void> refreshUser() async {
    final user = await _repository.me();
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

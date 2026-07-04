import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.errorMessage});
  final String? errorMessage;
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user, this.activeShiftId});
  final User user;
  final int? activeShiftId;
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthInitial()) {
    _restoreSession();
  }

  final Ref _ref;

  Future<void> _restoreSession() async {
    final repo = _ref.read(authRepositoryProvider);
    try {
      if (!await repo.hasToken()) {
        state = const AuthUnauthenticated();
        return;
      }

      final result = await repo.me();
      state = AuthAuthenticated(user: result.user, activeShiftId: result.activeShiftId);
    } catch (_) {
      state = const AuthUnauthenticated();
    }
  }

  Future<void> login(String username, String password) async {
    state = const AuthLoading();
    try {
      final repo = _ref.read(authRepositoryProvider);
      final user = await repo.login(username: username, password: password, deviceName: 'android-kasir');
      final me = await repo.me();
      state = AuthAuthenticated(user: user, activeShiftId: me.activeShiftId);
    } catch (e) {
      state = AuthUnauthenticated(errorMessage: e.toString());
    }
  }

  Future<void> logout() async {
    await _ref.read(authRepositoryProvider).logout();
    state = const AuthUnauthenticated();
  }

  void setActiveShift(int? shiftId) {
    final current = state;
    if (current is AuthAuthenticated) {
      state = AuthAuthenticated(user: current.user, activeShiftId: shiftId);
    }
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);

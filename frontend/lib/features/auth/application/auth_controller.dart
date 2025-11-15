import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../data/auth_repository.dart';
import '../domain/auth_exception.dart';
import 'auth_state.dart';

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    final repository = ref.watch(authRepositoryProvider);
    final controller = AuthController(repository);
    controller.restoreSession();
    return controller;
  },
);

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(AuthState.loading());

  final AuthRepository _repository;

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final session = await _repository.login(email, password);
      state = AuthState.authenticated(session);
    } on AuthException catch (error) {
      state = AuthState.unauthenticated(error: error.message);
    } catch (_) {
      state = AuthState.unauthenticated(
        error: 'Erro inesperado ao autenticar. Tente novamente.',
      );
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = AuthState.unauthenticated();
  }

  Future<void> restoreSession() async {
    try {
      final session = await _repository.restoreSession();
      if (session != null) {
        state = AuthState.authenticated(session);
      } else {
        state = AuthState.unauthenticated();
      }
    } catch (_) {
      state = AuthState.unauthenticated();
    }
  }
}

final currentClientIdProvider = Provider<String>((ref) {
  final authState = ref.watch(authControllerProvider);
  final session = authState.session;
  final appConfig = ref.watch(appConfigProvider);
  final baseUri = Uri.base;
  final hostClientId = appConfig.resolveClientIdForHost(
    baseUri.host,
    port: baseUri.hasPort ? baseUri.port : null,
  );

  if (session != null && session.user.clientIds.isNotEmpty) {
    if (hostClientId != null && session.user.clientIds.contains(hostClientId)) {
      return hostClientId;
    }

    if (session.user.clientIds.length == 1) {
      return session.user.clientIds.first;
    }

    return session.user.clientIds.first;
  }

  return hostClientId ?? appConfig.defaultClientId;
});

import '../domain/auth_models.dart';

class AuthState {
  const AuthState({
    required this.isLoading,
    this.session,
    this.errorMessage,
  });

  factory AuthState.loading() => const AuthState(isLoading: true);

  factory AuthState.authenticated(AuthSession session) =>
      AuthState(isLoading: false, session: session);

  factory AuthState.unauthenticated({String? error}) =>
      AuthState(isLoading: false, errorMessage: error);

  AuthState copyWith({
    bool? isLoading,
    AuthSession? session,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      session: session ?? this.session,
      errorMessage: errorMessage,
    );
  }

  bool get isAuthenticated => session != null;

  final bool isLoading;
  final AuthSession? session;
  final String? errorMessage;
}


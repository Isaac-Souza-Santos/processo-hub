import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/application/auth_controller.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/splash_page.dart';
import 'features/catalog/presentation/catalog_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/catalog',
        builder: (context, state) => const CatalogPage(),
      ),
    ],
    redirect: (context, state) {
      final path = state.uri.path;
      final isSplash = path == '/splash';
      final isLogin = path == '/login';
      final isAuthenticated = authState.session != null;

      if (authState.isLoading) {
        return isSplash ? null : '/splash';
      }

      if (!isAuthenticated) {
        return isLogin ? null : '/login';
      }

      if (isAuthenticated && (isSplash || isLogin)) {
        return '/catalog';
      }

      return null;
    },
  );

  ref.onDispose(router.dispose);
  return router;
});

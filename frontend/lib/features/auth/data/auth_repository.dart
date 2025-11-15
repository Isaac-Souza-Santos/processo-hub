import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/auth_models.dart';
import 'auth_api.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final api = ref.watch(authApiProvider);
  final storage = ref.watch(secureStorageProvider);
  final config = ref.watch(appConfigProvider);
  return AuthRepository(api, storage, config);
});

class AuthRepository {
  AuthRepository(this._api, this._storage, this._config);

  static const _sessionKey = 'auth_session';

  final AuthApi _api;
  final SecureStorageService _storage;
  final AppConfig _config;

  Future<AuthSession> login(String email, String password) async {
    final session = await _api.login(email: email, password: password);
    await _persistSession(session);
    return session;
  }

  Future<void> logout() async {
    await _storage.delete(_sessionKey);
  }

  Future<AuthSession?> restoreSession() async {
    final json = await _storage.read(_sessionKey);
    if (json == null) return null;

    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return AuthSession.fromJson(map);
    } catch (_) {
      await _storage.delete(_sessionKey);
      return null;
    }
  }

  Future<void> _persistSession(AuthSession session) async {
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode(session.toJson()),
    );
  }

  String resolveInitialClient(AuthSession session) {
    if (session.user.clientIds.isNotEmpty) {
      return session.user.clientIds.first;
    }
    return _config.defaultClientId;
  }
}


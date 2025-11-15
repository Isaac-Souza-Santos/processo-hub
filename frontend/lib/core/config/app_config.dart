import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.defaultClientId,
    this.hostClientMap = const {},
  });

  final String apiBaseUrl;
  final String defaultClientId;
  final Map<String, String> hostClientMap;

  String? resolveClientIdForHost(String host, {int? port}) {
    if (host.isEmpty) {
      return null;
    }

    final normalizedHost = host.toLowerCase();
    final withPort = port != null && port != 0
        ? '$normalizedHost:$port'
        : normalizedHost;

    return hostClientMap[withPort] ?? hostClientMap[normalizedHost];
  }
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('AppConfig not initialized'),
);

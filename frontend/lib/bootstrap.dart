import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  const hostClientOverrides = <String, String>{
    'devnology.com': 'brazil-store',
    'devnology.com:8000': 'brazil-store',
    'devnology.local': 'brazil-store',
    'devnology.local:8000': 'brazil-store',
    'brazil.localhost': 'brazil-store',
    'brazil.localhost:8000': 'brazil-store',
    'localhost': 'brazil-store',
    'localhost:8000': 'brazil-store',
    'in8.com': 'europe-store',
    'in8.com:8000': 'europe-store',
    'in8.local': 'europe-store',
    'in8.local:8000': 'europe-store',
    'europe.localhost': 'europe-store',
    'europe.localhost:8000': 'europe-store',
  };

  final baseUri = Uri.base;
  final host = baseUri.host.toLowerCase();
  final hostKey = baseUri.port != 0 ? '$host:${baseUri.port}' : host;
  final resolvedClientId =
      hostClientOverrides[hostKey] ??
      hostClientOverrides[host] ??
      'brazil-store';

  final config = AppConfig(
    apiBaseUrl: 'http://localhost:3000',
    defaultClientId: resolvedClientId,
    hostClientMap: hostClientOverrides,
  );

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const AppWidget(),
    ),
  );
}

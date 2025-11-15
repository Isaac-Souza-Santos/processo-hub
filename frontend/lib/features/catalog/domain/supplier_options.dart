import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';

class SupplierOption {
  const SupplierOption({required this.value, required this.label});

  final String value;
  final String label;
}

const _defaultOptions = <SupplierOption>[
  SupplierOption(value: '', label: 'Todos'),
  SupplierOption(value: 'brazil', label: 'Brasil'),
  SupplierOption(value: 'europe', label: 'Europa'),
];

const Map<String, List<SupplierOption>> _optionsByClient = {
  'brazil-store': [
    SupplierOption(value: '', label: 'Todos'),
    SupplierOption(value: 'brazil', label: 'Fornecedor Brasil'),
  ],
  'europe-store': [
    SupplierOption(value: '', label: 'Todos'),
    SupplierOption(value: 'europe', label: 'Fornecedor Europa'),
  ],
};

final supplierOptionsProvider = Provider<List<SupplierOption>>((ref) {
  final clientId = ref.watch(currentClientIdProvider);
  return _optionsByClient[clientId] ?? _defaultOptions;
});


import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../data/catalog_repository.dart';
import 'catalog_state.dart';

final catalogControllerProvider =
    StateNotifierProvider.autoDispose<CatalogController, CatalogState>((ref) {
      final repository = ref.watch(catalogRepositoryProvider);
      final controller = CatalogController(ref, repository);
      controller.loadProducts();

      ref.listen<String>(currentClientIdProvider, (previous, next) {
        if (previous != next) {
          controller.resetFilters();
          controller.loadProducts();
        }
      });

      return controller;
    });

class CatalogController extends StateNotifier<CatalogState> {
  CatalogController(this._ref, this._repository)
    : super(CatalogState.initial());

  final Ref _ref;
  final CatalogRepository _repository;

  Future<void> loadProducts() async {
    final clientId = _ref.read(currentClientIdProvider);
    if (clientId.isEmpty) return;

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final result = await _repository.fetchProducts(
        clientId: clientId,
        search: state.filters.searchTerm,
        supplier: state.filters.supplier.isEmpty
            ? null
            : state.filters.supplier,
      );

      state = state.copyWith(
        isLoading: false,
        products: result.items,
        total: result.total,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível carregar os produtos.',
      );
    }
  }

  Future<void> refresh() => loadProducts();

  void updateSearch(String value) {
    final trimmed = value.trim();
    if (trimmed == state.filters.searchTerm) return;
    state = state.copyWith(
      filters: state.filters.copyWith(searchTerm: trimmed),
    );
    loadProducts();
  }

  void updateSupplier(String value) {
    if (value == state.filters.supplier) return;
    state = state.copyWith(filters: state.filters.copyWith(supplier: value));
    loadProducts();
  }

  void resetFilters() {
    state = CatalogState.initial();
  }
}

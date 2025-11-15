import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/product.dart';
import 'catalog_api.dart';
import '../../auth/application/auth_controller.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  final api = ref.watch(catalogApiProvider);
  return CatalogRepository(ref, api);
});

class CatalogRepository {
  CatalogRepository(this._ref, this._api);

  final Ref _ref;
  final CatalogApi _api;

  Future<CatalogResult> fetchProducts({
    required String clientId,
    String? search,
    String? supplier,
  }) async {
    final authState = _ref.read(authControllerProvider);
    final token = authState.session?.accessToken;

    final response = await _api.fetchProducts(
      clientId: clientId,
      search: search,
      supplier: supplier,
      accessToken: token,
    );

    return CatalogResult(items: response.items, total: response.total);
  }

  Future<Product> fetchProductById({
    required String productId,
    required String clientId,
  }) async {
    final authState = _ref.read(authControllerProvider);
    final token = authState.session?.accessToken;

    return await _api.fetchProductById(
      productId: productId,
      clientId: clientId,
      accessToken: token,
    );
  }
}

class CatalogResult {
  const CatalogResult({required this.items, required this.total});

  final List<Product> items;
  final int total;
}

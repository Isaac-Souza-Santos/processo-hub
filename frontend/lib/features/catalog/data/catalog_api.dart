import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import '../domain/product.dart';

final catalogApiProvider = Provider<CatalogApi>((ref) {
  final dio = ref.watch(dioProvider);
  return CatalogApi(dio);
});

class CatalogApi {
  CatalogApi(this._dio);

  final Dio _dio;

  Future<CatalogResponse> fetchProducts({
    required String clientId,
    String? search,
    String? supplier,
    String? accessToken,
    int pageSize = 500,
    int page = 1,
  }) async {
    final query = <String, dynamic>{
      'clientId': clientId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (supplier != null && supplier.isNotEmpty) 'supplier': supplier,
      'pageSize': pageSize,
      'page': page,
    };

    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/products',
      queryParameters: query,
      options: Options(
        headers: accessToken != null && accessToken.isNotEmpty
            ? {'Authorization': 'Bearer $accessToken'}
            : null,
      ),
    );

    final data = response.data ?? const <String, dynamic>{};
    final items = (data['items'] as List<dynamic>? ?? const [])
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final total = data['total'] is num
        ? (data['total'] as num).toInt()
        : items.length;

    return CatalogResponse(items: items, total: total);
  }

  Future<Product> fetchProductById({
    required String productId,
    required String clientId,
    String? accessToken,
  }) async {
    final query = <String, dynamic>{'clientId': clientId};

    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/products/$productId',
      queryParameters: query,
      options: Options(
        headers: accessToken != null && accessToken.isNotEmpty
            ? {'Authorization': 'Bearer $accessToken'}
            : null,
      ),
    );

    final data = response.data ?? const <String, dynamic>{};
    return Product.fromJson(Map<String, dynamic>.from(data));
  }
}

class CatalogResponse {
  const CatalogResponse({required this.items, required this.total});

  final List<Product> items;
  final int total;
}

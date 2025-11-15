import '../domain/product.dart';

class CatalogFilters {
  const CatalogFilters({this.searchTerm = '', this.supplier = ''});

  CatalogFilters copyWith({String? searchTerm, String? supplier}) {
    return CatalogFilters(
      searchTerm: searchTerm ?? this.searchTerm,
      supplier: supplier ?? this.supplier,
    );
  }

  final String searchTerm;
  final String supplier;
}

class CatalogState {
  const CatalogState({
    required this.isLoading,
    required this.products,
    required this.filters,
    required this.total,
    this.errorMessage,
  });

  factory CatalogState.initial() => CatalogState(
    isLoading: true,
    products: const [],
    filters: const CatalogFilters(),
    total: 0,
  );

  CatalogState copyWith({
    bool? isLoading,
    List<Product>? products,
    CatalogFilters? filters,
    int? total,
    String? errorMessage,
  }) {
    return CatalogState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      filters: filters ?? this.filters,
      total: total ?? this.total,
      errorMessage: errorMessage,
    );
  }

  bool get hasError => errorMessage != null;

  final bool isLoading;
  final List<Product> products;
  final CatalogFilters filters;
  final int total;
  final String? errorMessage;
}

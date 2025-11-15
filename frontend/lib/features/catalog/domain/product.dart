class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.supplier,
    this.originalPrice,
    this.discount,
    this.finalPrice,
    this.hasDiscount = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: _parsePrice(json['price']),
      image: json['image']?.toString() ?? '',
      supplier: json['supplier']?.toString() ?? '',
      originalPrice: json['originalPrice'] != null
          ? _parsePrice(json['originalPrice'])
          : null,
      discount: json['discount'] != null ? _parsePrice(json['discount']) : null,
      finalPrice: json['finalPrice'] != null
          ? _parsePrice(json['finalPrice'])
          : null,
      hasDiscount: (json['hasDiscount'] as bool?) ?? false,
    );
  }

  static double _parsePrice(dynamic value) {
    if (value is num && value.isFinite) {
      return value.toDouble();
    }

    if (value is String) {
      final sanitized = value
          .replaceAll(RegExp(r'[^0-9,.-]'), '')
          .replaceAll(',', '.');
      final parsed = double.tryParse(sanitized);
      if (parsed != null && parsed.isFinite) {
        return parsed;
      }
    }

    return 0;
  }

  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String supplier;
  final double? originalPrice;
  final double? discount;
  final double? finalPrice;
  final bool hasDiscount;
}

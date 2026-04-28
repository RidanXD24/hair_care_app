class OwnedProduct {
  final String id;
  final String productId;
  final bool isFavorite;
  final DateTime? expiryDate;

  const OwnedProduct({
    required this.id,
    required this.productId,
    required this.isFavorite,
    required this.expiryDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'isFavorite': isFavorite,
        'expiryDate': expiryDate?.toIso8601String(),
      };

  factory OwnedProduct.fromMap(Map<String, dynamic> map) {
    return OwnedProduct(
      id: (map['id'] ?? '') as String,
      productId: (map['productId'] ?? '') as String,
      isFavorite: (map['isFavorite'] ?? false) as bool,
      expiryDate: map['expiryDate'] == null
          ? null
          : DateTime.tryParse(map['expiryDate'] as String),
    );
  }
}

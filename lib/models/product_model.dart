class Product {
  final String category;
  final String name;
  final String brand;
  final String tip;
  final String imageUrl;

  Product({
    required this.category,
    required this.name,
    required this.brand,
    required this.tip,
    this.imageUrl = "",
  });
}
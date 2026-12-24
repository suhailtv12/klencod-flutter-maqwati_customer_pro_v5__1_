class Product {
  final String id;
  final String name;
  final String category; // فاخر، مميز، عادي
  final String origin;
  final double price;
  final String? badge;
  final String description;
  final double rating;
  final int reviewsCount;
  final String freshnessLabel;
  final int accentShade; // Used for rich visual illustration styling
  final List<String> bundleOptions;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.origin,
    required this.price,
    this.badge,
    required this.description,
    required this.rating,
    required this.reviewsCount,
    required this.freshnessLabel,
    required this.accentShade,
    this.bundleOptions = const ['علاقة عادية', 'علاقة وسط', 'علاقة كبيرة (+1,500)'],
  });
}

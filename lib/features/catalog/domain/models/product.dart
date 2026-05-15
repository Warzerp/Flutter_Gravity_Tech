class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String? imageUrl;
  final String? category;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.imageUrl,
    this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id:          json['id'] as int,
      name:        json['name'] as String? ?? json['nombre'] as String? ?? '',
      description: json['description'] as String? ?? json['descripcion'] as String? ?? '',
      // El backend (PostgreSQL DECIMAL) puede devolver el precio como String o num
      price:       double.parse(json['price']?.toString() ?? json['precio']?.toString() ?? '0'),
      stock:       (json['stock'] as num?)?.toInt() ?? 0,
      imageUrl:    json['image_url'] as String?,
      category:    json['category'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id':          id,
      'name':        name,
      'description': description,
      'price':       price,
      'stock':       stock,
      'image_url':   imageUrl,
      'category':    category,
    };
  }
}

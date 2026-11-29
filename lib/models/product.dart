
class Product {
  final int? id;
  final int? apiId;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final String? imageUrl;

  Product({
    this.id,
    this.apiId,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    this.imageUrl,
  });

  // Convertir un producto en un mapa para SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'api_id': apiId,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
      'image_url': imageUrl,
    };
  }

  // Crear un producto a partir de un registro de SQLite.
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      apiId: map['api_id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      stock: map['stock'] as int,
      category: map['category'] as String,
      imageUrl: map['image_url'] as String?,
    );
  }

  // Convertir un producto recibido desde DummyJSON.
  factory Product.fromApiJson(Map<String, dynamic> json) {
    return Product(
      apiId: json['id'] as int?,
      name: json['title'] ?? 'Producto sin nombre',
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      stock: json['stock'] ?? 0,
      category: json['category'] ?? 'General',
      imageUrl: json['thumbnail'],
    );
  }

  // Crear una copia con nuevos valores.
  Product copyWith({
    int? id,
    int? apiId,
    String? name,
    String? description,
    double? price,
    int? stock,
    String? category,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      apiId: apiId ?? this.apiId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

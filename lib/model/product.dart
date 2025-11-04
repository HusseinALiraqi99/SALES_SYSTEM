class Product {
  final int? id;
  final String name;
  final double price;
  final String barcode;
  final int quantity;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.barcode,
    this.quantity = 1,
  });

  Product copyWith({
    int? id,
    String? name,
    double? price,
    String? barcode,
    int? quantity,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      barcode: barcode ?? this.barcode,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'barcode': barcode,
      'quantity': quantity,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      price: map['price'] as double,
      barcode: map['barcode'] as String,
      quantity: map['quantity'] as int? ?? 1,
    );
  }
}

class OrderItem {
  final int id;
  final int orderId;
  final int drinkId;
  String size;
  int quantity;
  int sweetness;
  int ice;
  String? notes;
  bool isFavorite;
  double price;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.drinkId,
    this.size = 'M',
    this.quantity = 1,
    this.sweetness = 100,
    this.ice = 100,
    this.notes,
    this.isFavorite = false,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      drinkId: json['drink_id'] ?? 0,
      size: json['size'] ?? 'M',
      quantity: json['quantity'] ?? 1,
      sweetness: json['sweetness'] ?? 100,
      ice: json['ice'] ?? 100,
      notes: json['notes'],
      isFavorite: json['is_favorite'] ?? false,
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'drink_id': drinkId,
      'size': size,
      'quantity': quantity,
      'sweetness': sweetness,
      'ice': ice,
      'notes': notes,
      'is_favorite': isFavorite,
      'price': price,
    };
  }
}
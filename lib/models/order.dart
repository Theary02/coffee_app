import 'order_item.dart';
class Order {
  final int id;
  String orderType;
  String arrivalTime;
  double totalAmount;
  String? paymentMethod;
  int userId;
  String status;
  String receiptNumber;
  List<OrderItem> items;

  Order({
    required this.id,
    required this.orderType,
    required this.arrivalTime,
    required this.totalAmount,
    this.paymentMethod,
    required this.userId,
    this.status = 'PENDING',
    required this.receiptNumber,
    this.items = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List? ?? [];
    return Order(
      id: json['id'] ?? 0,
      orderType: json['order_type'] ?? '',
      arrivalTime: json['arrival_time'] ?? '',
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      paymentMethod: json['paymentmethod'],
      userId: json['user_id'] ?? 0,
      status: json['status'] ?? 'PENDING',
      receiptNumber: json['receipt_number'] ?? '',
      items: itemsJson.map((e) => OrderItem.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_type': orderType,
      'arrival_time': arrivalTime,
      'total_amount': totalAmount,
      'paymentmethod': paymentMethod,
      'user_id': userId,
      'status': status,
      'receipt_number': receiptNumber,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }
}
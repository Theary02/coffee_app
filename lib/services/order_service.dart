// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import '../models/drink.dart';

// class OrderService {
//   final String baseUrl = kIsWeb ? "http://localhost:3000" : "http://10.0.2.2:3000";

//   Future<int?> saveOrderToDb({
//     required int userId,
//     required String orderType,
//     required String arrivalTime,
//     required double totalAmount,
//     required String paymentmethod,
//     required List<DrinkOrder> items,
//     required String receiptNumber,
//   }) async {
//     try {
//       final orderId = 1; 
//       return orderId;
//     } catch (e) {
//       return null;
//     }
//   }

//   Future<List<Map<String, dynamic>>> fetchOrders(int userId) async {
//     final response = await http.get(Uri.parse("$baseUrl/orders?user_id=$userId"));
//     if (response.statusCode != 200) return [];

//     final List data = jsonDecode(response.body);
//     return data.map((e) => {
//           'order_id': e['id'],
//           'user_id': e['user_id'],
//           'order_type': e['order_type'] ?? '',
//           'arrival_time': e['arrival_time'] ?? '',
//           'total_amount': double.tryParse(e['total_amount'].toString()) ?? 0.0,
//           'paymentmethod': e['paymentmethod'] ?? 'Cash',
//           'drink_id': e['drink_id'],
//           'size': e['size'] ?? 'M',
//           'quantity': int.tryParse(e['quantity'].toString()) ?? 1,
//           'sweetness': int.tryParse(e['sweetness'].toString()) ?? 100,
//           'ice': int.tryParse(e['ice'].toString()) ?? 100,
//           'notes': e['notes'] ?? '',
//           'is_favorite': e['is_favorite'] ?? false,
//           'price': double.tryParse(e['price'].toString()) ?? 0.0,
//         }).toList();
//   }

//   Future<Map<String, dynamic>?> fetchOrderByReceipt(int userId, String receiptNumber) async {
//     try {
//       final response = await http.get(
//         Uri.parse("$baseUrl/orders?user_id=$userId&receipt=$receiptNumber"),
//         headers: {"Content-Type": "application/json"},
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data is List && data.isNotEmpty && data[0] is Map<String, dynamic>) return data[0];
//         if (data is Map<String, dynamic>) return data;
//       }
//     } catch (e) {
//       print("Error fetchOrderByReceipt: $e");
//     }
//     return null;
//   }

//   Future<List<Map<String, dynamic>>> fetchOrdersForAdmin() async {
//     try {
//       final response = await http.get(Uri.parse('$baseUrl/orders/admin'));
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data is List) {
//           return List<Map<String, dynamic>>.from(data);
//         }
//         return [];
//       } else {
//         throw Exception('Failed to fetch orders: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching orders: $e');
//     }
//   }

//   /// Update the status of an order
//   Future<bool> updateOrderStatus(int orderId, String status) async {
//     try {
//       final response = await http.put(
//         Uri.parse('$baseUrl/orders/$orderId/status'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'status': status}),
//       );
//       return response.statusCode == 200;
//     } catch (e) {
//       print('Error updating order status: $e');
//       return false;
//     }
//   }

//   /// Delete an order
//   Future<bool> deleteOrder(int orderId) async {
//     try {
//       final response = await http.delete(
//         Uri.parse('$baseUrl/orders/$orderId'),
//       );
//       return response.statusCode == 200;
//     } catch (e) {
//       print('Error deleting order: $e');
//       return false;
//     }
//   }
  
// }
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/drink.dart';

class OrderService {
  final String baseUrl = kIsWeb ? "http://localhost:3000" : "http://10.0.2.2:3000";

  Future<int?> saveOrderToDb({
    required int userId,
    required String orderType,
    required String arrivalTime,
    required double totalAmount,
    required String paymentmethod,
    required List<DrinkOrder> items,
    required String receiptNumber,
  }) async {
    try {
      final itemsData = items.map((item) => {
        'drink_id': item.drink.id,
        'size': item.size,
        'quantity': item.quantity,
        'sweetness': item.sweetness,
        'ice': item.ice,
        'notes': item.notes,
        'price': item.totalPrice,
      }).toList();

      final response = await http.post(
        Uri.parse("$baseUrl/orders"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          'user_id': userId,
          'order_type': orderType,
          'arrival_time': arrivalTime,
          'total_amount': totalAmount,
          'payment_method': paymentmethod,
          'items': itemsData,
          'receipt_number': receiptNumber,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['orderId'];
      }
      return null;
    } catch (e) {
      print("Error saving order: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchOrders(int userId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/orders/user/$userId"),
      );
      
      if (response.statusCode != 200) return [];

      final List data = jsonDecode(response.body);
      return data.map((e) => {
        'order_id': e['order_id'],
        'user_id': e['user_id'],
        'order_type': e['order_type'] ?? '',
        'arrival_time': e['arrival_time'] ?? '',
        'total_amount': double.tryParse(e['total_amount'].toString()) ?? 0.0,
        'paymentmethod': e['paymentmethod'] ?? 'Cash',
        'receipt_number': e['receipt_number'] ?? 'N/A',
        'items': e['items'] ?? [],
      }).toList();
    } catch (e) {
      print("Error fetching orders: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchOrderByReceipt(String receiptNumber) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/orders/receipt/$receiptNumber"),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (e) {
      print("Error fetchOrderByReceipt: $e");
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchOrdersForAdmin() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/orders/admin/all'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
        return [];
      }
      return [];
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/orders/$orderId/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    }
  }

  Future<bool> deleteOrder(int orderId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/orders/$orderId'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting order: $e');
      return false;
    }
  }
}

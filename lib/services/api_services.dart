// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:flutter/foundation.dart';
// import '../models/data.dart';
// import 'package:image_picker/image_picker.dart';


// class DbService {

//   /// ---------- BASE URL ----------
//  final String baseUrl = kIsWeb
//     ? "http://localhost:3000"
//     : "http://10.0.2.2:3000";

//   /// ---------- FETCH DRINKS ----------
//   Future<List<Drink>> fetchDrinks() async {
//   final response = await http.get(Uri.parse("$baseUrl/drinks"));

//   print("DRINK RESPONSE: ${response.body}");

//   if (response.statusCode != 200) return [];

//   final List data = jsonDecode(response.body);

//   return data.map((e) {
//     String imagePath = e['image'] ?? "";

//     // ✅ if image comes from uploads folder
//     if (imagePath.startsWith("/uploads")) {
//       imagePath = "$baseUrl$imagePath";
//     }

//     return Drink.fromMap({
//       ...e,
//       'image': imagePath,
//     });
//   }).toList();
// }
//   Future<List<Drink>> fetchUserDrinksCategory() async {
//   final response = await http.get(Uri.parse('$baseUrl/drinkscategory'));

//   final List data = jsonDecode(response.body);

//   return data.map((e) => Drink.fromMap(e)).toList();
// }

//   /// ---------- CREATE USER ----------
//   Future<int?> createUser({
//     required String username,
//     required String email,
//     required String password_hash,
//     required String phone,
//     required String address,
//     required String avatarUrl,
//   }) async {
//     final response = await http.post(
//       Uri.parse("$baseUrl/createusers"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "username": username,
//         "email": email,
//         "password_hash": password_hash,
//         "phone": phone,
//         "address": address,
//         "avatar_url": avatarUrl,
//       }),
//     );

//     debugPrint("CreateUser status: ${response.statusCode}");
//     debugPrint("CreateUser body: ${response.body}");

//     if (response.statusCode == 200 || response.statusCode == 201) {
//       final data = jsonDecode(response.body);
//       return data["id"];
//     }

//     return null;
//   }

//   /// ---------- LOGIN ----------
//   Future<Map<String, dynamic>?> loginUser(
//       String username,
//       String phone,
//       String passwordHash) async {

//     final response = await http.post(
//       Uri.parse("$baseUrl/login"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "username": username,
//         "phone": phone,
//         "password_hash": passwordHash,
//       }),
//     );

//     if (response.statusCode != 200) return null;

//     return jsonDecode(response.body);
//   }

//   /// ---------- CREATE ORDER ----------
//  Future<int?> saveOrderToDb({
//     required int userId,
//     required String orderType,
//     required String arrivalTime,
//     required double totalAmount,
//     required String paymentmethod,
//     required List<DrinkOrder> items,
//     required String receiptNumber,
//   }) async {
//     try {
//       // Example: send POST request to your backend with order + items + receiptNumber
//       // Return order ID from server
//       final orderId = 1; // mock
//       return orderId;
//     } catch (e) {
//       return null;
//     }
//   }



//   /// ---------- FETCH ORDERS (USER) ----------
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

//   /// ---------- FETCH USER BALANCE ----------
//  Future<double> fetchUserBalance(int userId) async {
//   try {
//     final response = await http.get(Uri.parse("$baseUrl/users/$userId/balance"));
//     if (response.statusCode != 200) return 0.0;

//     final data = jsonDecode(response.body);

//     // Parse balance correctly, whether it's a String or a number
//     final balanceRaw = data['balance'];
//     double balance;

//     if (balanceRaw is String) {
//       balance = double.tryParse(balanceRaw) ?? 0.0;
//     } else if (balanceRaw is num) {
//       balance = balanceRaw.toDouble();
//     } else {
//       balance = 0.0;
//     }

//     return balance;
//   } catch (e) {
//     debugPrint("Fetch balance error: $e");
//     return 0.0;
//   }
// }

//   /// ---------- UPDATE USER BALANCE ----------

// /// Top-up balance
// Future<double?> topUpUserBalance(int userId, double amount) async {
//   final response = await http.post(
//     Uri.parse("$baseUrl/users/$userId/topup"),
//     headers: {"Content-Type": "application/json"},
//     body: jsonEncode({"amount": amount}),
//   );

//   if (response.statusCode == 200) {
//     final data = jsonDecode(response.body);

//     if (data['balance'] == null) return null;

//     return double.tryParse(data['balance'].toString());
//   }
//   print(response.body);
//   return null;
// }
//   /// ---------- DEDUCT USER BALANCE ----------
//   Future<bool> deductUserBalance(int userId, double amount) async {
//   try {
//     final response = await http.post(
//       Uri.parse("$baseUrl/users/$userId/deduct"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({"amount": amount}),
//     );

//     if (response.statusCode != 200) return false;

//     final data = jsonDecode(response.body);

//     return data['success'] == true;
//   } catch (e) {
//     debugPrint("Deduct balance error: $e");
//     return false;
//   }
// }

//  Future<Map<String, dynamic>> fetchUserProfile(int userId) async {
//   final response = await http.get(Uri.parse("$baseUrl/users/$userId"));
//   if (response.statusCode != 200) return {};

//   final data = jsonDecode(response.body);
//   String avatarUrl = data['avatar_url'] ?? '';
//   if (avatarUrl.isNotEmpty && !avatarUrl.startsWith("http")) {
//     avatarUrl = "$baseUrl$avatarUrl?ts=${DateTime.now().millisecondsSinceEpoch}";
//   }

//   return {
//     'username': data['username'] ?? 'User',
//     'phone': data['phone'] ?? '',
//     'address': data['address'] ?? '',
//     'avatar_url': avatarUrl,
//     'role': data['role'] ?? 'USER',
//   };
// }

//   // Upload profile image
//   Future<String?> uploadProfileImage(int userId, XFile pickedFile) async {
//   try {
//     final request = http.MultipartRequest(
//       'POST',
//       Uri.parse('$baseUrl/users/$userId/avatar'),
//     );

//     if (kIsWeb) {
//       final bytes = await pickedFile.readAsBytes();
//       request.files.add(
//         http.MultipartFile.fromBytes(
//           'avatar',
//           bytes,
//           filename: pickedFile.name,
//         ),
//       );
//     } else {
//       request.files.add(
//         await http.MultipartFile.fromPath('avatar', pickedFile.path),
//       );
//     }

//     final response = await request.send();
//     if (response.statusCode == 200) {
//       final respStr = await response.stream.bytesToString();
//       final data = jsonDecode(respStr);
//       return data['avatar_url'];
//     } else {
//       debugPrint("Upload failed: ${response.statusCode}");
//       return null;
//     }
//   } catch (e) {
//     debugPrint("Upload error: $e");
//     return null;
//   }
// }

//   // Update other profile info
//   Future<bool> updateUserProfile(int userId, Map<String, dynamic> updated) async {
//     try {
//       final response = await http.put(
//         Uri.parse('$baseUrl/users/$userId'),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode(updated),
//       );
//       return response.statusCode == 200;
//     } catch (e) {
//       debugPrint("Update profile error: $e");
//       return false;
//     }
//   }

// /// ---------- ADMIN: FETCH ORDERS ----------
// Future<List<Map<String, dynamic>>> fetchOrdersForAdmin() async {
//   final response = await http.get(Uri.parse("$baseUrl/admin/orders"));
//   if (response.statusCode != 200) return [];

//   final List data = jsonDecode(response.body);
//   final Map<int, Map<String, dynamic>> grouped = {};
//   for (final item in data) {
//     final id = item['order_id'];
//     if (!grouped.containsKey(id)) {
//       grouped[id] = {
//         'order_id': id,
//         'user_id': item['user_id'],
//         'order_type': item['order_type'],
//         'total_amount': item['total_amount'],
//         'paymentmethod': item['paymentmethod'],
//         'status': item['status'],
//         'items': [],
//       };
//     }
//     grouped[id]!['items'].add({
//       'drink_id': item['drink_id'],
//       'drink_name': item['drink_name'],
//       'size': item['size'],
//       'quantity': item['quantity'],
//       'price': item['price'],
//     });
//   }
//   return grouped.values.toList();
// }
// /// Fetch order by receipt
// Future<Map<String, dynamic>?> fetchOrderByReceipt(int userId, String receiptNumber) async {
//   try {
//     final response = await http.get(
//       Uri.parse("$baseUrl/orders?user_id=$userId&receipt=$receiptNumber"),
//       headers: {"Content-Type": "application/json"},
//     );

//     print("Fetch response: ${response.statusCode} ${response.body}");

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);

//       if (data is List && data.isNotEmpty && data[0] is Map<String, dynamic>) {
//         return data[0];
//       } else if (data is Map<String, dynamic>) {
//         return data;
//       }
//     }
//   } catch (e) {
//     print("Error in fetchOrderByReceipt: $e");
//   }

//   return null;
// }
// Future<Map<String, dynamic>?> updateOrderStatus(int orderId, String status) async {
//   final response = await http.put(
//     Uri.parse("$baseUrl/admin/orders/$orderId"),
//     headers: {"Content-Type": "application/json"},
//     body: jsonEncode({'status': status}),
//   );

//   print("Update response: ${response.statusCode} ${response.body}");

//   if (response.statusCode == 200) {
//     return jsonDecode(response.body) as Map<String, dynamic>; // updated row
//   }
//   return null;
// }



// Future<bool> deleteOrder(int orderId) async {
//   final response = await http.delete(
//     Uri.parse("$baseUrl/admin/orders/$orderId"),
//   );
//   return response.statusCode == 200;
// }

// /// ---------- ADMIN: USERS ----------
// Future<List<Map<String, dynamic>>> fetchUsersForAdmin() async {
//   final response = await http.get(Uri.parse("$baseUrl/admin/users"));
//   if (response.statusCode == 200) {
//     return List<Map<String, dynamic>>.from(jsonDecode(response.body));
//   } else {
//     throw Exception("Failed to load users");
//   }
// }

// Future<bool> updateUserInfo(int userId, Map<String, dynamic> updatedData) async {
//   final response = await http.put(
//     Uri.parse("$baseUrl/admin/users/$userId"),
//     headers: {"Content-Type": "application/json"},
//     body: jsonEncode(updatedData),
//   );
//   return response.statusCode == 200;
// }

// Future<bool> deleteUser(int userId) async {
//   final response = await http.delete(Uri.parse("$baseUrl/admin/users/$userId"));
//   return response.statusCode == 200;
// }

// /// ---------- ADMIN: DRINKS & CATEGORIES ----------
// Future<List<Map<String, dynamic>>> fetchDrinksWithCategories() async {
//   final response = await http.get(Uri.parse("$baseUrl/admin/drinks"));
//   if (response.statusCode == 200) {
//     final List<dynamic> data = jsonDecode(response.body);
//     return data.map((e) => e as Map<String, dynamic>).toList();
//   } else {
//     throw Exception("Failed to fetch drinks");
//   }
// }

// Future<List<Map<String, dynamic>>> fetchCategories() async {
//   final response = await http.get(Uri.parse("$baseUrl/admin/categories"));
//   if (response.statusCode == 200) {
//     return List<Map<String, dynamic>>.from(jsonDecode(response.body));
//   }
//   return [];
// }

// Future<bool> addCategory(String name) async {
//   final response = await http.post(
//     Uri.parse("$baseUrl/admin/categories"),
//     headers: {"Content-Type": "application/json"},
//     body: jsonEncode({'name': name}),
//   );
//   return response.statusCode == 200 || response.statusCode == 201;
// }

// Future<bool> updateCategory(int categoryId, String name) async {
//   final response = await http.put(
//     Uri.parse("$baseUrl/admin/categories/$categoryId"),
//     headers: {"Content-Type": "application/json"},
//     body: jsonEncode({'name': name}),
//   );
//   return response.statusCode == 200;
// }

// Future<bool> deleteCategory(int categoryId) async {
//   final response = await http.delete(
//     Uri.parse("$baseUrl/admin/categories/$categoryId"),
//   );
//   return response.statusCode == 200;
// }

// Future<bool> addDrink(Map<String, dynamic> drinkData) async {
//   final response = await http.post(
//     Uri.parse("$baseUrl/admin/drinks"),
//     headers: {"Content-Type": "application/json"},
//     body: jsonEncode(drinkData),
//   );
//   debugPrint(response.body);
//   return response.statusCode == 200 || response.statusCode == 201;
// }

// Future<void> updateDrink(Drink drink, XFile? imageFile) async {
//   var request = http.MultipartRequest(
//     "PUT",
//     Uri.parse("$baseUrl/drinks/${drink.id}"),
//   );

//   request.fields['name'] = drink.name;
//   request.fields['description'] = drink.description;
//   request.fields['rating'] = drink.rating.toString();
//   request.fields['category_id'] = drink.categoryId.toString();
//   request.fields['image'] = drink.image; // old image

//   // only if new image selected
//   if (imageFile != null) {
//     request.files.add(
//       await http.MultipartFile.fromPath(
//         'image',
//         imageFile.path,
//       ),
//     );
//   }

//   var response = await request.send();

//   final body = await response.stream.bytesToString();
//   print(body);
// }


// Future<bool> deleteDrink(int id) async {
//   final response = await http.delete(Uri.parse("$baseUrl/admin/drinks/$id"));
//   return response.statusCode == 200;
// }

// /// ---------- ADMIN: REPORTS ----------
// Future<Map<String, dynamic>> fetchReportSummary() async {
//   final res = await http.get(Uri.parse("$baseUrl/admin/reports/summary"));
//   if (res.statusCode == 200) return jsonDecode(res.body);
//   return {};
// }

// Future<List<dynamic>> fetchDailySales() async {
//   final res = await http.get(Uri.parse("$baseUrl/admin/reports/daily-sales"));
//   if (res.statusCode == 200) return jsonDecode(res.body);
//   return [];
// }

// Future<List<dynamic>> fetchTopDrinks() async {
//   final res = await http.get(Uri.parse("$baseUrl/admin/reports/top-drinks"));
//   if (res.statusCode == 200) return jsonDecode(res.body);
//   return [];
// }

//   /// ================= UPLOAD IMAGE =================
// Future<String?> uploadImage(XFile image) async {
//   final request =
//       http.MultipartRequest("POST", Uri.parse("$baseUrl/upload"));

//   /// WEB
//   if (kIsWeb) {
//     final bytes = await image.readAsBytes();

//     request.files.add(
//       http.MultipartFile.fromBytes(
//         "image",
//         bytes,
//         filename: image.name,
//       ),
//     );
//   }
//   /// MOBILE / DESKTOP
//   else {
//     request.files.add(
//       await http.MultipartFile.fromPath(
//         "image",
//         image.path,
//       ),
//     );
//   }

//   final response = await request.send();

//   if (response.statusCode == 200) {
//     final res = await response.stream.bytesToString();
//     final data = jsonDecode(res);

//     return data["image"]; // returns /uploads/filename.jpg
//   }

//   return null;
// }

// }









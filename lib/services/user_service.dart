import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class UserService {
  final String baseUrl = kIsWeb ? "http://localhost:3000" : "http://10.0.2.2:3000";

  /// ---------- FETCH USER PROFILE ----------
  Future<Map<String, dynamic>> fetchUserProfile(int userId) async {
    try {
      print("Fetching profile for user: $userId");
      
      final response = await http.get(
        Uri.parse("$baseUrl/users/$userId"),
        headers: {"Content-Type": "application/json"},
      );
      
      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode != 200) {
        print("Failed to fetch profile: ${response.statusCode}");
        return {};
      }

      final data = jsonDecode(response.body);
      
      // Safely extract avatar URL
      String avatarUrl = '';
      if (data != null && data['avatar_url'] != null) {
        avatarUrl = data['avatar_url'].toString().trim();
        
        // Clean up any extra characters
        avatarUrl = avatarUrl.replaceAll('}', '').replaceAll('"', '');
        
        // Remove existing query params
        if (avatarUrl.contains('?')) {
          avatarUrl = avatarUrl.split('?').first;
        }
        
        // Check if it's a relative path and convert to absolute URL
        if (avatarUrl.isNotEmpty && !avatarUrl.startsWith("http")) {
          avatarUrl = "$baseUrl$avatarUrl";
        }
        
        // Add cache busting timestamp only if URL is not empty
        if (avatarUrl.isNotEmpty) {
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          avatarUrl = "$avatarUrl?ts=$timestamp";
        }
      }

      print("Processed avatar URL: $avatarUrl");

      return {
        'id': data['id'] ?? 0,
        'username': (data['username'] ?? 'User').toString(),
        'email': (data['email'] ?? '').toString(),
        'phone': (data['phone'] ?? '').toString(),
        'address': (data['address'] ?? '').toString(),
        'avatar_url': avatarUrl,
        'role': (data['role'] ?? 'USER').toString(),
        'balance': data['balance'] ?? 0.0,
      };
    } catch (e) {
      print("Fetch profile error: $e");
      return {};
    }
  }

  /// ---------- UPLOAD PROFILE IMAGE ----------
  Future<String?> uploadProfileImage(int userId, XFile pickedFile) async {
    try {
      print("Starting avatar upload for user $userId");
      print("File name: ${pickedFile.name}");
      print("File path: ${pickedFile.path}");

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/users/$userId/avatar'),
      );

      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        print("Web file size: ${bytes.length} bytes");
        request.files.add(
          http.MultipartFile.fromBytes(
            'avatar',
            bytes,
            filename: pickedFile.name,
          ),
        );
      } else {
        print("Mobile file upload");
        request.files.add(
          await http.MultipartFile.fromPath('avatar', pickedFile.path),
        );
      }

      print("Sending multipart request to $baseUrl/users/$userId/avatar");
      final response = await request.send();

      print("Upload response status: ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final respStr = await response.stream.bytesToString();
        print("Upload response body: $respStr");

        if (respStr.isEmpty) {
          print("Empty response body");
          return null;
        }

        try {
          final data = jsonDecode(respStr);
          
          if (data == null) {
            print("Decoded data is null");
            return null;
          }

          String? uploadedUrl = data['avatar_url'];
          
          if (uploadedUrl == null || uploadedUrl.isEmpty) {
            print("No avatar_url in response");
            return null;
          }

          uploadedUrl = uploadedUrl.toString().trim();
          print("Raw uploaded URL: $uploadedUrl");

          // Clean up any extra characters
          uploadedUrl = uploadedUrl.replaceAll('}', '').replaceAll('"', '');

          // Ensure absolute URL
          if (!uploadedUrl.startsWith("http")) {
            uploadedUrl = "$baseUrl$uploadedUrl";
          }

          print("Final uploaded URL: $uploadedUrl");
          return uploadedUrl;
        } catch (parseError) {
          print("JSON parse error: $parseError");
          print("Response string: $respStr");
          return null;
        }
      } else {
        final respStr = await response.stream.bytesToString();
        print("Upload failed with status ${response.statusCode}: $respStr");
        return null;
      }
    } catch (e) {
      print("Upload error: $e");
      return null;
    }
  }

  /// ---------- UPDATE USER PROFILE ----------
  Future<bool> updateUserProfile(int userId, Map<String, dynamic> updated) async {
    try {
      print("=== Updating user profile ===");
      print("User ID: $userId");
      print("Update data: $updated");

      // Ensure avatar_url is a string
      final cleanData = {
        'username': updated['username']?.toString() ?? '',
        'phone': updated['phone']?.toString() ?? '',
        'address': updated['address']?.toString() ?? '',
        'avatar_url': updated['avatar_url']?.toString() ?? '',
      };

      print("Cleaned data: $cleanData");

      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(cleanData),
      );

      print("Update response status: ${response.statusCode}");
      print("Update response body: ${response.body}");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Update profile error: $e");
      return false;
    }
  }

  /// ---------- FETCH USER BALANCE ----------
  Future<double> fetchUserBalance(int userId) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/users/$userId/balance"));
      
      if (response.statusCode != 200) {
        print("Failed to fetch balance: ${response.statusCode}");
        return 0.0;
      }

      final data = jsonDecode(response.body);
      
      if (data == null || data['balance'] == null) {
        return 0.0;
      }

      final balanceRaw = data['balance'];
      if (balanceRaw is String) {
        return double.tryParse(balanceRaw) ?? 0.0;
      }
      if (balanceRaw is num) {
        return balanceRaw.toDouble();
      }
      return 0.0;
    } catch (e) {
      print("Fetch balance error: $e");
      return 0.0;
    }
  }

  /// ---------- TOP-UP BALANCE ----------
  Future<double?> topUpUserBalance(int userId, double amount) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/users/$userId/topup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"amount": amount}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data == null || data['balance'] == null) {
          return null;
        }

        return double.tryParse(data['balance'].toString());
      }
      return null;
    } catch (e) {
      print("Top-up error: $e");
      return null;
    }
  }

  /// ---------- DEDUCT BALANCE ----------
  Future<bool> deductUserBalance(int userId, double amount) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/users/$userId/deduct"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"amount": amount}),
      );

      if (response.statusCode != 200) {
        print("Deduct failed with status ${response.statusCode}");
        return false;
      }

      final data = jsonDecode(response.body);
      
      if (data == null) {
        return false;
      }

      return data['success'] == true;
    } catch (e) {
      print("Deduct balance error: $e");
      return false;
    }
  }

  /// ---------- LOGIN USER ----------
  Future<Map<String, dynamic>?> loginUser(
    String username,
    String phone,
    String passwordHash,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "phone": phone,
          "password_hash": passwordHash,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data is Map ? Map<String, dynamic>.from(data) : null;
      }
      return null;
    } catch (e) {
      print("Login error: $e");
      return null;
    }
  }

  /// ---------- CREATE USER ----------
  Future<int?> createUser({
    required String username,
    required String email,
    required String password_hash,
    required String phone,
    required String address,
    required String avatarUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/createusers"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "email": email,
          "password_hash": password_hash,
          "phone": phone,
          "address": address,
          "avatar_url": avatarUrl,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        
        if (data == null || data['id'] == null) {
          return null;
        }

        return int.tryParse(data['id'].toString());
      }

      return null;
    } catch (e) {
      print("Create user error: $e");
      return null;
    }
  }

  /// ---------- FETCH USERS FOR ADMIN ----------
  Future<List<Map<String, dynamic>>> fetchUsersForAdmin() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users'));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data == null || data is! List) {
          return [];
        }

        return List<Map<String, dynamic>>.from(
          (data as List).map((item) {
            if (item is Map) {
              return Map<String, dynamic>.from(item);
            }
            return {};
          }),
        );
      } else {
        print("Failed to fetch users: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Fetch users error: $e");
      return [];
    }
  }

  /// ---------- UPDATE USER INFO ----------
  Future<bool> updateUserInfo(int userId, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Update user info error: $e");
      return false;
    }
  }

  /// ---------- DELETE USER ----------
  Future<bool> deleteUser(int userId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/users/$userId'));
      return response.statusCode == 200;
    } catch (e) {
      print("Delete user error: $e");
      return false;
    }
  }

  /// ---------- FETCH ORDERS FOR ADMIN ----------
  Future<List<Map<String, dynamic>>> fetchOrdersForAdmin() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/orders/admin/all'));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data == null || data is! List) {
          return [];
        }

        return List<Map<String, dynamic>>.from(
          (data as List).map((item) {
            if (item is Map) {
              return Map<String, dynamic>.from(item);
            }
            return {};
          }),
        );
      } else {
        print("Failed to fetch orders: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Fetch orders error: $e");
      return [];
    }
  }

  /// ---------- UPDATE ORDER STATUS ----------
  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/orders/$orderId/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Update order status error: $e");
      return false;
    }
  }

  /// ---------- DELETE ORDER ----------
  Future<bool> deleteOrder(int orderId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/orders/$orderId'));
      return response.statusCode == 200;
    } catch (e) {
      print("Delete order error: $e");
      return false;
    }
  }
}

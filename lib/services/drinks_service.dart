import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class DrinkService {
  final String baseUrl = kIsWeb
      ? "http://localhost:3000"
      : "http://10.0.2.2:3000";

  String getFullImageUrl(String imagePath) {
  if (imagePath.startsWith("http")) return imagePath;
  return kIsWeb ? "http://localhost:3000$imagePath" : "http://10.0.2.2:3000$imagePath";
}
  /// ---------- USER DRINKS ----------
  Future<List<Map<String, dynamic>>> fetchAllDrinks() async {
  try {
    final response = await http.get(Uri.parse('$baseUrl/drinks'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data.map<Map<String, dynamic>>((drink) {
          final newDrink = Map<String, dynamic>.from(drink);
          newDrink['image'] = newDrink['image'] != null 
              ? getFullImageUrl(newDrink['image']) 
              : '';
          return newDrink;
        }).toList();
      }
      return [];
    } else {
      throw Exception('Failed to fetch drinks: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error fetching drinks: $e');
  }
}


  Future<List<Map<String, dynamic>>> fetchUserDrinksCategory() async {
    final response = await http.get(Uri.parse('$baseUrl/drinkscategory'));
    if (response.statusCode != 200) return [];
    final List data = jsonDecode(response.body);
    return data.map((e) => e as Map<String, dynamic>).toList();
  }

  /// ---------- ADMIN DRINKS & CATEGORIES ----------
  Future<List<Map<String, dynamic>>> fetchDrinksWithCategories() async {
    final response = await http.get(Uri.parse("$baseUrl/admin/drinks"));
    if (response.statusCode != 200) return [];
    final List data = jsonDecode(response.body);
    return data.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final response = await http.get(Uri.parse("$baseUrl/admin/categories"));
    if (response.statusCode != 200) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(response.body));
  }

  Future<bool> addCategory(String name) async {
    final response = await http.post(
      Uri.parse("$baseUrl/admin/categories"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({'name': name}),
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<bool> updateCategory(int categoryId, String name) async {
    final response = await http.put(
      Uri.parse("$baseUrl/admin/categories/$categoryId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({'name': name}),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteCategory(int categoryId) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/admin/categories/$categoryId"),
    );
    return response.statusCode == 200;
  }

  Future<bool> addDrink(Map<String, dynamic> drinkData) async {
    final response = await http.post(
      Uri.parse("$baseUrl/admin/drinks"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(drinkData),
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<void> updateDrink(Map<String, dynamic> drinkData, XFile? imageFile) async {
    final id = drinkData['id'];
    var request = http.MultipartRequest(
      "PUT",
      Uri.parse("$baseUrl/drinks/$id"),
    );

    drinkData.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }

    await request.send();
  }

  Future<bool> deleteDrink(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/admin/drinks/$id"));
    return response.statusCode == 200;
  }
}
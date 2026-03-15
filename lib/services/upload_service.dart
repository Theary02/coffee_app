import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class UploadService {
  final String baseUrl = kIsWeb
      ? "http://localhost:3000"
      : "http://10.0.2.2:3000";

  Future<String?> uploadImage(XFile image) async {
    final request = http.MultipartRequest("POST", Uri.parse("$baseUrl/upload"));

    if (kIsWeb) {
      final bytes = await image.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: image.name));
    } else {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final response = await request.send();
    if (response.statusCode == 200) {
      final res = await response.stream.bytesToString();
      final data = jsonDecode(res);
      return data["image"];
    }
    return null;
  }
}
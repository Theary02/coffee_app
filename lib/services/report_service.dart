import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ReportService {
  final String baseUrl = kIsWeb
      ? "http://localhost:3000"
      : "http://10.0.2.2:3000";

  Future<Map<String, dynamic>> fetchReportSummary() async {
    final res = await http.get(Uri.parse("$baseUrl/admin/reports/summary"));
    if (res.statusCode == 200) return jsonDecode(res.body);
    return {};
  }

  Future<List<dynamic>> fetchDailySales() async {
    final res = await http.get(Uri.parse("$baseUrl/admin/reports/daily-sales"));
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }

  Future<List<dynamic>> fetchTopDrinks() async {
    final res = await http.get(Uri.parse("$baseUrl/admin/reports/top-drinks"));
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }
}
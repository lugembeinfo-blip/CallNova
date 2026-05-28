import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone_number.dart';
import '../utils/config.dart';

class ApiService {
  final String baseUrl = AppConfig.baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<PhoneNumber> lookupNumber(String phoneNumber) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/lookup/$phoneNumber'),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return PhoneNumber.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to lookup number: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<PhoneNumber>> getSpamList() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/spam-list'),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((dynamic item) => PhoneNumber.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load spam list');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> reportSpam(String phoneNumber, String category, String? name) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/report-spam'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'phoneNumber': phoneNumber,
          'category': category,
          'reason': category,
          'displayName': name,
        }),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode != 201) {
        throw Exception('Failed to report spam: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}

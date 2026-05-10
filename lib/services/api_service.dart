// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class ApiService {
  static const String _baseUrl = 'https://api.quotable.io';
  static const Duration _timeout = Duration(seconds: 10);

  Future<QuoteModel> fetchRandomQuote() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/random')).timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return QuoteModel.fromJson(json);
      }
      return QuoteModel.fallback;
    } catch (_) {
      return QuoteModel.fallback;
    }
  }
}

// lib/services/quote_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote_model.dart';

class QuoteService {
  static const String _url = 'https://api.quotable.io/random';
  static const String _quoteKey = 'daily_quote';
  static const String _dateKey = 'quote_date';

  Future<Quote> fetchRandomQuote() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if we already have a quote for today
    final savedDate = prefs.getString(_dateKey);
    final today = DateTime.now().toIso8601String().substring(0, 10); // "2026-05-11"

    if (savedDate == today) {
      // Return saved quote for today
      final savedQuote = prefs.getString(_quoteKey);
      if (savedQuote != null) {
        final map = jsonDecode(savedQuote);
        return Quote.fromJson(map);
      }
    }

    // Fetch a new quote from API
    try {
      final response = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Save quote and today's date
        await prefs.setString(_quoteKey, jsonEncode({
          'content': data['content'],
          'author': data['author'],
        }));
        await prefs.setString(_dateKey, today);

        return Quote.fromJson(data);
      } else {
        throw Exception('Failed to load quote');
      }
    } catch (_) {
      // Return fallback if API fails
      return Quote(
        content: 'The secret of getting ahead is getting started.',
        author: 'Mark Twain',
      );
    }
  }
}
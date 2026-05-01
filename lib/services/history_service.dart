// ✅ lib/services/history_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HistoryService {
  static const String _key = 'tea_history';

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyStr = prefs.getString(_key);
    if (historyStr == null) return [];
    final List<dynamic> decoded = json.decode(historyStr);
    return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<List<Map<String, dynamic>>> getRawHistory() => getHistory(); // ← для совместимости

  static Future<void> addToHistory(String teaId) async {
    final history = await getHistory();
    if (!history.any((e) => e['teaId'] == teaId)) {
      history.insert(0, {'teaId': teaId, 'date': DateTime.now().toIso8601String(), 'rating': 0});
      if (history.length > 50) history.removeLast();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, json.encode(history));
    }
  }

  static Future<void> removeHistory(String teaId) async {
    final history = await getHistory();
    history.removeWhere((e) => e['teaId'] == teaId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(history));
  }

  static Future<void> updateRating(String teaId, int rating) async {
    final history = await getHistory();
    final index = history.indexWhere((e) => e['teaId'] == teaId);
    if (index != -1) {
      history[index]['rating'] = rating;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, json.encode(history));
    }
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
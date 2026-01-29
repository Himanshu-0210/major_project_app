import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ClassificationHistory {
  final String label;
  final double confidence;
  final DateTime timestamp;
  final String? imagePath;

  ClassificationHistory({
    required this.label,
    required this.confidence,
    required this.timestamp,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'confidence': confidence,
        'timestamp': timestamp.toIso8601String(),
        'imagePath': imagePath,
      };

  factory ClassificationHistory.fromJson(Map<String, dynamic> json) =>
      ClassificationHistory(
        label: json['label'],
        confidence: (json['confidence'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp']),
        imagePath: json['imagePath'],
      );
}

class HistoryService {
  static const String _historyKey = 'classification_history';
  static const int _maxHistorySize = 100;

  Future<List<ClassificationHistory>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_historyKey) ?? [];
      return historyJson
          .map((json) => ClassificationHistory.fromJson(jsonDecode(json)))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (e) {
      return [];
    }
  }

  Future<void> addToHistory(ClassificationHistory entry) async {
    try {
      final history = await getHistory();
      history.insert(0, entry);
      if (history.length > _maxHistorySize) {
        history.removeRange(_maxHistorySize, history.length);
      }
      final prefs = await SharedPreferences.getInstance();
      final historyJson = history
          .map((entry) => jsonEncode(entry.toJson()))
          .toList();
      await prefs.setStringList(_historyKey, historyJson);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<Map<String, int>> getLabelCounts() async {
    final history = await getHistory();
    final counts = <String, int>{};
    for (var entry in history) {
      counts[entry.label] = (counts[entry.label] ?? 0) + 1;
    }
    return counts;
  }

  Future<List<Map<String, dynamic>>> getDailyCounts({int days = 7}) async {
    final history = await getHistory();
    final now = DateTime.now();
    final dailyCounts = <String, int>{};
    
    for (var entry in history) {
      final daysDiff = now.difference(entry.timestamp).inDays;
      if (daysDiff < days) {
        final dateKey = DateTime(
          entry.timestamp.year,
          entry.timestamp.month,
          entry.timestamp.day,
        ).toIso8601String().split('T')[0];
        dailyCounts[dateKey] = (dailyCounts[dateKey] ?? 0) + 1;
      }
    }
    
    return dailyCounts.entries
        .map((e) => {'date': e.key, 'count': e.value})
        .toList()
      ..sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
  }
}


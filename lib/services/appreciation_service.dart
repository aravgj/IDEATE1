import 'package:flutter/material.dart';

class AppreciationService extends ChangeNotifier {
  // Singleton pattern
  static final AppreciationService _instance = AppreciationService._internal();
  factory AppreciationService() => _instance;
  AppreciationService._internal();

  // Store appreciation counts per profession
  final Map<String, int> _appreciationCounts = {};
  
  // Total appreciation count
  int _totalAppreciations = 0;

  int get totalAppreciations => _totalAppreciations;

  int getCount(String professionName) {
    return _appreciationCounts[professionName] ?? 0;
  }

  void addAppreciation(String professionName) {
    _appreciationCounts[professionName] = 
        (_appreciationCounts[professionName] ?? 0) + 1;
    _totalAppreciations++;
    notifyListeners();
  }

  // Get top appreciated professions
  List<MapEntry<String, int>> getTopAppreciated({int limit = 5}) {
    var sorted = _appreciationCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).toList();
  }

  // Get all appreciations sorted
  List<MapEntry<String, int>> getAllSorted() {
    var sorted = _appreciationCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted;
  }
}
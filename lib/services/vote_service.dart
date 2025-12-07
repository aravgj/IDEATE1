import 'package:flutter/material.dart';
import '../models/profession.dart';

class VoteService extends ChangeNotifier {
  // Singleton pattern
  static final VoteService _instance = VoteService._internal();
  factory VoteService() => _instance;
  VoteService._internal();

  // Store votes per profession
  final Map<String, int> _votes = {};
  
  // Track which professions user has voted for (to prevent double voting)
  final Set<String> _userVotedFor = {};

  int getVotes(String professionName) {
    return _votes[professionName] ?? 0;
  }

  bool hasVoted(String professionName) {
    return _userVotedFor.contains(professionName);
  }

  bool vote(String professionName) {
    if (_userVotedFor.contains(professionName)) {
      return false; // Already voted
    }
    
    _votes[professionName] = (_votes[professionName] ?? 0) + 1;
    _userVotedFor.add(professionName);
    notifyListeners();
    return true;
  }

  void removeVote(String professionName) {
    if (_userVotedFor.contains(professionName)) {
      _votes[professionName] = (_votes[professionName] ?? 1) - 1;
      if (_votes[professionName]! <= 0) {
        _votes.remove(professionName);
      }
      _userVotedFor.remove(professionName);
      notifyListeners();
    }
  }

  // Get top voted professions
  List<MapEntry<String, int>> getTopVoted({int limit = 10}) {
    var sorted = _votes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).toList();
  }

  // Get the top voted profession (single)
  Profession? getTopVotedProfession() {
    if (_votes.isEmpty) {
      return null;
    }
    var topEntry = _votes.entries.reduce((a, b) => a.value > b.value ? a : b);
    try {
      return allProfessions.firstWhere(
        (p) => p.name == topEntry.key,
      );
    } catch (e) {
      return null;
    }
  }

  // Get total votes
  int get totalVotes => _votes.values.fold(0, (sum, count) => sum + count);
}
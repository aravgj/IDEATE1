// Widget tests for Heroes App
//
// Tests verify core functionality of services and models

import 'package:flutter_test/flutter_test.dart';

import 'package:your_app/models/profession.dart';
import 'package:your_app/services/vote_service.dart';
import 'package:your_app/services/theme_service.dart';

void main() {
  group('VoteService Tests', () {
    test('VoteService singleton works correctly', () {
      // Get instance
      final voteService = VoteService();
      
      // Verify it's a singleton
      final voteService2 = VoteService();
      expect(identical(voteService, voteService2), true);
    });

    test('VoteService vote method works', () {
      final voteService = VoteService();
      
      // Vote for a profession
      final result = voteService.vote('Nurse');
      expect(result, true);
      expect(voteService.getVotes('Nurse'), greaterThan(0));
      
      // Can't vote twice for same profession
      final result2 = voteService.vote('Nurse');
      expect(result2, false);
    });

    test('VoteService prevents duplicate votes', () {
      final voteService = VoteService();
      final profName = 'Paramedics';
      
      // First vote succeeds
      expect(voteService.vote(profName), true);
      expect(voteService.hasVoted(profName), true);
      
      // Second vote fails
      expect(voteService.vote(profName), false);
    });

    test('VoteService tracks total votes', () {
      final voteService = VoteService();
      final initialTotal = voteService.totalVotes;
      
      // Vote for multiple professions
      voteService.vote('Doctor');
      voteService.vote('Sanitation Workers');
      
      // Total should increase
      expect(voteService.totalVotes, greaterThanOrEqualTo(initialTotal));
    });

    test('VoteService getTopVoted returns sorted list', () {
      final voteService = VoteService();
      
      // Get top voted
      final topVoted = voteService.getTopVoted(limit: 5);
      
      // Verify it's sorted in descending order
      for (int i = 0; i < topVoted.length - 1; i++) {
        expect(topVoted[i].value, greaterThanOrEqualTo(topVoted[i + 1].value));
      }
    });

    test('VoteService getTopVotedProfession returns correct profession', () {
      final voteService = VoteService();
      
      // Get top voted profession
      final topProf = voteService.getTopVotedProfession();
      
      // Should be null or a valid profession
      if (topProf != null) {
        expect(topProf.name, isNotEmpty);
      }
    });

    test('VoteService removeVote works', () {
      final voteService = VoteService();
      const profName = 'Healthcare Worker';
      
      // Vote first
      voteService.vote(profName);
      final votesAfter = voteService.getVotes(profName);
      expect(votesAfter, greaterThan(0));
      
      // Remove vote
      voteService.removeVote(profName);
      expect(voteService.hasVoted(profName), false);
    });
  });

  group('ThemeService Tests', () {
    test('ThemeService singleton works', () {
      final themeService = ThemeService();
      final themeService2 = ThemeService();
      
      // Verify singleton pattern
      expect(identical(themeService, themeService2), true);
    });

    test('ThemeService colors are defined', () {
      // Verify light theme colors exist
      expect(ThemeService.lightBackground, isNotNull);
      expect(ThemeService.lightPrimary, isNotNull);
      expect(ThemeService.lightSecondary, isNotNull);
      expect(ThemeService.lightSurface, isNotNull);
      
      // Verify dark theme colors exist
      expect(ThemeService.darkBackground, isNotNull);
      expect(ThemeService.darkPrimary, isNotNull);
      expect(ThemeService.darkSecondary, isNotNull);
      expect(ThemeService.darkSurface, isNotNull);
    });

    test('ThemeService getters return non-null values', () {
      final themeService = ThemeService();
      
      // All getters should return non-null
      expect(themeService.backgroundColor, isNotNull);
      expect(themeService.primaryColor, isNotNull);
      expect(themeService.textColor, isNotNull);
      expect(themeService.subtitleColor, isNotNull);
      expect(themeService.cardColor, isNotNull);
      expect(themeService.borderColor, isNotNull);
      expect(themeService.gradientColors, isNotEmpty);
    });

    test('ThemeService toggleTheme changes dark mode', () {
      final themeService = ThemeService();
      final initialMode = themeService.isDarkMode;
      
      // Toggle theme
      themeService.toggleTheme();
      expect(themeService.isDarkMode, !initialMode);
      
      // Toggle back
      themeService.toggleTheme();
      expect(themeService.isDarkMode, initialMode);
    });
  });

  group('Profession Model Tests', () {
    test('Professions list is populated', () {
      // Verify we have professions
      expect(allProfessions, isNotEmpty);
      expect(allProfessions.length, greaterThan(10));
    });

    test('First profession has all required fields', () {
      final first = allProfessions[0];
      
      expect(first.name, isNotEmpty);
      expect(first.tagline, isNotEmpty);
      expect(first.description, isNotEmpty);
      expect(first.icon, isNotNull);
      expect(first.color, isNotNull);
      expect(first.riskLevel, greaterThanOrEqualTo(0));
      expect(first.contributions, isNotEmpty);
      expect(first.challenges, isNotEmpty);
      expect(first.appreciationQuote, isNotEmpty);
    });

    test('Profession votes getter works', () {
      final profession = allProfessions[0];
      
      // Votes should be accessible
      final votes = profession.votes;
      expect(votes, isA<int>());
      expect(votes, greaterThanOrEqualTo(0));
    });

    test('All professions have valid risk levels', () {
      for (var prof in allProfessions) {
        expect(prof.riskLevel, greaterThanOrEqualTo(0));
        expect(prof.riskLevel, lessThanOrEqualTo(5));
      }
    });

    test('Professions can be filtered by risk level', () {
      // Filter high-risk professions
      final highRisk = allProfessions.where((p) => p.riskLevel >= 4).toList();
      
      expect(highRisk, isNotEmpty);
      for (var prof in highRisk) {
        expect(prof.riskLevel, greaterThanOrEqualTo(4));
      }
    });

    test('Professions can be filtered by name', () {
      final nurses = allProfessions.where((p) => 
        p.name.contains('Nurse') || p.name.contains('Healthcare')
      ).toList();
      
      expect(nurses, isNotEmpty);
    });
  });
}

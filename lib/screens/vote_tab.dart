// screens/vote_tab.dart

import 'package:flutter/material.dart';
import '../models/profession.dart';
import '../services/vote_service.dart';
import '../widgets/confetti_widget.dart';
import '../widgets/floating_particles.dart';

class VoteTab extends StatefulWidget {
  const VoteTab({super.key});

  @override
  State<VoteTab> createState() => _VoteTabState();
}

class _VoteTabState extends State<VoteTab> with SingleTickerProviderStateMixin {
  final ConfettiController _confettiController = ConfettiController();
  late AnimationController _animationController;
  
  String _selectedCategory = "All";
  final List<String> _categories = [
    "All",
    "High Risk",
    "Healthcare",
    "Service",
    "Essential",
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  List<Profession> _getFilteredProfessions() {
    switch (_selectedCategory) {
      case "High Risk":
        return allProfessions.where((p) => p.riskLevel >= 4).toList();
      case "Healthcare":
        return allProfessions.where((p) => 
          p.name.contains("Nurse") || 
          p.name.contains("Doctor") ||
          p.name.contains("Paramedic") ||
          p.name.contains("Hospital") ||
          p.name.contains("Health") ||
          p.name.contains("Caregiver")
        ).toList();
      case "Service":
        return allProfessions.where((p) => 
          p.name.contains("Worker") || 
          p.name.contains("Driver") ||
          p.name.contains("Guard") ||
          p.name.contains("Cleaner")
        ).toList();
      case "Essential":
        return allProfessions.where((p) => p.riskLevel >= 3).toList();
      default:
        return allProfessions;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfettiWidget(
      controller: _confettiController,
      child: Stack(
        children: [
          // Floating particles background
          const FloatingParticles(),

          // Original content
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),

                // Category Filter
                _buildCategoryFilter(),

                const SizedBox(height: 16),

                // Top Voted Section
                _buildTopVotedSection(),

                const SizedBox(height: 16),

                // Voting List
                Expanded(
                  child: _buildVotingList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "🗳️ Vote for Heroes",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.purpleAccent,
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ListenableBuilder(
                listenable: VoteService(),
                builder: (context, child) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.purple.withOpacity(0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.how_to_vote,
                          color: Colors.purple,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "${VoteService().totalVotes}",
                          style: const TextStyle(
                            color: Colors.purple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Vote for the most underappreciated profession!",
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = category;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.purple.withOpacity(0.3)
                      : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? Colors.purple.withOpacity(0.7)
                        : Colors.white.withOpacity(0.2),
                  ),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.purple.shade200 : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopVotedSection() {
    return ListenableBuilder(
      listenable: VoteService(),
      builder: (context, child) {
        final topVoted = VoteService().getTopVotedProfession();
        if (topVoted == null) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.withOpacity(0.3), Colors.blue.withOpacity(0.3)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Top Voted",
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      Text(
                        topVoted.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "${topVoted.votes}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVotingList() {
    final filteredProfessions = _getFilteredProfessions();

    return ListenableBuilder(
      listenable: VoteService(),
      builder: (context, child) {
        // Sort by votes in descending order
        filteredProfessions.sort((a, b) => b.votes.compareTo(a.votes));

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: filteredProfessions.length,
          itemBuilder: (context, index) {
            final profession = filteredProfessions[index];
            final hasVoted = VoteService().hasVoted(profession.name);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: hasVoted
                        ? profession.color.withOpacity(0.5)
                        : Colors.white.withOpacity(0.2),
                    width: hasVoted ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: profession.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      profession.icon,
                      color: profession.color,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    profession.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    profession.tagline,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: profession.color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${profession.votes}",
                          style: TextStyle(
                            color: profession.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          final voted = VoteService().vote(profession.name);
                          if (voted) {
                            _confettiController.play();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: hasVoted
                                ? profession.color
                                : profession.color.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            hasVoted ? Icons.check : Icons.how_to_vote,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

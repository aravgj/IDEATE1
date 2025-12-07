// screens/professions_tab.dart

import 'package:flutter/material.dart';
import '../models/profession.dart';
import '../widgets/profession_card.dart';
import '../widgets/floating_particles.dart';

class ProfessionsTab extends StatefulWidget {
  const ProfessionsTab({super.key});

  @override
  State<ProfessionsTab> createState() => _ProfessionsTabState();
}

class _ProfessionsTabState extends State<ProfessionsTab> {
  final TextEditingController _searchController = TextEditingController();
  List<Profession> _filteredProfessions = allProfessions;
  String _selectedFilter = "All";

  final List<String> _filters = ["All", "High Risk", "Medium Risk", "Low Risk"];

  void _filterProfessions(String query) {
    setState(() {
      _filteredProfessions = allProfessions.where((p) {
        final matchesSearch =
            p.name.toLowerCase().contains(query.toLowerCase()) ||
            p.tagline.toLowerCase().contains(query.toLowerCase());
        
        final matchesFilter = _selectedFilter == "All" ||
            (_selectedFilter == "High Risk" && p.riskLevel >= 4) ||
            (_selectedFilter == "Medium Risk" && p.riskLevel == 3) ||
            (_selectedFilter == "Low Risk" && p.riskLevel <= 2);
        
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ADD: Floating particles background
        const FloatingParticles(),

        // Original content
        SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Unsung Professions",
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
                    const SizedBox(height: 6),
                    Text(
                      "Tap to explore their contributions & challenges",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterProfessions,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search professions...",
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.white.withOpacity(0.7),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Filter Chips
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isSelected = _selectedFilter == filter;
                    
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilter = filter;
                          });
                          _filterProfessions(_searchController.text);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Colors.white.withOpacity(0.25) 
                                : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected 
                                  ? Colors.white.withOpacity(0.5) 
                                  : Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: Text(
                            filter,
                            style: TextStyle(
                              color: Colors.white.withOpacity(isSelected ? 1 : 0.7),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Professions List
              Expanded(
                child: _filteredProfessions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 80,
                              color: Colors.white.withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No professions found",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: _filteredProfessions.length,
                        itemBuilder: (context, index) {
                          return ProfessionCard(
                            profession: _filteredProfessions[index],
                            index: index,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
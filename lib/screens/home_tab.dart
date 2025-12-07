// screens/home_tab.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/profession.dart';
import '../widgets/appreciation_counter.dart';
import '../widgets/share_card.dart';
import '../widgets/floating_particles.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with TickerProviderStateMixin {
  // Carousel
  late PageController _carouselController;
  int _currentCarouselPage = 0;
  Timer? _carouselTimer;

  // Animated counters
  late AnimationController _counterController;
  late Animation<double> _counterAnimation;

  // Quote
  int _currentQuoteIndex = 0;
  final List<String> _quotes = [
    "Not all heroes wear capes. Some wear uniforms, some carry tools, and some simply show up every day.",
    "The real heroes are the ones who work silently to make the world better.",
    "Behind every functioning society are countless unsung heroes.",
    "Appreciation costs nothing but means everything.",
    "Every job is a self-portrait of the person who did it.",
    "Heroes are made by the paths they choose, not the powers they have.",
    "The world needs heroes who do small things with great love.",
  ];

  // Hero of the day
  late Profession _heroOfTheDay;

  @override
  void initState() {
    super.initState();

    // Carousel setup
    _carouselController = PageController(viewportFraction: 0.85);
    _startCarouselTimer();

    // Counter animation
    _counterController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _counterAnimation = CurvedAnimation(
      parent: _counterController,
      curve: Curves.easeOutCubic,
    );
    _counterController.forward();

    // Random hero of the day (based on date so it's same all day)
    final today = DateTime.now().day;
    _heroOfTheDay = allProfessions[today % allProfessions.length];
  }

  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_carouselController.hasClients) {
        int nextPage = _currentCarouselPage + 1;
        if (nextPage >= 5) nextPage = 0;

        _carouselController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _changeQuote() {
    setState(() {
      _currentQuoteIndex = (_currentQuoteIndex + 1) % _quotes.length;
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning! ☀️";
    if (hour < 17) return "Good Afternoon! 🌤️";
    if (hour < 21) return "Good Evening! 🌅";
    return "Good Night! 🌙";
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _carouselController.dispose();
    _counterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ADD: Floating particles background
        const FloatingParticles(),

        // Original content
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting Header
              _buildGreetingHeader(),

              const SizedBox(height: 20),

              // Animated Stats
              _buildAnimatedStats(),

              const SizedBox(height: 30),

              // Hero of the Day
              _buildHeroOfTheDay(),

              const SizedBox(height: 30),

              // Featured Carousel
              _buildSectionTitle("✨ Featured Professions"),
              const SizedBox(height: 16),
              _buildCarousel(),

              const SizedBox(height: 8),
              _buildCarouselIndicator(),

              const SizedBox(height: 30),

              // Quick Actions
              _buildSectionTitle("🚀 Quick Actions"),
              const SizedBox(height: 16),
              _buildQuickActions(),

              const SizedBox(height: 30),

              // Interactive Quote
              _buildInteractiveQuote(),

              const SizedBox(height: 30),

              // Leaderboard & Fun Facts
              _buildFunFacts(),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGreetingHeader() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // Counter at top right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Time-based greeting
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    _getGreeting(),
                    style: const TextStyle(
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
                ),

                // Appreciation counter
                const AppreciationCounter(),
              ],
            ),

            const SizedBox(height: 8),

            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1000),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: child,
                );
              },
              child: Text(
                "Discover heroes who make our world better",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedStats() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AnimatedBuilder(
        animation: _counterAnimation,
        builder: (context, child) {
          return Row(
            children: [
              _buildAnimatedStatCard(
                (allProfessions.length * _counterAnimation.value).toInt(),
                "Professions",
                Icons.work_outline,
                Colors.blue.shade300,
              ),
              const SizedBox(width: 12),
              _buildAnimatedStatCard(
                (allProfessions.where((p) => p.riskLevel >= 4).length *
                        _counterAnimation.value)
                    .toInt(),
                "High Risk",
                Icons.warning_amber_rounded,
                Colors.orange.shade300,
              ),
              const SizedBox(width: 12),
              _buildAnimatedStatCard(
                (_counterAnimation.value * 1000000).toInt(),
                "Heroes",
                Icons.favorite,
                Colors.pink.shade300,
                isMillions: true,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAnimatedStatCard(
    int value,
    String label,
    IconData icon,
    Color color, {
    bool isMillions = false,
  }) {
    String displayValue =
        isMillions ? "${(value / 1000000).toStringAsFixed(1)}M+" : "$value";
    if (isMillions && value == 0) displayValue = "0";

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(
              displayValue,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroOfTheDay() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          _showHeroDetails(_heroOfTheDay);
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _heroOfTheDay.color.withOpacity(0.4),
                _heroOfTheDay.color.withOpacity(0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _heroOfTheDay.color.withOpacity(0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _heroOfTheDay.color.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _heroOfTheDay.color,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _heroOfTheDay.color.withOpacity(0.5),
                      blurRadius: 15,
                    ),
                  ],
                ),
                child: Icon(
                  _heroOfTheDay.icon,
                  color: Colors.white,
                  size: 40,
                ),
              ),

              const SizedBox(width: 16),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "⭐ HERO OF THE DAY",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _heroOfTheDay.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _heroOfTheDay.tagline,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withOpacity(0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHeroDetails(Profession profession) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: const Color(0xFF1a1a2e),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(
              color: profession.color.withOpacity(0.5),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: profession.color,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              profession.icon,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profession.name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  profession.tagline,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Risk Level
                      _buildDetailSection(
                        "Risk Level",
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < profession.riskLevel
                                  ? Icons.warning
                                  : Icons.warning_outlined,
                              color: index < profession.riskLevel
                                  ? Colors.orange
                                  : Colors.grey,
                              size: 24,
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Description
                      _buildDetailSection(
                        "About",
                        Text(
                          profession.description,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            height: 1.6,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Contributions
                      _buildDetailSection(
                        "💪 Contributions",
                        Column(
                          children: profession.contributions
                              .map((c) => _buildListItem(c, Colors.green))
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Challenges
                      _buildDetailSection(
                        "⚠️ Challenges",
                        Column(
                          children: profession.challenges
                              .map((c) => _buildListItem(c, Colors.orange))
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Quote
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: profession.color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: profession.color.withOpacity(0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.format_quote,
                              color: profession.color,
                              size: 30,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                profession.appreciationQuote,
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                showShareCardDialog(context, profession);
                              },
                              icon: const Icon(Icons.share),
                              label: const Text("Share"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: profession.color,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.close),
                              label: const Text("Close"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withOpacity(0.1),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }

  Widget _buildListItem(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.purpleAccent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarousel() {
    return SizedBox(
      height: 200,
      child: PageView.builder(
        controller: _carouselController,
        onPageChanged: (index) {
          setState(() {
            _currentCarouselPage = index;
          });
        },
        itemCount: 5,
        itemBuilder: (context, index) {
          final profession = allProfessions[index];
          return _buildCarouselCard(profession, index);
        },
      ),
    );
  }

  Widget _buildCarouselIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentCarouselPage == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentCarouselPage == index
                ? Colors.purpleAccent
                : Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildCarouselCard(Profession profession, int index) {
    return AnimatedBuilder(
      animation: _carouselController,
      builder: (context, child) {
        double value = 1.0;
        if (_carouselController.position.haveDimensions) {
          value = (_carouselController.page! - index).abs();
          value = (1 - (value * 0.2)).clamp(0.0, 1.0);
        }

        return Center(
          child: Transform.scale(
            scale: Curves.easeOut.transform(value),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: () => _showHeroDetails(profession),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                profession.color.withOpacity(0.8),
                profession.color.withOpacity(0.4),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: profession.color.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        profession.icon,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    // Risk stars
                    Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          i < profession.riskLevel
                              ? Icons.star
                              : Icons.star_border,
                          size: 16,
                          color: Colors.white.withOpacity(0.9),
                        );
                      }),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  profession.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profession.tagline,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildActionButton(
            "Explore All",
            Icons.explore,
            Colors.blue,
            () {
              // Switch to professions tab
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Swipe to Professions tab! 👉"),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildActionButton(
            "Random Hero",
            Icons.shuffle,
            Colors.purple,
            () {
              final random = Random();
              final randomProfession =
                  allProfessions[random.nextInt(allProfessions.length)];
              _showHeroDetails(randomProfession);
            },
          ),
          const SizedBox(width: 12),
          _buildActionButton(
            "High Risk",
            Icons.warning_amber,
            Colors.orange,
            () {
              final highRisk =
                  allProfessions.where((p) => p.riskLevel >= 4).toList();
              final random = Random();
              _showHeroDetails(highRisk[random.nextInt(highRisk.length)]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.5),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveQuote() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: _changeQuote,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Container(
            key: ValueKey(_currentQuoteIndex),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.format_quote,
                  size: 36,
                  color: Colors.white.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  _quotes[_currentQuoteIndex],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    height: 1.6,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.touch_app,
                      size: 16,
                      color: Colors.white.withOpacity(0.5),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Tap for new quote",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFunFacts() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("🏆 Appreciation Leaderboard"),
          const SizedBox(height: 16),
          const AppreciationLeaderboard(),

          const SizedBox(height: 24),

          _buildSectionTitle("📊 Fun Facts"),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildFactCard(
                "Most Risky",
                allProfessions
                    .where((p) => p.riskLevel == 5)
                    .length
                    .toString(),
                "professions",
                Colors.red,
                Icons.dangerous,
              ),
              const SizedBox(width: 12),
              _buildFactCard(
                "Categories",
                "10+",
                "job types",
                Colors.green,
                Icons.category,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFactCard(
    String title,
    String value,
    String subtitle,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
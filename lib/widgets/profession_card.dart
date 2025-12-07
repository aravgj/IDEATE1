import 'package:flutter/material.dart';
import '../models/profession.dart';
import '../services/appreciation_service.dart';
import 'hardship_meter.dart';
import 'confetti_widget.dart';
import 'share_card.dart';

class ProfessionCard extends StatefulWidget {
  final Profession profession;
  final int index;

  const ProfessionCard({
    super.key,
    required this.profession,
    required this.index,
  });

  @override
  State<ProfessionCard> createState() => _ProfessionCardState();
}

class _ProfessionCardState extends State<ProfessionCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _showThankYou = false;
  bool _isVisible = false;

  late AnimationController _entryController;
  late Animation<double> _entryAnimation;
  late Animation<Offset> _slideAnimation;

  final ConfettiController _confettiController = ConfettiController();

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _entryAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOutBack),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOut),
    );

    // Staggered entry based on index
    Future.delayed(Duration(milliseconds: widget.index * 100), () {
      if (mounted) {
        setState(() {
          _isVisible = true;
        });
        _entryController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _showAppreciation() {
    setState(() {
      _showThankYou = true;
    });

    // Add to appreciation service
    AppreciationService().addAppreciation(widget.profession.name);

    // Play confetti!
    _confettiController.play();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showThankYou = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profession = widget.profession;

    // Don't show until animation starts
    if (!_isVisible) {
      return const SizedBox(height: 100);
    }

    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: Opacity(
            opacity: _entryAnimation.value.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.9 + (_entryAnimation.value.clamp(0.0, 1.0) * 0.1),
              child: child,
            ),
          ),
        );
      },
      child: ConfettiWidget(
        controller: _confettiController,
        child: _buildCard(profession),
      ),
    );
  }

  Widget _buildCard(Profession profession) {
    return GestureDetector(
      onTap: _toggleExpanded,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: profession.color.withOpacity(_isExpanded ? 0.4 : 0.2),
              blurRadius: _isExpanded ? 25 : 15,
              offset: const Offset(0, 8),
              spreadRadius: _isExpanded ? 2 : 0,
            ),
          ],
          border: Border.all(
            color: profession.color.withOpacity(_isExpanded ? 0.6 : 0.3),
            width: _isExpanded ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: [
              // Header
              _buildHeader(profession),

              // Expanded Content
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: _buildExpandedContent(profession),
                crossFadeState: _isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 400),
                sizeCurve: Curves.easeInOut,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Profession profession) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            profession.color.withOpacity(0.25),
            profession.color.withOpacity(0.1),
          ],
        ),
      ),
      child: Row(
        children: [
          // Image or Icon Container
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _isExpanded ? 60 : 52,
            height: _isExpanded ? 60 : 52,
            decoration: BoxDecoration(
              color: profession.color,
              borderRadius: BorderRadius.circular(_isExpanded ? 18 : 15),
              boxShadow: [
                BoxShadow(
                  color: profession.color.withOpacity(0.5),
                  blurRadius: _isExpanded ? 15 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_isExpanded ? 18 : 15),
              child: profession.imageUrl.isNotEmpty
                  ? Image.network(
                      profession.imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          profession.icon,
                          color: Colors.white,
                          size: _isExpanded ? 32 : 28,
                        );
                      },
                    )
                  : Icon(
                      profession.icon,
                      color: Colors.white,
                      size: _isExpanded ? 32 : 28,
                    ),
            ),
          ),

          const SizedBox(width: 16),

          // Title & Tagline
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profession.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profession.tagline,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.7),
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Risk Level Indicator (mini)
          if (!_isExpanded)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getRiskColor(profession.riskLevel).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _getRiskColor(profession.riskLevel).withOpacity(0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 14,
                    color: _getRiskColor(profession.riskLevel),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "${profession.riskLevel}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getRiskColor(profession.riskLevel),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(width: 8),

          // Expand icon
          AnimatedRotation(
            turns: _isExpanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: profession.color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.keyboard_arrow_down,
                color: profession.color,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRiskColor(int level) {
    switch (level) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.deepOrange;
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildExpandedContent(Profession profession) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Image (Large)
          if (profession.imageUrl.isNotEmpty)
            Container(
              width: double.infinity,
              height: 180,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: profession.color.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      profession.imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: profession.color.withOpacity(0.3),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: profession.color.withOpacity(0.3),
                          child: Icon(
                            profession.icon,
                            color: Colors.white,
                            size: 60,
                          ),
                        );
                      },
                    ),
                    // Gradient overlay
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(
                              profession.icon,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              profession.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Description with icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: profession.color,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  profession.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.85),
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Risk Meter
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            child: HardshipMeter(
              level: profession.riskLevel,
              color: profession.color,
            ),
          ),

          const SizedBox(height: 24),

          // Contributions
          _buildSection(
            "💪 Contributions to Society",
            profession.contributions,
            Colors.green,
            Icons.volunteer_activism,
          ),

          const SizedBox(height: 20),

          // Challenges
          _buildSection(
            "⚠️ Challenges They Face",
            profession.challenges,
            Colors.orange,
            Icons.warning_amber_rounded,
          ),

          const SizedBox(height: 24),

          // Quote
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  profession.color.withOpacity(0.25),
                  profession.color.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: profession.color.withOpacity(0.4),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.format_quote,
                  color: profession.color,
                  size: 36,
                ),
                const SizedBox(height: 12),
                Text(
                  profession.appreciationQuote,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Stats Row
          Row(
            children: [
              _buildStatChip(
                Icons.people,
                "Essential",
                Colors.blue,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                Icons.favorite,
                "Appreciated",
                Colors.pink,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                Icons.star,
                "Heroic",
                Colors.amber,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Thank You Button with confetti
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: child,
                );
              },
              child: _showThankYou
                  ? Container(
                      key: const ValueKey("thanks"),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.green, Colors.teal],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.favorite, color: Colors.white, size: 24),
                          SizedBox(width: 10),
                          Text(
                            "Thank You Sent! 🎉",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      key: const ValueKey("button"),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: profession.color.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _showAppreciation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: profession.color,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.volunteer_activism, size: 24),
                            SizedBox(width: 10),
                            Text(
                              "Say Thank You",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 8),

          // Hint text
          if (!_showThankYou)
            Center(
              child: Text(
                "Tap to show your appreciation! ✨",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Share Button
          Center(
            child: TextButton.icon(
              onPressed: () {
                showShareCardDialog(context, widget.profession);
              },
              icon: Icon(
                Icons.share,
                color: widget.profession.color,
              ),
              label: Text(
                "Share Hero Card",
                style: TextStyle(
                  color: widget.profession.color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    String title,
    List<String> items,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 300 + (index * 100)),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(20 * (1 - value), 0),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.85),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
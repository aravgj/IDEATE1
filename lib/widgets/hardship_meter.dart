import 'package:flutter/material.dart';

class HardshipMeter extends StatefulWidget {
  final int level; // 1-5
  final Color color;

  const HardshipMeter({
    super.key,
    required this.level,
    required this.color,
  });

  @override
  State<HardshipMeter> createState() => _HardshipMeterState();
}

class _HardshipMeterState extends State<HardshipMeter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: _getRiskColor(widget.level),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Risk Level",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getRiskColor(widget.level).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getRiskColor(widget.level).withOpacity(0.5),
                    ),
                  ),
                  child: Text(
                    _getRiskLabel(widget.level),
                    style: TextStyle(
                      color: _getRiskColor(widget.level),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Meter bars
            Row(
              children: List.generate(5, (index) {
                final isActive = index < widget.level;
                final shouldAnimate = (_animation.value * 5) > index;
                
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: isActive && shouldAnimate
                          ? _getRiskColor(widget.level)
                          : Colors.white.withOpacity(0.2),
                      boxShadow: isActive && shouldAnimate
                          ? [
                              BoxShadow(
                                color: _getRiskColor(widget.level).withOpacity(0.5),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              }),
            ),
            
            const SizedBox(height: 8),
            
            // Labels
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Low",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 10,
                  ),
                ),
                Text(
                  "High",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  String _getRiskLabel(int level) {
    switch (level) {
      case 1:
        return "Low Risk";
      case 2:
        return "Moderate";
      case 3:
        return "Medium";
      case 4:
        return "High Risk";
      case 5:
        return "Very High";
      default:
        return "Unknown";
    }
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
}
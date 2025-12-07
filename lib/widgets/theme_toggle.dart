import 'package:flutter/material.dart';
import '../services/theme_service.dart';

class ThemeToggle extends StatelessWidget {
  final bool showLabel;

  const ThemeToggle({
    super.key,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, child) {
        final themeService = ThemeService();
        final isDark = themeService.isDarkMode;

        return GestureDetector(
          onTap: () {
            themeService.toggleTheme();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.2)
                    : Colors.black.withOpacity(0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sun icon
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: isDark ? 0.5 : 1.0,
                  child: Icon(
                    Icons.wb_sunny,
                    color: isDark ? Colors.white54 : Colors.orange,
                    size: 20,
                  ),
                ),

                // Toggle switch
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 44,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.purple.withOpacity(0.5)
                          : Colors.orange.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          left: isDark ? 22 : 2,
                          top: 2,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Moon icon
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: isDark ? 1.0 : 0.5,
                  child: Icon(
                    Icons.nightlight_round,
                    color: isDark ? Colors.purple.shade200 : Colors.grey,
                    size: 20,
                  ),
                ),

                if (showLabel) ...[
                  const SizedBox(width: 8),
                  Text(
                    isDark ? "Dark" : "Light",
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// Simple theme icon button
class ThemeIconButton extends StatelessWidget {
  const ThemeIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, child) {
        final isDark = ThemeService().isDarkMode;

        return IconButton(
          onPressed: () {
            ThemeService().toggleTheme();
          },
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: animation,
                child: ScaleTransition(
                  scale: animation,
                  child: child,
                ),
              );
            },
            child: Icon(
              isDark ? Icons.wb_sunny : Icons.nightlight_round,
              key: ValueKey(isDark),
              color: isDark ? Colors.amber : Colors.purple,
            ),
          ),
        );
      },
    );
  }
}
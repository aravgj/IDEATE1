import 'package:flutter/material.dart';
import '../services/theme_service.dart';
import 'animated_background.dart';

class ThemedBackground extends StatelessWidget {
  final Widget child;

  const ThemedBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final themeService = ThemeService();

        return AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: themeService.gradientColors,
            ),
          ),
          child: Stack(
            children: [
              // Animated stars (only in dark mode)
              if (themeService.isDarkMode) const FloatingStars(),
              child,
            ],
          ),
        );
      },
    );
  }
}

// Themed card widget
class ThemedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? highlightColor;

  const ThemedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final themeService = ThemeService();
        final isDark = themeService.isDarkMode;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: highlightColor?.withOpacity(isDark ? 0.5 : 0.3) ??
                  (isDark
                      ? Colors.white.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.2)),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: child,
        );
      },
    );
  }
}

// Themed text widget
class ThemedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final bool isSubtitle;
  final TextAlign? textAlign;

  const ThemedText(
    this.text, {
    super.key,
    this.style,
    this.isSubtitle = false,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final themeService = ThemeService();

        return Text(
          text,
          textAlign: textAlign,
          style: (style ?? const TextStyle()).copyWith(
            color: style?.color ??
                (isSubtitle ? themeService.subtitleColor : themeService.textColor),
          ),
        );
      },
    );
  }
}
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Animated health bar with smooth transitions
class AnimatedHpBar extends StatelessWidget {
  final int currentHp;
  final int maxHp;
  final double height;
  final Color? color;
  final Color? backgroundColor;
  final bool showLabel;
  final Duration duration;

  const AnimatedHpBar({
    super.key,
    required this.currentHp,
    required this.maxHp,
    this.height = 12,
    this.color,
    this.backgroundColor,
    this.showLabel = true,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    final percentage = maxHp > 0 ? (currentHp / maxHp).clamp(0.0, 1.0) : 0.0;
    final barColor = color ?? _getColorForPercentage(percentage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.favorite,
                      color: barColor,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'HP',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Text(
                  '$currentHp / $maxHp',
                  style: TextStyle(
                    color: barColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Stack(
            children: [
              // Background
              Container(
                height: height,
                decoration: BoxDecoration(
                  color: backgroundColor ?? AppTheme.backgroundDark,
                ),
              ),
              // Animated fill
              AnimatedContainer(
                duration: duration,
                curve: Curves.easeOutCubic,
                height: height,
                width: double.infinity,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: percentage,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          barColor,
                          barColor.withValues(alpha: 0.8),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: barColor.withValues(alpha: 0.5),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Shine effect
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.2),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.5],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getColorForPercentage(double percentage) {
    if (percentage > 0.5) {
      return AppTheme.healthColor;
    } else if (percentage > 0.25) {
      return AppTheme.warningColor;
    } else {
      return AppTheme.dangerColor;
    }
  }
}

/// Animated resource bar (for armor, XP, etc.)
class AnimatedResourceBar extends StatelessWidget {
  final int current;
  final int? max;
  final double height;
  final Color color;
  final Color? backgroundColor;
  final IconData icon;
  final String label;
  final Duration duration;

  const AnimatedResourceBar({
    super.key,
    required this.current,
    this.max,
    this.height = 8,
    required this.color,
    this.backgroundColor,
    required this.icon,
    required this.label,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    final percentage = max != null && max! > 0
        ? (current / max!).clamp(0.0, 1.0)
        : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              Text(
                max != null ? '$current / $max' : '$current',
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (max != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: Stack(
              children: [
                Container(
                  height: height,
                  color: backgroundColor ?? AppTheme.backgroundDark,
                ),
                AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  height: height,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: percentage,
                    child: Container(color: color),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

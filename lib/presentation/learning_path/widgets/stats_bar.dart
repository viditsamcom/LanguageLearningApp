import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StatsBar extends StatelessWidget {
  final int totalXp;
  final int streak;
  final int gems;
  final int hearts;

  const StatsBar({
    super.key,
    required this.totalXp,
    this.streak = 1,
    this.gems = 520,
    this.hearts = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Flag with XP
          _StatItem(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3), width: 0.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Column(
                      children: [
                        Expanded(
                            child: Container(
                                color: const Color(0xFFB22234), width: 28)),
                        Expanded(
                            child:
                                Container(color: Colors.white, width: 28)),
                        Expanded(
                            child: Container(
                                color: const Color(0xFF3C3B6E), width: 28)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$totalXp',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          // Streak
          _StatItem(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department,
                    color: AppTheme.streakOrange, size: 24),
                const SizedBox(width: 4),
                Text(
                  '$streak',
                  style: const TextStyle(
                    color: AppTheme.streakOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          // Gems
          _StatItem(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.diamond, color: AppTheme.gemBlue, size: 22),
                const SizedBox(width: 4),
                Text(
                  '$gems',
                  style: const TextStyle(
                    color: AppTheme.gemBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          // Hearts/Lightning
          _StatItem(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.bolt,
                        color: AppTheme.lightningPurple, size: 24),
                    Positioned(
                      right: -3,
                      top: -3,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.heartPink,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                Text(
                  '$hearts',
                  style: const TextStyle(
                    color: AppTheme.lightningPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final Widget child;

  const _StatItem({required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ExerciseProgressBar extends StatelessWidget {
  final double progress;

  const ExerciseProgressBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 14,
        backgroundColor: AppTheme.lockedNodeGrey,
        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
      ),
    );
  }
}

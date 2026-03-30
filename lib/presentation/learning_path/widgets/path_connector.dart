import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class PathConnector extends StatelessWidget {
  final bool isCompleted;

  const PathConnector({
    super.key,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Center(
        child: Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: isCompleted
                ? AppTheme.primaryGreen.withValues(alpha: 0.4)
                : AppTheme.lockedNodeGrey.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

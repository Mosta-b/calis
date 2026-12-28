import 'package:material_ui/material_ui.dart';

import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/config/level_style.dart';

class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.level, this.compact = false});

  final WorkoutLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = level.color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(level.icon, size: compact ? 13 : 14, color: color),
          const SizedBox(width: 5),
          Text(
            level.label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class CustomBadge extends StatelessWidget {
  const CustomBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_rounded,
            size: compact ? 12 : 13,
            color: AppColors.blue,
          ),
          const SizedBox(width: 4),
          Text(
            'MY PLAN',
            style: TextStyle(
              color: AppColors.blue,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

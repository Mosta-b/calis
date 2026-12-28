import 'package:material_ui/material_ui.dart';

import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/core/config/app_theme.dart';

/// Small label for one muscle group. Main muscles are orange, extra muscles
/// use a quieter style.
class MuscleChip extends StatelessWidget {
  const MuscleChip({
    super.key,
    required this.label,
    this.primary = false,
    this.dense = false,
  });

  final String label;
  final bool primary;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? AppColors.orange : AppColors.muted;
    final background = primary
        ? AppColors.orange.withValues(alpha: 0.13)
        : AppColors.surfaceHigh;
    final borderColor = primary
        ? AppColors.orange.withValues(alpha: 0.4)
        : AppColors.stroke;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: dense ? 11 : 12,
          fontWeight: primary ? FontWeight.w600 : FontWeight.w500,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Shows the main muscles and extra muscles for a library guide.
class MuscleChips extends StatelessWidget {
  const MuscleChips({
    super.key,
    required this.guide,
    this.showSecondary = true,
    this.maxCount,
    this.dense = false,
  });

  final ExerciseGuide guide;
  final bool showSecondary;
  final int? maxCount;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final labels = <({String label, bool primary})>[
      for (final muscle in guide.primaryMuscles) (label: muscle, primary: true),
      if (showSecondary)
        for (final muscle in guide.secondaryMuscles)
          (label: muscle, primary: false),
    ];
    final limit = maxCount ?? labels.length;
    final shown = labels.take(limit).toList(growable: false);
    final hidden = labels.length - shown.length;

    return Wrap(
      spacing: dense ? 5 : 6,
      runSpacing: dense ? 5 : 6,
      children: [
        for (final item in shown)
          MuscleChip(label: item.label, primary: item.primary, dense: dense),
        if (hidden > 0) MuscleChip(label: '+$hidden', dense: dense),
      ],
    );
  }
}

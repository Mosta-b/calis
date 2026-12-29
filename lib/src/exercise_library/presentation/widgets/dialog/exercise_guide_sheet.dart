import 'package:material_ui/material_ui.dart';

import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/exercise_tutorial_player.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/muscle_chips.dart';

/// Opens the exercise guide: real picture, tutorial video, muscles and form
/// cues. The video plays inside Calis.
Future<void> showExerciseGuideSheet(
  BuildContext context, {
  required Exercise exercise,
  required ExerciseGuide guide,
  bool autoPlay = false,
  bool showPrescription = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ExerciseGuideSheet(
      exercise: exercise,
      guide: guide,
      autoPlay: autoPlay,
      showPrescription: showPrescription,
    ),
  );
}

class ExerciseGuideSheet extends StatelessWidget {
  const ExerciseGuideSheet({
    super.key,
    required this.exercise,
    required this.guide,
    this.autoPlay = false,
    this.showPrescription = true,
  });

  final Exercise exercise;
  final ExerciseGuide guide;
  final bool autoPlay;

  /// False when the sheet is opened from the library, where there is no set
  /// and rep plan for the move.
  final bool showPrescription;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    final cues = <String>[
      if (exercise.cue.trim().isNotEmpty) exercise.cue.trim(),
      for (final cue in guide.cues)
        if (cue.trim().toLowerCase() != exercise.cue.trim().toLowerCase())
          cue.trim(),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(guide.name, style: textTheme.headlineSmall),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaPill(
                            icon: Icons.fitness_center_rounded,
                            label: guide.equipment,
                          ),
                          if (showPrescription)
                            _MetaPill(
                              icon: Icons.repeat_rounded,
                              label:
                                  '${exercise.prescription} · ${exercise.restLabel}',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'Close exercise guide',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (guide.videoId.isEmpty)
              _NoVideoPanel(isCustom: guide.isCustom)
            else ...[
              ExerciseTutorialPlayer(
                key: ValueKey('tutorial-${guide.id}'),
                guide: guide,
                autoPlay: autoPlay,
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.wifi_rounded,
                    size: 14,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Plays inside Calis and needs internet. Video: ${guide.videoTitle} · ${guide.videoAuthor}.',
                      style: textTheme.bodySmall?.copyWith(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            Text(
              'MUSCLES WORKED',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final muscle in guide.primaryMuscles)
                  MuscleChip(label: muscle, primary: true),
              ],
            ),
            if (guide.secondaryMuscles.isNotEmpty) ...[
              const SizedBox(height: 13),
              Text(
                'ALSO WORKS',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 9),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final muscle in guide.secondaryMuscles)
                    MuscleChip(label: muscle),
                ],
              ),
            ],
            if (cues.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                'FORM CUES',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < cues.length; i++) ...[
                _CueRow(number: i + 1, text: cues[i]),
                if (i < cues.length - 1) const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _NoVideoPanel extends StatelessWidget {
  const _NoVideoPanel({required this.isCustom});

  final bool isCustom;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.ondemand_video_rounded,
            size: 34,
            color: AppColors.orange,
          ),
          const SizedBox(height: 8),
          Text(
            'No tutorial video yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            isCustom
                ? 'This is your own move. To add a video, create it again with a YouTube link.'
                : 'This move has no tutorial video.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.muted),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CueRow extends StatelessWidget {
  const _CueRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: AppColors.orange,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.text.withValues(alpha: 0.9),
                  height: 1.42,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

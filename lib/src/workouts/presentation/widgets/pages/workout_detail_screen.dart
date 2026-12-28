import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/progress_math.dart';
import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/exercise_thumbnail.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/muscle_chips.dart';
import 'package:calis/src/exercise_library/presentation/widgets/dialog/exercise_guide_sheet.dart';
import 'package:calis/src/progress/presentation/bloc/progress_bloc.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_bloc.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/level_badge.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_cover.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_video.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/active_workout_screen.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/workout_editor_screen.dart';
import 'package:calis/core/helpers/section_header.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WorkoutDetailScreen extends StatefulWidget {
  const WorkoutDetailScreen({super.key, required this.workoutId, this.heroTag});

  final String workoutId;

  /// Matches the tapped card so the cover picture can fly between pages.
  final Object? heroTag;

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  Future<void> _openEditor(Workout workout) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final saved = await navigator.push<Workout>(
      MaterialPageRoute<Workout>(
        builder: (_) => WorkoutEditorScreen(initialWorkout: workout),
      ),
    );
    if (saved == null || !mounted) return;
    final madeCopy = saved.id != widget.workoutId;
    if (madeCopy) {
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => WorkoutDetailScreen(workoutId: saved.id),
        ),
      );
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          madeCopy ? 'Saved as your own plan.' : 'Workout updated.',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Workout workout) async {
    final app = context.read<WorkoutsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this workout?'),
        content: Text(
          '"${workout.title}" and its saved picture and video will be removed. '
          'Your session history stays.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await app.deleteCustom(workout.id);
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('"${workout.title}" deleted.')),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not delete the workout. Try again.'),
        ),
      );
    }
  }

  void _start(Workout workout) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActiveWorkoutScreen(workout: workout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<WorkoutsBloc>();
    final workout = app.byId(widget.workoutId);
    if (workout == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 44,
                    color: AppColors.muted,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'This workout is no longer available.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('Go back'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final sessions = context.watch<ProgressBloc>().state.sessions;
    final doneCount = ProgressMath.doneCount(sessions, workout.id);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _DetailHero(
            workout: workout,
            heroTag: widget.heroTag,
            doneCount: doneCount,
            onBack: () => Navigator.of(context).maybePop(),
            onEdit: workout.isCustom ? () => _openEditor(workout) : null,
            onDelete: workout.isCustom ? () => _confirmDelete(workout) : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.schedule_rounded,
                        value: '~${workout.estimatedMinutes} min',
                        label: 'estimate',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.fitness_center_rounded,
                        value: '${workout.exercises.length}',
                        label: 'exercises',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.repeat_rounded,
                        value: '${workout.totalSets}',
                        label: 'sets',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                if (workout.hasVideo) ...[
                  const SectionHeader(title: 'Overview clip'),
                  const SizedBox(height: 4),
                  Text(
                    'A short look at this plan. Every exercise below has its own tutorial video.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 12),
                  WorkoutVideo(
                    key: ValueKey(
                      'detail-video-${workout.videoAsset ?? workout.videoFile}',
                    ),
                    workout: workout,
                  ),
                  const SizedBox(height: 28),
                ],
                const SectionHeader(title: "What's inside"),
                const SizedBox(height: 4),
                Text(
                  'Tap any exercise for its real picture, muscles and tutorial video.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < workout.exercises.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final exercise = workout.exercises[i];
                      final guide = context.read<ExerciseLibraryBloc>().guideFor(exercise);
                      return _ExerciseTile(
                        index: i,
                        exercise: exercise,
                        guide: guide,
                        onTap: guide == null
                            ? null
                            : () => showExerciseGuideSheet(
                                context,
                                exercise: exercise,
                                guide: guide,
                              ),
                      );
                    },
                  ),
                  if (i < workout.exercises.length - 1)
                    const SizedBox(height: 10),
                ],
                const SizedBox(height: 26),
                FilledButton.icon(
                  onPressed: () => _start(workout),
                  icon: const Icon(Icons.play_arrow_rounded, size: 27),
                  label: const Text('Start workout'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _openEditor(workout),
                  icon: Icon(
                    workout.isCustom ? Icons.edit_rounded : Icons.tune_rounded,
                    size: 20,
                  ),
                  label: Text(
                    workout.isCustom
                        ? 'Edit this workout'
                        : 'Customize this plan',
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    workout.isCustom
                        ? 'This is your personal plan. Edit it any time.'
                        : 'Customizing makes your own copy. The original stays untouched.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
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

class _DetailHero extends StatelessWidget {
  const _DetailHero({
    required this.workout,
    required this.doneCount,
    required this.onBack,
    this.heroTag,
    this.onEdit,
    this.onDelete,
  });

  final Workout workout;
  final Object? heroTag;
  final int doneCount;
  final VoidCallback onBack;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: 430,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (heroTag != null)
            Hero(
              tag: heroTag!,
              child: WorkoutCover(workout: workout),
            )
          else
            WorkoutCover(workout: workout),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.3, 0.6, 0.86, 1.0],
                colors: [
                  Color(0x88000000),
                  Color(0x1A000000),
                  Color(0x4D000000),
                  Color(0xE60B0D11),
                  AppColors.bg,
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _OverlayButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onPressed: onBack,
                  ),
                  const Spacer(),
                  if (doneCount > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: AppColors.lime,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Done $doneCount×',
                            style: const TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (onEdit != null) ...[
                    _OverlayButton(
                      icon: Icons.edit_rounded,
                      tooltip: 'Edit workout',
                      onPressed: onEdit!,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (onDelete != null)
                    _OverlayButton(
                      icon: Icons.delete_outline_rounded,
                      tooltip: 'Delete workout',
                      onPressed: onDelete!,
                      foreground: AppColors.red,
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    LevelBadge(level: workout.level),
                    if (workout.isCustom) const CustomBadge(),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  workout.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.displayMedium?.copyWith(fontSize: 46),
                ),
                const SizedBox(height: 9),
                Text(
                  workout.summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.text.withValues(alpha: 0.82),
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

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.foreground,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, color: foreground ?? AppColors.text, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: Colors.black.withValues(alpha: 0.5),
        minimumSize: const Size(44, 44),
        side: const BorderSide(color: Colors.white24),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.orange),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontFamily: 'BarlowCondensed',
                fontWeight: FontWeight.w700,
                fontSize: 21,
                color: AppColors.text,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    required this.index,
    required this.exercise,
    required this.guide,
    this.onTap,
  });

  final int index;
  final Exercise exercise;
  final ExerciseGuide? guide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final guide = this.guide;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.stroke.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (guide != null)
                Stack(
                  children: [
                    ExerciseThumbnail(
                      guide: guide,
                      width: 80,
                      height: 80,
                      borderRadius: 16,
                      showPlay: true,
                    ),
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.68),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          '${index + 1}'.padLeft(2, '0'),
                          style: const TextStyle(
                            fontFamily: 'BarlowCondensed',
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            height: 1.0,
                            color: AppColors.orange,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(
                    '${index + 1}'.padLeft(2, '0'),
                    style: const TextStyle(
                      fontFamily: 'BarlowCondensed',
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              exercise.name,
                              style: textTheme.titleMedium,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.stroke),
                          ),
                          child: Text(
                            exercise.prescription,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (guide != null) ...[
                      const SizedBox(height: 7),
                      MuscleChips(guide: guide, maxCount: 4, dense: true),
                    ],
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          exercise.isTimed
                              ? Icons.timer_outlined
                              : Icons.repeat_rounded,
                          size: 13,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          exercise.restLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (guide != null)
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.ondemand_video_rounded,
                                      size: 13,
                                      color: AppColors.orange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Picture + video',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.orange,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (exercise.cue.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        exercise.cue,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.text.withValues(alpha: 0.68),
                          height: 1.42,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

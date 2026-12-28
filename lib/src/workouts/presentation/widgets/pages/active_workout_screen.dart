import 'dart:async';
import 'dart:math' as math;

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/formatters.dart';
import 'package:calis/core/helpers/stat_tile.dart';
import 'package:calis/core/services/app_feedback_service.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/exercise_thumbnail.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/muscle_chips.dart';
import 'package:calis/src/exercise_library/presentation/widgets/dialog/exercise_guide_sheet.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/progress/presentation/bloc/progress_bloc.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/level_badge.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_cover.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

enum _Phase { ready, work, rest, done }

enum _ExitChoice { keepGoing, discard, finishAndSave }

/// Runs a workout set by set.
///
/// Rep sets wait for "Set done". Timed sets count down by themselves. Rest
/// starts automatically after every set except the final one.
class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({super.key, required this.workout});

  final Workout workout;

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  int _exerciseIndex = 0;
  int _setIndex = 0;
  _Phase _phase = _Phase.ready;

  bool _paused = false;
  bool _allowPop = false;
  bool _saving = false;
  bool _saved = false;
  String? _saveError;

  int _completedSets = 0;
  int _remaining = 0;
  int _phaseTotal = 0;
  DateTime? _phaseEndsAt;
  int _pausedRemainingMs = 0;
  Timer? _ticker;
  final Stopwatch _stopwatch = Stopwatch();

  WorkoutSession? _lastSession;

  List<Exercise> get _exercises => widget.workout.exercises;
  Exercise get _exercise => _exercises[_exerciseIndex];
  int get _totalSets => widget.workout.totalSets;
  bool get _isLastSetOfExercise => _setIndex == _exercise.sets - 1;
  bool get _isFinalSet =>
      _exerciseIndex == _exercises.length - 1 && _isLastSetOfExercise;

  Exercise get _nextExercise => _setIndex + 1 < _exercise.sets
      ? _exercise
      : _exercises[_exerciseIndex + 1];
  int get _nextSetNumber => _setIndex + 1 < _exercise.sets ? _setIndex + 2 : 1;

  @override
  void initState() {
    super.initState();
    unawaited(AppFeedback.wakeLock(true));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch.stop();
    unawaited(AppFeedback.wakeLock(false));
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Session flow
  // ---------------------------------------------------------------------------

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), _onTick);
  }

  void _onTick(Timer timer) {
    if (!mounted) return;
    if (_phase != _Phase.work && _phase != _Phase.rest) {
      timer.cancel();
      return;
    }
    if (_paused) return;

    final endsAt = _phaseEndsAt;
    if (endsAt != null) {
      final remainingMs = endsAt.difference(DateTime.now()).inMilliseconds;
      if (remainingMs <= 0) {
        if (_phase == _Phase.rest) {
          unawaited(AppFeedback.beep());
          _advanceAfterRest();
        } else {
          _completeSet();
        }
        return;
      }
      final seconds = (remainingMs / 1000).ceil();
      if (seconds != _remaining) {
        setState(() => _remaining = seconds);
      }
    } else if (_phase == _Phase.work) {
      // Rep-based work has no countdown, but the elapsed clock still ticks.
      setState(() {});
    }
  }

  void _beginWorkout() {
    if (_phase != _Phase.ready || _exercises.isEmpty) return;
    _stopwatch.start();
    _enterWork();
  }

  void _enterWork() {
    final exercise = _exercise;
    final timed = exercise.isTimed;
    _phaseEndsAt = timed
        ? DateTime.now().add(Duration(seconds: exercise.seconds))
        : null;
    setState(() {
      _phase = _Phase.work;
      _paused = false;
      _pausedRemainingMs = 0;
      _remaining = timed ? exercise.seconds : 0;
      _phaseTotal = timed ? exercise.seconds : 0;
    });
    _startTicker();
  }

  void _completeSet() {
    if (_phase != _Phase.work) return;
    _completedSets++;
    unawaited(AppFeedback.beep());
    if (_isFinalSet || _completedSets >= _totalSets) {
      unawaited(_finish());
      return;
    }
    if (_paused || !_stopwatch.isRunning) {
      _paused = false;
      _pausedRemainingMs = 0;
      _stopwatch.start();
    }
    _startRest();
  }

  void _startRest() {
    final rest = _exercise.restSeconds;
    if (rest <= 0) {
      _advanceAfterRest();
      return;
    }
    _phaseEndsAt = DateTime.now().add(Duration(seconds: rest));
    setState(() {
      _phase = _Phase.rest;
      _paused = false;
      _pausedRemainingMs = 0;
      _remaining = rest;
      _phaseTotal = rest;
    });
    _startTicker();
  }

  void _advanceAfterRest() {
    // Called from rest, or straight from a set when the rest time is zero.
    _phaseEndsAt = null;
    if (_setIndex + 1 < _exercise.sets) {
      _setIndex++;
    } else {
      _exerciseIndex++;
      _setIndex = 0;
    }
    _enterWork();
  }

  void _skipRest() {
    if (_phase != _Phase.rest) return;
    unawaited(AppFeedback.lightTap());
    _paused = false;
    _pausedRemainingMs = 0;
    if (!_stopwatch.isRunning) _stopwatch.start();
    _advanceAfterRest();
  }

  void _togglePause() {
    if (_phase != _Phase.work && _phase != _Phase.rest) return;
    unawaited(AppFeedback.lightTap());
    final timedWork = _phase == _Phase.work && _exercise.isTimed;
    final hasCountdown = _phase == _Phase.rest || timedWork;

    if (!_paused) {
      final endsAt = _phaseEndsAt;
      final remainingMs =
          endsAt?.difference(DateTime.now()).inMilliseconds ?? 0;
      _pausedRemainingMs = math.max(0, remainingMs);
      _phaseEndsAt = null;
      if (hasCountdown) {
        _remaining = (_pausedRemainingMs / 1000).ceil();
      }
      _stopwatch.stop();
      _ticker?.cancel();
      _ticker = null;
      setState(() => _paused = true);
    } else {
      _paused = false;
      _stopwatch.start();
      if (hasCountdown) {
        _phaseEndsAt = DateTime.now().add(
          Duration(milliseconds: math.max(1, _pausedRemainingMs)),
        );
      }
      _pausedRemainingMs = 0;
      setState(() {});
      _startTicker();
    }
  }

  void _addRestTime() {
    if (_phase != _Phase.rest) return;
    unawaited(AppFeedback.lightTap());
    if (_paused) {
      setState(() {
        _pausedRemainingMs += 15000;
        _remaining = (_pausedRemainingMs / 1000).ceil();
        _phaseTotal = math.max(_phaseTotal, _remaining);
      });
      return;
    }
    final endsAt = _phaseEndsAt;
    if (endsAt == null) return;
    _phaseEndsAt = endsAt.add(const Duration(seconds: 15));
    setState(() {
      _remaining += 15;
      _phaseTotal = math.max(_phaseTotal, _remaining);
    });
  }

  Future<void> _finish() async {
    if (_phase == _Phase.done) return;
    _ticker?.cancel();
    _ticker = null;
    _phaseEndsAt = null;
    _paused = false;
    _pausedRemainingMs = 0;
    _stopwatch.stop();

    final elapsedSeconds = math.max(1, _stopwatch.elapsed.inSeconds);
    final session = WorkoutSession(
      id: const Uuid().v4(),
      workoutId: widget.workout.id,
      workoutTitle: widget.workout.title,
      level: widget.workout.level,
      completedAt: DateTime.now(),
      durationSeconds: elapsedSeconds,
      completedSets: _completedSets,
      totalSets: _totalSets,
    );
    _lastSession = session;

    setState(() {
      _phase = _Phase.done;
      _saving = true;
      _saved = false;
      _saveError = null;
    });
    unawaited(AppFeedback.beep(times: 2));
    await _saveSession(session);
  }

  Future<void> _saveSession(WorkoutSession session) async {
    if (!mounted) return;
    final progress = context.read<ProgressBloc>();
    try {
      await progress.addWorkoutSession(session);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = true;
        _saveError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = false;
        _saveError = 'Could not save this session. Your sets are still here.';
      });
    }
  }

  void _retrySave() {
    final session = _lastSession;
    if (session == null || _saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    unawaited(_saveSession(session));
  }

  void _leave() {
    if (!mounted) return;
    setState(() => _allowPop = true);
    Navigator.of(context).pop();
  }

  Future<void> _handleExitRequest() async {
    if (_phase == _Phase.done) {
      if (!_saving) _leave();
      return;
    }
    if (_phase == _Phase.ready) {
      _leave();
      return;
    }

    final wasPaused = _paused;
    if (!_paused) _togglePause();

    final choice = await showDialog<_ExitChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _completedSets == 0 ? 'Leave this workout?' : 'Finish early?',
        ),
        content: Text(
          _completedSets == 0
              ? 'No sets are saved if you leave now.'
              : 'You finished $_completedSets of $_totalSets sets. Save this partial session to your progress?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_ExitChoice.keepGoing),
            child: const Text('Keep going'),
          ),
          if (_completedSets == 0)
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_ExitChoice.discard),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: const Text('Leave'),
            )
          else ...[
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_ExitChoice.discard),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: const Text('Discard'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Barlow',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_ExitChoice.finishAndSave),
              child: const Text('Finish & save'),
            ),
          ],
        ],
      ),
    );
    if (!mounted) return;

    if (choice == null || choice == _ExitChoice.keepGoing) {
      if (choice == _ExitChoice.keepGoing && !wasPaused && _paused) {
        _togglePause();
      }
      return;
    }
    if (choice == _ExitChoice.finishAndSave) {
      await _finish();
      return;
    }
    _leave();
  }

  Future<void> _showFormGuide() async {
    // During rest, show the movement that is coming up next.
    final exercise = _phase == _Phase.rest ? _nextExercise : _exercise;
    final guide = context.read<ExerciseLibraryBloc>().guideFor(exercise);
    if (guide == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This exercise has no tutorial yet. Edit the workout and pick a library move.',
          ),
        ),
      );
      return;
    }
    await showExerciseGuideSheet(
      context,
      exercise: exercise,
      guide: guide,
      autoPlay: true,
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _allowPop || (_phase == _Phase.done && !_saving),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_phase == _Phase.done) {
          if (!_saving) _leave();
          return;
        }
        unawaited(_handleExitRequest());
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: switch (_phase) {
            _Phase.ready => _buildReady(context),
            _Phase.done => _buildDone(context),
            _Phase.work || _Phase.rest => _buildActive(context),
          },
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, {required bool active}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      child: Row(
        children: [
          _SessionCircleButton(
            icon: Icons.close_rounded,
            tooltip: 'End workout',
            onPressed: () => unawaited(_handleExitRequest()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: active
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ELAPSED',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.muted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        formatClock(_stopwatch.elapsed.inSeconds),
                        style: const TextStyle(
                          fontFamily: 'BarlowCondensed',
                          fontWeight: FontWeight.w700,
                          fontSize: 23,
                          color: AppColors.text,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  )
                : Text(
                    'GET READY',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.muted, letterSpacing: 1.4),
                  ),
          ),
          if (active)
            TextButton.icon(
              onPressed: _showFormGuide,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.text,
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.stroke),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(
                Icons.ondemand_video_rounded,
                size: 18,
                color: AppColors.orange,
              ),
              label: const Text('Form'),
            ),
        ],
      ),
    );
  }

  Widget _buildReady(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final workout = widget.workout;
    final first = workout.exercises.first;
    final firstGuide = context.read<ExerciseLibraryBloc>().guideFor(first);

    return Column(
      children: [
        _topBar(context, active: false),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: SizedBox(
                    height: 196,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        WorkoutCover(workout: workout),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x33000000),
                                Color(0x11000000),
                                Color(0xAA0B0D11),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 14,
                          top: 14,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              LevelBadge(level: workout.level),
                              if (workout.isCustom) const CustomBadge(),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 14,
                          top: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Text(
                              '~${workout.estimatedMinutes} min',
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 14,
                          child: Text(
                            '${workout.exercises.length} exercises  ·  ${workout.totalSets} sets',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(workout.title, style: textTheme.displayMedium),
                const SizedBox(height: 10),
                Text(
                  workout.summary,
                  style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.stroke.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.orange.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.flag_rounded,
                          color: AppColors.orange,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FIRST UP',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.orange,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(first.name, style: textTheme.titleLarge),
                            const SizedBox(height: 3),
                            Text(
                              '${first.prescription} · ${first.restLabel}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (firstGuide != null) ...[
                        const SizedBox(width: 10),
                        ExerciseThumbnail(
                          guide: firstGuide,
                          width: 58,
                          height: 58,
                          borderRadius: 14,
                          showPlay: true,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _beginWorkout,
                  icon: const Icon(Icons.play_arrow_rounded, size: 28),
                  label: const Text('Start workout'),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Your screen stays awake. After each set, the rest timer starts by itself.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActive(BuildContext context) {
    final isRest = _phase == _Phase.rest;
    final accent = isRest ? AppColors.lime : AppColors.orange;
    final completedFraction = _totalSets == 0
        ? 0.0
        : (_completedSets / _totalSets).clamp(0.0, 1.0);

    return Column(
      children: [
        _topBar(context, active: true),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    isRest
                        ? 'REST'
                        : 'EXERCISE ${_exerciseIndex + 1} OF ${_exercises.length}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: accent, letterSpacing: 1.3),
                  ),
                  const Spacer(),
                  Text(
                    'SET ${_setIndex + 1} OF ${_exercise.sets}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.muted, letterSpacing: 1.1),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: completedFraction.toDouble(),
                  minHeight: 5,
                  backgroundColor: AppColors.stroke,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: isRest ? _buildRestBody(context) : _buildWorkBody(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
          child: _buildControls(isRest),
        ),
      ],
    );
  }

  Widget _buildWorkBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final exercise = _exercise;
    final timed = exercise.isTimed;
    final guide = context.read<ExerciseLibraryBloc>().guideFor(exercise);

    return Column(
      children: [
        Text(
          timed ? 'TIMED SET' : 'REP SET',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.muted,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          exercise.name,
          textAlign: TextAlign.center,
          style: textTheme.displayMedium?.copyWith(fontSize: 42),
        ),
        if (guide != null) ...[
          const SizedBox(height: 10),
          Center(child: MuscleChips(guide: guide, maxCount: 4, dense: true)),
        ],
        const SizedBox(height: 20),
        if (timed)
          _CountdownRing(
            remaining: _remaining,
            total: _phaseTotal,
            accent: AppColors.orange,
            caption: _paused ? 'PAUSED' : 'SECONDS LEFT',
            paused: _paused,
          )
        else
          _RepDisplay(reps: exercise.reps, paused: _paused),
        const SizedBox(height: 20),
        if (exercise.cue.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.stroke.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.orange,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    exercise.cue,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.text.withValues(alpha: 0.88),
                      height: 1.42,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(
          timed
              ? 'The set ends by itself at zero. Use "Finish set" to stop it early.'
              : 'Do your reps at a clean pace, then tap "Set done". Rest starts by itself.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildRestBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final nextExercise = _nextExercise;
    final nextSetNumber = _nextSetNumber;
    final nextGuide = context.read<ExerciseLibraryBloc>().guideFor(nextExercise);

    return Column(
      children: [
        Text(
          'REST & RESET',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.lime,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Breathe. Shake it out.',
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),
        _CountdownRing(
          remaining: _remaining,
          total: _phaseTotal,
          accent: AppColors.lime,
          caption: _paused ? 'PAUSED' : 'REST',
          paused: _paused,
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _addRestTime,
          style: TextButton.styleFrom(foregroundColor: AppColors.lime),
          icon: const Icon(Icons.add_rounded, size: 19),
          label: const Text('Add 15 seconds'),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.8)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.lime.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.skip_next_rounded,
                  color: AppColors.lime,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UP NEXT',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.lime,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(nextExercise.name, style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      'Set $nextSetNumber of ${nextExercise.sets} · ${nextExercise.targetShort}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (nextGuide != null) ...[
                const SizedBox(width: 10),
                ExerciseThumbnail(
                  guide: nextGuide,
                  width: 48,
                  height: 48,
                  borderRadius: 13,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(bool isRest) {
    if (_paused) {
      return FilledButton.icon(
        onPressed: _togglePause,
        icon: const Icon(Icons.play_arrow_rounded, size: 25),
        label: const Text('Resume'),
      );
    }

    final String primaryLabel;
    final IconData primaryIcon;
    final VoidCallback primaryAction;
    if (isRest) {
      primaryLabel = 'Skip rest';
      primaryIcon = Icons.skip_next_rounded;
      primaryAction = _skipRest;
    } else if (_exercise.isTimed) {
      primaryLabel = 'Finish set';
      primaryIcon = Icons.done_all_rounded;
      primaryAction = _completeSet;
    } else {
      primaryLabel = 'Set done';
      primaryIcon = Icons.check_circle_outline_rounded;
      primaryAction = _completeSet;
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _togglePause,
            icon: const Icon(Icons.pause_rounded, size: 22),
            label: const Text('Pause'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: primaryAction,
            icon: Icon(primaryIcon, size: 22),
            label: Text(primaryLabel),
          ),
        ),
      ],
    );
  }

  Widget _buildDone(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final completed = _completedSets >= _totalSets;
    final percent = _totalSets == 0
        ? 0
        : ((_completedSets / _totalSets) * 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: Transform.scale(scale: 0.75 + 0.25 * value, child: child),
            ),
            child: Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lime.withValues(alpha: 0.13),
                border: Border.all(
                  color: AppColors.lime.withValues(alpha: 0.7),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.lime,
                size: 58,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            completed ? 'Session complete.' : 'Session saved.',
            textAlign: TextAlign.center,
            style: textTheme.displayMedium?.copyWith(fontSize: 44),
          ),
          const SizedBox(height: 10),
          Text(
            completed
                ? 'You showed up and finished every set. That is how strength is built.'
                : 'You finished $_completedSets of $_totalSets sets. Something is always better than nothing.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 28),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.timer_outlined,
                    value: formatDurationLabel(_stopwatch.elapsed.inSeconds),
                    label: 'time',
                    accent: AppColors.orange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.check_circle_outline_rounded,
                    value: '$_completedSets/$_totalSets',
                    label: 'sets',
                    accent: AppColors.lime,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.pie_chart_outline_rounded,
                    value: '$percent%',
                    label: 'complete',
                    accent: AppColors.blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (_saving)
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                ),
                SizedBox(width: 10),
                Text('Saving your session…'),
              ],
            )
          else if (_saveError != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.red.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _saveError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.text),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _retrySave,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    label: const Text('Try saving again'),
                  ),
                ],
              ),
            )
          else if (_saved)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.lime.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.lime.withValues(alpha: 0.32),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.saved_search_rounded,
                    size: 18,
                    color: AppColors.lime,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Saved to your progress',
                    style: TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _saving ? null : _leave,
            icon: const Icon(Icons.done_rounded, size: 23),
            label: const Text('Done'),
          ),
          const SizedBox(height: 10),
          Text(
            'Consistency beats intensity. See you at the next session.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SessionCircleButton extends StatelessWidget {
  const _SessionCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        minimumSize: const Size(42, 42),
        side: const BorderSide(color: AppColors.stroke),
      ),
    );
  }
}

class _CountdownRing extends StatelessWidget {
  const _CountdownRing({
    required this.remaining,
    required this.total,
    required this.accent,
    required this.caption,
    required this.paused,
  });

  final int remaining;
  final int total;
  final Color accent;
  final String caption;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final fraction = total <= 0 ? 0.0 : (remaining / total).clamp(0.0, 1.0);
    return SizedBox(
      width: 238,
      height: 238,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: fraction.toDouble(),
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              backgroundColor: AppColors.stroke,
              color: accent,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatClock(remaining),
                style: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontWeight: FontWeight.w800,
                  fontSize: 66,
                  height: 1.0,
                  letterSpacing: 0.5,
                  color: paused ? AppColors.muted : AppColors.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 5),
              Text(
                caption,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                  color: paused ? AppColors.muted : accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RepDisplay extends StatelessWidget {
  const _RepDisplay({required this.reps, required this.paused});

  final int reps;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: 238,
      height: 238,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0x3DFF6A2B), AppColors.surface],
        ),
        border: Border.all(
          color: AppColors.orange.withValues(alpha: 0.65),
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$reps',
            style: textTheme.displayLarge?.copyWith(
              fontSize: 92,
              height: 0.9,
              color: paused ? AppColors.muted : AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            paused ? 'PAUSED' : 'REPS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: paused ? AppColors.muted : AppColors.orange,
            ),
          ),
        ],
      ),
    );
  }
}

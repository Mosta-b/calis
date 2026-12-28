import 'package:calis/core/config/app_theme.dart';
import 'package:calis/src/home/presentation/bloc/home_state.dart';
import 'package:calis/src/home/presentation/widgets/view_manager.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:calis/core/config/level_style.dart';
import 'package:calis/core/helpers/formatters.dart';
import 'package:calis/core/helpers/progress_math.dart';
import 'package:calis/core/helpers/section_header.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_card.dart';
import 'package:calis/src/home/presentation/widgets/pages/root_shell.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/active_workout_screen.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/workout_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeViewManager(builder: _buildContent);
  }

  Widget _buildContent(BuildContext context, HomeState state) {
    final overview = state.overview!;
    final sessions = overview.sessions;
    final now = overview.now;
    final next = overview.nextWorkout;
    final stage = overview.stage;
    final stageLevel = overview.stageLevel;
    final stageDone = overview.stageDone;
    final stageTarget = overview.stageTarget;
    final streak = overview.streak;
    final weekCount = overview.weekCount;
    final weeklyGoal = overview.weeklyGoal;
    final weekDays = ProgressMath.weekDays(now);
    final explore = overview.explore;

    void openDetail(Workout workout, Object heroTag) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              WorkoutDetailScreen(workoutId: workout.id, heroTag: heroTag),
        ),
      );
    }

    void startNext() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ActiveWorkoutScreen(workout: next),
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        children: [
          _TopBar(streak: streak),
          const SizedBox(height: 26),
          Text(
            formatDayLabel(now).toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.orange, letterSpacing: 1.5),
          ),
          const SizedBox(height: 10),
          Text(
            'Show up.\nGet stronger.',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 12),
          Text(
            'A little every day adds up. Your next session is ready when you are.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          _PathCard(
            stage: stage,
            stageLevel: stageLevel,
            stageDone: stageDone,
            stageTarget: stageTarget,
          ),
          const SizedBox(height: 14),
          _WeekCard(
            weekCount: weekCount,
            weeklyGoal: weeklyGoal,
            days: weekDays,
            sessions: sessions,
            now: now,
          ),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Next session',
            actionLabel: 'All plans',
            onAction: () => RootShellScope.maybeOf(context)?.goToTab(1),
          ),
          const SizedBox(height: 12),
          WorkoutCard(
            workout: next,
            height: 300,
            featured: true,
            heroTag: 'home-next-${next.id}',
            onTap: () => openDetail(next, 'home-next-${next.id}'),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: startNext,
            icon: const Icon(Icons.play_arrow_rounded, size: 26),
            label: const Text('Start next session'),
          ),
          const SizedBox(height: 30),
          SectionHeader(
            title: 'Explore plans',
            actionLabel: 'See all',
            onAction: () => RootShellScope.maybeOf(context)?.goToTab(1),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 208,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: explore.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final workout = explore[index];
                return SizedBox(
                  width: 292,
                  child: WorkoutCard(
                    workout: workout,
                    heroTag: 'home-explore-${workout.id}',
                    onTap: () =>
                        openDetail(workout, 'home-explore-${workout.id}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final label = streak == 0
        ? 'Start a streak'
        : '$streak day${streak == 1 ? '' : 's'} streak';
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: AppColors.orange,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'CALIS',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 23,
            letterSpacing: 2.4,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.stroke),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: AppColors.orange,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({
    required this.stage,
    required this.stageLevel,
    required this.stageDone,
    required this.stageTarget,
  });

  final int stage;
  final WorkoutLevel stageLevel;
  final int stageDone;
  final int stageTarget;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final levels = WorkoutLevel.values;
    final nextLevel = stage < levels.length - 1 ? levels[stage + 1] : null;
    final remaining = stageTarget - stageDone;
    final String caption;
    if (nextLevel != null) {
      caption =
          'Complete $remaining more ${stageLevel.label.toLowerCase()} session${remaining == 1 ? '' : 's'} to move up to ${nextLevel.label}.';
    } else if (stageDone == 0) {
      caption = 'You reached the advanced stage. Pick any advanced plan and keep sharpening your skills.';
    } else {
      caption =
          '$stageDone advanced session${stageDone == 1 ? '' : 's'} done. Keep your skills sharp and recover well.';
    }

    final progress = stageTarget == 0
        ? 0.0
        : (stageDone / stageTarget).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceHigh, AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR PATH',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stageLevel.label} stage',
                      style: textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: stageLevel.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'STAGE ${stage + 1} / 3',
                  style: TextStyle(
                    color: stageLevel.color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < levels.length; i++)
                Expanded(
                  child: _StageNode(
                    level: levels[i],
                    done: i < stage,
                    current: i == stage,
                    showLeftLine: i > 0,
                    showRightLine: i < levels.length - 1,
                    leftLineActive: i <= stage,
                    rightLineActive: i < stage,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (stageTarget > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppColors.stroke,
                color: stageLevel.color,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            caption,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _StageNode extends StatelessWidget {
  const _StageNode({
    required this.level,
    required this.done,
    required this.current,
    required this.showLeftLine,
    required this.showRightLine,
    required this.leftLineActive,
    required this.rightLineActive,
  });

  final WorkoutLevel level;
  final bool done;
  final bool current;
  final bool showLeftLine;
  final bool showRightLine;
  final bool leftLineActive;
  final bool rightLineActive;

  @override
  Widget build(BuildContext context) {
    final color = level.color;
    Color lineColor(bool active) =>
        active ? color.withValues(alpha: 0.55) : AppColors.stroke;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: showLeftLine
                  ? Container(height: 2, color: lineColor(leftLineActive))
                  : const SizedBox.shrink(),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: current
                    ? color
                    : done
                    ? color.withValues(alpha: 0.18)
                    : AppColors.surfaceHigher,
                border: Border.all(
                  color: current || done ? color : AppColors.stroke,
                  width: 1.4,
                ),
              ),
              child: Icon(
                done ? Icons.check_rounded : level.icon,
                size: 18,
                color: current
                    ? AppColors.ink
                    : done
                    ? color
                    : AppColors.muted,
              ),
            ),
            Expanded(
              child: showRightLine
                  ? Container(height: 2, color: lineColor(rightLineActive))
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          level.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: current ? FontWeight.w700 : FontWeight.w500,
            color: current
                ? color
                : done
                ? AppColors.text
                : AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.weekCount,
    required this.weeklyGoal,
    required this.days,
    required this.sessions,
    required this.now,
  });

  final int weekCount;
  final int weeklyGoal;
  final List<DateTime> days;
  final List<WorkoutSession> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = ProgressMath.dayOnly(now);
    final percent = (weekCount / weeklyGoal).clamp(0.0, 1.0).toDouble();
    final remaining = weeklyGoal - weekCount;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THIS WEEK',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$weekCount of $weeklyGoal sessions',
                      style: textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              Text(
                remaining <= 0 ? 'Goal hit' : '$remaining to go',
                style: textTheme.bodySmall?.copyWith(
                  color: remaining <= 0 ? AppColors.lime : AppColors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 5,
              backgroundColor: AppColors.stroke,
              color: remaining <= 0 ? AppColors.lime : AppColors.orange,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: _DayCell(
                    day: day,
                    count: ProgressMath.sessionsOnDay(sessions, day),
                    isToday: day == today,
                    isFuture: day.isAfter(today),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.count,
    required this.isToday,
    required this.isFuture,
  });

  final DateTime day;
  final int count;
  final bool isToday;
  final bool isFuture;

  @override
  Widget build(BuildContext context) {
    final done = count > 0;
    return Column(
      children: [
        Text(
          formatWeekdayShort(day).substring(0, 1),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isToday ? AppColors.orange : AppColors.muted,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? AppColors.orange
                : isFuture
                ? AppColors.surfaceHigh.withValues(alpha: 0.45)
                : AppColors.surfaceHigh,
            border: Border.all(
              color: isToday
                  ? AppColors.orange
                  : done
                  ? AppColors.orange
                  : AppColors.stroke,
              width: isToday ? 1.6 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: done
              ? Icon(
                  count > 1 ? Icons.done_all_rounded : Icons.check_rounded,
                  size: 17,
                  color: AppColors.ink,
                )
              : Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFuture
                        ? AppColors.muted.withValues(alpha: 0.35)
                        : AppColors.muted.withValues(alpha: 0.55),
                  ),
                ),
        ),
        const SizedBox(height: 5),
        Text(
          '${day.day}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: isToday ? AppColors.text : AppColors.muted,
          ),
        ),
      ],
    );
  }
}

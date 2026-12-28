import 'dart:async';

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/config/level_style.dart';
import 'package:calis/core/helpers/count_stepper.dart';
import 'package:calis/core/helpers/formatters.dart';
import 'package:calis/core/helpers/progress_math.dart';
import 'package:calis/core/helpers/section_header.dart';
import 'package:calis/core/helpers/stat_tile.dart';
import 'package:calis/src/body_tracker/domain/entities/body_tracker.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_tracker_bloc.dart';
import 'package:calis/src/body_tracker/presentation/widgets/pages/body_tracker_view.dart';
import 'package:calis/src/progress/domain/entities/progress.dart';
import 'package:calis/src/progress/presentation/bloc/progress_bloc.dart';
import 'package:calis/src/settings/presentation/bloc/settings_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum _ProgressMode { training, body }

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  _ProgressMode _mode = _ProgressMode.training;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROGRESS',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.orange,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _mode == _ProgressMode.training
                      ? 'Your progress'
                      : 'Body tracker',
                  style: textTheme.displayLarge?.copyWith(fontSize: 46),
                ),
                const SizedBox(height: 14),
                _ModeToggle(
                  mode: _mode,
                  onChanged: (value) => setState(() => _mode = value),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _mode.index,
              children: [
                _TrainingView(
                  onOpenBody: () => setState(() => _mode = _ProgressMode.body),
                ),
                const BodyTrackerView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final _ProgressMode mode;
  final ValueChanged<_ProgressMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: 'Training',
              icon: Icons.insights_rounded,
              selected: mode == _ProgressMode.training,
              onTap: () => onChanged(_ProgressMode.training),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeButton(
              label: 'Body',
              icon: Icons.monitor_weight_outlined,
              selected: mode == _ProgressMode.body,
              onTap: () => onChanged(_ProgressMode.body),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.orange : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? AppColors.ink : AppColors.muted,
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? AppColors.ink : AppColors.muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrainingView extends StatelessWidget {
  const _TrainingView({required this.onOpenBody});

  final VoidCallback onOpenBody;

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<ProgressBloc>().state.sessions;
    final metrics = context.watch<BodyTrackerBloc>().state.metrics;
    final settingsBloc = context.watch<SettingsBloc>();
    final settings = settingsBloc.state.settings;
    final now = DateTime.now();
    final today = ProgressMath.dayOnly(now);
    final goal = settings.weeklyGoal;
    final weekCount = ProgressMath.weeklyCount(sessions, now: now);
    final remaining = goal - weekCount;
    final percent = (weekCount / goal).clamp(0.0, 1.0).toDouble();
    final streak = ProgressMath.currentStreak(sessions, now: now);
    final totalSeconds = ProgressMath.totalSeconds(sessions);
    final weekDays = ProgressMath.weekDays(now);

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.calendar_today_rounded,
                  value: '$weekCount/$goal',
                  label: 'sessions this week',
                  accent: AppColors.orange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.fitness_center_rounded,
                  value: '${sessions.length}',
                  label: 'sessions all time',
                  accent: AppColors.lime,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.timer_outlined,
                  value: formatTotalTime(totalSeconds),
                  label: 'training time',
                  accent: AppColors.blue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.local_fire_department_rounded,
                  value: '$streak',
                  label: 'day streak',
                  accent: AppColors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _BodyQuickCard(metrics: metrics, onTap: onOpenBody),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Weekly goal'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.75)),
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
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.muted,
                                letterSpacing: 1.2,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$weekCount of $goal sessions done',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    remaining <= 0 ? 'Goal hit' : '$remaining to go',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
                  minHeight: 6,
                  backgroundColor: AppColors.stroke,
                  color: remaining <= 0 ? AppColors.lime : AppColors.orange,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final day in weekDays)
                    Expanded(
                      child: _TrainingDayCell(
                        day: day,
                        count: ProgressMath.sessionsOnDay(sessions, day),
                        isToday: day == today,
                        isFuture: day.isAfter(today),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              CountStepper(
                compact: true,
                label: 'Weekly target',
                valueText: '$goal ${goal == 1 ? 'session' : 'sessions'}',
                hint: 'Tap minus or plus. Saved automatically.',
                onDecrease: goal > 1
                    ? () => unawaited(
                        settingsBloc.updateSettings(
                          settings.copyWith(weeklyGoal: goal - 1),
                        ),
                      )
                    : null,
                onIncrease: goal < 14
                    ? () => unawaited(
                        settingsBloc.updateSettings(
                          settings.copyWith(weeklyGoal: goal + 1),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Recent sessions'),
        const SizedBox(height: 10),
        if (sessions.isEmpty)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.stroke.withValues(alpha: 0.75),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.history_rounded,
                  color: AppColors.muted,
                  size: 34,
                ),
                const SizedBox(height: 8),
                Text(
                  'No sessions yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Finish a workout and it will show up here with your time and sets.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          )
        else
          for (final session in sessions) ...[
            _SessionRow(session: session, now: now),
            const SizedBox(height: 9),
          ],
      ],
    );
  }
}

class _BodyQuickCard extends StatelessWidget {
  const _BodyQuickCard({required this.metrics, required this.onTap});

  final List<BodyMetric> metrics;
  final VoidCallback onTap;

  BodyMetric? _latestWith(double? Function(BodyMetric) read) {
    for (final metric in metrics) {
      if (read(metric) != null) return metric;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final weight = _latestWith((item) => item.weightKg);
    final fat = _latestWith((item) => item.bodyFatPercent);
    final String summary;
    if (weight == null && fat == null) {
      summary =
          'Log weight and body fat. See your trend on a calendar and chart.';
    } else {
      final weightText = weight == null
          ? 'no weight yet'
          : '${formatMetricNumber(weight.weightKg!)} kg';
      final fatText = fat == null
          ? 'no body fat yet'
          : '${formatMetricNumber(fat.bodyFatPercent!)}% body fat';
      summary = 'Latest: $weightText · $fatText';
    }

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.75)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.blue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.monitor_weight_outlined,
                  color: AppColors.blue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BODY CHECK-IN',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.blue,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Weight & body fat tracker',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: AppColors.orange),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrainingDayCell extends StatelessWidget {
  const _TrainingDayCell({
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

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.now});

  final WorkoutSession session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final levelColor = session.level.color;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: levelColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(session.level.icon, color: levelColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.workoutTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  '${session.level.label} · ${formatRelativeDate(session.completedAt, now: now)} · ${formatTimeOfDay(session.completedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatDurationLabel(session.durationSeconds),
                style: const TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontWeight: FontWeight.w700,
                  fontSize: 19,
                  color: AppColors.text,
                  height: 1,
                ),
              ),
              const SizedBox(height: 5),
              if (session.isComplete)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lime.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'COMPLETE',
                    style: TextStyle(
                      color: AppColors.lime,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                )
              else
                Text(
                  '${session.completedSets}/${session.totalSets} sets',
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

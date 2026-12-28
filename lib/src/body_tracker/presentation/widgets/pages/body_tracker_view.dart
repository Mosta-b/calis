import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/formatters.dart';
import 'package:calis/core/helpers/progress_math.dart';
import 'package:calis/core/helpers/section_header.dart';
import 'package:calis/src/body_tracker/domain/entities/body_tracker.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_tracker_bloc.dart';
import 'package:calis/src/body_tracker/presentation/widgets/custom/body_chart.dart';
import 'package:calis/src/body_tracker/presentation/widgets/dialog/body_entry_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum _ChartMetric { weight, fat }

enum _ChartRange { month, threeMonths, sixMonths, all }

class BodyTrackerView extends StatefulWidget {
  const BodyTrackerView({super.key});

  @override
  State<BodyTrackerView> createState() => _BodyTrackerViewState();
}

class _BodyTrackerViewState extends State<BodyTrackerView> {
  _ChartMetric _metric = _ChartMetric.weight;
  _ChartRange _range = _ChartRange.threeMonths;
  late DateTime _visibleMonth;
  late DateTime _selectedDay;

  DateTime get _today => ProgressMath.dayOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    final today = _today;
    _visibleMonth = DateTime(today.year, today.month);
    _selectedDay = today;
  }

  Future<void> _openEntry(DateTime date, BodyMetric? existing) async {
    final body = context.read<BodyTrackerBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showBodyEntrySheet(
      context,
      date: date,
      existing: existing,
    );
    if (result == null || !mounted) return;
    try {
      await body.saveMetric(result);
      if (!mounted) return;
      setState(() {
        _selectedDay = result.date;
        _visibleMonth = DateTime(result.date.year, result.date.month);
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text('Check-in saved for ${formatMonthDay(result.date)}.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not save the check-in. Try again.'),
        ),
      );
    }
  }

  Future<void> _deleteEntry(BodyMetric entry) async {
    final body = context.read<BodyTrackerBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this check-in?'),
        content: Text(
          'The weight and body fat for ${formatDayLabel(entry.date)} will be removed.',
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
      await body.deleteMetric(entry.id);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Check-in deleted.')),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not delete the check-in. Try again.'),
        ),
      );
    }
  }

  void _changeMonth(int delta) {
    final candidate = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    final today = _today;
    final currentMonth = DateTime(today.year, today.month);
    if (candidate.isAfter(currentMonth)) return;
    setState(() {
      _visibleMonth = candidate;
      _selectedDay = candidate == currentMonth ? today : candidate;
    });
  }

  _MetricSummary _summarize(
    List<BodyMetric> metrics,
    double? Function(BodyMetric) read,
  ) {
    final entries = metrics.where((item) => read(item) != null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (entries.isEmpty) return const _MetricSummary.empty();
    final latest = read(entries.last)!;
    final first = read(entries.first)!;
    return _MetricSummary(
      latest: latest,
      delta: latest - first,
      count: entries.length,
    );
  }

  List<BodyChartPoint> _points(List<BodyMetric> metrics, _ChartMetric metric) {
    final today = _today;
    final cutoffDays = switch (_range) {
      _ChartRange.month => 29,
      _ChartRange.threeMonths => 89,
      _ChartRange.sixMonths => 179,
      _ChartRange.all => null,
    };
    final cutoff = cutoffDays == null
        ? null
        : today.subtract(Duration(days: cutoffDays));
    final entries = metrics.where((item) {
      final value = metric == _ChartMetric.weight
          ? item.weightKg
          : item.bodyFatPercent;
      if (value == null) return false;
      if (item.date.isAfter(today)) return false;
      if (cutoff != null && item.date.isBefore(cutoff)) return false;
      return true;
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
    final limited = entries.length > 60
        ? entries.sublist(entries.length - 60)
        : entries;
    return [
      for (final item in limited)
        BodyChartPoint(
          date: item.date,
          value: (metric == _ChartMetric.weight
              ? item.weightKg
              : item.bodyFatPercent)!,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BodyTrackerBloc>().state;
    final metrics = state.metrics;
    final now = _today;
    final today = now;
    final todayEntry = state.metricOn(today);
    final weightSummary = _summarize(metrics, (item) => item.weightKg);
    final fatSummary = _summarize(metrics, (item) => item.bodyFatPercent);
    final chartPoints = _points(metrics, _metric);
    final chartColor = _metric == _ChartMetric.weight
        ? AppColors.orange
        : AppColors.blue;
    final chartUnit = _metric == _ChartMetric.weight ? 'kg' : '%';

    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month);
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final leadingBlanks = firstOfMonth.weekday - DateTime.monday;
    final rowCount = ((leadingBlanks + daysInMonth + 6) ~/ 7);
    final currentMonth = DateTime(today.year, today.month);
    final canGoNext = _visibleMonth.isBefore(currentMonth);
    final selectedEntry = state.metricOn(_selectedDay);
    final selectedIsFuture = _selectedDay.isAfter(today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'WEIGHT',
                  icon: Icons.monitor_weight_outlined,
                  accent: AppColors.orange,
                  unit: 'kg',
                  summary: weightSummary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryCard(
                  label: 'BODY FAT',
                  icon: Icons.percent_rounded,
                  accent: AppColors.blue,
                  unit: '%',
                  summary: fatSummary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _openEntry(today, todayEntry),
          icon: Icon(
            todayEntry == null ? Icons.add_rounded : Icons.edit_rounded,
            size: 22,
          ),
          label: Text(
            todayEntry == null
                ? "Log today's check-in"
                : "Update today's check-in",
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.75)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'TREND',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                  _MetricSwitch(
                    metric: _metric,
                    onChanged: (value) => setState(() => _metric = value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _RangeSwitch(
                range: _range,
                onChanged: (value) => setState(() => _range = value),
              ),
              const SizedBox(height: 6),
              if (chartPoints.isEmpty)
                SizedBox(
                  height: 232,
                  child: Center(
                    child: Text(
                      metrics.isEmpty
                          ? 'Log a check-in to see your trend.'
                          : 'No ${_metric == _ChartMetric.weight ? 'weight' : 'body fat'} check-ins in this range.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ),
                )
              else
                BodyChart(
                  points: chartPoints,
                  color: chartColor,
                  unit: chartUnit,
                ),
              if (chartPoints.length == 1)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Add one more check-in to see a line.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Calendar'),
        const SizedBox(height: 4),
        Text(
          'Tap a day to see or edit its check-in. Coloured dots mark saved days.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.75)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    tooltip: 'Previous month',
                    icon: const Icon(Icons.chevron_left_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceHigh,
                      minimumSize: const Size(40, 40),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      formatMonthYear(_visibleMonth),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontSize: 22),
                    ),
                  ),
                  IconButton(
                    onPressed: canGoNext ? () => _changeMonth(1) : null,
                    tooltip: 'Next month',
                    icon: const Icon(Icons.chevron_right_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceHigh,
                      minimumSize: const Size(40, 40),
                      disabledBackgroundColor: AppColors.surfaceHigh.withValues(
                        alpha: 0.35,
                      ),
                      disabledForegroundColor: AppColors.muted.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final letter in const [
                    'M',
                    'T',
                    'W',
                    'T',
                    'F',
                    'S',
                    'S',
                  ])
                    Expanded(
                      child: Center(
                        child: Text(
                          letter,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: rowCount * 7,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 2,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (context, index) {
                  final dayNumber = index - leadingBlanks + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const SizedBox.shrink();
                  }
                  final date = DateTime(
                    _visibleMonth.year,
                    _visibleMonth.month,
                    dayNumber,
                  );
                  return _CalendarDayCell(
                    date: date,
                    entry: state.metricOn(date),
                    selected: date == _selectedDay,
                    today: date == today,
                    future: date.isAfter(today),
                    onTap: date.isAfter(today)
                        ? null
                        : () => setState(() => _selectedDay = date),
                  );
                },
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: AppColors.orange, label: 'Weight'),
                  const SizedBox(width: 16),
                  _LegendDot(color: AppColors.blue, label: 'Body fat'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.75)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.orange.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.event_available_rounded,
                      color: AppColors.orange,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedDay == today ? 'TODAY' : 'SELECTED DAY',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.orange,
                                letterSpacing: 1.2,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${formatDayLabel(_selectedDay)}, ${_selectedDay.year}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  if (selectedEntry != null)
                    IconButton(
                      onPressed: () => _deleteEntry(selectedEntry),
                      tooltip: 'Delete check-in',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.red,
                        size: 21,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (selectedEntry == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    selectedIsFuture
                        ? 'Future days cannot be logged.'
                        : 'No check-in saved for this day.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.muted),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _DayValue(
                        label: 'WEIGHT',
                        value: selectedEntry.weightKg == null
                            ? 'Not logged'
                            : '${formatMetricNumber(selectedEntry.weightKg!)} kg',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DayValue(
                        label: 'BODY FAT',
                        value: selectedEntry.bodyFatPercent == null
                            ? 'Not logged'
                            : '${formatMetricNumber(selectedEntry.bodyFatPercent!)}%',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: selectedIsFuture
                    ? null
                    : () => _openEntry(_selectedDay, selectedEntry),
                icon: Icon(
                  selectedEntry == null
                      ? Icons.add_rounded
                      : Icons.edit_rounded,
                  size: 20,
                ),
                label: Text(
                  selectedEntry == null ? 'Log this day' : 'Edit this day',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Recent check-ins'),
        const SizedBox(height: 10),
        if (metrics.isEmpty)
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
                  Icons.monitor_heart_outlined,
                  color: AppColors.muted,
                  size: 34,
                ),
                const SizedBox(height: 8),
                Text(
                  'No check-ins yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Weight and body fat will build a trend here over time.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          )
        else
          for (final entry in metrics) ...[
            _MetricHistoryRow(
              entry: entry,
              onTap: () => _openEntry(entry.date, entry),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _MetricSummary {
  const _MetricSummary({
    required this.latest,
    required this.delta,
    required this.count,
  });

  const _MetricSummary.empty() : latest = null, delta = 0, count = 0;

  final double? latest;
  final double delta;
  final int count;

  bool get hasData => count > 0;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.icon,
    required this.accent,
    required this.unit,
    required this.summary,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final String unit;
  final _MetricSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final String caption;
    if (!summary.hasData) {
      caption = 'No entries yet';
    } else if (summary.count == 1) {
      caption = 'First check-in';
    } else if (summary.delta.abs() < 0.05) {
      caption = 'No change since first log';
    } else {
      caption =
          '${formatSignedMetric(summary.delta, unit: unit)} since first log';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 19),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  summary.latest == null
                      ? '—'
                      : formatMetricNumber(summary.latest!),
                  style: textTheme.headlineLarge?.copyWith(fontSize: 36),
                ),
                if (summary.latest != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: textTheme.titleMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: summary.hasData && summary.count > 1
                  ? AppColors.text.withValues(alpha: 0.72)
                  : AppColors.muted,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricSwitch extends StatelessWidget {
  const _MetricSwitch({required this.metric, required this.onChanged});

  final _ChartMetric metric;
  final ValueChanged<_ChartMetric> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SwitchPill(
            label: 'Weight',
            selected: metric == _ChartMetric.weight,
            accent: AppColors.orange,
            onTap: () => onChanged(_ChartMetric.weight),
          ),
          _SwitchPill(
            label: 'Body fat',
            selected: metric == _ChartMetric.fat,
            accent: AppColors.blue,
            onTap: () => onChanged(_ChartMetric.fat),
          ),
        ],
      ),
    );
  }
}

class _SwitchPill extends StatelessWidget {
  const _SwitchPill({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withValues(alpha: 0.16) : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.55)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? accent : AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _RangeSwitch extends StatelessWidget {
  const _RangeSwitch({required this.range, required this.onChanged});

  final _ChartRange range;
  final ValueChanged<_ChartRange> onChanged;

  static const List<(_ChartRange, String)> _options = [
    (_ChartRange.month, '1M'),
    (_ChartRange.threeMonths, '3M'),
    (_ChartRange.sixMonths, '6M'),
    (_ChartRange.all, 'All'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final option in _options)
            Expanded(
              child: Material(
                color: range == option.$1
                    ? AppColors.orange.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(11),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(option.$1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: Text(
                        option.$2,
                        style: TextStyle(
                          color: range == option.$1
                              ? AppColors.orange
                              : AppColors.muted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.entry,
    required this.selected,
    required this.today,
    required this.future,
    required this.onTap,
  });

  final DateTime date;
  final BodyMetric? entry;
  final bool selected;
  final bool today;
  final bool future;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasEntry = entry != null;
    final weightDot = selected ? AppColors.ink : AppColors.orange;
    final fatDot = selected
        ? AppColors.ink.withValues(alpha: 0.6)
        : AppColors.blue;

    Color? background;
    if (selected) {
      background = AppColors.orange;
    } else if (hasEntry) {
      background = AppColors.surfaceHigh;
    }

    Color borderColor = Colors.transparent;
    if (selected) {
      borderColor = AppColors.orange;
    } else if (today) {
      borderColor = AppColors.orange;
    } else if (hasEntry) {
      borderColor = AppColors.orange.withValues(alpha: 0.35);
    }

    return Semantics(
      button: !future,
      selected: selected,
      label: '${formatDayLabel(date)}${hasEntry ? ', check-in saved' : ''}',
      child: Material(
        color: background ?? Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: borderColor,
            width: selected || today ? 1.4 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected || today
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? AppColors.ink
                      : future
                      ? AppColors.muted.withValues(alpha: 0.35)
                      : AppColors.text,
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (entry?.weightKg != null) _TinyDot(color: weightDot),
                    if (entry?.weightKg != null &&
                        entry?.bodyFatPercent != null)
                      const SizedBox(width: 3),
                    if (entry?.bodyFatPercent != null) _TinyDot(color: fatDot),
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

class _TinyDot extends StatelessWidget {
  const _TinyDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}

class _DayValue extends StatelessWidget {
  const _DayValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.muted,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _MetricHistoryRow extends StatelessWidget {
  const _MetricHistoryRow({required this.entry, required this.onTap});

  final BodyMetric entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final weightText = entry.weightKg == null
        ? 'Weight not logged'
        : 'Weight ${formatMetricNumber(entry.weightKg!)} kg';
    final fatText = entry.bodyFatPercent == null
        ? 'Body fat not logged'
        : 'Body fat ${formatMetricNumber(entry.bodyFatPercent!)}%';

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${entry.date.day}',
                      style: const TextStyle(
                        fontFamily: 'BarlowCondensed',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatMonthShort(entry.date).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: AppColors.muted,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.isOn(ProgressMath.dayOnly(DateTime.now()))
                          ? '$weightText · Today'
                          : weightText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fatText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.edit_outlined, size: 18, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

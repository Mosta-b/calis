import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:calis/src/body_tracker/domain/entities/body_tracker.dart';
import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/formatters.dart';
import 'package:calis/core/helpers/progress_math.dart';

/// Opens the check-in form for [date]. Pass [existing] when editing that day.
Future<BodyMetric?> showBodyEntrySheet(
  BuildContext context, {
  required DateTime date,
  BodyMetric? existing,
}) {
  return showModalBottomSheet<BodyMetric>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BodyEntrySheet(date: date, existing: existing),
  );
}

class BodyEntrySheet extends StatefulWidget {
  const BodyEntrySheet({super.key, required this.date, this.existing});

  final DateTime date;
  final BodyMetric? existing;

  @override
  State<BodyEntrySheet> createState() => _BodyEntrySheetState();
}

class _BodyEntrySheetState extends State<BodyEntrySheet> {
  late final TextEditingController _weightController;
  late final TextEditingController _fatController;
  String? _weightError;
  String? _fatError;
  String? _generalError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _weightController = TextEditingController(
      text: existing?.weightKg == null
          ? ''
          : formatMetricNumber(existing!.weightKg!, decimals: 1),
    );
    _fatController = TextEditingController(
      text: existing?.bodyFatPercent == null
          ? ''
          : formatMetricNumber(existing!.bodyFatPercent!, decimals: 1),
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  double? _parse(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  void _submit() {
    final weightText = _weightController.text.trim();
    final fatText = _fatController.text.trim();
    String? weightError;
    String? fatError;
    String? generalError;

    double? weight;
    double? fat;

    if (weightText.isEmpty && fatText.isEmpty) {
      generalError = 'Enter weight, body fat, or both.';
    } else {
      if (weightText.isNotEmpty) {
        weight = _parse(weightText);
        if (weight == null || weight < 20 || weight > 400) {
          weightError = 'Enter a weight between 20 and 400 kg.';
        }
      }
      if (fatText.isNotEmpty) {
        fat = _parse(fatText);
        if (fat == null || fat < 2 || fat > 75) {
          fatError = 'Enter body fat between 2 and 75%.';
        }
      }
    }

    if (weightError != null || fatError != null || generalError != null) {
      setState(() {
        _weightError = weightError;
        _fatError = fatError;
        _generalError = generalError;
      });
      return;
    }

    final result = BodyMetric(
      id: widget.existing?.id ?? const Uuid().v4(),
      date: widget.date,
      weightKg: weight,
      bodyFatPercent: fat,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = ProgressMath.dayOnly(DateTime.now());
    final day = ProgressMath.dayOnly(widget.date);
    final isToday = day == today;
    final isFuture = day.isAfter(today);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit check-in' : 'Log check-in',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: AppColors.orange,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '${isToday ? 'Today · ' : ''}${formatDayLabel(widget.date)}, ${widget.date.year}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isFuture
                    ? 'This day is in the future. Pick today or an earlier day.'
                    : 'Leave one field empty if you only measured one. Weigh in at the same time of day for a cleaner trend.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _weightController,
                enabled: !isFuture,
                autofocus: !_isEditing && !isFuture,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: InputDecoration(
                  labelText: 'Weight',
                  hintText: 'e.g. 78.4',
                  suffixText: 'kg',
                  errorText: _weightError,
                  prefixIcon: const Icon(
                    Icons.monitor_weight_outlined,
                    size: 21,
                  ),
                ),
                onChanged: (_) {
                  if (_weightError != null || _generalError != null) {
                    setState(() {
                      _weightError = null;
                      _generalError = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _fatController,
                enabled: !isFuture,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: InputDecoration(
                  labelText: 'Body fat',
                  hintText: 'e.g. 18.2',
                  suffixText: '%',
                  errorText: _fatError,
                  prefixIcon: const Icon(Icons.percent_rounded, size: 21),
                ),
                onChanged: (_) {
                  if (_fatError != null || _generalError != null) {
                    setState(() {
                      _fatError = null;
                      _generalError = null;
                    });
                  }
                },
                onSubmitted: (_) {
                  if (!isFuture) _submit();
                },
              ),
              if (_generalError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _generalError!,
                  style: const TextStyle(color: AppColors.red, fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: isFuture ? null : _submit,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(_isEditing ? 'Update check-in' : 'Save check-in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

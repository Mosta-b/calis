import 'dart:math' as math;

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/count_stepper.dart';
import 'package:calis/core/helpers/formatters.dart';
import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/exercise_thumbnail.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/muscle_chips.dart';
import 'package:calis/src/exercise_library/presentation/widgets/dialog/exercise_guide_sheet.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

Future<Exercise?> showExerciseEditorSheet(
  BuildContext context, {
  Exercise? initial,
  ExerciseGuide? guide,
}) {
  return showModalBottomSheet<Exercise>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ExerciseEditorSheet(initial: initial, guide: guide),
  );
}

class ExerciseEditorSheet extends StatefulWidget {
  const ExerciseEditorSheet({super.key, this.initial, this.guide});

  final Exercise? initial;

  /// Library entry picked for a new exercise. When omitted, the guide is found
  /// from the existing exercise.
  final ExerciseGuide? guide;

  @override
  State<ExerciseEditorSheet> createState() => _ExerciseEditorSheetState();
}

class _ExerciseEditorSheetState extends State<ExerciseEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _cueController;
  late ExerciseKind _kind;
  late int _sets;
  late int _reps;
  late int _seconds;
  late int _restSeconds;
  late ExerciseGuide? _guide;
  String? _nameError;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _guide =
        widget.guide ??
        (initial == null
            ? null
            : context.read<ExerciseLibraryBloc>().guideFor(initial));
    _nameController = TextEditingController(
      text: initial?.name ?? _guide?.name ?? '',
    );
    _cueController = TextEditingController(
      text: initial?.cue ?? _guide?.defaultCue ?? '',
    );
    _kind = initial?.kind ?? ExerciseKind.reps;
    _sets = initial?.sets ?? 3;
    _reps = (initial?.reps ?? 0) > 0 ? initial!.reps : 8;
    _seconds = (initial?.seconds ?? 0) > 0 ? initial!.seconds : 30;
    _restSeconds = initial?.restSeconds ?? 60;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cueController.dispose();
    super.dispose();
  }

  Exercise _buildExercise() {
    return Exercise(
      id: widget.initial?.id ?? const Uuid().v4(),
      libraryId: _guide?.id ?? widget.initial?.libraryId,
      name: _nameController.text.trim().isEmpty
          ? 'Exercise'
          : _nameController.text.trim(),
      kind: _kind,
      sets: _sets,
      reps: _kind == ExerciseKind.reps ? _reps : 0,
      seconds: _kind == ExerciseKind.timed ? _seconds : 0,
      restSeconds: _restSeconds,
      cue: _cueController.text.trim(),
    );
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Give this exercise a name.');
      return;
    }
    final result = Exercise(
      id: widget.initial?.id ?? const Uuid().v4(),
      libraryId: _guide?.id ?? widget.initial?.libraryId,
      name: name,
      kind: _kind,
      sets: _sets,
      reps: _kind == ExerciseKind.reps ? _reps : 0,
      seconds: _kind == ExerciseKind.timed ? _seconds : 0,
      restSeconds: _restSeconds,
      cue: _cueController.text.trim(),
    );
    Navigator.of(context).pop(result);
  }

  Future<void> _openGuide() async {
    final guide = _guide;
    if (guide == null) return;
    await showExerciseGuideSheet(
      context,
      exercise: _buildExercise(),
      guide: guide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    final guide = _guide;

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
                      _isEditing ? 'Edit exercise' : 'Add exercise',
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
              const SizedBox(height: 14),
              if (guide != null)
                _GuidePreview(
                  guide: guide,
                  name: _nameController.text.trim(),
                  onViewGuide: _openGuide,
                )
              else ...[
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Exercise name',
                    hintText: 'e.g. Pull-Up',
                    errorText: _nameError,
                    prefixIcon: const Icon(
                      Icons.fitness_center_rounded,
                      size: 20,
                    ),
                  ),
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'This is an older custom move with no library picture or video. To get media, add a move from the library.',
                  style: textTheme.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _cueController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Form cue (optional)',
                  hintText: 'One thing to remember, e.g. Keep elbows back.',
                  prefixIcon: Icon(Icons.lightbulb_outline_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'HOW DO YOU COUNT IT?',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _KindButton(
                      label: 'Reps',
                      hint: 'Tap when done',
                      icon: Icons.repeat_rounded,
                      selected: _kind == ExerciseKind.reps,
                      onTap: () => setState(() => _kind = ExerciseKind.reps),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KindButton(
                      label: 'Timed',
                      hint: 'Countdown set',
                      icon: Icons.timer_outlined,
                      selected: _kind == ExerciseKind.timed,
                      onTap: () => setState(() => _kind = ExerciseKind.timed),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CountStepper(
                label: 'Sets',
                valueText: '$_sets',
                onDecrease: _sets > 1 ? () => setState(() => _sets--) : null,
                onIncrease: _sets < 10 ? () => setState(() => _sets++) : null,
              ),
              const SizedBox(height: 10),
              if (_kind == ExerciseKind.reps)
                CountStepper(
                  label: 'Reps per set',
                  valueText: '$_reps',
                  hint: 'Time is estimated at 3 seconds per rep.',
                  onDecrease: _reps > 1 ? () => setState(() => _reps--) : null,
                  onIncrease: _reps < 100
                      ? () => setState(() => _reps++)
                      : null,
                )
              else
                CountStepper(
                  label: 'Seconds per set',
                  valueText: formatClock(_seconds),
                  hint: 'The set finishes by itself when the timer hits zero.',
                  onDecrease: _seconds > 5
                      ? () =>
                            setState(() => _seconds = math.max(5, _seconds - 5))
                      : null,
                  onIncrease: _seconds < 600
                      ? () => setState(
                          () => _seconds = math.min(600, _seconds + 5),
                        )
                      : null,
                ),
              const SizedBox(height: 10),
              CountStepper(
                label: 'Rest after each set',
                valueText: _restSeconds == 0
                    ? 'No rest'
                    : formatClock(_restSeconds),
                hint:
                    'The rest timer starts by itself. You can add 15s or skip.',
                onDecrease: _restSeconds > 0
                    ? () => setState(
                        () => _restSeconds = math.max(0, _restSeconds - 15),
                      )
                    : null,
                onIncrease: _restSeconds < 600
                    ? () => setState(
                        () => _restSeconds = math.min(600, _restSeconds + 15),
                      )
                    : null,
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _submit,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(_isEditing ? 'Save changes' : 'Add to workout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidePreview extends StatelessWidget {
  const _GuidePreview({
    required this.guide,
    required this.name,
    required this.onViewGuide,
  });

  final ExerciseGuide guide;
  final String name;
  final VoidCallback onViewGuide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExerciseThumbnail(
            guide: guide,
            width: 72,
            height: 72,
            borderRadius: 15,
            showPlay: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? guide.name : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                MuscleChips(guide: guide, maxCount: 4, dense: true),
                const SizedBox(height: 2),
                TextButton.icon(
                  onPressed: onViewGuide,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.ondemand_video_rounded, size: 17),
                  label: Text(
                    'Picture, muscles & video',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w600,
                    ),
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

class _KindButton extends StatelessWidget {
  const _KindButton({
    required this.label,
    required this.hint,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: selected
          ? AppColors.orange.withValues(alpha: 0.13)
          : AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.orange : AppColors.stroke,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 21,
                color: selected ? AppColors.orange : AppColors.muted,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: textTheme.titleMedium?.copyWith(
                  color: selected ? AppColors.orange : AppColors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(hint, style: textTheme.bodySmall?.copyWith(fontSize: 11.5)),
            ],
          ),
        ),
      ),
    );
  }
}

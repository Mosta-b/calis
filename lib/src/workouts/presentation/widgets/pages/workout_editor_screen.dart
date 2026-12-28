import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/config/level_style.dart';
import 'package:calis/core/helpers/section_header.dart';
import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/exercise_thumbnail.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/muscle_chips.dart';
import 'package:calis/src/exercise_library/presentation/widgets/pages/exercise_library_screen.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_bloc.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_cover.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_video.dart';
import 'package:calis/src/workouts/presentation/widgets/dialog/exercise_editor_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

enum _ExerciseAction { edit, moveUp, moveDown, remove }

/// Create a new workout, edit a personal one, or customize a ready plan.
///
/// When [initialWorkout] is a ready plan, saving creates a personal copy.
class WorkoutEditorScreen extends StatefulWidget {
  const WorkoutEditorScreen({super.key, this.initialWorkout});

  final Workout? initialWorkout;

  @override
  State<WorkoutEditorScreen> createState() => _WorkoutEditorScreenState();
}

class _WorkoutEditorScreenState extends State<WorkoutEditorScreen> {
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _summaryController;
  late String _id;
  late WorkoutLevel _level;
  late List<Exercise> _exercises;
  late DateTime _createdAt;

  bool _editingExisting = false;
  bool _copyOfReady = false;

  String? _coverAsset;
  String? _coverFile;
  String? _videoAsset;
  String? _videoFile;
  String? _originalCoverFile;
  String? _originalVideoFile;

  final Set<String> _replacedFiles = {};
  bool _busyImage = false;
  bool _busyVideo = false;
  bool _saving = false;
  bool _titleError = false;

  @override
  void initState() {
    super.initState();
    final seed = widget.initialWorkout;

    if (seed == null) {
      _id = const Uuid().v4();
      _titleController = TextEditingController();
      _summaryController = TextEditingController();
      _level = WorkoutLevel.beginner;
      _exercises = [];
      _createdAt = DateTime.now();
    } else if (seed.isCustom) {
      _editingExisting = true;
      _id = seed.id;
      _titleController = TextEditingController(text: seed.title);
      _summaryController = TextEditingController(text: seed.summary);
      _level = seed.level;
      _exercises = List.of(seed.exercises);
      _createdAt = seed.createdAt;
      _coverAsset = seed.coverAsset;
      _coverFile = seed.coverFile;
      _videoAsset = seed.videoAsset;
      _videoFile = seed.videoFile;
      _originalCoverFile = seed.coverFile;
      _originalVideoFile = seed.videoFile;
    } else {
      _copyOfReady = true;
      _id = const Uuid().v4();
      _titleController = TextEditingController(text: '${seed.title} (My copy)');
      _summaryController = TextEditingController(text: seed.summary);
      _level = seed.level;
      _exercises = seed.exercises
          .map((exercise) => exercise.copyWith(id: const Uuid().v4()))
          .toList();
      _createdAt = DateTime.now();
      _coverAsset = seed.coverAsset;
      _coverFile = seed.coverFile;
      _videoAsset = seed.videoAsset;
      _videoFile = seed.videoFile;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  String get _screenTitle {
    if (_editingExisting) return 'Edit workout';
    if (_copyOfReady) return 'Customize plan';
    return 'Create workout';
  }

  String get _saveLabel {
    if (_saving) return 'Saving…';
    if (_editingExisting) return 'Save changes';
    return 'Save to My plans';
  }

  bool get _hasCover => _coverAsset != null || _coverFile != null;
  bool get _hasVideo => _videoAsset != null || _videoFile != null;

  Workout _previewWorkout() {
    final title = _titleController.text.trim();
    return Workout(
      id: _id,
      title: title.isEmpty ? 'Your workout' : title,
      summary: '',
      level: _level,
      exercises: List.unmodifiable(_exercises),
      isCustom: true,
      coverAsset: _coverAsset,
      coverFile: _coverFile,
      videoAsset: _videoAsset,
      videoFile: _videoFile,
      createdAt: _createdAt,
    );
  }

  Future<void> _pickImage() async {
    if (_busyImage) return;
    final workouts = context.read<WorkoutsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 86,
      );
      if (picked == null || !mounted) return;
      setState(() => _busyImage = true);
      final relative = await workouts.importMedia(picked.path, isVideo: false);
      if (!mounted) return;
      setState(() {
        if (_coverFile != null && _coverFile != _originalCoverFile) {
          _replacedFiles.add(_coverFile!);
        }
        _coverFile = relative;
        _coverAsset = null;
        _busyImage = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _busyImage = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not use that picture. Try another one.'),
        ),
      );
    }
  }

  Future<void> _pickVideo() async {
    if (_busyVideo) return;
    final workouts = context.read<WorkoutsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      setState(() => _busyVideo = true);
      final relative = await workouts.importMedia(picked.path, isVideo: true);
      if (!mounted) return;
      setState(() {
        if (_videoFile != null && _videoFile != _originalVideoFile) {
          _replacedFiles.add(_videoFile!);
        }
        _videoFile = relative;
        _videoAsset = null;
        _busyVideo = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _busyVideo = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not use that video. Try another one.'),
        ),
      );
    }
  }

  Future<void> _addExercise() async {
    final guide = await Navigator.of(context).push<ExerciseGuide>(
      MaterialPageRoute<ExerciseGuide>(
        builder: (_) => const ExerciseLibraryScreen(),
      ),
    );
    if (guide == null || !mounted) return;
    final result = await showExerciseEditorSheet(context, guide: guide);
    if (result == null || !mounted) return;
    setState(() => _exercises.add(result));
  }

  Future<void> _editExercise(int index) async {
    final initial = _exercises[index];
    final result = await showExerciseEditorSheet(
      context,
      initial: initial,
      guide: context.read<ExerciseLibraryBloc>().guideFor(initial),
    );
    if (result == null || !mounted) return;
    setState(() => _exercises[index] = result);
  }

  void _moveExercise(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _exercises.length) return;
    setState(() {
      final moved = _exercises.removeAt(index);
      _exercises.insert(target, moved);
    });
  }

  void _removeExercise(int index) {
    setState(() => _exercises.removeAt(index));
  }

  Future<void> _onExerciseAction(int index, _ExerciseAction action) async {
    switch (action) {
      case _ExerciseAction.edit:
        await _editExercise(index);
      case _ExerciseAction.moveUp:
        _moveExercise(index, -1);
      case _ExerciseAction.moveDown:
        _moveExercise(index, 1);
      case _ExerciseAction.remove:
        _removeExercise(index);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final workouts = context.read<WorkoutsBloc>();
    final navigator = Navigator.of(context);
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      setState(() => _titleError = true);
      messenger.showSnackBar(
        const SnackBar(content: Text('Give your workout a name.')),
      );
      return;
    }
    if (_exercises.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Add at least one exercise.')),
      );
      return;
    }

    setState(() => _saving = true);
    final summary = _summaryController.text.trim();
    final workout = Workout(
      id: _id,
      title: title,
      summary: summary.isEmpty ? 'My own calisthenics session.' : summary,
      level: _level,
      exercises: List.unmodifiable(_exercises),
      isCustom: true,
      coverAsset: _coverAsset,
      coverFile: _coverFile,
      videoAsset: _videoAsset,
      videoFile: _videoFile,
      createdAt: _createdAt,
    );

    try {
      await workouts.saveCustom(workout);

      // Remove files that this edit replaced and nothing else uses.
      final stale = <String>{..._replacedFiles};
      if (_originalCoverFile != null && _coverFile != _originalCoverFile) {
        stale.add(_originalCoverFile!);
      }
      if (_originalVideoFile != null && _videoFile != _originalVideoFile) {
        stale.add(_originalVideoFile!);
      }
      for (final path in stale) {
        await workouts.cleanupMediaIfUnused(path);
      }

      if (!mounted) return;
      navigator.pop(workout);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not save the workout. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final preview = _previewWorkout();
    final firstGuide = context.read<ExerciseLibraryBloc>().guideForWorkout(preview);

    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
          children: [
            Text('Plan details', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              maxLength: 42,
              decoration: InputDecoration(
                labelText: 'Workout name',
                hintText: 'e.g. Morning Bar Basics',
                errorText: _titleError ? 'Give your workout a name.' : null,
                prefixIcon: const Icon(Icons.edit_outlined, size: 20),
                counterText: '',
              ),
              onChanged: (_) {
                if (_titleError) setState(() => _titleError = false);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _summaryController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Short description (optional)',
                hintText: 'What is this session about?',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'DIFFICULTY',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final level in WorkoutLevel.values) ...[
                  Expanded(
                    child: _LevelChoice(
                      level: level,
                      selected: _level == level,
                      onTap: () => setState(() => _level = level),
                    ),
                  ),
                  if (level != WorkoutLevel.values.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Cover picture'),
            const SizedBox(height: 4),
            Text(
              'Optional. Pick your own photo from the gallery, or leave it empty. Calis uses the first exercise picture instead.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 178,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_hasCover || firstGuide != null)
                      WorkoutCover(workout: preview)
                    else
                      const _EmptyMedia(
                        icon: Icons.image_outlined,
                        title: 'No picture yet',
                        subtitle: 'Pick a photo, or add an exercise to use its picture.',
                      ),
                    if (_busyImage)
                      ColoredBox(
                        color: Colors.black.withValues(alpha: 0.55),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.orange,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busyImage ? null : _pickImage,
              icon: Icon(
                _hasCover
                    ? Icons.photo_library_outlined
                    : Icons.add_photo_alternate_outlined,
                size: 20,
              ),
              label: Text(
                _hasCover
                    ? 'Replace picture'
                    : firstGuide != null
                    ? 'Choose your own picture'
                    : 'Choose picture',
              ),
            ),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Overview video (optional)'),
            const SizedBox(height: 4),
            Text(
              'Every exercise below has its own tutorial video. Add a short overview clip only if you want one.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (_hasVideo)
              WorkoutVideo(
                key: ValueKey('editor-video-${_videoAsset ?? _videoFile}'),
                workout: preview,
              )
            else
              const SizedBox(
                height: 190,
                child: _EmptyMedia(
                  icon: Icons.video_library_outlined,
                  title: 'No overview clip',
                  subtitle: 'Not needed. The exercise tutorials are in the list below.',
                ),
              ),
            if (_busyVideo) ...[
              const SizedBox(height: 10),
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('Copying video into the app…'),
                ],
              ),
            ],
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busyVideo ? null : _pickVideo,
              icon: Icon(
                _hasVideo
                    ? Icons.video_library_outlined
                    : Icons.video_call_outlined,
                size: 20,
              ),
              label: Text(
                _hasVideo ? 'Replace overview clip' : 'Choose overview clip',
              ),
            ),
            const SizedBox(height: 28),
            SectionHeader(
              title: 'Exercises',
              actionLabel: 'Add from library',
              onAction: _addExercise,
            ),
            const SizedBox(height: 4),
            Text(
              _exercises.isEmpty
                  ? 'Pick moves from the exercise library. Every move shows its picture, muscles and tutorial video.'
                  : '${_exercises.length} exercise${_exercises.length == 1 ? '' : 's'} · ${_exercises.fold<int>(0, (sum, item) => sum + item.sets)} sets · about ${preview.estimatedMinutes} min',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (_exercises.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.stroke),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.playlist_add_rounded,
                      color: AppColors.muted,
                      size: 34,
                    ),
                    const SizedBox(height: 8),
                    Text('No exercises yet', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Choose your first move from the library.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              )
            else
              for (var i = 0; i < _exercises.length; i++) ...[
                _EditorExerciseRow(
                  index: i,
                  exercise: _exercises[i],
                  guide: context.read<ExerciseLibraryBloc>().guideFor(_exercises[i]),
                  isFirst: i == 0,
                  isLast: i == _exercises.length - 1,
                  onTap: () => _editExercise(i),
                  onAction: (action) => _onExerciseAction(i, action),
                ),
                if (i < _exercises.length - 1) const SizedBox(height: 8),
              ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('add-from-library'),
              onPressed: _addExercise,
              icon: const Icon(Icons.library_add_outlined, size: 21),
              label: const Text('Add from library'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: BoxDecoration(
            color: AppColors.bg,
            border: Border(
              top: BorderSide(color: AppColors.stroke.withValues(alpha: 0.7)),
            ),
          ),
          child: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.ink,
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 22),
            label: Text(_saveLabel),
          ),
        ),
      ),
    );
  }
}

class _LevelChoice extends StatelessWidget {
  const _LevelChoice({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final WorkoutLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = level.color;
    return Material(
      color: selected ? color.withValues(alpha: 0.16) : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? color : AppColors.stroke,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                level.icon,
                size: 19,
                color: selected ? color : AppColors.muted,
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  level.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? color : AppColors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyMedia extends StatelessWidget {
  const _EmptyMedia({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.stroke),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.muted, size: 36),
          const SizedBox(height: 8),
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _EditorExerciseRow extends StatelessWidget {
  const _EditorExerciseRow({
    required this.index,
    required this.exercise,
    required this.guide,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
    required this.onAction,
  });

  final int index;
  final Exercise exercise;
  final ExerciseGuide? guide;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;
  final ValueChanged<_ExerciseAction> onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.stroke.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              if (guide != null)
                ExerciseThumbnail(
                  guide: guide!,
                  width: 54,
                  height: 54,
                  borderRadius: 14,
                  showPlay: true,
                )
              else
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${index + 1}'.padLeft(2, '0'),
                    style: const TextStyle(
                      fontFamily: 'BarlowCondensed',
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    if (guide != null) ...[
                      const SizedBox(height: 5),
                      MuscleChips(guide: guide!, maxCount: 3, dense: true),
                    ],
                    const SizedBox(height: 5),
                    Text(
                      '${exercise.prescription} · ${exercise.restLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_ExerciseAction>(
                tooltip: 'Exercise options',
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.muted,
                ),
                color: AppColors.surfaceHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.stroke),
                ),
                onSelected: onAction,
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: _ExerciseAction.edit,
                    child: _MenuRow(icon: Icons.edit_outlined, label: 'Edit'),
                  ),
                  PopupMenuItem(
                    value: _ExerciseAction.moveUp,
                    enabled: !isFirst,
                    child: const _MenuRow(
                      icon: Icons.arrow_upward_rounded,
                      label: 'Move up',
                    ),
                  ),
                  PopupMenuItem(
                    value: _ExerciseAction.moveDown,
                    enabled: !isLast,
                    child: const _MenuRow(
                      icon: Icons.arrow_downward_rounded,
                      label: 'Move down',
                    ),
                  ),
                  const PopupMenuItem(
                    value: _ExerciseAction.remove,
                    child: _MenuRow(
                      icon: Icons.delete_outline_rounded,
                      label: 'Remove',
                      color: AppColors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? AppColors.text;
    return Row(
      children: [
        Icon(icon, size: 19, color: foreground),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: foreground, fontSize: 14.5)),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/src/exercise_library/domain/entities/custom_exercise_guide.dart';

/// Muscle names the library filters use. A custom move picks one main muscle.
const List<String> kCustomMuscleOptions = [
  'Chest',
  'Lats',
  'Upper back',
  'Lower back',
  'Shoulders',
  'Biceps',
  'Triceps',
  'Abs',
  'Obliques',
  'Hip flexors',
  'Glutes',
  'Quads',
  'Hamstrings',
  'Calves',
  'Full body',
];

/// Opens the form for a new custom exercise move.
Future<CustomExerciseGuide?> showCustomExerciseSheet(BuildContext context) {
  return showModalBottomSheet<CustomExerciseGuide>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const CustomExerciseSheet(),
  );
}

/// Reads a YouTube link or video id and returns the 11-character video id.
String? parseYouTubeVideoId(String input) {
  final text = input.trim();
  if (text.isEmpty) return null;
  final linkMatch = RegExp(
    r'(?:youtube\.com/(?:watch\?.*v=|embed/|shorts/|live/)|youtu\.be/)([A-Za-z0-9_-]{11})',
  ).firstMatch(text);
  if (linkMatch != null) return linkMatch.group(1);
  if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(text)) return text;
  return null;
}

class CustomExerciseSheet extends StatefulWidget {
  const CustomExerciseSheet({super.key});

  @override
  State<CustomExerciseSheet> createState() => _CustomExerciseSheetState();
}

class _CustomExerciseSheetState extends State<CustomExerciseSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cueController = TextEditingController();
  final TextEditingController _videoController = TextEditingController();
  String _muscle = kCustomMuscleOptions.first;
  String? _nameError;
  String? _videoError;

  @override
  void dispose() {
    _nameController.dispose();
    _cueController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final videoInput = _videoController.text.trim();
    final videoId = parseYouTubeVideoId(videoInput);

    String? nameError;
    String? videoError;
    if (name.isEmpty) nameError = 'Give this exercise a name.';
    if (videoInput.isNotEmpty && videoId == null) {
      videoError = 'Paste a YouTube link or an 11-character video id.';
    }
    if (nameError != null || videoError != null) {
      setState(() {
        _nameError = nameError;
        _videoError = videoError;
      });
      return;
    }

    Navigator.of(context).pop(
      CustomExerciseGuide(
        id: 'custom-${const Uuid().v4()}',
        name: name,
        primaryMuscle: _muscle,
        cue: _cueController.text.trim(),
        videoId: videoId,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;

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
                    child: Text('New exercise', style: textTheme.headlineSmall),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Add your own move to the exercise library. It will appear in the list and can be used in your workouts.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('custom-exercise-name'),
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 42,
                decoration: InputDecoration(
                  labelText: 'Exercise name',
                  hintText: 'e.g. Ring Row',
                  counterText: '',
                  errorText: _nameError,
                  prefixIcon: const Icon(Icons.fitness_center_rounded, size: 20),
                ),
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('custom-exercise-muscle'),
                initialValue: _muscle,
                dropdownColor: AppColors.surfaceHigh,
                decoration: const InputDecoration(
                  labelText: 'Main muscle',
                  prefixIcon: Icon(Icons.accessibility_new_rounded, size: 20),
                ),
                items: [
                  for (final muscle in kCustomMuscleOptions)
                    DropdownMenuItem(value: muscle, child: Text(muscle)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _muscle = value);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _cueController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Form cue (optional)',
                  hintText: 'One thing to remember, e.g. Keep elbows back.',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.lightbulb_outline_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('custom-exercise-video'),
                controller: _videoController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'YouTube link (optional)',
                  hintText: 'https://youtu.be/...',
                  errorText: _videoError,
                  prefixIcon: const Icon(
                    Icons.ondemand_video_rounded,
                    size: 20,
                  ),
                ),
                onChanged: (_) {
                  if (_videoError != null) setState(() => _videoError = null);
                },
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              Text(
                'Without a link, your move still shows its muscle and cue, but it has no picture or tutorial video.',
                style: textTheme.bodySmall?.copyWith(fontSize: 11.5),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('custom-exercise-save'),
                onPressed: _submit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add to library'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

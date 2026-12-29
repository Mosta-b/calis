import 'package:calis/core/config/app_theme.dart';
import 'package:calis/src/exercise_library/domain/entities/exercise_library.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_event.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_state.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/exercise_thumbnail.dart';
import 'package:calis/src/exercise_library/presentation/widgets/custom/muscle_chips.dart';
import 'package:calis/src/exercise_library/presentation/widgets/dialog/custom_exercise_sheet.dart';
import 'package:calis/src/exercise_library/presentation/widgets/dialog/exercise_guide_sheet.dart';
import 'package:calis/src/exercise_library/presentation/widgets/view_manager.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Browse and search the exercise library.
///
/// In picker mode (the default), the chosen guide is returned to the caller so
/// the user can set sets, reps or time. In browse mode, used by the Library
/// tab, tapping a move opens its guide and the user can add or delete custom
/// moves.
class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key, this.browse = false});

  final bool browse;

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExerciseLibraryViewManager(builder: _buildContent);
  }

  Future<void> _addCustomExercise() async {
    final bloc = context.read<ExerciseLibraryBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final guide = await showCustomExerciseSheet(context);
    if (guide == null || !mounted) return;
    bloc.add(ExerciseLibraryCustomGuideAdded(guide));
    messenger.showSnackBar(
      SnackBar(content: Text('"${guide.name}" added to your library.')),
    );
  }

  Future<void> _openGuide(ExerciseGuide guide) async {
    await showExerciseGuideSheet(
      context,
      exercise: Exercise(
        id: guide.id,
        libraryId: guide.id,
        name: guide.name,
        kind: ExerciseKind.reps,
        sets: 3,
        restSeconds: 60,
      ),
      guide: guide,
      showPrescription: false,
    );
  }

  Future<void> _confirmDelete(ExerciseGuide guide) async {
    final bloc = context.read<ExerciseLibraryBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this exercise?'),
        content: Text(
          '"${guide.name}" will be removed from your library. Workouts that '
          'already use it keep the move, but lose its picture and guide.',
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
    bloc.add(ExerciseLibraryCustomGuideRemoved(guide.id));
    messenger.showSnackBar(
      SnackBar(content: Text('"${guide.name}" removed from your library.')),
    );
  }

  Widget _buildContent(BuildContext context, ExerciseLibraryState state) {
    final textTheme = Theme.of(context).textTheme;
    final results = state.results;
    final query = state.query;
    final filterId = state.filterId;
    final bloc = context.read<ExerciseLibraryBloc>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise library'),
        automaticallyImplyLeading: !widget.browse,
        leading: widget.browse
            ? null
            : IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new-exercise'),
        heroTag: 'new-exercise-fab',
        onPressed: _addCustomExercise,
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.ink,
        elevation: 5,
        highlightElevation: 2,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'New exercise',
          style: TextStyle(
            fontFamily: 'Barlow',
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: TextField(
                key: const Key('exercise-search'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search exercises or muscles',
                  prefixIcon: const Icon(Icons.search_rounded, size: 21),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            bloc.add(const ExerciseLibraryQueryChanged(''));
                          },
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 19),
                        ),
                ),
                onChanged: (value) =>
                    bloc.add(ExerciseLibraryQueryChanged(value)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: state.filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = state.filters[index];
                  final selected = filter.id == filterId;
                  return _FilterPill(
                    label: filter.label,
                    selected: selected,
                    onTap: () =>
                        bloc.add(ExerciseLibraryFilterChanged(filter.id)),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${results.length} ${results.length == 1 ? 'move' : 'moves'} · real pictures, muscles and video',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? _EmptyResults(
                      onClear: () {
                        _searchController.clear();
                        bloc.add(const ExerciseLibraryQueryChanged(''));
                        bloc.add(const ExerciseLibraryFilterChanged('all'));
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final guide = results[index];
                        return _LibraryTile(
                          key: ValueKey('library-${guide.id}'),
                          guide: guide,
                          onTap: () => widget.browse
                              ? _openGuide(guide)
                              : Navigator.of(context).pop(guide),
                          onDelete: guide.isCustom
                              ? () => _confirmDelete(guide)
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.orange.withValues(alpha: 0.15)
          : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.orange : AppColors.stroke,
          width: selected ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.orange : AppColors.text,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({
    super.key,
    required this.guide,
    required this.onTap,
    this.onDelete,
  });

  final ExerciseGuide guide;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
          padding: const EdgeInsets.all(11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExerciseThumbnail(
                guide: guide,
                width: 82,
                height: 82,
                borderRadius: 16,
                showPlay: guide.videoId.isNotEmpty,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        guide.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 6),
                    MuscleChips(guide: guide, maxCount: 4, dense: true),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.fitness_center_rounded,
                          size: 13,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            guide.equipment,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        if (guide.isCustom)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'MY MOVE',
                              style: TextStyle(
                                color: AppColors.orange,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        if (onDelete != null)
                          IconButton(
                            onPressed: onDelete,
                            tooltip: 'Delete custom exercise',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
                              color: AppColors.muted,
                            ),
                          )
                        else ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.muted,
                          ),
                        ],
                      ],
                    ),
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

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 42,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text('No exercises found', style: textTheme.titleMedium),
            const SizedBox(height: 5),
            Text(
              'Try another name, muscle, or clear the filters.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onClear,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
              ),
              child: const Text('Show all exercises'),
            ),
          ],
        ),
      ),
    );
  }
}

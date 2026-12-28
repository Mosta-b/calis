import 'package:calis/core/config/app_theme.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_state.dart';
import 'package:calis/src/workouts/presentation/widgets/custom/workout_card.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/workout_detail_screen.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/workout_editor_screen.dart';
import 'package:calis/src/workouts/presentation/widgets/view_manager.dart';
import 'package:material_ui/material_ui.dart';

enum _WorkoutFilter { all, beginner, intermediate, advanced, mine }

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  _WorkoutFilter _filter = _WorkoutFilter.all;

  List<Workout> _applyFilter(List<Workout> all) {
    switch (_filter) {
      case _WorkoutFilter.all:
        return all;
      case _WorkoutFilter.beginner:
        return all.where((w) => w.level == WorkoutLevel.beginner).toList();
      case _WorkoutFilter.intermediate:
        return all.where((w) => w.level == WorkoutLevel.intermediate).toList();
      case _WorkoutFilter.advanced:
        return all.where((w) => w.level == WorkoutLevel.advanced).toList();
      case _WorkoutFilter.mine:
        return all.where((w) => w.isCustom).toList();
    }
  }

  void _openDetail(Workout workout) {
    final heroTag = 'library-${workout.id}';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            WorkoutDetailScreen(workoutId: workout.id, heroTag: heroTag),
      ),
    );
  }

  Future<void> _createWorkout() async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).push<Workout>(
      MaterialPageRoute<Workout>(builder: (_) => const WorkoutEditorScreen()),
    );
    if (saved == null || !mounted) return;
    setState(() => _filter = _WorkoutFilter.mine);
    messenger.showSnackBar(
      SnackBar(content: Text('"${saved.title}" added to My plans.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WorkoutsViewManager(builder: _buildContent);
  }

  Widget _buildContent(BuildContext context, WorkoutsState state) {
    final textTheme = Theme.of(context).textTheme;
    final all = state.workouts;
    final filtered = _applyFilter(all);

    final filters = <(_WorkoutFilter, String, int)>[
      (_WorkoutFilter.all, 'All', all.length),
      (
        _WorkoutFilter.beginner,
        'Beginner',
        all.where((w) => w.level == WorkoutLevel.beginner).length,
      ),
      (
        _WorkoutFilter.intermediate,
        'Intermediate',
        all.where((w) => w.level == WorkoutLevel.intermediate).length,
      ),
      (
        _WorkoutFilter.advanced,
        'Advanced',
        all.where((w) => w.level == WorkoutLevel.advanced).length,
      ),
      (_WorkoutFilter.mine, 'My plans', all.where((w) => w.isCustom).length),
    ];

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
            children: [
              Text(
                'WORKOUT LIBRARY',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.orange,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Find your\nnext move.',
                style: textTheme.displayLarge?.copyWith(fontSize: 48),
              ),
              const SizedBox(height: 12),
              Text(
                'Start with a ready plan, then make it yours. Each exercise has a picture, muscle guide and tutorial video.',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final item in filters) ...[
                      _FilterPill(
                        label: item.$2,
                        count: item.$3,
                        selected: _filter == item.$1,
                        onTap: () => setState(() => _filter = item.$1),
                      ),
                      if (item != filters.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (filtered.isEmpty)
                _EmptyLibrary(onCreate: _createWorkout)
              else
                for (final workout in filtered)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: WorkoutCard(
                      workout: workout,
                      height: 216,
                      heroTag: 'library-${workout.id}',
                      onTap: () => _openDetail(workout),
                    ),
                  ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 18,
            child: FloatingActionButton.extended(
              onPressed: _createWorkout,
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.ink,
              elevation: 5,
              highlightElevation: 2,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add_rounded, size: 24),
              label: const Text(
                'New workout',
                style: TextStyle(
                  fontFamily: 'Barlow',
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count plans',
      child: Material(
        color: selected ? AppColors.orange : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? AppColors.orange : AppColors.stroke,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? AppColors.ink : AppColors.text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.ink.withValues(alpha: 0.13)
                        : AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: selected ? AppColors.ink : AppColors.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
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

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.8)),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_motion_rounded,
              color: AppColors.orange,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your plans live here',
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Create a workout with your own picture, video, exercises and rest times. Or open a ready plan and tap "Customize this plan".',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded, size: 21),
            label: const Text('Build my first workout'),
          ),
        ],
      ),
    );
  }
}

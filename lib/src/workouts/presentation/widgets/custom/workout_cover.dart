import 'dart:io';

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/services/storage_service.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/workouts/domain/entities/workout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Shows a workout's bundled picture, its private gallery picture, or the
/// first library exercise picture when the user did not pick a cover.
class WorkoutCover extends StatelessWidget {
  const WorkoutCover({
    super.key,
    required this.workout,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });

  final Workout workout;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceHigher, AppColors.surface],
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.fitness_center_rounded,
        color: AppColors.orange,
        size: 44,
      ),
    );

    Widget image = fallback;
    if (workout.coverAsset != null) {
      image = Image.asset(
        workout.coverAsset!,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (workout.coverFile != null) {
      final relative = workout.coverFile!;
      final path = context.read<StorageService>().resolveMediaPath(relative);
      image = Image.file(
        File(path),
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      // No own cover: use the first exercise picture from the library.
      final guide = context
          .read<ExerciseLibraryBloc>()
          .guideForWorkout(workout);
      if (guide != null) {
        image = Image.network(
          guide.thumbnailUrl,
          fit: fit,
          alignment: alignment,
          width: width,
          height: height,
          gaplessPlayback: true,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : fallback,
          errorBuilder: (_, _, _) => fallback,
        );
      }
    }

    return SizedBox(width: width, height: height, child: image);
  }
}

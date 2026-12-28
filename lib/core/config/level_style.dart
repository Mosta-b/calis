import 'package:material_ui/material_ui.dart';

import 'package:calis/src/workouts/domain/entities/workout.dart';

extension WorkoutLevelStyle on WorkoutLevel {
  String get label {
    switch (this) {
      case WorkoutLevel.beginner:
        return 'Beginner';
      case WorkoutLevel.intermediate:
        return 'Intermediate';
      case WorkoutLevel.advanced:
        return 'Advanced';
    }
  }

  Color get color {
    switch (this) {
      case WorkoutLevel.beginner:
        return const Color(0xFFC7F03A);
      case WorkoutLevel.intermediate:
        return const Color(0xFFFF8A3D);
      case WorkoutLevel.advanced:
        return const Color(0xFFFF4D6D);
    }
  }

  IconData get icon {
    switch (this) {
      case WorkoutLevel.beginner:
        return Icons.eco_rounded;
      case WorkoutLevel.intermediate:
        return Icons.local_fire_department_rounded;
      case WorkoutLevel.advanced:
        return Icons.bolt_rounded;
    }
  }
}

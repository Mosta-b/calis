import 'package:calis/core/constant/load_status.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/workout.dart';

class WorkoutsState extends Equatable {
  const WorkoutsState({
    this.status = LoadStatus.initial,
    this.workouts = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<Workout> workouts;
  final String? errorMessage;

  List<Workout> get customWorkouts =>
      workouts.where((workout) => workout.isCustom).toList(growable: false);

  List<Workout> get readyWorkouts =>
      workouts.where((workout) => !workout.isCustom).toList(growable: false);

  Workout? byId(String id) {
    for (final workout in workouts) {
      if (workout.id == id) return workout;
    }
    return null;
  }

  WorkoutsState copyWith({
    LoadStatus? status,
    List<Workout>? workouts,
    String? errorMessage,
  }) {
    return WorkoutsState(
      status: status ?? this.status,
      workouts: workouts ?? this.workouts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, workouts, errorMessage];
}

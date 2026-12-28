import 'package:equatable/equatable.dart';

/// Events for the workouts feature.
sealed class WorkoutsEvent extends Equatable {
  const WorkoutsEvent();
}

/// Requests a fresh read of all ready and personal workouts.
class WorkoutsRequested extends WorkoutsEvent {
  const WorkoutsRequested();

  @override
  List<Object?> get props => const [];
}

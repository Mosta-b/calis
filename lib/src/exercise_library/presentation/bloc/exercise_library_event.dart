import 'package:equatable/equatable.dart';

import '../../domain/entities/custom_exercise_guide.dart';

/// Events for the exercise library picker.
sealed class ExerciseLibraryEvent extends Equatable {
  const ExerciseLibraryEvent();
}

/// Initial load of the exercise library catalog.
class ExerciseLibraryRequested extends ExerciseLibraryEvent {
  const ExerciseLibraryRequested();

  @override
  List<Object?> get props => [];
}

/// Search text changed on the exercise picker.
class ExerciseLibraryQueryChanged extends ExerciseLibraryEvent {
  const ExerciseLibraryQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// A muscle filter chip was selected.
class ExerciseLibraryFilterChanged extends ExerciseLibraryEvent {
  const ExerciseLibraryFilterChanged(this.filterId);

  final String filterId;

  @override
  List<Object?> get props => [filterId];
}

/// Adds a new custom move to the library.
class ExerciseLibraryCustomGuideAdded extends ExerciseLibraryEvent {
  const ExerciseLibraryCustomGuideAdded(this.guide);

  final CustomExerciseGuide guide;

  @override
  List<Object?> get props => [guide];
}

/// Removes a custom move that the user created.
class ExerciseLibraryCustomGuideRemoved extends ExerciseLibraryEvent {
  const ExerciseLibraryCustomGuideRemoved(this.guideId);

  final String guideId;

  @override
  List<Object?> get props => [guideId];
}

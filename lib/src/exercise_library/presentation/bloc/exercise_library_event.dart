import 'package:equatable/equatable.dart';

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

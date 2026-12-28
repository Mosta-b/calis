/// Failure types for the workouts feature.
sealed class WorkoutsFailure implements Exception {
  const WorkoutsFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class WorkoutsLoadFailure extends WorkoutsFailure {
  const WorkoutsLoadFailure([super.message = 'Could not load workouts.']);
}

class WorkoutSaveFailure extends WorkoutsFailure {
  const WorkoutSaveFailure([super.message = 'Could not save the workout.']);
}

class WorkoutMediaFailure extends WorkoutsFailure {
  const WorkoutMediaFailure([super.message = 'Could not use that file.']);
}

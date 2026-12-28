import 'package:equatable/equatable.dart';

/// Events for the progress feature.
sealed class ProgressEvent extends Equatable {
  const ProgressEvent();
}

/// Requests a fresh read of the saved sessions.
class ProgressRequested extends ProgressEvent {
  const ProgressRequested();

  @override
  List<Object?> get props => const [];
}

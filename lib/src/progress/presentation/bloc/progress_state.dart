import 'package:calis/core/constant/load_status.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/progress.dart';

class ProgressState extends Equatable {
  const ProgressState({
    this.status = LoadStatus.initial,
    this.sessions = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<WorkoutSession> sessions;
  final String? errorMessage;

  ProgressState copyWith({
    LoadStatus? status,
    List<WorkoutSession>? sessions,
    String? errorMessage,
  }) {
    return ProgressState(
      status: status ?? this.status,
      sessions: sessions ?? this.sessions,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, sessions, errorMessage];
}

import 'package:equatable/equatable.dart';
import 'package:calis/src/body_tracker/domain/entities/body_tracker.dart';

/// Events for the body tracker feature.
sealed class BodyTrackerEvent extends Equatable {
  const BodyTrackerEvent();
}

/// Requests a fresh read of body check-ins.
class BodyTrackerRequested extends BodyTrackerEvent {
  const BodyTrackerRequested();

  @override
  List<Object?> get props => const [];
}

/// Records one saved body check-in.
class BodyMetricSaved extends BodyTrackerEvent {
  const BodyMetricSaved({required this.metric});

  final BodyMetric metric;

  @override
  List<Object?> get props => [metric];
}

/// Removes one saved body check-in.
class BodyMetricDeleted extends BodyTrackerEvent {
  const BodyMetricDeleted({required this.id});

  final String id;

  @override
  List<Object?> get props => [id];
}

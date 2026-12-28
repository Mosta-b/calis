import 'package:calis/core/constant/load_status.dart';
import 'package:equatable/equatable.dart';
import 'package:calis/src/body_tracker/domain/entities/body_tracker.dart';

class BodyTrackerState extends Equatable {
  const BodyTrackerState({
    required this.status,
    this.metrics = const [],
  });

  final LoadStatus status;
  final List<BodyMetric> metrics;

  BodyTrackerState copyWith({
    LoadStatus? status,
    List<BodyMetric>? metrics,
  }) {
    return BodyTrackerState(
      status: status ?? this.status,
      metrics: metrics ?? this.metrics,
    );
  }

  BodyMetric? metricOn(DateTime day) {
    for (final m in metrics) {
      if (m.isOn(day)) return m;
    }
    return null;
  }

  @override
  List<Object?> get props => [status, metrics];
}

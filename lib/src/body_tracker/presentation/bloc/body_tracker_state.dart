import 'package:calis/core/constant/load_status.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/body_tracker.dart';

class BodyTrackerState extends Equatable {
  const BodyTrackerState({
    this.status = LoadStatus.initial,
    this.metrics = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<BodyMetric> metrics;
  final String? errorMessage;

  /// The check-in for a calendar day, if one exists.
  BodyMetric? metricOn(DateTime day) {
    for (final metric in metrics) {
      if (metric.isOn(day)) return metric;
    }
    return null;
  }

  BodyTrackerState copyWith({
    LoadStatus? status,
    List<BodyMetric>? metrics,
    String? errorMessage,
  }) {
    return BodyTrackerState(
      status: status ?? this.status,
      metrics: metrics ?? this.metrics,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, metrics, errorMessage];
}

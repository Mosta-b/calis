import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/core/constant/load_status.dart';
import 'package:calis/src/body_tracker/domain/use_cases/delete_body_metric.dart' as delete_uc;
import 'package:calis/src/body_tracker/domain/use_cases/get_body_metrics.dart' as get_uc;
import 'package:calis/src/body_tracker/domain/use_cases/save_body_metric.dart' as save_uc;
import 'body_state.dart';
import 'body_tracker_event.dart';

/// Syncs saved body metrics and their UI rendering.
class BodyTrackerBloc extends Bloc<BodyTrackerEvent, BodyTrackerState> {
  final get_uc.GetBodyMetricsUseCase getMetrics;
  final save_uc.SaveMetricUseCase saveMetric;
  final delete_uc.DeleteMetricUseCase deleteMetric;

  BodyTrackerBloc({
    required this.getMetrics,
    required this.saveMetric,
    required this.deleteMetric,
  }) : super(BodyTrackerState(status: LoadStatus.loading)) {
    on<BodyTrackerRequested>(_onRequested);
    on<BodyMetricSaved>(_onSaved);
    on<BodyMetricDeleted>(_onDeleted);
  }

  Future<void> _onRequested(
    BodyTrackerRequested event,
    Emitter<BodyTrackerState> emit,
  ) async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final metrics = await getMetrics();
      emit(
        BodyTrackerState(
          status: LoadStatus.loaded,
          metrics: metrics,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  Future<void> _onSaved(
    BodyMetricSaved event,
    Emitter<BodyTrackerState> emit,
  ) async {
    await saveMetric(event.metric);
    add(const BodyTrackerRequested());
  }

  Future<void> _onDeleted(
    BodyMetricDeleted event,
    Emitter<BodyTrackerState> emit,
  ) async {
    await deleteMetric(event.id);
    add(const BodyTrackerRequested());
  }
}

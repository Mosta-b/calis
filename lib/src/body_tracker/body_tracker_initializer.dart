import 'package:calis/core/services/storage_service.dart';

import 'data/data_source/body_tracker_data_source.dart';
import 'data/repositories/body_tracker_repository_implementation.dart';
import 'domain/repositories/body_tracker_repository.dart';
import 'domain/use_cases/delete_body_metric.dart' as delete_uc;
import 'domain/use_cases/get_body_metrics.dart' as get_uc;
import 'domain/use_cases/save_body_metric.dart' as save_uc;
import 'presentation/bloc/body_tracker_bloc.dart';

/// Builds the body tracker data layer, use cases and bloc.
class BodyTrackerInitializer {
  BodyTrackerInitializer({required StorageService storage}) {
    final dataSource = BodyTrackerDataSource(storage);
    repository = BodyTrackerRepositoryImplementation(dataSource);
    getMetrics = () => get_uc.getBodyMetrics(repository);
    saveMetric = (metric) => save_uc.saveMetric(repository, metric);
    deleteMetric = (id) => delete_uc.deleteMetric(repository, id);
  }

  late final BodyTrackerRepository repository;
  late final get_uc.GetBodyMetricsUseCase getMetrics;
  late final save_uc.SaveMetricUseCase saveMetric;
  late final delete_uc.DeleteMetricUseCase deleteMetric;

  Future<BodyTrackerBloc> createBloc() async {
    return BodyTrackerBloc(
      getMetrics: getMetrics,
      saveMetric: saveMetric,
      deleteMetric: deleteMetric,
    );
  }
}

import 'package:calis/core/services/storage_service.dart';

import 'data/data_source/progress_data_source.dart';
import 'data/repositories/progress_repository_implementation.dart';
import 'domain/repositories/progress_repository.dart';
import 'domain/use_cases/add_session.dart' as add_uc;
import 'domain/use_cases/get_sessions.dart' as get_uc;
import 'presentation/bloc/progress_bloc.dart';

/// Builds the progress data layer, use cases and bloc.
class ProgressInitializer {
  ProgressInitializer({required StorageService storage}) {
    final dataSource = ProgressDataSource(storage);
    repository = ProgressRepositoryImplementation(dataSource);
    getSessions = () => get_uc.getSessions(repository);
    addSession = (session) => add_uc.addSession(repository, session);
  }

  late final ProgressRepository repository;
  late final get_uc.GetSessionsUseCase getSessions;
  late final add_uc.AddSessionUseCase addSession;

  Future<ProgressBloc> createBloc() async {
    return ProgressBloc(
      getSessions: getSessions,
      addSession: addSession,
    );
  }
}

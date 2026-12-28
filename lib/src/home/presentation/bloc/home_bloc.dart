import 'package:calis/core/constant/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/src/home/domain/use_cases/get_home_overview.dart';
import 'home_event.dart';
import 'home_state.dart';

/// Aggregates the Today dashboard from workouts, progress, and settings.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHomeOverviewUseCase getOverview;

  HomeBloc({
    required this.getOverview,
  }) : super(const HomeState(status: LoadStatus.loading)) {
    on<HomeRequested>((event, emit) async {
      try {
        emit(state.copyWith(status: LoadStatus.loading));
        final overview = await getOverview();
        emit(state.copyWith(status: LoadStatus.loaded, overview: overview));
      } catch (error) {
        if (error is Exception) {
          emit(state.copyWith(status: LoadStatus.failure));
        } else {
          rethrow;
        }
      }
    });
  }
}

import 'package:calis/core/constant/load_status.dart';
import 'package:calis/core/helpers/app_state_views.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_bloc.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_event.dart';
import 'package:calis/src/workouts/presentation/bloc/workouts_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Handles loading and failure views for the workouts feature.
class WorkoutsViewManager extends StatelessWidget {
  const WorkoutsViewManager({super.key, required this.builder});

  final Widget Function(BuildContext context, WorkoutsState state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkoutsBloc, WorkoutsState>(
      builder: (context, state) {
        if (state.status == LoadStatus.failure && state.workouts.isEmpty) {
          return AppErrorView(
            message:
                state.errorMessage ?? 'Could not load your workouts. Try again.',
            onRetry: () =>
                context.read<WorkoutsBloc>().add(const WorkoutsRequested()),
          );
        }
        if (state.status == LoadStatus.initial ||
            (state.status == LoadStatus.loading && state.workouts.isEmpty)) {
          return const AppLoadingView();
        }
        return builder(context, state);
      },
    );
  }
}

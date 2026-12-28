import 'package:calis/core/constant/load_status.dart';
import 'package:calis/core/helpers/app_state_views.dart';
import 'package:calis/src/progress/presentation/bloc/progress_bloc.dart';
import 'package:calis/src/progress/presentation/bloc/progress_event.dart';
import 'package:calis/src/progress/presentation/bloc/progress_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Handles loading and failure views for the training progress tab.
class ProgressViewManager extends StatelessWidget {
  const ProgressViewManager({super.key, required this.builder});

  final Widget Function(BuildContext context, ProgressState state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgressBloc, ProgressState>(
      builder: (context, state) {
        if (state.status == LoadStatus.failure && state.sessions.isEmpty) {
          return AppErrorView(
            message:
                state.errorMessage ?? 'Could not load your progress. Try again.',
            onRetry: () =>
                context.read<ProgressBloc>().add(const ProgressRequested()),
          );
        }
        if (state.status == LoadStatus.initial && state.sessions.isEmpty) {
          return const AppLoadingView();
        }
        return builder(context, state);
      },
    );
  }
}

import 'package:calis/core/constant/load_status.dart';
import 'package:calis/core/helpers/app_state_views.dart';
import 'package:calis/src/timer/presentation/bloc/timer_bloc.dart';
import 'package:calis/src/timer/presentation/bloc/timer_event.dart';
import 'package:calis/src/timer/presentation/bloc/timer_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Handles loading and failure views for the timer settings.
class TimerViewManager extends StatelessWidget {
  const TimerViewManager({super.key, required this.builder});

  final Widget Function(BuildContext context, TimerState state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        if (state.status == LoadStatus.failure && state.presets.isEmpty) {
          return AppErrorView(
            message:
                state.errorMessage ?? 'Could not load timer settings. Try again.',
            onRetry: () => context.read<TimerBloc>().add(const TimerRequested()),
          );
        }
        if (state.status == LoadStatus.initial) {
          return const AppLoadingView();
        }
        return builder(context, state);
      },
    );
  }
}

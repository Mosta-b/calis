import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_state.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_tracker_bloc.dart';
import 'package:calis/src/body_tracker/presentation/bloc/body_tracker_event.dart';

typedef BodyTrackerViewWidget = Widget Function(
    BuildContext context, BodyTrackerState state);

/// Wraps a body tracker page so it receives a bloc and its current state.
class BodyTrackerViewManager extends StatelessWidget {
  const BodyTrackerViewManager({super.key, required this.page});

  final BodyTrackerViewWidget page;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BodyTrackerBloc>(
      create: (context) => BodyTrackerBloc(
        getMetrics: () => Future.value([]),
        saveMetric: (_) => Future.value(),
        deleteMetric: (_) => Future.value(),
      )..add(const BodyTrackerRequested()),
      child: BlocBuilder<BodyTrackerBloc, BodyTrackerState>(
        builder: (context, state) => page(context, state),
      ),
    );
  }
}

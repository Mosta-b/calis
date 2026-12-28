import 'package:calis/core/constant/load_status.dart';
import 'package:calis/core/helpers/app_state_views.dart';
import 'package:calis/src/home/presentation/bloc/home_bloc.dart';
import 'package:calis/src/home/presentation/bloc/home_event.dart';
import 'package:calis/src/home/presentation/bloc/home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Handles loading and failure views for the Today tab.
class HomeViewManager extends StatelessWidget {
  const HomeViewManager({super.key, required this.builder});

  final Widget Function(BuildContext context, HomeState state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.status == LoadStatus.failure && state.overview == null) {
          return AppErrorView(
            message:
                state.errorMessage ?? 'Could not load your Today page. Try again.',
            onRetry: () => context.read<HomeBloc>().add(const HomeRequested()),
          );
        }
        if (state.overview == null) return const AppLoadingView();
        return builder(context, state);
      },
    );
  }
}

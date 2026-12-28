import 'package:calis/core/constant/load_status.dart';
import 'package:calis/core/helpers/app_state_views.dart';
import 'package:calis/src/settings/presentation/bloc/settings_bloc.dart';
import 'package:calis/src/settings/presentation/bloc/settings_event.dart';
import 'package:calis/src/settings/presentation/bloc/settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Handles loading and failure views for shared app settings.
class SettingsViewManager extends StatelessWidget {
  const SettingsViewManager({super.key, required this.builder});

  final Widget Function(BuildContext context, SettingsState state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state.status == LoadStatus.failure) {
          return AppErrorView(
            message:
                state.errorMessage ?? 'Could not load your settings. Try again.',
            onRetry: () =>
                context.read<SettingsBloc>().add(const SettingsRequested()),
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

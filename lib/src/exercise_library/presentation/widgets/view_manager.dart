import 'package:calis/core/constant/load_status.dart';
import 'package:calis/core/helpers/app_state_views.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_bloc.dart';
import 'package:calis/src/exercise_library/presentation/bloc/exercise_library_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Handles loading and failure views for the exercise picker.
class ExerciseLibraryViewManager extends StatelessWidget {
  const ExerciseLibraryViewManager({super.key, required this.builder});

  final Widget Function(BuildContext context, ExerciseLibraryState state)
  builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExerciseLibraryBloc, ExerciseLibraryState>(
      builder: (context, state) {
        if (state.status == LoadStatus.failure && state.guides.isEmpty) {
          return Scaffold(
            body: AppErrorView(
              message:
                  state.errorMessage ?? 'Could not load the exercise library.',
            ),
          );
        }
        if (state.status == LoadStatus.initial && state.guides.isEmpty) {
          return const Scaffold(body: AppLoadingView());
        }
        return builder(context, state);
      },
    );
  }
}

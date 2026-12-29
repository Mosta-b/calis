import 'package:calis/core/constant/load_status.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/exercise_library.dart';

class ExerciseLibraryState extends Equatable {
  const ExerciseLibraryState({
    this.status = LoadStatus.initial,
    this.guides = const [],
    this.filters = const [],
    this.results = const [],
    this.query = '',
    this.filterId = 'all',
    this.errorMessage,
  });

  final LoadStatus status;
  final List<ExerciseGuide> guides;
  final List<MuscleFilter> filters;
  final List<ExerciseGuide> results;
  final String query;
  final String filterId;
  final String? errorMessage;

  /// All loaded guides, including custom ones.
  List<ExerciseGuide> get allGuides => guides;

  ExerciseLibraryState copyWith({
    LoadStatus? status,
    List<ExerciseGuide>? guides,
    List<MuscleFilter>? filters,
    List<ExerciseGuide>? results,
    String? query,
    String? filterId,
    String? errorMessage,
  }) {
    return ExerciseLibraryState(
      status: status ?? this.status,
      guides: guides ?? this.guides,
      filters: filters ?? this.filters,
      results: results ?? this.results,
      query: query ?? this.query,
      filterId: filterId ?? this.filterId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    guides,
    filters,
    results,
    query,
    filterId,
    errorMessage,
  ];
}

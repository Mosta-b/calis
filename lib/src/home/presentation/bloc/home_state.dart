import 'package:calis/core/constant/load_status.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/home.dart';

class HomeState extends Equatable {
  const HomeState({
    this.status = LoadStatus.initial,
    this.overview,
    this.errorMessage,
  });

  final LoadStatus status;
  final HomeOverview? overview;
  final String? errorMessage;

  HomeState copyWith({
    LoadStatus? status,
    HomeOverview? overview,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      overview: overview ?? this.overview,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, overview, errorMessage];
}

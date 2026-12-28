import 'package:equatable/equatable.dart';

/// Events for the Today dashboard.
sealed class HomeEvent extends Equatable {
  const HomeEvent();
}

/// Requests a fresh overview for the Today tab.
class HomeRequested extends HomeEvent {
  const HomeRequested();

  @override
  List<Object?> get props => const [];
}

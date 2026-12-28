import 'package:equatable/equatable.dart';

abstract class BodyTrackerEvent extends Equatable {
  const BodyTrackerEvent();

  @override
  List<Object?> get props => [];
}

class BodyTrackerRequested extends BodyTrackerEvent {
  const BodyTrackerRequested();
}

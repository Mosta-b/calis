import 'package:equatable/equatable.dart';

class EntityState<Entity> extends Equatable {
  const EntityState._();

  const factory EntityState.loaded(List<Entity> entities) = EntityLoaded<Entity>;
  const factory EntityState.loading() = EntityLoading<Entity>;
  const factory EntityState.failure() = EntityFailure<Entity>;

  @override
  List<Object?> get props => [null];
}

class EntityLoaded<Entity> extends EntityState<Entity> {
  final List<Entity> entities;

  const EntityLoaded(this.entities) : super._();

  @override
  List<Object?> get props => [entities];
}

class EntityLoading<Entity> extends EntityState<Entity> {
  const EntityLoading() : super._();

  @override
  List<Object?> get props => [null];
}

class EntityFailure<Entity> extends EntityState<Entity> {
  const EntityFailure() : super._();

  @override
  List<Object?> get props => [null];
}

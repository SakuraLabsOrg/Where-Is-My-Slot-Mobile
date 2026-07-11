import 'package:equatable/equatable.dart';
import '../../domain/entities/parking_entity.dart';

abstract class ParkingState extends Equatable {
  const ParkingState();

  @override
  List<Object?> get props => [];
}

class ParkingInitial extends ParkingState {}

class ParkingLoadInProgress extends ParkingState {}

class ParkingAreasLoadSuccess extends ParkingState {
  final List<ParkingAreaEntity> areas;
  const ParkingAreasLoadSuccess(this.areas);

  @override
  List<Object?> get props => [areas];
}

class ParkingDetailsLoadSuccess extends ParkingState {
  final ParkingAreaEntity area;
  const ParkingDetailsLoadSuccess(this.area);

  @override
  List<Object?> get props => [area];
}

/// Emitted while a slot reservation or layout save is in progress.
/// Carries the current [area] so the UI stays visible during the action.
class ParkingActionInProgress extends ParkingState {
  final ParkingAreaEntity area;
  const ParkingActionInProgress(this.area);

  @override
  List<Object?> get props => [area];
}

class ParkingActionSuccess extends ParkingState {
  final ParkingAreaEntity area;
  final String message;

  const ParkingActionSuccess(this.area, this.message);

  @override
  List<Object?> get props => [area, message];
}

class ParkingLoadFailure extends ParkingState {
  final String errorMessage;
  const ParkingLoadFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

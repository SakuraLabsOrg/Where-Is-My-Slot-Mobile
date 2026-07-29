import 'dart:async';
import 'package:equatable/equatable.dart';

abstract class AetherEvent extends Equatable {
  const AetherEvent();

  @override
  List<Object?> get props => [];
}

class FacilityLoadedEvent extends AetherEvent {
  final String facilityId;
  final String facilityName;

  const FacilityLoadedEvent({required this.facilityId, required this.facilityName});

  @override
  List<Object?> get props => [facilityId, facilityName];
}

class JourneyStartedEvent extends AetherEvent {
  final String journeyId;
  final String destinationId;

  const JourneyStartedEvent({required this.journeyId, required this.destinationId});

  @override
  List<Object?> get props => [journeyId, destinationId];
}

class JourneyCompletedEvent extends AetherEvent {
  final String journeyId;

  const JourneyCompletedEvent({required this.journeyId});

  @override
  List<Object?> get props => [journeyId];
}

class ParkingReservedEvent extends AetherEvent {
  final String assetId;
  final String facilityId;

  const ParkingReservedEvent({required this.assetId, required this.facilityId});

  @override
  List<Object?> get props => [assetId, facilityId];
}

class DestinationChangedEvent extends AetherEvent {
  final String destinationId;
  final String destinationName;

  const DestinationChangedEvent({required this.destinationId, required this.destinationName});

  @override
  List<Object?> get props => [destinationId, destinationName];
}

class AetherEventBus {
  static final AetherEventBus _instance = AetherEventBus._internal();
  factory AetherEventBus() => _instance;
  AetherEventBus._internal();

  final _streamController = StreamController<AetherEvent>.broadcast();

  Stream<T> on<T extends AetherEvent>() {
    return _streamController.stream.where((event) => event is T).cast<T>();
  }

  void fire(AetherEvent event) {
    _streamController.add(event);
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/parking_repository.dart';
import 'parking_event.dart';
import 'parking_state.dart';

class ParkingBloc extends Bloc<ParkingEvent, ParkingState> {
  final ParkingRepository _parkingRepository;

  ParkingBloc(this._parkingRepository) : super(ParkingInitial()) {
    on<ParkingAreasLoadRequested>(_onParkingAreasLoadRequested);
    on<ParkingDetailsLoadRequested>(_onParkingDetailsLoadRequested);
    on<ParkingSlotReservationRequested>(_onParkingSlotReservationRequested);
    on<ParkingLayoutSaveRequested>(_onParkingLayoutSaveRequested);
  }

  Future<void> _onParkingAreasLoadRequested(
    ParkingAreasLoadRequested event,
    Emitter<ParkingState> emit,
  ) async {
    emit(ParkingLoadInProgress());
    final result = await _parkingRepository.getParkingAreas(event.city);
    if (result.isSuccess) {
      emit(ParkingAreasLoadSuccess(result.dataOrThrow));
    } else {
      emit(ParkingLoadFailure(result.error?.message ?? 'Failed to load parking.'));
    }
  }

  Future<void> _onParkingDetailsLoadRequested(
    ParkingDetailsLoadRequested event,
    Emitter<ParkingState> emit,
  ) async {
    emit(ParkingLoadInProgress());
    final result = await _parkingRepository.getParkingDetails(event.id);
    if (result.isSuccess) {
      emit(ParkingDetailsLoadSuccess(result.dataOrThrow));
    } else {
      emit(ParkingLoadFailure(result.error?.message ?? 'Failed to load details.'));
    }
  }

  Future<void> _onParkingSlotReservationRequested(
    ParkingSlotReservationRequested event,
    Emitter<ParkingState> emit,
  ) async {
    // Keep the UI visible during reservation — emit ActionInProgress with current area
    final currentArea = state is ParkingDetailsLoadSuccess
        ? (state as ParkingDetailsLoadSuccess).area
        : state is ParkingActionSuccess
            ? (state as ParkingActionSuccess).area
            : null;
    if (currentArea != null) {
      emit(ParkingActionInProgress(currentArea));
    } else {
      emit(ParkingLoadInProgress());
    }
    final result = await _parkingRepository.reserveParkingSlot(
      event.areaId,
      event.floorId,
      event.sectionId,
      event.slotId,
    );
    if (result.isSuccess) {
      emit(ParkingActionSuccess(result.dataOrThrow, 'Parking slot reserved successfully!'));
    } else {
      emit(ParkingLoadFailure(result.error?.message ?? 'Failed to reserve slot.'));
    }
  }

  Future<void> _onParkingLayoutSaveRequested(
    ParkingLayoutSaveRequested event,
    Emitter<ParkingState> emit,
  ) async {
    // Keep the UI visible during save — emit ActionInProgress with current area
    final currentArea = state is ParkingDetailsLoadSuccess
        ? (state as ParkingDetailsLoadSuccess).area
        : state is ParkingActionSuccess
            ? (state as ParkingActionSuccess).area
            : null;
    if (currentArea != null) {
      emit(ParkingActionInProgress(currentArea));
    } else {
      emit(ParkingLoadInProgress());
    }
    final result = await _parkingRepository.saveParkingLayout(
      event.areaId,
      event.floors,
    );
    if (result.isSuccess) {
      emit(ParkingActionSuccess(result.dataOrThrow, 'Visual parking layout saved successfully!'));
    } else {
      emit(ParkingLoadFailure(result.error?.message ?? 'Failed to save layout.'));
    }
  }
}

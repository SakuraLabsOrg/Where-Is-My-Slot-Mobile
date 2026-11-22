import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../../domain/repositories/business_repository.dart';
import 'business_event.dart';
import 'business_state.dart';

class BusinessBloc extends Bloc<BusinessEvent, BusinessState> {
  final BusinessRepository _businessRepository;

  BusinessBloc(this._businessRepository) : super(const BusinessState()) {
    on<BusinessLoadRequested>(_onLoadRequested);
    on<BusinessOnboardRequested>(_onOnboardRequested);
    on<BusinessSwitchRequested>(_onSwitchRequested);
    on<BusinessUpdateRequested>(_onUpdateRequested);
    on<BusinessClearRequested>(_onClearRequested);
  }

  Future<void> _onLoadRequested(
    BusinessLoadRequested event,
    Emitter<BusinessState> emit,
  ) async {
    emit(state.copyWith(status: BusinessStatus.loading, clearErrorMessage: true));
    final result = await _businessRepository.fetchMyBusinesses();
    if (result.isSuccess) {
      final list = result.dataOrThrow;
      emit(state.copyWith(
        ownedBusinesses: list,
        activeBusiness: list.isNotEmpty ? list.first : null,
        clearActiveBusiness: list.isEmpty,
        status: BusinessStatus.success,
        clearErrorMessage: true,
      ));
    } else {
      emit(state.copyWith(
        ownedBusinesses: const [],
        clearActiveBusiness: true,
        status: BusinessStatus.failure,
        errorMessage: result.error?.message ?? 'Failed to load businesses',
      ));
    }
  }

  Future<void> _onOnboardRequested(
    BusinessOnboardRequested event,
    Emitter<BusinessState> emit,
  ) async {
    emit(state.copyWith(isCreating: true, clearErrorMessage: true));
    final result = await _businessRepository.onboardBusiness(event.business, event.password);
    if (result.isSuccess) {
      final created = result.dataOrThrow;
      final newList = List<ListedBusiness>.from(state.ownedBusinesses)..add(created);
      emit(state.copyWith(
        ownedBusinesses: newList,
        activeBusiness: created,
        isCreating: false,
        status: BusinessStatus.success,
        clearErrorMessage: true,
      ));
    } else {
      emit(state.copyWith(
        isCreating: false,
        status: BusinessStatus.failure,
        errorMessage: result.error?.message ?? 'Failed to list business',
      ));
    }
  }

  Future<void> _onSwitchRequested(
    BusinessSwitchRequested event,
    Emitter<BusinessState> emit,
  ) async {
    emit(state.copyWith(isSwitching: true));
    await Future.delayed(const Duration(milliseconds: 300));
    emit(state.copyWith(
      activeBusiness: event.business,
      isSwitching: false,
    ));
  }

  Future<void> _onUpdateRequested(
    BusinessUpdateRequested event,
    Emitter<BusinessState> emit,
  ) async {
    final result = await _businessRepository.updateMyBusiness(event.business);
    if (result.isSuccess) {
      final updated = result.dataOrThrow;
      final newList = state.ownedBusinesses.map((b) {
        // Compare unique field email (or custom ID if available)
        return b.email == updated.email ? updated : b;
      }).toList();
      emit(state.copyWith(
        ownedBusinesses: newList,
        activeBusiness: state.activeBusiness?.email == updated.email ? updated : state.activeBusiness,
        status: BusinessStatus.success,
      ));
    } else {
      emit(state.copyWith(
        status: BusinessStatus.failure,
        errorMessage: result.error?.message ?? 'Failed to update business',
      ));
    }
  }

  void _onClearRequested(
    BusinessClearRequested event,
    Emitter<BusinessState> emit,
  ) {
    emit(const BusinessState());
  }
}

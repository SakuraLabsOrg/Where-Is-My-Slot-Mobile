import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'business_wizard_event.dart';
part 'business_wizard_state.dart';

class BusinessWizardBloc extends Bloc<BusinessWizardEvent, BusinessWizardState> {
  BusinessWizardBloc() : super(const BusinessWizardState()) {
    on<BusinessWizardStepChanged>(_onStepChanged);
    on<BusinessWizardIdentityUpdated>(_onIdentityUpdated);
    on<BusinessWizardContactUpdated>(_onContactUpdated);
    on<BusinessWizardTimingsUpdated>(_onTimingsUpdated);
    on<BusinessWizardFacilitiesUpdated>(_onFacilitiesUpdated);
    on<BusinessWizardInfoUpdated>(_onInfoUpdated);
    on<BusinessWizardLocationUpdated>(_onLocationUpdated);
    on<BusinessWizardDetailsUpdated>(_onDetailsUpdated);
    on<BusinessWizardUploadsUpdated>(_onUploadsUpdated);
  }

  void _onStepChanged(BusinessWizardStepChanged event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(currentStep: event.step));
  }

  void _onTimingsUpdated(BusinessWizardTimingsUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      openDays: event.openDays,
      dayTimings: event.dayTimings,
      openTime: event.openTime,
      closeTime: event.closeTime,
    ));
  }

  void _onFacilitiesUpdated(BusinessWizardFacilitiesUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      providesParking: event.providesParking,
      parkingSlots: event.parkingSlots,
      valetAvailable: event.valetAvailable,
      valetCapacity: event.valetCapacity,
      amenities: event.amenities,
      paymentMethods: event.paymentMethods,
    ));
  }

  void _onIdentityUpdated(BusinessWizardIdentityUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      name: event.name,
      tagline: event.tagline,
      category: event.category,
      subCategory: event.subCategory,
      description: event.description,
      establishedYear: event.establishedYear,
    ));
  }

  void _onContactUpdated(BusinessWizardContactUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      contactPerson: event.contactPerson,
      gst: event.gst,
      phone: event.phone,
      whatsapp: event.whatsapp,
      website: event.website,
    ));
  }

  void _onInfoUpdated(BusinessWizardInfoUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      name: event.name,
      tagline: event.tagline,
      category: event.category,
      subCategory: event.subCategory,
      description: event.description,
      contactPerson: event.contactPerson,
      gst: event.gst,
      establishedYear: event.establishedYear,
      phone: event.phone,
      whatsapp: event.whatsapp,
      email: event.email,
      website: event.website,
    ));
  }

  void _onLocationUpdated(BusinessWizardLocationUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      country: event.country,
      stateName: event.stateName,
      city: event.city,
      address: event.address,
      building: event.building,
      landmark: event.landmark,
      area: event.area,
      pincode: event.pincode,
      latitude: event.latitude,
      longitude: event.longitude,
    ));
  }

  void _onDetailsUpdated(BusinessWizardDetailsUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      parkingSlots: event.parkingSlots,
      bikeSlots: event.bikeSlots,
      valetAvailable: event.valetAvailable,
      valetCapacity: event.valetCapacity,
      amenities: event.amenities,
      paymentMethods: event.paymentMethods,
      petPolicy: event.petPolicy,
      seating: event.seating,
      openTime: event.openTime,
      closeTime: event.closeTime,
    ));
  }

  void _onUploadsUpdated(BusinessWizardUploadsUpdated event, Emitter<BusinessWizardState> emit) {
    emit(state.copyWith(
      images: event.images,
      logoUrl: event.logoUrl,
      coverPhotoUrl: event.coverPhotoUrl,
      registrationProofUrl: event.registrationProofUrl,
      ownerIdProofUrl: event.ownerIdProofUrl,
    ));
  }
}

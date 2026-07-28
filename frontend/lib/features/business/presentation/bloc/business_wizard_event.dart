part of 'business_wizard_bloc.dart';

abstract class BusinessWizardEvent extends Equatable {
  const BusinessWizardEvent();

  @override
  List<Object?> get props => [];
}

class BusinessWizardStepChanged extends BusinessWizardEvent {
  final int step;
  const BusinessWizardStepChanged(this.step);

  @override
  List<Object?> get props => [step];
}

class BusinessWizardIdentityUpdated extends BusinessWizardEvent {
  final String name;
  final String tagline;
  final String category;
  final String subCategory;
  final String description;
  final String establishedYear;

  const BusinessWizardIdentityUpdated({
    required this.name,
    required this.tagline,
    required this.category,
    this.subCategory = '',
    required this.description,
    required this.establishedYear,
  });

  @override
  List<Object?> get props => [
        name,
        tagline,
        category,
        subCategory,
        description,
        establishedYear,
      ];
}

class BusinessWizardContactUpdated extends BusinessWizardEvent {
  final String contactPerson;
  final String gst;
  final String phone;
  final String whatsapp;
  final String website;

  const BusinessWizardContactUpdated({
    required this.contactPerson,
    required this.gst,
    required this.phone,
    required this.whatsapp,
    required this.website,
  });

  @override
  List<Object?> get props => [
        contactPerson,
        gst,
        phone,
        whatsapp,
        website,
      ];
}

class BusinessWizardTimingsUpdated extends BusinessWizardEvent {
  final List<String> openDays;
  final Map<String, Map<String, String>> dayTimings;
  final String openTime;
  final String closeTime;

  const BusinessWizardTimingsUpdated({
    required this.openDays,
    required this.dayTimings,
    required this.openTime,
    required this.closeTime,
  });

  @override
  List<Object?> get props => [openDays, dayTimings, openTime, closeTime];
}

class BusinessWizardFacilitiesUpdated extends BusinessWizardEvent {
  final bool providesParking;
  final int parkingSlots;
  final bool valetAvailable;
  final int valetCapacity;
  final List<String> amenities;
  final List<String> paymentMethods;

  const BusinessWizardFacilitiesUpdated({
    required this.providesParking,
    required this.parkingSlots,
    required this.valetAvailable,
    required this.valetCapacity,
    required this.amenities,
    required this.paymentMethods,
  });

  @override
  List<Object?> get props => [
        providesParking,
        parkingSlots,
        valetAvailable,
        valetCapacity,
        amenities,
        paymentMethods,
      ];
}

class BusinessWizardInfoUpdated extends BusinessWizardEvent {
  final String name;
  final String tagline;
  final String category;
  final String subCategory;
  final String description;
  final String contactPerson;
  final String gst;
  final String establishedYear;
  final String phone;
  final String whatsapp;
  final String email;
  final String website;

  const BusinessWizardInfoUpdated({
    required this.name,
    required this.tagline,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.contactPerson,
    required this.gst,
    required this.establishedYear,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.website,
  });

  @override
  List<Object?> get props => [
        name,
        tagline,
        category,
        subCategory,
        description,
        contactPerson,
        gst,
        establishedYear,
        phone,
        whatsapp,
        email,
        website,
      ];
}

class BusinessWizardLocationUpdated extends BusinessWizardEvent {
  final String country;
  final String stateName;
  final String city;
  final String address;
  final String building;
  final String landmark;
  final String area;
  final String pincode;
  final double latitude;
  final double longitude;

  const BusinessWizardLocationUpdated({
    required this.country,
    required this.stateName,
    required this.city,
    required this.address,
    required this.building,
    required this.landmark,
    required this.area,
    required this.pincode,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [
        country,
        stateName,
        city,
        address,
        building,
        landmark,
        area,
        pincode,
        latitude,
        longitude,
      ];
}

class BusinessWizardDetailsUpdated extends BusinessWizardEvent {
  final int parkingSlots;
  final int bikeSlots;
  final bool valetAvailable;
  final int valetCapacity;
  final List<String> amenities;
  final List<String> paymentMethods;
  final String petPolicy;
  final List<String> seating;
  final String openTime;
  final String closeTime;

  const BusinessWizardDetailsUpdated({
    required this.parkingSlots,
    required this.bikeSlots,
    required this.valetAvailable,
    required this.valetCapacity,
    required this.amenities,
    required this.paymentMethods,
    required this.petPolicy,
    required this.seating,
    required this.openTime,
    required this.closeTime,
  });

  @override
  List<Object?> get props => [
        parkingSlots,
        bikeSlots,
        valetAvailable,
        valetCapacity,
        amenities,
        paymentMethods,
        petPolicy,
        seating,
        openTime,
        closeTime,
      ];
}

class BusinessWizardUploadsUpdated extends BusinessWizardEvent {
  final List<String> images;
  final String logoUrl;
  final String coverPhotoUrl;
  final String registrationProofUrl;
  final String ownerIdProofUrl;

  const BusinessWizardUploadsUpdated({
    required this.images,
    required this.logoUrl,
    required this.coverPhotoUrl,
    required this.registrationProofUrl,
    required this.ownerIdProofUrl,
  });

  @override
  List<Object?> get props => [
        images,
        logoUrl,
        coverPhotoUrl,
        registrationProofUrl,
        ownerIdProofUrl,
      ];
}

part of 'business_wizard_bloc.dart';

class BusinessWizardState extends Equatable {
  final int currentStep;

  // Step 1: Info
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

  // Step 2: Location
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

  // Step 4: Timings & Step 5: Facilities & Parking
  final List<String> openDays;
  final Map<String, Map<String, String>> dayTimings;
  final bool providesParking;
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

  // Step 6: Uploads & Verification Proofs
  final List<String> images;
  final String logoUrl;
  final String coverPhotoUrl;
  final String registrationProofUrl;
  final String ownerIdProofUrl;

  const BusinessWizardState({
    this.currentStep = 1,
    this.name = '',
    this.tagline = '',
    this.category = '',
    this.subCategory = '',
    this.description = '',
    this.contactPerson = '',
    this.gst = '',
    this.establishedYear = '',
    this.phone = '',
    this.whatsapp = '',
    this.email = '',
    this.website = '',
    this.country = 'India',
    this.stateName = '',
    this.city = '',
    this.address = '',
    this.building = '',
    this.landmark = '',
    this.area = '',
    this.pincode = '',
    this.latitude = 12.9716,
    this.longitude = 77.5946,
    this.openDays = const [],
    this.dayTimings = const {},
    this.providesParking = false,
    this.parkingSlots = 0,
    this.bikeSlots = 0,
    this.valetAvailable = false,
    this.valetCapacity = 0,
    this.amenities = const [],
    this.paymentMethods = const [],
    this.petPolicy = 'Not Allowed',
    this.seating = const [],
    this.openTime = '',
    this.closeTime = '',
    this.images = const [],
    this.logoUrl = '',
    this.coverPhotoUrl = '',
    this.registrationProofUrl = '',
    this.ownerIdProofUrl = '',
  });

  BusinessWizardState copyWith({
    int? currentStep,
    String? name,
    String? tagline,
    String? category,
    String? subCategory,
    String? description,
    String? contactPerson,
    String? gst,
    String? establishedYear,
    String? phone,
    String? whatsapp,
    String? email,
    String? website,
    String? country,
    String? stateName,
    String? city,
    String? address,
    String? building,
    String? landmark,
    String? area,
    String? pincode,
    double? latitude,
    double? longitude,
    List<String>? openDays,
    Map<String, Map<String, String>>? dayTimings,
    bool? providesParking,
    int? parkingSlots,
    int? bikeSlots,
    bool? valetAvailable,
    int? valetCapacity,
    List<String>? amenities,
    List<String>? paymentMethods,
    String? petPolicy,
    List<String>? seating,
    String? openTime,
    String? closeTime,
    List<String>? images,
    String? logoUrl,
    String? coverPhotoUrl,
    String? registrationProofUrl,
    String? ownerIdProofUrl,
  }) {
    return BusinessWizardState(
      currentStep: currentStep ?? this.currentStep,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      description: description ?? this.description,
      contactPerson: contactPerson ?? this.contactPerson,
      gst: gst ?? this.gst,
      establishedYear: establishedYear ?? this.establishedYear,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      website: website ?? this.website,
      country: country ?? this.country,
      stateName: stateName ?? this.stateName,
      city: city ?? this.city,
      address: address ?? this.address,
      building: building ?? this.building,
      landmark: landmark ?? this.landmark,
      area: area ?? this.area,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      openDays: openDays ?? this.openDays,
      dayTimings: dayTimings ?? this.dayTimings,
      providesParking: providesParking ?? this.providesParking,
      parkingSlots: parkingSlots ?? this.parkingSlots,
      bikeSlots: bikeSlots ?? this.bikeSlots,
      valetAvailable: valetAvailable ?? this.valetAvailable,
      valetCapacity: valetCapacity ?? this.valetCapacity,
      amenities: amenities ?? this.amenities,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      petPolicy: petPolicy ?? this.petPolicy,
      seating: seating ?? this.seating,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      images: images ?? this.images,
      logoUrl: logoUrl ?? this.logoUrl,
      coverPhotoUrl: coverPhotoUrl ?? this.coverPhotoUrl,
      registrationProofUrl: registrationProofUrl ?? this.registrationProofUrl,
      ownerIdProofUrl: ownerIdProofUrl ?? this.ownerIdProofUrl,
    );
  }

  @override
  List<Object?> get props => [
        currentStep,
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
        openDays,
        dayTimings,
        providesParking,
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
        images,
        logoUrl,
        coverPhotoUrl,
        registrationProofUrl,
        ownerIdProofUrl,
      ];
}

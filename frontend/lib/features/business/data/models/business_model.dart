import '../../../onboarding/data/repositories/business_repository.dart'
    show ListedBusiness;

/// Full business object parsed from the backend API.
///
/// The domain layer currently uses [ListedBusiness] as a lighter model.
/// [BusinessModel] holds the complete schema and provides a [toListedBusiness()]
/// helper to bridge to the domain.
class BusinessModel {
  final String id;
  final String? ownerId;
  final String contactEmail;
  final bool isPasswordSet;
  final String name;
  final String? username;
  final String? tagline;
  final String? description;
  final int? establishedYear;
  final String? gstNumber;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? websiteUrl;
  final String? whatsappNumber;
  final List<String> mobileNumbers;
  final List<String> landlineNumbers;
  final List<String> emails;
  final String? address;
  final String? pincode;
  final String? plotNo;
  final String? buildingName;
  final String? streetName;
  final String? landmark;
  final String? area;
  final String? city;
  final String? state;
  final double? latitude;
  final double? longitude;
  final String? googleMapsUrl;
  final Map<String, dynamic> timings;
  final String? primaryCategory;
  final List<String> subCategories;
  final List<String> amenities;
  final Map<String, dynamic> parking;
  final String? logo;
  final String? coverPhoto;
  final List<String> images;
  final Map<String, dynamic> socialLinks;
  final bool isVerified;
  final String status; // PENDING | APPROVED | REJECTED
  final DateTime createdAt;
  final DateTime updatedAt;

  BusinessModel({
    required this.id,
    this.ownerId,
    required this.contactEmail,
    required this.isPasswordSet,
    required this.name,
    this.username,
    this.tagline,
    this.description,
    this.establishedYear,
    this.gstNumber,
    this.contactPerson,
    this.phone,
    this.email,
    this.websiteUrl,
    this.whatsappNumber,
    this.mobileNumbers = const [],
    this.landlineNumbers = const [],
    this.emails = const [],
    this.address,
    this.pincode,
    this.plotNo,
    this.buildingName,
    this.streetName,
    this.landmark,
    this.area,
    this.city,
    this.state,
    this.latitude,
    this.longitude,
    this.googleMapsUrl,
    this.timings = const {},
    this.primaryCategory,
    this.subCategories = const [],
    this.amenities = const [],
    this.parking = const {},
    this.logo,
    this.coverPhoto,
    this.images = const [],
    this.socialLinks = const {},
    required this.isVerified,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString(),
      contactEmail: json['contactEmail']?.toString() ?? '',
      isPasswordSet: json['isPasswordSet'] as bool? ?? false,
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString(),
      tagline: json['tagline']?.toString(),
      description: json['description']?.toString(),
      establishedYear: json['establishedYear'] is int
          ? json['establishedYear'] as int
          : int.tryParse(json['establishedYear']?.toString() ?? ''),
      gstNumber: json['gstNumber']?.toString(),
      contactPerson: json['contactPerson']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      websiteUrl: json['websiteUrl']?.toString(),
      whatsappNumber: json['whatsappNumber']?.toString(),
      mobileNumbers: _toStringList(json['mobileNumbers']),
      landlineNumbers: _toStringList(json['landlineNumbers']),
      emails: _toStringList(json['emails']),
      address: json['address']?.toString(),
      pincode: json['pincode']?.toString(),
      plotNo: json['plotNo']?.toString(),
      buildingName: json['buildingName']?.toString(),
      streetName: json['streetName']?.toString(),
      landmark: json['landmark']?.toString(),
      area: json['area']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      googleMapsUrl: json['googleMapsUrl']?.toString(),
      timings: json['timings'] is Map<String, dynamic>
          ? json['timings'] as Map<String, dynamic>
          : {},
      primaryCategory: json['primaryCategory']?.toString(),
      subCategories: _toStringList(json['subCategories']),
      amenities: _toStringList(json['amenities']),
      parking: json['parking'] is Map<String, dynamic>
          ? json['parking'] as Map<String, dynamic>
          : {},
      logo: json['logo']?.toString(),
      coverPhoto: json['coverPhoto']?.toString(),
      images: _toStringList(json['images']),
      socialLinks: json['socialLinks'] is Map<String, dynamic>
          ? json['socialLinks'] as Map<String, dynamic>
          : {},
      isVerified: json['isVerified'] as bool? ?? false,
      status: json['status']?.toString() ?? 'PENDING',
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  /// Converts to the domain's [ListedBusiness] (the subset the UI uses today).
  ListedBusiness toListedBusiness() {
    final parkingData = parking;
    return ListedBusiness(
      name: name,
      email: email ?? contactEmail,
      phone: phone ?? (mobileNumbers.isNotEmpty ? mobileNumbers.first : ''),
      category: primaryCategory ?? '',
      description: description ?? '',
      address: [address, buildingName, streetName].whereType<String>().join(', '),
      city: city ?? '',
      state: state ?? '',
      pincode: pincode ?? '',
      parkingAvailable: parkingData['parkingAvailable'] as bool? ?? false,
      parkingSlots: parkingData['parkingSlots'] as int?,
      valetParkingAvailable:
          parkingData['valetParkingAvailable'] as bool? ?? false,
      valetCapacity: parkingData['valetCapacity'] as int?,
      amenities: amenities,
      images: images,
      status: status,
    );
  }
}

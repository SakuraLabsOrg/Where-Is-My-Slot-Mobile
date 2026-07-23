import '../../../../core/network/network_result.dart';

class ListedBusiness {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String category;
  final String description;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;
  final double latitude;
  final double longitude;
  final bool parkingAvailable;
  final int? parkingSlots;
  final bool valetParkingAvailable;
  final int? valetCapacity;
  final List<String> amenities;
  final List<String> images;
  final String status; // 'PENDING', 'APPROVED', 'REJECTED'
  final String? coverPhoto;
  final String? logo;
  final bool isVerified;

  // Additional backend fields from Api-002.md
  final String? tagline;
  final int? establishedYear;
  final String? gstNumber;
  final String? contactPerson;
  final String? websiteUrl;
  final String? whatsappNumber;
  final String? plotNo;
  final String? buildingName;
  final String? streetName;
  final String? landmark;
  final String? area;
  final String? googleMapsUrl;
  final String? petPolicy;
  final List<String>? seating;
  final List<String>? paymentModes;
  final Map<String, dynamic>? timings;
  final String? businessRegistrationProof;
  final String? ownerIdProof;

  ListedBusiness({
    this.id = '',
    required this.name,
    required this.email,
    required this.phone,
    required this.category,
    required this.description,
    required this.address,
    required this.city,
    required this.state,
    this.country = 'India',
    required this.pincode,
    this.latitude = 12.9716,
    this.longitude = 77.5946,
    required this.parkingAvailable,
    this.parkingSlots,
    this.valetParkingAvailable = false,
    this.valetCapacity,
    required this.amenities,
    required this.images,
    this.status = 'APPROVED',
    this.coverPhoto,
    this.logo,
    this.isVerified = false,
    this.tagline,
    this.establishedYear,
    this.gstNumber,
    this.contactPerson,
    this.websiteUrl,
    this.whatsappNumber,
    this.plotNo,
    this.buildingName,
    this.streetName,
    this.landmark,
    this.area,
    this.googleMapsUrl,
    this.petPolicy,
    this.seating,
    this.paymentModes,
    this.timings,
    this.businessRegistrationProof,
    this.ownerIdProof,
  });

  ListedBusiness copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? category,
    String? description,
    String? address,
    String? city,
    String? state,
    String? country,
    String? pincode,
    double? latitude,
    double? longitude,
    bool? parkingAvailable,
    int? parkingSlots,
    bool? valetParkingAvailable,
    int? valetCapacity,
    List<String>? amenities,
    List<String>? images,
    String? status,
    String? coverPhoto,
    String? logo,
    bool? isVerified,
    String? tagline,
    int? establishedYear,
    String? gstNumber,
    String? contactPerson,
    String? websiteUrl,
    String? whatsappNumber,
    String? plotNo,
    String? buildingName,
    String? streetName,
    String? landmark,
    String? area,
    String? googleMapsUrl,
    String? petPolicy,
    List<String>? seating,
    List<String>? paymentModes,
    Map<String, dynamic>? timings,
    String? businessRegistrationProof,
    String? ownerIdProof,
  }) {
    return ListedBusiness(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      category: category ?? this.category,
      description: description ?? this.description,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      parkingAvailable: parkingAvailable ?? this.parkingAvailable,
      parkingSlots: parkingSlots ?? this.parkingSlots,
      valetParkingAvailable: valetParkingAvailable ?? this.valetParkingAvailable,
      valetCapacity: valetCapacity ?? this.valetCapacity,
      amenities: amenities ?? this.amenities,
      images: images ?? this.images,
      status: status ?? this.status,
      coverPhoto: coverPhoto ?? this.coverPhoto,
      logo: logo ?? this.logo,
      isVerified: isVerified ?? this.isVerified,
      tagline: tagline ?? this.tagline,
      establishedYear: establishedYear ?? this.establishedYear,
      gstNumber: gstNumber ?? this.gstNumber,
      contactPerson: contactPerson ?? this.contactPerson,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      plotNo: plotNo ?? this.plotNo,
      buildingName: buildingName ?? this.buildingName,
      streetName: streetName ?? this.streetName,
      landmark: landmark ?? this.landmark,
      area: area ?? this.area,
      googleMapsUrl: googleMapsUrl ?? this.googleMapsUrl,
      petPolicy: petPolicy ?? this.petPolicy,
      seating: seating ?? this.seating,
      paymentModes: paymentModes ?? this.paymentModes,
      timings: timings ?? this.timings,
      businessRegistrationProof: businessRegistrationProof ?? this.businessRegistrationProof,
      ownerIdProof: ownerIdProof ?? this.ownerIdProof,
    );
  }

  factory ListedBusiness.fromJson(Map<String, dynamic> json) {
    final parkingJson = json['parking'] as Map<String, dynamic>?;

    double parseLat() {
      if (json['latitude'] != null) return (json['latitude'] as num).toDouble();
      if (json['location'] is Map<String, dynamic>) {
        final locMap = json['location'] as Map<String, dynamic>;
        final coords = locMap['coordinates'];
        if (coords is List && coords.length >= 2) {
          return (coords[1] as num).toDouble();
        }
      }
      return 12.9716;
    }

    double parseLng() {
      if (json['longitude'] != null) return (json['longitude'] as num).toDouble();
      if (json['location'] is Map<String, dynamic>) {
        final locMap = json['location'] as Map<String, dynamic>;
        final coords = locMap['coordinates'];
        if (coords is List && coords.length >= 2) {
          return (coords[0] as num).toDouble();
        }
      }
      return 77.5946;
    }

    return ListedBusiness(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? json['contactEmail'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      category: json['primaryCategory'] as String? ?? json['category'] as String? ?? 'Food & Beverage',
      description: json['description'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      country: json['country'] as String? ?? 'India',
      pincode: json['pincode'] as String? ?? '',
      latitude: parseLat(),
      longitude: parseLng(),
      parkingAvailable: parkingJson?['parkingAvailable'] as bool? ?? (parkingJson?['available'] as bool? ?? false),
      parkingSlots: parkingJson?['parkingSlots'] as int? ?? (parkingJson?['slots'] as int?),
      valetParkingAvailable: parkingJson?['valetParkingAvailable'] as bool? ?? (parkingJson?['valet'] as bool? ?? false),
      valetCapacity: parkingJson?['valetCapacity'] as int?,
      amenities: (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      status: json['status'] as String? ?? 'PENDING',
      coverPhoto: json['coverPhoto']?.toString(),
      logo: json['logo']?.toString(),
      isVerified: json['isVerified'] as bool? ?? false,
      tagline: json['tagline'] as String?,
      establishedYear: json['establishedYear'] as int?,
      gstNumber: json['gstNumber'] as String?,
      contactPerson: json['contactPerson'] as String?,
      websiteUrl: json['websiteUrl'] as String?,
      whatsappNumber: json['whatsappNumber'] as String?,
      plotNo: json['plotNo'] as String?,
      buildingName: json['buildingName'] as String?,
      streetName: json['streetName'] as String?,
      landmark: json['landmark'] as String?,
      area: json['area'] as String?,
      googleMapsUrl: json['googleMapsUrl'] as String?,
      petPolicy: json['petPolicy'] as String?,
      seating: (json['seating'] as List?)?.map((e) => e.toString()).toList() ?? [],
      paymentModes: (json['paymentModes'] as List?)?.map((e) => e.toString()).toList() ?? [],
      timings: json['timings'] as Map<String, dynamic>?,
      businessRegistrationProof: json['businessRegistrationProof']?.toString(),
      ownerIdProof: json['ownerIdProof']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    String formatPhone(String raw) {
      final clean = raw.trim().replaceAll(RegExp(r'[^\d+]'), '');
      if (clean.isEmpty) return '';
      if (clean.startsWith('+')) return clean;
      if (clean.startsWith('91') && clean.length == 12) return '+$clean';
      if (clean.length == 10) return '+91$clean';
      return '+91$clean';
    }

    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': formatPhone(phone),
      'primaryCategory': category,
      'description': description,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
      'latitude': latitude,
      'longitude': longitude,
      'parking': {
        'available': parkingAvailable,
        'slots': parkingSlots,
        'valet': valetParkingAvailable,
        'valetCapacity': valetCapacity,
      },
      'amenities': amenities,
      'images': images,
      'status': status,
      'coverPhoto': coverPhoto,
      'logo': logo,
      'isVerified': isVerified,
      'tagline': tagline,
      'establishedYear': establishedYear,
      'gstNumber': gstNumber,
      'contactPerson': contactPerson,
      'websiteUrl': websiteUrl,
      'whatsappNumber': (whatsappNumber != null && whatsappNumber!.isNotEmpty) ? formatPhone(whatsappNumber!) : null,
      'plotNo': plotNo,
      'buildingName': buildingName,
      'streetName': streetName,
      'landmark': landmark,
      'area': area,
      'googleMapsUrl': googleMapsUrl,
      'petPolicy': petPolicy,
      'seating': seating,
      'paymentModes': paymentModes,
      'timings': timings,
      'businessRegistrationProof': businessRegistrationProof,
      'ownerIdProof': ownerIdProof,
    };
  }
}

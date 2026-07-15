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
  final String pincode;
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

  // New backend fields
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
    required this.pincode,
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
    String? pincode,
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
      pincode: pincode ?? this.pincode,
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
    );
  }

  factory ListedBusiness.fromJson(Map<String, dynamic> json) {
    final parkingJson = json['parking'] as Map<String, dynamic>?;
    return ListedBusiness(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      category: json['primaryCategory'] as String? ?? 'Food & Beverage',
      description: json['description'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      parkingAvailable: parkingJson?['parkingAvailable'] as bool? ?? false,
      parkingSlots: parkingJson?['parkingSlots'] as int?,
      valetParkingAvailable: parkingJson?['valetParkingAvailable'] as bool? ?? false,
      valetCapacity: parkingJson?['valetCapacity'] as int?,
      amenities: (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      status: json['status'] as String? ?? 'APPROVED',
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
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'primaryCategory': category,
      'description': description,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'parking': {
        'parkingAvailable': parkingAvailable,
        'parkingSlots': parkingSlots,
        'valetParkingAvailable': valetParkingAvailable,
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
      'whatsappNumber': whatsappNumber,
      'plotNo': plotNo,
      'buildingName': buildingName,
      'streetName': streetName,
      'landmark': landmark,
      'area': area,
      'googleMapsUrl': googleMapsUrl,
    };
  }
}

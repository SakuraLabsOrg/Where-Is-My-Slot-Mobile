

class ListedBusiness {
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

  ListedBusiness({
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
    this.status = 'APPROVED', // Default to APPROVED to let user explore merchant features
  });

  ListedBusiness copyWith({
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
  }) {
    return ListedBusiness(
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
    );
  }

  factory ListedBusiness.fromJson(Map<String, dynamic> json) {
    final parkingJson = json['parking'] as Map<String, dynamic>?;
    return ListedBusiness(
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
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
    };
  }
}



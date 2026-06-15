import 'package:flutter/material.dart';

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
  final String status; // 'Active', 'Pending Approval'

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
    this.status = 'Pending Approval',
  });
}

class BusinessRepository {
  BusinessRepository._internal();
  static final BusinessRepository instance = BusinessRepository._internal();

  final ValueNotifier<ListedBusiness?> businessProfileNotifier = ValueNotifier<ListedBusiness?>(null);
  final ValueNotifier<bool> isBusinessAccountNotifier = ValueNotifier<bool>(false);

  void setBusinessProfile(ListedBusiness business) {
    businessProfileNotifier.value = business;
  }

  void loadInitialBusinesses() {
    if (businessProfileNotifier.value == null) {
      businessProfileNotifier.value = ListedBusiness(
        name: 'The Grand Cafe',
        email: 'grandcafe@gmail.com',
        phone: '+91 98765 43210',
        category: 'Food & Beverage',
        description: 'Authentic brewed coffees & pastries.',
        address: '12, MG Road',
        city: 'Bengaluru',
        state: 'Karnataka',
        pincode: '560001',
        parkingAvailable: true,
        parkingSlots: 15,
        valetParkingAvailable: true,
        valetCapacity: 10,
        amenities: const ['WiFi', 'Air Conditioning', 'Card Payment'],
        images: const ['https://placehold.co/600x400/7C3AED/FFFFFF/png?text=The+Grand+Cafe'],
        status: 'Active',
      );
    }
  }
}

class OnboardingStateController {
  OnboardingStateController._internal();
  static final OnboardingStateController instance = OnboardingStateController._internal();

  // View only flag
  bool isViewOnly = false;

  // Step 1: Basics
  String name = '';
  String email = '';
  String phone = '';
  String category = 'Food & Beverage';
  String description = '';
  String password = '';

  // Step 2: Location
  String address = '';
  String city = '';
  String state = '';
  String pincode = '';

  // Step 3: Details
  bool parkingAvailable = false;
  int? parkingSlots;
  bool valetParkingAvailable = false;
  int? valetCapacity;
  List<String> amenities = [];

  // Step 4: Media
  List<String> images = [];

  void populateFromBusiness(dynamic business, {bool viewOnly = false}) {
    name = business.name;
    email = business.email;
    phone = business.phone;
    category = business.category;
    description = business.description;
    address = business.address;
    city = business.city;
    state = business.state;
    pincode = business.pincode;
    parkingAvailable = business.parkingAvailable;
    parkingSlots = business.parkingSlots;
    valetParkingAvailable = business.valetParkingAvailable;
    valetCapacity = business.valetCapacity;
    amenities = List<String>.from(business.amenities);
    images = List<String>.from(business.images);
    isViewOnly = viewOnly;
  }

  void clear() {
    isViewOnly = false;
    name = '';
    email = '';
    phone = '';
    category = 'Food & Beverage';
    description = '';
    password = '';
    address = '';
    city = '';
    state = '';
    pincode = '';
    parkingAvailable = false;
    parkingSlots = null;
    valetParkingAvailable = false;
    valetCapacity = null;
    amenities = [];
    images = [];
  }
}

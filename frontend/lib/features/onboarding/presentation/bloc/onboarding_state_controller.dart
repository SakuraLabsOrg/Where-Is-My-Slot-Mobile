class OnboardingStateController {
  OnboardingStateController._internal();
  static final OnboardingStateController instance = OnboardingStateController._internal();

  // Step 1: Basics
  String name = '';
  String email = '';
  String phone = '';
  String category = 'Food & Beverage';
  String description = '';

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

  void clear() {
    name = '';
    email = '';
    phone = '';
    category = 'Food & Beverage';
    description = '';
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

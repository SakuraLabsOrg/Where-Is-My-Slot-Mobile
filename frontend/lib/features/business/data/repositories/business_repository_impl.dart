import '../../../../core/network/network_result.dart';
import '../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../../domain/repositories/business_repository.dart';

class BusinessRepositoryImpl implements BusinessRepository {
  final List<ListedBusiness> _ownedBusinesses = [
    ListedBusiness(
      name: 'Slot Coffee House',
      email: 'coffee@slot.com',
      phone: '1234567890',
      category: 'Food & Beverage',
      description: 'Cozy coffee shop with live street views and parking updates.',
      address: '123 Brew Lane',
      city: 'San Francisco',
      state: 'CA',
      pincode: '94103',
      parkingAvailable: true,
      parkingSlots: 15,
      valetParkingAvailable: true,
      valetCapacity: 5,
      amenities: const ['WiFi', 'Outdoor Seating'],
      images: const ['https://images.unsplash.com/photo-1554118811-1e0d58224f24?q=80&w=600'],
    ),
    ListedBusiness(
      name: 'Downtown Slot Parking',
      email: 'parking@slot.com',
      phone: '0987654321',
      category: 'Retail & Services',
      description: 'Safe underground parking slots in downtown core.',
      address: '456 Garage St',
      city: 'San Francisco',
      state: 'CA',
      pincode: '94104',
      parkingAvailable: true,
      parkingSlots: 120,
      valetParkingAvailable: false,
      amenities: const ['24/7 Access', 'CCTV Security'],
      images: const ['https://images.unsplash.com/photo-1506015391300-4802dc74de2e?q=80&w=600'],
    ),
  ];

  @override
  Future<NetworkResult<List<ListedBusiness>>> fetchMyBusinesses() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return Success(List<ListedBusiness>.from(_ownedBusinesses));
  }

  @override
  Future<NetworkResult<ListedBusiness>> onboardBusiness(ListedBusiness business) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final created = business.copyWith(status: 'APPROVED');
    _ownedBusinesses.add(created);
    return Success(created);
  }

  @override
  Future<NetworkResult<ListedBusiness>> updateMyBusiness(ListedBusiness business) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final index = _ownedBusinesses.indexWhere((b) => b.email == business.email);
    if (index != -1) {
      _ownedBusinesses[index] = business;
    } else {
      _ownedBusinesses.add(business);
    }
    return Success(business);
  }
}

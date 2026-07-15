import '../../../../core/network/network_result.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

abstract class BusinessRepository {
  Future<NetworkResult<List<ListedBusiness>>> fetchMyBusinesses();
  Future<NetworkResult<ListedBusiness>> onboardBusiness(ListedBusiness business, String password);
  Future<NetworkResult<ListedBusiness>> updateMyBusiness(ListedBusiness business);
}

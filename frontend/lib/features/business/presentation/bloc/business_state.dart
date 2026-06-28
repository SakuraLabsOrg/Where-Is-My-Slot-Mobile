import 'package:equatable/equatable.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

enum BusinessStatus { initial, loading, success, failure }

class BusinessState extends Equatable {
  final List<ListedBusiness> ownedBusinesses;
  final ListedBusiness? activeBusiness;
  final BusinessStatus status;
  final bool isCreating;
  final bool isSwitching;
  final String? errorMessage;

  const BusinessState({
    this.ownedBusinesses = const [],
    this.activeBusiness,
    this.status = BusinessStatus.initial,
    this.isCreating = false,
    this.isSwitching = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
        ownedBusinesses,
        activeBusiness,
        status,
        isCreating,
        isSwitching,
        errorMessage,
      ];

  BusinessState copyWith({
    List<ListedBusiness>? ownedBusinesses,
    ListedBusiness? activeBusiness,
    BusinessStatus? status,
    bool? isCreating,
    bool? isSwitching,
    String? errorMessage,
  }) {
    return BusinessState(
      ownedBusinesses: ownedBusinesses ?? this.ownedBusinesses,
      activeBusiness: activeBusiness ?? this.activeBusiness,
      status: status ?? this.status,
      isCreating: isCreating ?? this.isCreating,
      isSwitching: isSwitching ?? this.isSwitching,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

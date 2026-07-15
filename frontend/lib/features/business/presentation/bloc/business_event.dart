import 'package:equatable/equatable.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

abstract class BusinessEvent extends Equatable {
  const BusinessEvent();

  @override
  List<Object?> get props => [];
}

class BusinessLoadRequested extends BusinessEvent {}

class BusinessOnboardRequested extends BusinessEvent {
  final ListedBusiness business;
  final String password;
  const BusinessOnboardRequested(this.business, this.password);

  @override
  List<Object?> get props => [business, password];
}

class BusinessSwitchRequested extends BusinessEvent {
  final ListedBusiness business;
  const BusinessSwitchRequested(this.business);

  @override
  List<Object?> get props => [business];
}

class BusinessUpdateRequested extends BusinessEvent {
  final ListedBusiness business;
  const BusinessUpdateRequested(this.business);

  @override
  List<Object?> get props => [business];
}

class BusinessClearRequested extends BusinessEvent {}

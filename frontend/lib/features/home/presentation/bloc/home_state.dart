import 'package:equatable/equatable.dart';
import '../../../flash_sales/domain/entities/flash_sale_entity.dart';
import '../../../onboarding/data/repositories/business_repository.dart';
import '../../../posts/domain/entities/post_entity.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<PostEntity> posts;
  final List<FlashDealEntity> flashDeals;
  final List<ListedBusiness> nearbyBusinesses;

  const HomeLoaded({
    this.posts = const [],
    this.flashDeals = const [],
    this.nearbyBusinesses = const [],
  });

  @override
  List<Object?> get props => [posts, flashDeals, nearbyBusinesses];
}

class HomeError extends HomeState {
  final String message;
  const HomeError({required this.message});

  @override
  List<Object?> get props => [message];
}

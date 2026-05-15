import 'package:equatable/equatable.dart';
import '../../domain/entities/offer_entity.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<OfferEntity> offers;

  const HomeLoaded({required this.offers});

  @override
  List<Object?> get props => [offers];
}

class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object?> get props => [message];
}

import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Load all home screen data: posts, flash deals, nearby businesses.
class LoadHomeData extends HomeEvent {}

/// Refresh only the posts feed.
class RefreshPosts extends HomeEvent {}

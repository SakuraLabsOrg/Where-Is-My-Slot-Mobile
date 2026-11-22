import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';

abstract class AppInitState extends Equatable {
  const AppInitState();

  @override
  List<Object?> get props => [];
}

class AppInitInitial extends AppInitState {}

class AppInitInProgress extends AppInitState {
  final String stepMessage;
  const AppInitInProgress(this.stepMessage);

  @override
  List<Object?> get props => [stepMessage];
}

class AppInitSuccess extends AppInitState {
  final bool isAuthenticated;
  final UserEntity? user;
  const AppInitSuccess({required this.isAuthenticated, this.user});

  @override
  List<Object?> get props => [isAuthenticated, user];
}

class AppInitFailure extends AppInitState {
  final String errorMessage;
  const AppInitFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

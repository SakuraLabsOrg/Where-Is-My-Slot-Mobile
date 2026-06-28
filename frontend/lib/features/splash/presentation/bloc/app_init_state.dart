import 'package:equatable/equatable.dart';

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
  const AppInitSuccess({required this.isAuthenticated});

  @override
  List<Object?> get props => [isAuthenticated];
}

class AppInitFailure extends AppInitState {
  final String errorMessage;
  const AppInitFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

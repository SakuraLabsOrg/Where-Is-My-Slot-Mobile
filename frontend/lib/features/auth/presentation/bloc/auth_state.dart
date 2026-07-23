import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthGuest extends AuthState {}

class AuthCheckingSession extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  final ListedBusiness? business;
  const AuthAuthenticated({required this.user, this.business});

  @override
  List<Object?> get props => [user, business];
}

class AuthUnauthenticated extends AuthState {}

class AuthSessionExpired extends AuthState {}

class AuthLogoutSuccess extends AuthState {}

class AuthPasswordSetSuccess extends AuthState {}

class AuthBusinessPending extends AuthState {
  final UserEntity user;
  final ListedBusiness business;
  const AuthBusinessPending({required this.user, required this.business});

  @override
  List<Object?> get props => [user, business];
}

class AuthBusinessApproved extends AuthState {
  final UserEntity user;
  final ListedBusiness business;
  const AuthBusinessApproved({required this.user, required this.business});

  @override
  List<Object?> get props => [user, business];
}

class AuthBusinessRejected extends AuthState {
  final UserEntity user;
  final String reason;
  const AuthBusinessRejected({required this.user, required this.reason});

  @override
  List<Object?> get props => [user, reason];
}

class AuthOtpSent extends AuthState {
  final String email;
  const AuthOtpSent(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthOtpVerified extends AuthState {
  final String email;
  const AuthOtpVerified(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

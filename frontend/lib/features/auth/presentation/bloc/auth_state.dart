import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthUnauthenticated extends AuthState {}

class AuthOtpSent extends AuthState {
  final String email;
  const AuthOtpSent(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthOtpVerified extends AuthState {
  /// The email that was verified — passed forward to the register screen.
  final String email;
  const AuthOtpVerified(this.email);

  @override
  List<Object?> get props => [email];
}

/// Emitted when a new user has successfully registered.
class AuthRegistered extends AuthState {
  final UserEntity user;
  const AuthRegistered(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthPasswordSetSuccess extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

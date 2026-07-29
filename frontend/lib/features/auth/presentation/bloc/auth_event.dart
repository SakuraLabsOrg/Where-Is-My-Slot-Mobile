import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckStatusRequested extends AuthEvent {}

class AuthSendOtpRequested extends AuthEvent {
  final String email;
  const AuthSendOtpRequested(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthVerifyOtpRequested extends AuthEvent {
  final String email;
  final String otp;
  const AuthVerifyOtpRequested({required this.email, required this.otp});

  @override
  List<Object?> get props => [email, otp];
}

class AuthSetPasswordRequested extends AuthEvent {
  final String newPassword;
  const AuthSetPasswordRequested(this.newPassword);

  @override
  List<Object?> get props => [newPassword];
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthBusinessLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthBusinessLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthBusinessRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String otp;

  const AuthBusinessRegisterRequested({
    required this.email,
    required this.password,
    required this.otp,
  });

  @override
  List<Object?> get props => [email, password, otp];
}

class AuthLogoutRequested extends AuthEvent {}

/// Fired when the user submits the registration form.
/// Requires a valid [otp] from a prior [AuthVerifyOtpRequested] call.
class AuthRegisterRequested extends AuthEvent {
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String password;
  final String otp;

  const AuthRegisterRequested({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.password,
    required this.otp,
  });

  @override
  List<Object?> get props =>
      [firstName, lastName, username, email, password, otp];
}


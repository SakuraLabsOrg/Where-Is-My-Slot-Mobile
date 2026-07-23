part of 'registration_bloc.dart';

abstract class RegistrationEvent extends Equatable {
  const RegistrationEvent();

  @override
  List<Object?> get props => [];
}

class RegistrationStepChanged extends RegistrationEvent {
  final int step;
  const RegistrationStepChanged(this.step);

  @override
  List<Object?> get props => [step];
}

class RegistrationEmailChanged extends RegistrationEvent {
  final String email;
  final bool isValid;
  const RegistrationEmailChanged(this.email, {required this.isValid});

  @override
  List<Object?> get props => [email, isValid];
}

class RegistrationOtpChanged extends RegistrationEvent {
  final String otp;
  final bool isValid;
  const RegistrationOtpChanged(this.otp, {required this.isValid});

  @override
  List<Object?> get props => [otp, isValid];
}

class RegistrationPasswordChanged extends RegistrationEvent {
  final String password;
  final bool isValid;
  const RegistrationPasswordChanged(this.password, {required this.isValid});

  @override
  List<Object?> get props => [password, isValid];
}

class RegistrationProfileDetailsChanged extends RegistrationEvent {
  final String firstName;
  final String lastName;
  final String username;
  final bool isUsernameValid;

  const RegistrationProfileDetailsChanged({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.isUsernameValid,
  });

  @override
  List<Object?> get props => [firstName, lastName, username, isUsernameValid];
}

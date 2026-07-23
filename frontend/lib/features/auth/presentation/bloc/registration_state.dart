part of 'registration_bloc.dart';

class RegistrationState extends Equatable {
  final int currentStep;
  final String email;
  final bool isEmailValid;
  final String otp;
  final bool isOtpValid;
  final String password;
  final bool isPasswordValid;
  final String firstName;
  final String lastName;
  final String username;
  final bool isUsernameValid;

  const RegistrationState({
    this.currentStep = 1,
    this.email = '',
    this.isEmailValid = false,
    this.otp = '',
    this.isOtpValid = false,
    this.password = '',
    this.isPasswordValid = false,
    this.firstName = '',
    this.lastName = '',
    this.username = '',
    this.isUsernameValid = false,
  });

  RegistrationState copyWith({
    int? currentStep,
    String? email,
    bool? isEmailValid,
    String? otp,
    bool? isOtpValid,
    String? password,
    bool? isPasswordValid,
    String? firstName,
    String? lastName,
    String? username,
    bool? isUsernameValid,
  }) {
    return RegistrationState(
      currentStep: currentStep ?? this.currentStep,
      email: email ?? this.email,
      isEmailValid: isEmailValid ?? this.isEmailValid,
      otp: otp ?? this.otp,
      isOtpValid: isOtpValid ?? this.isOtpValid,
      password: password ?? this.password,
      isPasswordValid: isPasswordValid ?? this.isPasswordValid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      isUsernameValid: isUsernameValid ?? this.isUsernameValid,
    );
  }

  @override
  List<Object?> get props => [
        currentStep,
        email,
        isEmailValid,
        otp,
        isOtpValid,
        password,
        isPasswordValid,
        firstName,
        lastName,
        username,
        isUsernameValid,
      ];
}

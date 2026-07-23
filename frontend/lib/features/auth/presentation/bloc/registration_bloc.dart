import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'registration_event.dart';
part 'registration_state.dart';

class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  RegistrationBloc() : super(const RegistrationState()) {
    on<RegistrationStepChanged>(_onStepChanged);
    on<RegistrationEmailChanged>(_onEmailChanged);
    on<RegistrationOtpChanged>(_onOtpChanged);
    on<RegistrationPasswordChanged>(_onPasswordChanged);
    on<RegistrationProfileDetailsChanged>(_onProfileDetailsChanged);
  }

  void _onStepChanged(RegistrationStepChanged event, Emitter<RegistrationState> emit) {
    emit(state.copyWith(currentStep: event.step));
  }

  void _onEmailChanged(RegistrationEmailChanged event, Emitter<RegistrationState> emit) {
    emit(state.copyWith(email: event.email, isEmailValid: event.isValid));
  }

  void _onOtpChanged(RegistrationOtpChanged event, Emitter<RegistrationState> emit) {
    emit(state.copyWith(otp: event.otp, isOtpValid: event.isValid));
  }

  void _onPasswordChanged(RegistrationPasswordChanged event, Emitter<RegistrationState> emit) {
    emit(state.copyWith(
      password: event.password,
      isPasswordValid: event.isValid,
    ));
  }

  void _onProfileDetailsChanged(RegistrationProfileDetailsChanged event, Emitter<RegistrationState> emit) {
    emit(state.copyWith(
      firstName: event.firstName,
      lastName: event.lastName,
      username: event.username,
      isUsernameValid: event.isUsernameValid,
    ));
  }
}

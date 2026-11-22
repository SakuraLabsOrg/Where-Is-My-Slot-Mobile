import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<AuthCheckStatusRequested>(_onCheckStatus);
    on<AuthSendOtpRequested>(_onSendOtp);
    on<AuthVerifyOtpRequested>(_onVerifyOtp);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthBusinessRegisterRequested>(_onBusinessRegister);
    on<AuthSetPasswordRequested>(_onSetPassword);
    on<AuthLoginRequested>(_onLogin);
    on<AuthBusinessLoginRequested>(_onBusinessLogin);
    on<AuthLogoutRequested>(_onLogout);
  }


  Future<void> _onCheckStatus(
    AuthCheckStatusRequested event,
    Emitter<AuthState> emit,
  ) async {
    final previousState = state;
    if (previousState is! AuthAuthenticated) {
      emit(AuthCheckingSession());
    }
    final loggedIn = await _authRepository.isLoggedIn();
    if (loggedIn) {
      final result = await _authRepository.getMe();
      if (result.isSuccess) {
        emit(AuthAuthenticated(user: result.dataOrThrow));
      } else if (result.error is UnauthorizedException) {
        await _authRepository.logout();
        emit(AuthGuest());
      } else {
        // Transient network/server error — preserve existing session & tokens
        if (previousState is AuthAuthenticated) {
          emit(previousState);
        } else {
          emit(AuthGuest());
        }
      }
    } else {
      emit(AuthGuest());
    }
  }

  Future<void> _onSendOtp(
    AuthSendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.sendOtp(event.email);
    if (result.isSuccess) {
      emit(AuthOtpSent(event.email));
    } else {
      emit(AuthFailure(result.error!.message));
    }
  }

  Future<void> _onVerifyOtp(
    AuthVerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.verifyOtp(
      email: event.email,
      otp: event.otp,
    );
    if (result.isSuccess) {
      emit(AuthOtpVerified(event.email));
    } else {
      emit(AuthFailure(result.error!.message));
    }
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.register(
      firstName: event.firstName,
      lastName: event.lastName,
      username: event.username,
      email: event.email,
      password: event.password,
      otp: event.otp,
    );
    if (result.isSuccess) {
      emit(AuthAuthenticated(user: result.dataOrThrow));
    } else {
      emit(AuthFailure(result.error!.message));
    }
  }

  Future<void> _onSetPassword(
    AuthSetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.setPassword(
        newPassword: event.newPassword);
    if (result.isSuccess) {
      emit(AuthUnauthenticated());
    } else {
      emit(AuthFailure(result.error!.message));
    }
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.login(
      email: event.email,
      password: event.password,
    );
    if (result.isSuccess) {
      emit(AuthAuthenticated(user: result.dataOrThrow));
    } else {
      emit(AuthFailure(result.error!.message));
    }
  }

  Future<void> _onBusinessRegister(
    AuthBusinessRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.businessRegister(
      email: event.email,
      password: event.password,
      otp: event.otp,
    );
    if (result.isSuccess) {
      emit(AuthAuthenticated(user: result.dataOrThrow));
    } else {
      emit(AuthFailure(result.error!.message));
    }
  }

  Future<void> _onBusinessLogin(
    AuthBusinessLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.businessLogin(
      email: event.email,
      password: event.password,
    );
    if (result.isSuccess) {
      emit(AuthAuthenticated(user: result.dataOrThrow));
    } else {
      emit(AuthFailure(result.error!.message));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await _authRepository.logout();
    emit(AuthLogoutSuccess());
  }
}


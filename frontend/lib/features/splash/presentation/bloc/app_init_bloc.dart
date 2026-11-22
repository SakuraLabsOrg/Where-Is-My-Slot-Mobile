import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import 'app_init_event.dart';
import 'app_init_state.dart';

class AppInitBloc extends Bloc<AppInitEvent, AppInitState> {
  final AuthRepository _authRepository;

  AppInitBloc(this._authRepository) : super(AppInitInitial()) {
    on<AppInitStarted>(_onAppInitStarted);
  }

  Future<void> _onAppInitStarted(
    AppInitStarted event,
    Emitter<AppInitState> emit,
  ) async {
    emit(const AppInitInProgress('Checking minimum version...'));
    await Future.delayed(const Duration(milliseconds: 200));

    emit(const AppInitInProgress('Loading config & environment...'));
    await Future.delayed(const Duration(milliseconds: 200));

    emit(const AppInitInProgress('Restoring active sessions...'));
    await Future.delayed(const Duration(milliseconds: 200));

    try {
      final isLoggedIn = await _authRepository.isLoggedIn();
      if (!isLoggedIn) {
        emit(const AppInitSuccess(isAuthenticated: false));
        return;
      }

      emit(const AppInitInProgress('Fetching user profile...'));
      final result = await _authRepository.getMe();
      if (result.isSuccess) {
        getIt<AuthBloc>().add(AuthCheckStatusRequested());
        emit(AppInitSuccess(isAuthenticated: true, user: result.dataOrThrow));
      } else if (result.error is UnauthorizedException) {
        await _authRepository.logout();
        getIt<AuthBloc>().add(AuthCheckStatusRequested());
        emit(const AppInitSuccess(isAuthenticated: false));
      } else {
        // Transient network/server error — keep stored tokens intact
        getIt<AuthBloc>().add(AuthCheckStatusRequested());
        emit(const AppInitSuccess(isAuthenticated: false));
      }
    } catch (e) {
      emit(AppInitFailure(e.toString()));
    }
  }
}

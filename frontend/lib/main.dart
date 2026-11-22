import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/constants/app_strings.dart';
import 'core/config/env_config.dart';
import 'core/di/dependency_injection.dart';
import 'core/storage/secure_storage_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/business/presentation/bloc/business_bloc.dart';
import 'features/business/presentation/bloc/business_event.dart';
import 'features/location/presentation/bloc/location_bloc.dart';
import 'features/location/presentation/bloc/location_event.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/home/presentation/bloc/home_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ---------------------------------------------------------------------------
  // 🌐 Environment Toggle
  //
  // Switch the [AppEnvironment] value below to change which backend is used:
  //   • AppEnvironment.development → https://api.whereslot.shamveelp.xyz/api/v1  ✅ (active)
  //   • AppEnvironment.staging     → https://staging-api.whereismyslot.com/api/v1 (placeholder)
  //   • AppEnvironment.production  → https://api.whereismyslot.com/api/v1         🚧 (not ready)
  // ---------------------------------------------------------------------------
  EnvConfig.initialize(AppEnvironment.development);

  
  // Setup Dependency Injection
  await setupDependencyInjection();

  // Clear keychain cached items on fresh installation
  await getIt<SecureStorageService>().checkFirstRun();

  // Load Saved Theme Preference from SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final themeStr = prefs.getString('theme_mode');
  if (themeStr == 'dark') {
    OfferSocialApp.themeNotifier.value = ThemeMode.dark;
  } else if (themeStr == 'light') {
    OfferSocialApp.themeNotifier.value = ThemeMode.light;
  } else {
    OfferSocialApp.themeNotifier.value = ThemeMode.system;
  }

  // Register listener to persist theme mode changes automatically
  OfferSocialApp.themeNotifier.addListener(() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('theme_mode', OfferSocialApp.themeNotifier.value.name);
  });

  runApp(const OfferSocialApp());
}

class OfferSocialApp extends StatelessWidget {
  const OfferSocialApp({super.key});

  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, _) {
        return ResponsiveSizer(
          builder: (context, orientation, screenType) {
            return MultiBlocProvider(
              providers: [
                // Global AuthBloc — singleton; all screens react to login/logout
                BlocProvider<AuthBloc>.value(
                  value: getIt<AuthBloc>()..add(AuthCheckStatusRequested()),
                ),
                // Global BusinessBloc — singleton; loaded when auth succeeds
                BlocProvider<BusinessBloc>.value(
                  value: getIt<BusinessBloc>(),
                ),
                // Global LocationBloc
                BlocProvider<LocationBloc>(
                  create: (context) => getIt<LocationBloc>()..add(CheckLocationPermissionStarted()),
                ),
                // Global HomeBloc
                BlocProvider<HomeBloc>(
                  create: (context) => getIt<HomeBloc>()..add(LoadHomeData()),
                ),
              ],
              child: BlocListener<AuthBloc, AuthState>(
                listener: (context, authState) {
                  if (authState is AuthAuthenticated) {
                    context.read<BusinessBloc>().add(BusinessLoadRequested());
                  } else if (authState is AuthUnauthenticated ||
                      authState is AuthLogoutSuccess ||
                      authState is AuthGuest) {
                    context.read<BusinessBloc>().add(BusinessClearRequested());
                  }
                },
                child: MaterialApp.router(
                  title: AppStrings.appName,
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: currentMode,
                  routerConfig: AppRouter.router,
                ),
              ),
            );
          },
        );
      },
    );
  }
}


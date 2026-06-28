import 'package:get_it/get_it.dart';
import '../storage/secure_storage_service.dart';
import '../network/dio_client.dart';
import '../network/api_client.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/business/data/repositories/offer_repository.dart';

import '../../features/business/domain/repositories/business_repository.dart';
import '../../features/business/data/repositories/business_repository_impl.dart';
import '../../features/business/presentation/bloc/business_bloc.dart';
import '../../features/splash/presentation/bloc/app_init_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // Storage
  getIt.registerLazySingleton<SecureStorageService>(() => SecureStorageService());

  // Dio Client & Custom Api Client
  getIt.registerLazySingleton(() => DioClient(getIt<SecureStorageService>()).build());
  getIt.registerLazySingleton(() => ApiClient(getIt()));

  // Auth Feature
  getIt.registerLazySingleton(() => AuthRemoteDataSource(getIt<ApiClient>()));
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<SecureStorageService>()),
  );
  getIt.registerFactory(() => AuthBloc(getIt<AuthRepository>()));

  // Business Feature
  getIt.registerLazySingleton<BusinessRepository>(() => BusinessRepositoryImpl());
  getIt.registerFactory(() => BusinessBloc(getIt<BusinessRepository>()));
  getIt.registerFactory(() => AppInitBloc(getIt<AuthRepository>()));

  // Offers Feature (Backend-Ready Repository Contract)
  getIt.registerLazySingleton<OfferRepository>(() => MockOfferRepositoryImpl());
}

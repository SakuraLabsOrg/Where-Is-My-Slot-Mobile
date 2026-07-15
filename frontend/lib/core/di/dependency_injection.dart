import 'package:get_it/get_it.dart';
import '../storage/secure_storage_service.dart';
import '../network/dio_client.dart';
import '../network/api_client.dart';
import '../services/location_service.dart';

// Auth Feature
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Business Feature
import '../../features/business/data/datasources/business_remote_datasource.dart';
import '../../features/business/data/repositories/business_repository_impl.dart';
import '../../features/business/data/repositories/offer_repository.dart';
import '../../features/business/domain/repositories/business_repository.dart';
import '../../features/business/presentation/bloc/business_bloc.dart';

// Splash Feature
import '../../features/splash/presentation/bloc/app_init_bloc.dart';

// Location Feature
import '../../features/location/data/datasources/location_remote_datasource.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/presentation/bloc/location_bloc.dart';

// Stories Feature
import '../../features/stories/domain/repositories/story_repository.dart';
import '../../features/stories/data/repositories/story_repository_impl.dart';
import '../../features/stories/presentation/bloc/stories_bloc.dart';

// Parking Feature
import '../../features/parking/domain/repositories/parking_repository.dart';
import '../../features/parking/data/repositories/parking_repository_impl.dart';
import '../../features/parking/presentation/bloc/parking_bloc.dart';

// Posts Feature
import '../../features/posts/data/datasources/posts_remote_datasource.dart';

// Flash Deals Feature
import '../../features/flash_sales/data/datasources/flash_deals_remote_datasource.dart';

// Home Feature
import '../../features/home/presentation/bloc/home_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<SecureStorageService>(() => SecureStorageService());

  // ---------------------------------------------------------------------------
  // Location Service (GPS)
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<LocationService>(() => LocationService());

  // ---------------------------------------------------------------------------
  // Dio Client & ApiClient
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton(
      () => DioClient(getIt<SecureStorageService>()).build());
  getIt.registerLazySingleton(() => ApiClient(getIt()));

  // ---------------------------------------------------------------------------
  // Remote DataSources
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton(() => AuthRemoteDataSource(getIt<ApiClient>()));
  getIt.registerLazySingleton(
      () => BusinessRemoteDataSource(getIt<ApiClient>()));
  getIt.registerLazySingleton(
      () => PostsRemoteDataSource(getIt<ApiClient>()));
  getIt.registerLazySingleton(
      () => FlashDealsRemoteDataSource(getIt<ApiClient>()));
  getIt.registerLazySingleton(
      () => LocationRemoteDataSource(getIt<ApiClient>()));

  // ---------------------------------------------------------------------------
  // Auth Feature
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthRemoteDataSource>(),
      getIt<SecureStorageService>(),
    ),
  );
  getIt.registerLazySingleton(() => AuthBloc(getIt<AuthRepository>()));

  // ---------------------------------------------------------------------------
  // Business Feature
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<BusinessRepository>(
    () => BusinessRepositoryImpl(getIt<BusinessRemoteDataSource>()),
  );
  getIt.registerLazySingleton(() => BusinessBloc(getIt<BusinessRepository>()));
  getIt.registerFactory(() => AppInitBloc(getIt<AuthRepository>()));

  // Offers Feature (still mock — backend endpoint not fully mapped yet)
  getIt.registerLazySingleton<OfferRepository>(() => MockOfferRepositoryImpl());

  // ---------------------------------------------------------------------------
  // Location Feature
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(getIt<LocationService>()),
  );
  getIt.registerFactory(() => LocationBloc(getIt<LocationRepository>()));

  // ---------------------------------------------------------------------------
  // Stories Feature
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<StoryRepository>(() => StoryRepositoryImpl());
  getIt.registerFactory(() => StoriesBloc(getIt<StoryRepository>()));

  // ---------------------------------------------------------------------------
  // Parking Feature
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<ParkingRepository>(() => ParkingRepositoryImpl());
  getIt.registerFactory(() => ParkingBloc(getIt<ParkingRepository>()));

  // ---------------------------------------------------------------------------
  // Home Feature
  // ---------------------------------------------------------------------------
  getIt.registerFactory<HomeBloc>(() => HomeBloc(
        postsSource: getIt<PostsRemoteDataSource>(),
        flashDealsSource: getIt<FlashDealsRemoteDataSource>(),
        businessSource: getIt<BusinessRemoteDataSource>(),
      ));
}


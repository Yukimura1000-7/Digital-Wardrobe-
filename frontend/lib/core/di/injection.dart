import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../api/dio_client.dart';
import '../auth/auth_state_notifier.dart';
import '../l10n/locale_cubit.dart';
import '../theme/theme_cubit.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/wardrobe/data/datasources/wardrobe_remote_datasource.dart';
import '../../features/wardrobe/data/repositories/wardrobe_repository_impl.dart';
import '../../features/wardrobe/domain/repositories/wardrobe_repository.dart';
import '../../features/wardrobe/presentation/bloc/wardrobe_bloc.dart';
import '../../features/outfits/data/datasources/outfits_remote_datasource.dart';
import '../../features/outfits/data/repositories/outfits_repository_impl.dart';
import '../../features/outfits/domain/repositories/outfits_repository.dart';
import '../../features/outfits/presentation/bloc/outfit_history_bloc.dart';
import '../../features/outfits/presentation/bloc/recommendation_bloc.dart';
import '../../features/weather/data/datasources/weather_remote_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/repositories/weather_repository.dart';
import '../../features/weather/presentation/cubit/weather_cubit.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Hive
  await Hive.initFlutter();
  final settingsBox = await Hive.openBox('settings');
  getIt.registerLazySingleton<Box>(() => settingsBox);

  // Core
  getIt.registerLazySingleton<AuthStateNotifier>(() => AuthStateNotifier());
  getIt.registerLazySingleton<DioClient>(() => DioClient(getIt<Box>(), getIt<AuthStateNotifier>()));

  // Settings cubits
  getIt.registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt<Box>()));
  getIt.registerLazySingleton<LocaleCubit>(() => LocaleCubit(getIt<Box>()));

  // Auth
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt(), getIt<Box>(), getIt()),
  );
  getIt.registerFactory(() => AuthBloc(getIt()));

  // Wardrobe
  getIt.registerLazySingleton<WardrobeRemoteDataSource>(
    () => WardrobeRemoteDataSource(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<WardrobeRepository>(
    () => WardrobeRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => WardrobeBloc(getIt()));

  // Outfits
  getIt.registerLazySingleton<OutfitsRemoteDataSource>(
    () => OutfitsRemoteDataSource(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<OutfitsRepository>(
    () => OutfitsRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => RecommendationBloc(getIt()));
  getIt.registerFactory(() => OutfitHistoryBloc(getIt()));

  // Weather
  getIt.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSource(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => WeatherCubit(getIt()));

  // Profile
  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSource(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => ProfileBloc(getIt()));
}

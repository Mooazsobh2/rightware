import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/shops/data/datasources/shops_remote_data_source.dart';
import '../../features/shops/data/repositories/shops_repository_impl.dart';
import '../../features/shops/domain/repositories/shops_repository.dart';
import '../../features/shops/domain/usecases/get_shops.dart';
import '../config/app_config.dart';
import '../network/dio_client.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator(AppConfig config) async {
  if (sl.isRegistered<AppConfig>()) return;

  sl.registerSingleton<AppConfig>(config);

  sl.registerLazySingleton<Dio>(() => createDio(config));

  sl.registerLazySingleton<ShopsRemoteDataSource>(
    () => ShopsRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<ShopsRepository>(
    () => ShopsRepositoryImpl(remote: sl()),
  );

  sl.registerLazySingleton<GetShops>(() => GetShops(sl()));
}


import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:daya_light/core/config/app_config.dart';
import 'package:daya_light/core/config/server_config_service.dart';
import 'package:daya_light/core/database/app_database.dart';
import 'package:daya_light/core/network/dio_client.dart';
import 'package:daya_light/core/storage/secure_token_storage.dart';
import 'package:daya_light/features/alerts/data/alerts_repository.dart';
import 'package:daya_light/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:daya_light/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:daya_light/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:daya_light/features/authentication/domain/repositories/auth_repository.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/bulk_verification/presentation/cubit/bulk_verification_cubit.dart';
import 'package:daya_light/features/dashboard/data/dashboard_repository.dart';
import 'package:daya_light/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daya_light/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:daya_light/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:daya_light/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:daya_light/features/inventory/presentation/cubit/inventory_search_cubit.dart';
import 'package:daya_light/features/reports/data/reports_repository.dart';
import 'package:daya_light/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:daya_light/features/rfid/data/repositories/mock_rfid_reader_repository.dart';
import 'package:daya_light/features/rfid/data/repositories/uhr2_rfid_reader_repository.dart';
import 'package:daya_light/features/rfid/domain/repositories/rfid_reader_repository.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/single_scan/presentation/cubit/single_scan_cubit.dart';
import 'package:daya_light/features/stock_management/data/repositories/offline_sync_repository.dart';
import 'package:daya_light/features/stock_management/presentation/cubit/offline_sync_cubit.dart';
import 'package:daya_light/features/stock_management/presentation/cubit/stock_management_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<SharedPreferences>()) return;

  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  final serverConfigService = ServerConfigService(prefs);
  sl.registerSingleton<ServerConfigService>(serverConfigService);

  final appConfig = AppConfig.fromEnvironment(
    overrideBaseUrl: serverConfigService.getBaseUrl(),
  );
  sl.registerSingleton<AppConfig>(appConfig);

  sl.registerLazySingleton<SecureTokenStorage>(() => SecureTokenStorage());
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      serverConfigService: sl<ServerConfigService>(),
      tokenStorage: sl<SecureTokenStorage>(),
      onUnauthorized: () {
        if (sl.isRegistered<AuthCubit>()) {
          sl<AuthCubit>().handleSessionExpired();
        }
      },
      isDebug: sl<AppConfig>().isDebug,
    ),
  );

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(sl<DioClient>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      tokenStorage: sl<SecureTokenStorage>(),
    ),
  );
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl<AuthRepository>()));

  // Inventory
  sl.registerLazySingleton<InventoryRemoteDataSource>(
    () => InventoryRemoteDataSource(sl<DioClient>()),
  );
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryImpl(sl<InventoryRemoteDataSource>()),
  );

  // Offline Sync
  sl.registerLazySingleton<OfflineSyncRepository>(
    () => OfflineSyncRepository(
      database: sl<AppDatabase>(),
      inventoryRepository: sl<InventoryRepository>(),
    ),
  );
  sl.registerLazySingleton<OfflineSyncCubit>(
    () => OfflineSyncCubit(
      syncRepository: sl<OfflineSyncRepository>(),
      connectivity: sl<Connectivity>(),
    ),
  );

  // RFID Hardware Integration (real UHR2 by default; mock only when explicitly enabled)
  sl.registerLazySingleton<RfidReaderRepository>(
    () => sl<AppConfig>().useMockRfid
        ? MockRfidReaderRepository()
        : Uhr2RfidReaderRepository(),
  );
  sl.registerLazySingleton<RfidCubit>(
    () => RfidCubit(sl<RfidReaderRepository>()),
  );

  // Dashboard, Reports, Alerts
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepository(sl<DioClient>()),
  );
  sl.registerLazySingleton<ReportsRepository>(
    () => ReportsRepository(sl<DioClient>()),
  );
  sl.registerLazySingleton<AlertsRepository>(
    () => AlertsRepository(sl<DioClient>()),
  );
  sl.registerLazySingleton<AlertsCubit>(
    () => AlertsCubit(sl<AlertsRepository>()),
  );

  // Feature Cubits (factories so each screen gets clean state)
  sl.registerFactory<DashboardCubit>(
    () => DashboardCubit(sl<DashboardRepository>()),
  );
  sl.registerFactory<SingleScanCubit>(
    () => SingleScanCubit(
      inventoryRepository: sl<InventoryRepository>(),
      rfidCubit: sl<RfidCubit>(),
    ),
  );
  sl.registerFactory<BulkVerificationCubit>(
    () => BulkVerificationCubit(
      inventoryRepository: sl<InventoryRepository>(),
      rfidCubit: sl<RfidCubit>(),
    ),
  );
  sl.registerFactory<StockManagementCubit>(
    () => StockManagementCubit(
      inventoryRepository: sl<InventoryRepository>(),
      offlineSyncRepository: sl<OfflineSyncRepository>(),
      rfidCubit: sl<RfidCubit>(),
    ),
  );
  sl.registerFactory<InventorySearchCubit>(
    () => InventorySearchCubit(sl<InventoryRepository>()),
  );
  sl.registerFactory<ReportsCubit>(
    () => ReportsCubit(sl<ReportsRepository>()),
  );
}

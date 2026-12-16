import 'package:bloc_test/bloc_test.dart';
import 'package:daya_light/core/database/app_database.dart';
import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/utils/app_logger.dart';
import 'package:daya_light/core/utils/epc_utils.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/authentication/domain/entities/user_entity.dart';
import 'package:daya_light/features/authentication/domain/repositories/auth_repository.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_state.dart';
import 'package:daya_light/features/bulk_verification/presentation/cubit/bulk_verification_cubit.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:daya_light/features/rfid/data/repositories/mock_rfid_reader_repository.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/single_scan/presentation/cubit/single_scan_cubit.dart';
import 'package:daya_light/features/stock_management/data/repositories/offline_sync_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockInventoryRepository extends Mock implements InventoryRepository {}

void main() {
  const sampleUser = UserEntity(
    id: 2,
    username: 'operator',
    fullName: 'Ravi Sharma',
    role: 'USER',
    location: 'Main Warehouse',
    active: true,
    permissions: {'SCAN_READ', 'UPDATE_STATUS'},
  );

  const sampleItem = InventoryItemEntity(
    id: 1,
    epc: 'E28011700000020F1A2B0001',
    productName: 'LED Panel Light 18W',
    modelNo: 'LP-18W-CW',
    price: 1450.0,
    category: 'Lighting',
    location: 'Main Warehouse',
    rackId: 'R01-A1',
    status: 'IN',
  );

  group('EpcUtils', () {
    test('normalizes lowercase and removes whitespace', () {
      expect(
        EpcUtils.normalize(' e280 1170\t0000020f1a2b0001 '),
        'E28011700000020F1A2B0001',
      );
    });

    test('validates even-length hexadecimal EPC strings', () {
      expect(EpcUtils.isValid('E28011700000020F1A2B0001'), isTrue);
      expect(EpcUtils.isValid(''), isFalse);
      expect(EpcUtils.isValid('ABC'), isFalse); // odd length
      expect(EpcUtils.isValid('ZZZZ'), isFalse); // non-hex
    });

    test('deduplicates preserving order and dropping invalid entries', () {
      final result = EpcUtils.deduplicate([
        'e28011700000020f1a2b0001',
        'E280 1170 0000 020F 1A2B 0001',
        'INVALID',
        'e28011700000020f1a2b0002',
      ]);
      expect(result, [
        'E28011700000020F1A2B0001',
        'E28011700000020F1A2B0002',
      ]);
    });
  });

  group('LocalDateTimeUtils', () {
    test('formats local ISO-8601 without Z or timezone offset', () {
      final formatted = LocalDateTimeUtils.toApiString(
        DateTime(2026, 12, 9, 14, 30, 5),
      );
      expect(formatted, '2026-12-09T14:30:05');
      expect(formatted.contains('Z'), isFalse);
      expect(formatted.contains('+'), isFalse);
    });
  });

  group('AppLogger.redact', () {
    test('redacts sensitive keys in nested maps', () {
      final redacted = AppLogger.redact({
        'username': 'operator',
        'password': 'secret',
        'token': 'jwt-value',
      }) as Map;
      expect(redacted['username'], 'operator');
      expect(redacted['password'], '***REDACTED***');
      expect(redacted['token'], '***REDACTED***');
    });
  });

  group('AuthCubit', () {
    late _MockAuthRepository authRepo;

    setUp(() {
      authRepo = _MockAuthRepository();
    });

    blocTest<AuthCubit, AuthState>(
      'emits AuthLoading then AuthAuthenticated on valid login',
      build: () {
        when(() => authRepo.login(username: 'operator', password: 'pw'))
            .thenAnswer((_) async => sampleUser);
        return AuthCubit(authRepo);
      },
      act: (cubit) => cubit.login(username: 'operator', password: 'pw'),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(sampleUser),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits AuthLoading then AuthFailure on invalid credentials',
      build: () {
        when(() => authRepo.login(username: 'operator', password: 'bad'))
            .thenThrow(const UnauthorizedException(message: 'Invalid username or password'));
        return AuthCubit(authRepo);
      },
      act: (cubit) => cubit.login(username: 'operator', password: 'bad'),
      expect: () => [
        const AuthLoading(),
        const AuthFailure('Invalid username or password'),
      ],
    );
  });

  group('SingleScanCubit', () {
    late _MockInventoryRepository inventoryRepo;
    late MockRfidReaderRepository mockReader;
    late RfidCubit rfidCubit;

    setUp(() {
      inventoryRepo = _MockInventoryRepository();
      mockReader = MockRfidReaderRepository(sampleEpcs: const []);
      rfidCubit = RfidCubit(mockReader);
    });

    tearDown(() async {
      await rfidCubit.close();
      await mockReader.dispose();
    });

    test('ignores UNKNOWN tags and deduplicates repeated EPC reads', () async {
      when(
        () => inventoryRepo.logSingleScan(
          epc: 'E28011700000020F1A2B0001',
          location: any(named: 'location'),
          scannedAt: any(named: 'scannedAt'),
        ),
      ).thenAnswer(
        (_) async => const ScanLogResultEntity(
          reportId: 10,
          epc: 'E28011700000020F1A2B0001',
          category: 'FOUND',
          item: sampleItem,
        ),
      );
      when(
        () => inventoryRepo.logSingleScan(
          epc: 'E200FFFF00000000000000AA',
          location: any(named: 'location'),
          scannedAt: any(named: 'scannedAt'),
        ),
      ).thenAnswer(
        (_) async => const ScanLogResultEntity(
          reportId: 11,
          epc: 'E200FFFF00000000000000AA',
          category: 'UNKNOWN',
          item: null,
        ),
      );

      final cubit = SingleScanCubit(
        inventoryRepository: inventoryRepo,
        rfidCubit: rfidCubit,
      );

      await cubit.processManualOrReadEpc('e280 1170 0000 020f 1a2b 0001');
      await cubit.processManualOrReadEpc('E28011700000020F1A2B0001'); // duplicate
      await cubit.processManualOrReadEpc('E200FFFF00000000000000AA'); // unknown

      expect(cubit.state.results.length, 1);
      expect(cubit.state.results.first.epc, 'E28011700000020F1A2B0001');
      verify(
        () => inventoryRepo.logSingleScan(
          epc: 'E28011700000020F1A2B0001',
          location: any(named: 'location'),
          scannedAt: any(named: 'scannedAt'),
        ),
      ).called(1);

      await cubit.close();
    });
  });

  group('BulkVerificationCubit', () {
    test('collects only unique normalized valid EPCs', () async {
      final inventoryRepo = _MockInventoryRepository();
      final mockReader = MockRfidReaderRepository(sampleEpcs: const []);
      final rfidCubit = RfidCubit(mockReader);

      final cubit = BulkVerificationCubit(
        inventoryRepository: inventoryRepo,
        rfidCubit: rfidCubit,
      );

      cubit.addEpc('e28011700000020f1a2b0001');
      cubit.addEpc('E280 1170 0000 020F 1A2B 0001');
      cubit.addEpc('BAD_EPC');
      cubit.addEpc('E28011700000020F1A2B0002');

      expect(cubit.state.collectedEpcs, [
        'E28011700000020F1A2B0001',
        'E28011700000020F1A2B0002',
      ]);

      await cubit.close();
      await rfidCubit.close();
      await mockReader.dispose();
    });
  });

  group('OfflineSyncRepository', () {
    late AppDatabase db;
    late _MockInventoryRepository inventoryRepo;
    late OfflineSyncRepository syncRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      inventoryRepo = _MockInventoryRepository();
      syncRepo = OfflineSyncRepository(
        database: db,
        inventoryRepository: inventoryRepo,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('partial success removes only succeeded events and retains failures',
        () async {
      await syncRepo.enqueueEvent(
        epc: 'E28011700000020F1A2B0001',
        status: 'OUT',
        scannedAt: '2026-12-09T14:30:00',
        notes: 'Issued',
      );
      await syncRepo.enqueueEvent(
        epc: 'E28011700000020F1A2B9999',
        status: 'MISSING',
        scannedAt: '2026-12-09T14:31:00',
      );

      when(() => inventoryRepo.syncEvents(any())).thenAnswer(
        (_) async => const SyncBatchResultEntity(
          totalEvents: 2,
          succeeded: 1,
          failed: 1,
          results: [
            SyncEventResultEntity(
              epc: 'E28011700000020F1A2B0001',
              success: true,
              item: sampleItem,
            ),
            SyncEventResultEntity(
              epc: 'E28011700000020F1A2B9999',
              success: false,
              message: 'No inventory item found for this EPC',
            ),
          ],
        ),
      );

      final summary = await syncRepo.syncPendingEvents();
      expect(summary.totalAttempted, 2);
      expect(summary.succeeded, 1);
      expect(summary.failed, 1);
      expect(summary.isPartialSuccess, isTrue);

      final remaining = await syncRepo.getPendingEvents();
      expect(remaining.length, 1);
      expect(remaining.first.epc, 'E28011700000020F1A2B9999');
      expect(remaining.first.syncState, 'failed');
      expect(
        remaining.first.errorMessage,
        'No inventory item found for this EPC',
      );
    });
  });
}

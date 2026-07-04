import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network/api_client.dart';
import 'storage/token_storage.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/menu/data/menu_repository.dart';
import '../features/shift/data/shift_repository.dart';
import '../features/pos/data/order_repository.dart';
import '../features/reports/data/report_repository.dart';

final tokenStorageProvider = Provider((ref) => TokenStorage());

final apiClientProvider = Provider((ref) => ApiClient(ref.watch(tokenStorageProvider)));

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(apiClientProvider), ref.watch(tokenStorageProvider)),
);

final menuRepositoryProvider = Provider((ref) => MenuRepository(ref.watch(apiClientProvider)));

final shiftRepositoryProvider = Provider((ref) => ShiftRepository(ref.watch(apiClientProvider)));

final orderRepositoryProvider = Provider((ref) => OrderRepository(ref.watch(apiClientProvider)));

final reportRepositoryProvider = Provider((ref) => ReportRepository(ref.watch(apiClientProvider)));

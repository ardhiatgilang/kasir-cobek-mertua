import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network/api_client.dart';
import 'storage/printer_prefs_storage.dart';
import 'storage/token_storage.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/expenses/data/expense_repository.dart';
import '../features/ingredients/data/ingredient_repository.dart';
import '../features/menu/data/menu_repository.dart';
import '../features/settings/data/branch_repository.dart';
import '../features/shift/data/shift_repository.dart';
import '../features/pos/data/order_repository.dart';
import '../features/reports/data/report_repository.dart';
import '../features/user_management/data/user_repository.dart';

final tokenStorageProvider = Provider((ref) => TokenStorage());

final printerPrefsStorageProvider = Provider((ref) => PrinterPrefsStorage());

final apiClientProvider = Provider((ref) => ApiClient(ref.watch(tokenStorageProvider)));

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(apiClientProvider), ref.watch(tokenStorageProvider)),
);

final menuRepositoryProvider = Provider((ref) => MenuRepository(ref.watch(apiClientProvider)));

final shiftRepositoryProvider = Provider((ref) => ShiftRepository(ref.watch(apiClientProvider)));

final orderRepositoryProvider = Provider((ref) => OrderRepository(ref.watch(apiClientProvider)));

final reportRepositoryProvider = Provider((ref) => ReportRepository(ref.watch(apiClientProvider)));

final userRepositoryProvider = Provider((ref) => UserRepository(ref.watch(apiClientProvider)));

final expenseRepositoryProvider = Provider((ref) => ExpenseRepository(ref.watch(apiClientProvider)));

final branchRepositoryProvider = Provider((ref) => BranchRepository(ref.watch(apiClientProvider)));

final ingredientRepositoryProvider = Provider((ref) => IngredientRepository(ref.watch(apiClientProvider)));

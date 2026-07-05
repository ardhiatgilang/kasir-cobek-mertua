import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

final categoriesManagementProvider =
    FutureProvider.autoDispose((ref) => ref.watch(menuRepositoryProvider).categories());

final menusManagementProvider =
    FutureProvider.autoDispose((ref) => ref.watch(menuRepositoryProvider).menus());

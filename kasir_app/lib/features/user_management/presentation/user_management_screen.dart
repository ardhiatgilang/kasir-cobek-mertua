import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'user_form_dialog.dart';

final userListProvider = FutureProvider.autoDispose((ref) => ref.watch(userRepositoryProvider).list());

class UserManagementScreen extends ConsumerWidget {
  const UserManagementScreen({super.key});

  Future<void> _addUser(BuildContext context, WidgetRef ref) async {
    final result = await showUserFormDialog(context);
    if (result == null) return;

    try {
      await ref.read(userRepositoryProvider).create(
            name: result.name,
            username: result.username,
            password: result.password,
            role: 'kasir',
            phone: result.phone,
          );
      ref.invalidate(userListProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _toggleStatus(BuildContext context, WidgetRef ref, int userId, bool newValue) async {
    try {
      await ref.read(userRepositoryProvider).updateStatus(userId, newValue);
      ref.invalidate(userListProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(userListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Akun Kasir')),
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat akun: $e')),
        data: (users) {
          final kasirUsers = users.where((u) => !u.isOwner).toList();

          if (kasirUsers.isEmpty) {
            return const Center(child: Text('Belum ada akun kasir. Tekan + untuk menambah.'));
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(userListProvider),
            child: ListView.separated(
              itemCount: kasirUsers.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final user = kasirUsers[index];
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text('@${user.username}${user.phone != null ? " • ${user.phone}" : ""}'),
                  trailing: Switch(
                    value: user.isActive,
                    onChanged: (v) => _toggleStatus(context, ref, user.id, v),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addUser(context, ref),
        child: const Icon(Icons.person_add_alt),
      ),
    );
  }
}

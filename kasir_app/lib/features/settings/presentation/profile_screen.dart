import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../order_history/presentation/order_history_screen.dart';
import '../../user_management/presentation/user_management_screen.dart';
import 'change_password_dialog.dart';

final branchProfileProvider = FutureProvider.autoDispose((ref) => ref.watch(branchRepositoryProvider).current());

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  int? _branchId;
  bool _isSaving = false;
  bool _isEditing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _branchId == null) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(branchRepositoryProvider).update(
            _branchId!,
            name: _nameController.text.trim(),
            address: _addressController.text.trim(),
            phone: _phoneController.text.trim(),
          );
      ref.invalidate(branchProfileProvider);
      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil toko berhasil diperbarui.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final branchAsync = ref.watch(branchProfileProvider);
    final authState = ref.watch(authControllerProvider);
    final ownerName = authState is AuthAuthenticated ? authState.user.name : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          branchAsync.maybeWhen(
            data: (branch) => branch == null
                ? const SizedBox.shrink()
                : IconButton(
                    icon: Icon(_isEditing ? Icons.close : Icons.edit_outlined),
                    onPressed: () => setState(() => _isEditing = !_isEditing),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: branchAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat profil toko: $e')),
        data: (branch) {
          if (branch == null) {
            return const Center(child: Text('Data toko belum tersedia.'));
          }

          if (!_isEditing) {
            _nameController.text = branch.name;
            _addressController.text = branch.address ?? '';
            _phoneController.text = branch.phone ?? '';
          }
          _branchId = branch.id;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CircleAvatar(
                radius: 32,
                child: Text(ownerName.isNotEmpty ? ownerName[0].toUpperCase() : '?'),
              ),
              const SizedBox(height: 8),
              Center(child: Text(ownerName, style: Theme.of(context).textTheme.titleMedium)),
              const Center(child: Text('Pemilik', style: TextStyle(color: Colors.grey))),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      enabled: _isEditing,
                      decoration: const InputDecoration(labelText: 'Nama Toko'),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      enabled: _isEditing,
                      decoration: const InputDecoration(labelText: 'Alamat'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      enabled: _isEditing,
                      decoration: const InputDecoration(labelText: 'No. Telepon'),
                      keyboardType: TextInputType.phone,
                    ),
                  ],
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Simpan Perubahan'),
                ),
              ],
              const SizedBox(height: 24),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Riwayat Transaksi'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.people_outline),
                title: const Text('Kelola Akun Kasir'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UserManagementScreen()),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Ganti Password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showChangePasswordDialog(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Tentang Aplikasi'),
                subtitle: const Text('Kasir Ayam Penyet Cobek Mertua • v1.0.0'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Keluar', style: TextStyle(color: Colors.red)),
                onTap: () => ref.read(authControllerProvider.notifier).logout(),
              ),
            ],
          );
        },
      ),
    );
  }
}

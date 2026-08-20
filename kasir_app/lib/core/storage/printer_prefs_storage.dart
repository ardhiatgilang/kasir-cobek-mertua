import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrinterPrefsStorage {
  PrinterPrefsStorage() : _storage = const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _addressKey = 'printer_address';
  static const _nameKey = 'printer_name';

  Future<void> save({required String address, String? name}) async {
    await _storage.write(key: _addressKey, value: address);
    await _storage.write(key: _nameKey, value: name ?? address);
  }

  Future<(String address, String name)?> read() async {
    final address = await _storage.read(key: _addressKey);
    if (address == null) return null;
    final name = await _storage.read(key: _nameKey) ?? address;
    return (address, name);
  }

  Future<void> clear() async {
    await _storage.delete(key: _addressKey);
    await _storage.delete(key: _nameKey);
  }
}

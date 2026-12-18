import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrivateStorage {
  const PrivateStorage();
  static const _storage = FlutterSecureStorage();
  Future<String> read() async => await _storage.read(key: 'private_diary') ?? '';
  Future<void> save(String value) => _storage.write(key: 'private_diary', value: value);
}

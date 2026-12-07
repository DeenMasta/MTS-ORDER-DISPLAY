import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SessionStorage {
  Future<void> clear();

  Future<String?> read();

  Future<void> write(String value);
}

class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? FlutterSecureStorage();

  static const _key = 'display_session';

  final FlutterSecureStorage _storage;

  @override
  Future<void> clear() => _storage.delete(key: _key);

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);
}

/// Uses Android secure storage when possible, but keeps ODS usable on devices
/// where the Android KeyStore is unavailable. The fallback holds only local
/// display pairing metadata, never orders or POS credentials.
class ResilientSessionStorage implements SessionStorage {
  ResilientSessionStorage({
    required SessionStorage secureStorage,
    required SessionStorage fallbackStorage,
  }) : _secureStorage = secureStorage,
       _fallbackStorage = fallbackStorage;

  final SessionStorage _secureStorage;
  final SessionStorage _fallbackStorage;
  bool _useFallback = false;

  @override
  Future<void> clear() async {
    try {
      await _secureStorage.clear();
    } on Object {
      _useFallback = true;
    }
    await _fallbackStorage.clear();
  }

  @override
  Future<String?> read() async {
    if (_useFallback) return _fallbackStorage.read();
    try {
      return await _secureStorage.read();
    } on Object {
      _useFallback = true;
      return _fallbackStorage.read();
    }
  }

  @override
  Future<void> write(String value) async {
    if (_useFallback) return _fallbackStorage.write(value);
    try {
      await _secureStorage.write(value);
    } on Object {
      _useFallback = true;
      await _fallbackStorage.write(value);
    }
  }
}

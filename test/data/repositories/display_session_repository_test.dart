import 'package:flutter_test/flutter_test.dart';
import 'package:mysztech_order_display/data/repositories/display_session_repository.dart';
import 'package:mysztech_order_display/data/services/secure_session_storage.dart';

void main() {
  test('clears a malformed stored display session', () async {
    final storage = FakeSessionStorage('{not-json');
    final repository = StoredDisplaySessionRepository(storage: storage);

    final session = await repository.load();

    expect(session, isNull);
    expect(storage.wasCleared, isTrue);
  });

  test('uses fallback storage when secure storage cannot be read', () async {
    final secureStorage = ThrowingSessionStorage();
    final fallbackStorage = FakeSessionStorage(null);
    final storage = ResilientSessionStorage(
      secureStorage: secureStorage,
      fallbackStorage: fallbackStorage,
    );

    expect(await storage.read(), isNull);
    await storage.write('paired-session');

    expect(fallbackStorage.value, 'paired-session');
  });
}

class FakeSessionStorage implements SessionStorage {
  FakeSessionStorage(this.value);

  String? value;
  bool wasCleared = false;

  @override
  Future<void> clear() async {
    wasCleared = true;
    value = null;
  }

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async {
    this.value = value;
  }
}

class ThrowingSessionStorage implements SessionStorage {
  @override
  Future<void> clear() =>
      Future<void>.error(StateError('KeyStore unavailable'));

  @override
  Future<String?> read() =>
      Future<String?>.error(StateError('KeyStore unavailable'));

  @override
  Future<void> write(String value) =>
      Future<void>.error(StateError('KeyStore unavailable'));
}

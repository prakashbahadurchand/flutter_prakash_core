import 'package:flutter_prakash_core/src/storage/storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSecureStorageClient implements SecureStorageClient {
  final Map<String, String> values = <String, String>{};
  int readCalls = 0;
  int writeCalls = 0;
  int deleteCalls = 0;
  int deleteAllCalls = 0;
  int readAllCalls = 0;
  AppleOptions? lastIOptions;
  AndroidOptions? lastAOptions;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) async {
    readCalls++;
    lastIOptions = iOptions;
    lastAOptions = aOptions;
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) async {
    writeCalls++;
    lastIOptions = iOptions;
    lastAOptions = aOptions;
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) async {
    deleteCalls++;
    lastIOptions = iOptions;
    lastAOptions = aOptions;
    values.remove(key);
  }

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) async {
    deleteAllCalls++;
    lastIOptions = iOptions;
    lastAOptions = aOptions;
    values.clear();
  }

  @override
  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) async {
    readAllCalls++;
    lastIOptions = iOptions;
    lastAOptions = aOptions;
    return Map<String, String>.from(values);
  }
}

void main() {
  late _FakeSecureStorageClient client;
  late SecureStorage storage;

  setUp(() {
    client = _FakeSecureStorageClient();
    storage = FpSecureStorage(client);
  });

  test('writes, reads and deletes a secret', () async {
    await storage.write(FpStorageKeys.accessToken, 'token-123');
    expect(await storage.read(FpStorageKeys.accessToken), 'token-123');

    await storage.delete(FpStorageKeys.accessToken);
    expect(await storage.read(FpStorageKeys.accessToken), isNull);

    expect(client.writeCalls, 1);
    expect(client.readCalls, 2);
    expect(client.deleteCalls, 1);
  });

  test('null write removes the entry', () async {
    await storage.write(FpStorageKeys.refreshToken, 'refresh');
    await storage.write(FpStorageKeys.refreshToken, null);
    expect(await storage.readAll(), isEmpty);
  });

  test('readAll and deleteAll delegate to the client', () async {
    await storage.write('a', '1');
    await storage.write('b', '2');
    expect(await storage.readAll(), {'a': '1', 'b': '2'});

    await storage.deleteAll();
    expect(await storage.readAll(), isEmpty);
    expect(client.deleteAllCalls, 1);
    expect(client.readAllCalls, 2);
  });

  test('applies secure platform defaults on every operation', () async {
    await storage.read('k');
    await storage.write('k', 'v');
    await storage.delete('k');
    await storage.readAll();
    await storage.deleteAll();

    expect(client.lastAOptions, FpSecureStorage.androidOptions);
    expect(client.lastIOptions, FpSecureStorage.iosOptions);
    expect(
      FpSecureStorage.iosOptions.accessibility,
      KeychainAccessibility.first_unlock_this_device,
    );
  });
}

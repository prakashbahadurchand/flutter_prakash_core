import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Platform-neutral contract for secret key/value storage.
///
/// Secrets (tokens, credentials) belong here. Non-secret preferences should
/// continue to use [BasePrefs] from `base/base_prefs.dart`.
abstract interface class SecureStorage {
  /// Reads the value stored for [key], or `null` when absent.
  Future<String?> read(String key);

  /// Persists [value] for [key]. A `null` value removes the entry.
  Future<void> write(String key, String? value);

  /// Removes the entry for [key].
  Future<void> delete(String key);

  /// Removes every entry. Use with care.
  Future<void> deleteAll();

  /// Returns all currently stored entries.
  Future<Map<String, String>> readAll();
}

/// Thin, testable seam over [FlutterSecureStorage].
///
/// Kept separate from [FpSecureStorage] so the facade can be unit-tested
/// without a platform channel.
abstract interface class SecureStorageClient {
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  });

  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  });

  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  });

  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  });

  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  });
}

/// Default [SecureStorageClient] backed by [FlutterSecureStorage].
class FlutterSecureStorageClient implements SecureStorageClient {
  const FlutterSecureStorageClient([
    this._storage = const FlutterSecureStorage(),
  ]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) =>
      _storage.read(key: key, iOptions: iOptions, aOptions: aOptions);

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) =>
      _storage.write(
        key: key,
        value: value,
        iOptions: iOptions,
        aOptions: aOptions,
      );

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) =>
      _storage.delete(key: key, iOptions: iOptions, aOptions: aOptions);

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) =>
      _storage.deleteAll(iOptions: iOptions, aOptions: aOptions);

  @override
  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
  }) =>
      _storage.readAll(iOptions: iOptions, aOptions: aOptions);
}

/// Secure key/value facade with safe platform defaults.
///
/// Android uses encrypted shared preferences; iOS uses keychain items that
/// survive a restart but require the device to have been unlocked once.
///
/// Consuming apps register this in their own `@module` — injectable does not
/// scan annotations inside dependency packages.
class FpSecureStorage implements SecureStorage {
  const FpSecureStorage([SecureStorageClient? client])
      : _client = client ?? const FlutterSecureStorageClient();

  final SecureStorageClient _client;

  /// v11 uses KeyStore-backed AES-GCM by default; no legacy
  /// `encryptedSharedPreferences` flag exists any more.
  static const AndroidOptions androidOptions = AndroidOptions.defaultOptions;

  static const IOSOptions iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  @override
  Future<String?> read(String key) => _client.read(
        key: key,
        aOptions: androidOptions,
        iOptions: iosOptions,
      );

  @override
  Future<void> write(String key, String? value) => _client.write(
        key: key,
        value: value,
        aOptions: androidOptions,
        iOptions: iosOptions,
      );

  @override
  Future<void> delete(String key) => _client.delete(
        key: key,
        aOptions: androidOptions,
        iOptions: iosOptions,
      );

  @override
  Future<void> deleteAll() => _client.deleteAll(
        aOptions: androidOptions,
        iOptions: iosOptions,
      );

  @override
  Future<Map<String, String>> readAll() => _client.readAll(
        aOptions: androidOptions,
        iOptions: iosOptions,
      );
}

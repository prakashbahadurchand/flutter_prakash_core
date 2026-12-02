/// Core-owned keys for values that must live in secure storage.
///
/// App-specific keys belong in the consuming app, never here.
abstract final class FpStorageKeys {
  /// Short-lived bearer token.
  static const String accessToken = 'fp_access_token';

  /// Long-lived token used to refresh [accessToken].
  static const String refreshToken = 'fp_refresh_token';
}

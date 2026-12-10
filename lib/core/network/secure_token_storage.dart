import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:vgreen_mobile/core/network/auth_interceptor.dart';

/// [TokenStorage] backed by [FlutterSecureStorage] with an in-memory cache.
///
/// Reads are cached in memory after the first lookup to avoid repeated
/// Keystore/Keychain decryption overhead on every API request.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _accessTokenKey = 'vgreen_access_token';
  static const String _refreshTokenKey = 'vgreen_refresh_token';

  final FlutterSecureStorage _storage;

  String? _cachedAccessToken;
  String? _cachedRefreshToken;
  bool _accessTokenLoaded = false;
  bool _refreshTokenLoaded = false;

  @override
  Future<String?> getAccessToken() async {
    if (_accessTokenLoaded) return _cachedAccessToken;

    _cachedAccessToken = await _safeRead(_accessTokenKey);
    _accessTokenLoaded = true;
    return _cachedAccessToken;
  }

  @override
  Future<String?> getRefreshToken() async {
    if (_refreshTokenLoaded) return _cachedRefreshToken;

    _cachedRefreshToken = await _safeRead(_refreshTokenKey);
    _refreshTokenLoaded = true;
    return _cachedRefreshToken;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _cachedAccessToken = accessToken;
    _accessTokenLoaded = true;
    await _safeWrite(_accessTokenKey, accessToken);

    if (refreshToken != null) {
      _cachedRefreshToken = refreshToken;
      _refreshTokenLoaded = true;
      await _safeWrite(_refreshTokenKey, refreshToken);
    }
  }

  @override
  Future<void> clearTokens() async {
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    _accessTokenLoaded = true;
    _refreshTokenLoaded = true;

    await _safeDelete(_accessTokenKey);
    await _safeDelete(_refreshTokenKey);
  }

  Future<String?> _safeRead(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      // Keystore decryption can fail after backup/restore on a new device.
      await clearTokens();
      return null;
    } catch (_) {
      // Fallback for test environments without FlutterSecureStorage bindings.
      return null;
    }
  }

  Future<void> _safeWrite(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Fallback for test environments without FlutterSecureStorage bindings.
    }
  }

  Future<void> _safeDelete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Fallback for test environments without FlutterSecureStorage bindings.
    }
  }
}

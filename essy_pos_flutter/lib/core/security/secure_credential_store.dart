import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Honest platform-specific security guarantees for local token/session storage.
///
/// Cashier PINs are NEVER stored in [SecureCredentialStore]; PINs are stored only
/// as 32,000-iteration salted PBKDF2-HMAC-SHA256 hashes in SQLite.
/// [SecureCredentialStore] holds future backend JWT access/refresh tokens and
/// device registration secrets, with explicit awareness that desktop OS keyrings
/// do not offer identical hardware-backed isolation to Android Keystore / iOS Secure Enclave.
enum PlatformSecurityBacking {
  androidKeystoreEncryptedPrefs(
    isHardwareBackedWhenAvailable: true,
    summary:
        'Android Keystore AES encryption wrapping app-private preferences.',
  ),
  iosKeychain(
    isHardwareBackedWhenAvailable: true,
    summary:
        'iOS Keychain Services scoped to kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly.',
  ),
  macosKeychain(
    isHardwareBackedWhenAvailable: true,
    summary:
        'macOS Keychain user login keyring (requires signed app entitlement in production).',
  ),
  windowsDpapi(
    isHardwareBackedWhenAvailable: false,
    summary:
        'Windows Data Protection API (DPAPI) tied to the logged-in OS user account.',
  ),
  linuxLibSecret(
    isHardwareBackedWhenAvailable: false,
    summary:
        'Linux Secret Service API (libsecret / GNOME Keyring / KWallet); falls back cleanly if headless/unlocked keyring is absent.',
  ),
  inMemoryFallback(
    isHardwareBackedWhenAvailable: false,
    summary: 'Volatile in-memory session vault (cleared on process exit).',
  );

  const PlatformSecurityBacking({
    required this.isHardwareBackedWhenAvailable,
    required this.summary,
  });

  final bool isHardwareBackedWhenAvailable;
  final String summary;
}

abstract interface class SecureCredentialStore {
  PlatformSecurityBacking get securityBacking;

  Future<void> writeSecret({required String key, required String value});

  Future<String?> readSecret({required String key});

  Future<void> deleteSecret({required String key});

  Future<void> clearAll();
}

/// Production platform-aware secure credential vault wrapping [FlutterSecureStorage]
/// with safe runtime fallback if a Linux desktop environment lacks an active D-Bus
/// `org.freedesktop.secrets` keyring daemon.
class PlatformSecureCredentialStore implements SecureCredentialStore {
  PlatformSecureCredentialStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
              mOptions: MacOsOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const String syncAccessTokenKey = 'essy.sync.access_token';
  static const String syncRefreshTokenKey = 'essy.sync.refresh_token';
  static const String activeCashierUserIdKey = 'essy.session.active_cashier_id';

  final FlutterSecureStorage _storage;
  final Map<String, String> _volatileFallback = <String, String>{};
  bool _usingFallback = false;

  @override
  PlatformSecurityBacking get securityBacking {
    if (_usingFallback || kIsWeb) {
      return PlatformSecurityBacking.inMemoryFallback;
    }
    if (Platform.isAndroid) {
      return PlatformSecurityBacking.androidKeystoreEncryptedPrefs;
    }
    if (Platform.isIOS) {
      return PlatformSecurityBacking.iosKeychain;
    }
    if (Platform.isMacOS) {
      return PlatformSecurityBacking.macosKeychain;
    }
    if (Platform.isWindows) {
      return PlatformSecurityBacking.windowsDpapi;
    }
    if (Platform.isLinux) {
      return PlatformSecurityBacking.linuxLibSecret;
    }
    return PlatformSecurityBacking.inMemoryFallback;
  }

  @override
  Future<void> writeSecret({required String key, required String value}) async {
    if (_usingFallback) {
      _volatileFallback[key] = value;
      return;
    }
    try {
      await _storage.write(key: key, value: value);
    } on Object {
      _usingFallback = true;
      _volatileFallback[key] = value;
    }
  }

  @override
  Future<String?> readSecret({required String key}) async {
    if (_usingFallback) {
      return _volatileFallback[key];
    }
    try {
      return await _storage.read(key: key);
    } on Object {
      _usingFallback = true;
      return _volatileFallback[key];
    }
  }

  @override
  Future<void> deleteSecret({required String key}) async {
    _volatileFallback.remove(key);
    if (_usingFallback) {
      return;
    }
    try {
      await _storage.delete(key: key);
    } on Object {
      _usingFallback = true;
    }
  }

  @override
  Future<void> clearAll() async {
    _volatileFallback.clear();
    if (_usingFallback) {
      return;
    }
    try {
      await _storage.deleteAll();
    } on Object {
      _usingFallback = true;
    }
  }
}

/// Deterministic in-memory [SecureCredentialStore] for unit and widget tests.
class InMemorySecureCredentialStore implements SecureCredentialStore {
  final Map<String, String> _entries = <String, String>{};

  @override
  PlatformSecurityBacking get securityBacking =>
      PlatformSecurityBacking.inMemoryFallback;

  @override
  Future<void> writeSecret({required String key, required String value}) async {
    _entries[key] = value;
  }

  @override
  Future<String?> readSecret({required String key}) async => _entries[key];

  @override
  Future<void> deleteSecret({required String key}) async {
    _entries.remove(key);
  }

  @override
  Future<void> clearAll() async {
    _entries.clear();
  }
}

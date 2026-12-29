import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as dart_crypto;
import 'package:cryptography/cryptography.dart';

/// Base exception for backup cryptography failures (never embeds passphrases or keys).
class BackupCryptoException implements Exception {
  const BackupCryptoException(this.message);
  final String message;

  @override
  String toString() => 'BackupCryptoException: $message';
}

/// Thrown when an unknown or unsupported cipher/KDF identifier is encountered.
class BackupCryptoUnsupportedAlgorithmException extends BackupCryptoException {
  const BackupCryptoUnsupportedAlgorithmException(super.message);
}

/// Thrown when salt, nonce, tag, or ciphertext encoding is malformed or truncated.
class BackupCryptoFormatException extends BackupCryptoException {
  const BackupCryptoFormatException(super.message);
}

/// Thrown when AEAD tag or legacy MAC verification fails (wrong password or tampering).
class BackupCryptoAuthException extends BackupCryptoException {
  const BackupCryptoAuthException(super.message);
}

/// Hardened v2 authenticated encryption container (`AES-256-GCM` + `PBKDF2-HMAC-SHA256`).
class BackupEncryptedBlobV2 {
  const BackupEncryptedBlobV2({
    required this.cipher,
    required this.kdf,
    required this.iterations,
    required this.saltBase64Url,
    required this.nonceBase64Url,
    required this.tagBase64Url,
    required this.ciphertextBase64,
  });

  final String cipher;
  final String kdf;
  final int iterations;
  final String saltBase64Url;
  final String nonceBase64Url;
  final String tagBase64Url;
  final String ciphertextBase64;

  Map<String, Object> toJson() => <String, Object>{
        'cipher': cipher,
        'kdf': kdf,
        'iterations': iterations,
        'salt': saltBase64Url,
        'nonce': nonceBase64Url,
        'tag': tagBase64Url,
        'ciphertext': ciphertextBase64,
      };

  /// Parses and validates algorithm identifiers and structural types.
  static BackupEncryptedBlobV2 parse(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw const BackupCryptoFormatException(
        'Encrypted backup metadata is missing or malformed.',
      );
    }
    final cipher = raw['cipher'];
    final kdf = raw['kdf'];
    final iterations = raw['iterations'];
    final salt = raw['salt'];
    final nonce = raw['nonce'];
    final tag = raw['tag'];
    final ciphertext = raw['ciphertext'];

    if (cipher is! String || kdf is! String) {
      throw const BackupCryptoFormatException(
        'Backup encryption algorithm metadata is malformed.',
      );
    }
    if (cipher != BackupCrypto.v2CipherName || kdf != BackupCrypto.v2KdfName) {
      throw BackupCryptoUnsupportedAlgorithmException(
        'Unsupported backup encryption algorithm ($cipher / $kdf).',
      );
    }
    if (iterations is! int ||
        iterations < BackupCrypto.minAcceptedPbkdf2Iterations ||
        iterations > BackupCrypto.maxAcceptedPbkdf2Iterations) {
      throw const BackupCryptoFormatException(
        'Backup key derivation iteration count is outside supported bounds.',
      );
    }
    if (salt is! String ||
        nonce is! String ||
        tag is! String ||
        ciphertext is! String ||
        salt.isEmpty ||
        nonce.isEmpty ||
        tag.isEmpty ||
        ciphertext.isEmpty) {
      throw const BackupCryptoFormatException(
        'Encrypted backup fields are incomplete or malformed.',
      );
    }

    return BackupEncryptedBlobV2(
      cipher: cipher,
      kdf: kdf,
      iterations: iterations,
      saltBase64Url: salt,
      nonceBase64Url: nonce,
      tagBase64Url: tag,
      ciphertextBase64: ciphertext,
    );
  }
}

/// Read-only container for backward-compatible decryption of legacy v1 encrypted backups.
class LegacyBackupEncryptedBlobV1 {
  const LegacyBackupEncryptedBlobV1({
    required this.iterations,
    required this.saltBase64,
    required this.ivBase64,
    required this.macHex,
    required this.ciphertextBase64,
  });

  final int iterations;
  final String saltBase64;
  final String ivBase64;
  final String macHex;
  final String ciphertextBase64;

  static LegacyBackupEncryptedBlobV1 parse(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw const BackupCryptoFormatException(
        'Legacy encrypted backup metadata is malformed.',
      );
    }
    final cipher = raw['cipher'];
    final kdf = raw['kdf'];
    if (cipher != null && cipher != 'SHA256-CTR-HMAC-SHA256') {
      throw BackupCryptoUnsupportedAlgorithmException(
        'Unsupported legacy cipher: $cipher',
      );
    }
    if (kdf != null && kdf != 'PBKDF2-HMAC-SHA256') {
      throw BackupCryptoUnsupportedAlgorithmException(
        'Unsupported legacy KDF: $kdf',
      );
    }
    final iterations = raw['iterations'];
    final salt = raw['salt'];
    final iv = raw['iv'];
    final mac = raw['mac'];
    final ciphertext = raw['ciphertext'];
    if (iterations is! int ||
        iterations < 1000 ||
        iterations > 500000 ||
        salt is! String ||
        iv is! String ||
        mac is! String ||
        ciphertext is! String) {
      throw const BackupCryptoFormatException(
        'Legacy encrypted backup fields are incomplete or malformed.',
      );
    }
    return LegacyBackupEncryptedBlobV1(
      iterations: iterations,
      saltBase64: salt,
      ivBase64: iv,
      macHex: mac,
      ciphertextBase64: ciphertext,
    );
  }
}

/// Hardened backup cryptography utilities.
///
/// - **v2 Encryption (all new encrypted backups):** Vetted `AES-256-GCM`
///   (`package:cryptography` + native offload via `cryptography_flutter`) with
///   12-byte CSPRNG nonce, 16-byte authentication tag, canonical envelope AAD,
///   and OWASP-compliant `PBKDF2-HMAC-SHA256` (`600,000` iterations, 16-byte CSPRNG salt).
/// - **v1 Decryption (read-only backward compatibility):** Safely decrypts legacy
///   v1 encrypted backups for migration; never used to create new backups.
/// - **Memory hygiene:** Overwrites temporary `Uint8List` key buffers in `finally`
///   blocks. Note: Dart `String` values are immutable and garbage-collected, so
///   complete physical RAM erasure is not guaranteed by the Dart VM.
abstract final class BackupCrypto {
  static const String v2CipherName = 'AES-256-GCM';
  static const String v2KdfName = 'PBKDF2-HMAC-SHA256';

  /// OWASP 2024/2025 minimum recommended iteration count for PBKDF2-HMAC-SHA256.
  static const int defaultPbkdf2Iterations = 600000;
  static const int minAcceptedPbkdf2Iterations = 1000;
  static const int maxAcceptedPbkdf2Iterations = 2000000;

  static const int saltLengthBytes = 16;
  static const int gcmNonceLengthBytes = 12;
  static const int gcmTagLengthBytes = 16;

  static const List<int> _legacyV1MacDomainPrefix = <int>[
    0x65, 0x73, 0x73, 0x79, 0x5f, 0x62, 0x61, 0x63, // essy_bac
    0x6b, 0x75, 0x70, 0x5f, 0x76, 0x31, // kup_v1
  ];

  static String sha256Hex(Uint8List bytes) =>
      dart_crypto.sha256.convert(bytes).toString();

  static bool constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) {
      return false;
    }
    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }

  /// Generates cryptographically secure random bytes via `Random.secure()`.
  static Uint8List randomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
  }

  /// Builds canonical Associated Authenticated Data (AAD) binding security-sensitive
  /// backup envelope metadata and KDF/nonce parameters to the AES-256-GCM tag.
  static Uint8List buildCanonicalAad({
    required String format,
    required int backupVersion,
    required int schemaVersion,
    required String appVersion,
    required int createdAtEpochMs,
    required String shopId,
    required String shopName,
    required int recordCount,
    required bool encrypted,
    required String cipher,
    required String kdf,
    required int iterations,
    required String saltBase64Url,
    required String nonceBase64Url,
  }) {
    final canonical = <String, Object>{
      'format': format,
      'backupVersion': backupVersion,
      'schemaVersion': schemaVersion,
      'appVersion': appVersion,
      'createdAtEpochMs': createdAtEpochMs,
      'shopId': shopId,
      'shopName': shopName,
      'recordCount': recordCount,
      'encrypted': encrypted,
      'cipher': cipher,
      'kdf': kdf,
      'iterations': iterations,
      'salt': saltBase64Url,
      'nonce': nonceBase64Url,
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(canonical)));
  }

  static bool get _isNativePlatformCryptoActive =>
      Cryptography.instance.runtimeType.toString().contains('Flutter');

  /// Encrypts [plaintext] using vetted `AES-256-GCM` with `PBKDF2-HMAC-SHA256`
  /// and canonical envelope [aadBuilder] (which receives the fresh salt & nonce).
  static Future<BackupEncryptedBlobV2> encryptV2({
    required Uint8List plaintext,
    required String passphrase,
    required Uint8List Function(String saltBase64Url, String nonceBase64Url)
        aadBuilder,
    int iterations = defaultPbkdf2Iterations,
  }) async {
    if (passphrase.isEmpty) {
      throw const BackupCryptoAuthException(
        'Backup passphrase cannot be empty.',
      );
    }
    final salt = randomBytes(saltLengthBytes);
    final nonce = randomBytes(gcmNonceLengthBytes);
    final saltB64 = base64Url.encode(salt);
    final nonceB64 = base64Url.encode(nonce);
    final aad = aadBuilder(saltB64, nonceB64);

    if (_isNativePlatformCryptoActive) {
      return _encryptV2Internal(
        plaintext: plaintext,
        passphrase: passphrase,
        salt: salt,
        nonce: nonce,
        saltB64: saltB64,
        nonceB64: nonceB64,
        aad: aad,
        iterations: iterations,
      );
    }
    return Isolate.run(
      () => _encryptV2Internal(
        plaintext: plaintext,
        passphrase: passphrase,
        salt: salt,
        nonce: nonce,
        saltB64: saltB64,
        nonceB64: nonceB64,
        aad: aad,
        iterations: iterations,
      ),
    );
  }

  static Future<BackupEncryptedBlobV2> _encryptV2Internal({
    required Uint8List plaintext,
    required String passphrase,
    required Uint8List salt,
    required Uint8List nonce,
    required String saltB64,
    required String nonceB64,
    required Uint8List aad,
    required int iterations,
  }) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final aesGcm = AesGcm.with256bits(nonceLength: gcmNonceLengthBytes);
    SecretKeyData? derivedKeyData;
    Uint8List? keyBytesCopy;
    try {
      final derived = await pbkdf2.deriveKeyFromPassword(
        password: passphrase,
        nonce: salt,
      );
      derivedKeyData = await derived.extract();
      keyBytesCopy = Uint8List.fromList(derivedKeyData.bytes);
      final secretBox = await aesGcm.encrypt(
        plaintext,
        secretKey: SecretKey(keyBytesCopy),
        nonce: nonce,
        aad: aad,
      );
      if (secretBox.mac.bytes.length != gcmTagLengthBytes) {
        throw const BackupCryptoFormatException(
          'Unexpected AES-GCM authentication tag length.',
        );
      }
      return BackupEncryptedBlobV2(
        cipher: v2CipherName,
        kdf: v2KdfName,
        iterations: iterations,
        saltBase64Url: saltB64,
        nonceBase64Url: nonceB64,
        tagBase64Url: base64Url.encode(secretBox.mac.bytes),
        ciphertextBase64: base64.encode(secretBox.cipherText),
      );
    } finally {
      derivedKeyData?.destroy();
      if (keyBytesCopy != null) {
        keyBytesCopy.fillRange(0, keyBytesCopy.length, 0);
      }
    }
  }

  /// Authenticates AAD + GCM tag and decrypts a hardened v2 encrypted backup.
  static Future<Uint8List> decryptV2({
    required BackupEncryptedBlobV2 blob,
    required String passphrase,
    required Uint8List aad,
  }) async {
    if (passphrase.isEmpty) {
      throw const BackupCryptoAuthException('Backup passphrase is required.');
    }

    final Uint8List salt;
    final Uint8List nonce;
    final Uint8List tag;
    final Uint8List ciphertext;
    try {
      salt = Uint8List.fromList(base64Url.decode(blob.saltBase64Url));
      nonce = Uint8List.fromList(base64Url.decode(blob.nonceBase64Url));
      tag = Uint8List.fromList(base64Url.decode(blob.tagBase64Url));
      ciphertext = Uint8List.fromList(base64.decode(blob.ciphertextBase64));
    } on FormatException {
      throw const BackupCryptoFormatException(
        'Encrypted backup encoding is malformed or truncated.',
      );
    }

    if (salt.length != saltLengthBytes) {
      throw const BackupCryptoFormatException(
        'Invalid backup salt length.',
      );
    }
    if (nonce.length != gcmNonceLengthBytes) {
      throw const BackupCryptoFormatException(
        'Invalid backup nonce length.',
      );
    }
    if (tag.length != gcmTagLengthBytes) {
      throw const BackupCryptoFormatException(
        'Invalid backup authentication tag length.',
      );
    }
    if (ciphertext.isEmpty) {
      throw const BackupCryptoFormatException(
        'Encrypted backup payload is empty.',
      );
    }

    if (_isNativePlatformCryptoActive) {
      return _decryptV2Internal(
        passphrase: passphrase,
        salt: salt,
        nonce: nonce,
        tag: tag,
        ciphertext: ciphertext,
        aad: aad,
        iterations: blob.iterations,
      );
    }
    return Isolate.run(
      () => _decryptV2Internal(
        passphrase: passphrase,
        salt: salt,
        nonce: nonce,
        tag: tag,
        ciphertext: ciphertext,
        aad: aad,
        iterations: blob.iterations,
      ),
    );
  }

  static Future<Uint8List> _decryptV2Internal({
    required String passphrase,
    required Uint8List salt,
    required Uint8List nonce,
    required Uint8List tag,
    required Uint8List ciphertext,
    required Uint8List aad,
    required int iterations,
  }) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final aesGcm = AesGcm.with256bits(nonceLength: gcmNonceLengthBytes);
    SecretKeyData? derivedKeyData;
    Uint8List? keyBytesCopy;
    try {
      final derived = await pbkdf2.deriveKeyFromPassword(
        password: passphrase,
        nonce: salt,
      );
      derivedKeyData = await derived.extract();
      keyBytesCopy = Uint8List.fromList(derivedKeyData.bytes);
      final secretBox = SecretBox(
        ciphertext,
        nonce: nonce,
        mac: Mac(tag),
      );
      final clear = await aesGcm.decrypt(
        secretBox,
        secretKey: SecretKey(keyBytesCopy),
        aad: aad,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const BackupCryptoAuthException(
        'Incorrect backup passphrase or modified backup file.',
      );
    } finally {
      derivedKeyData?.destroy();
      if (keyBytesCopy != null) {
        keyBytesCopy.fillRange(0, keyBytesCopy.length, 0);
      }
    }
  }

  /// Read-only legacy decryption for `backupVersion == 1` encrypted backups.
  /// Never used to encrypt new backups.
  static Future<Uint8List> decryptLegacyV1Async({
    required LegacyBackupEncryptedBlobV1 blob,
    required String passphrase,
  }) {
    return Isolate.run(
      () => _decryptLegacyV1Sync(blob: blob, passphrase: passphrase),
    );
  }

  static Uint8List _decryptLegacyV1Sync({
    required LegacyBackupEncryptedBlobV1 blob,
    required String passphrase,
  }) {
    if (passphrase.isEmpty) {
      throw const BackupCryptoAuthException('Backup passphrase is required.');
    }
    final Uint8List salt;
    final Uint8List iv;
    final Uint8List ciphertext;
    try {
      salt = Uint8List.fromList(base64Url.decode(blob.saltBase64));
      iv = Uint8List.fromList(base64Url.decode(blob.ivBase64));
      ciphertext = Uint8List.fromList(base64.decode(blob.ciphertextBase64));
    } on FormatException {
      throw const BackupCryptoFormatException(
        'Legacy encrypted backup payload is malformed.',
      );
    }
    // SEC-43-03: Reject malformed legacy parameters before burning CPU on PBKDF2.
    if (salt.length < saltLengthBytes ||
        iv.length < gcmNonceLengthBytes ||
        ciphertext.isEmpty ||
        !RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(blob.macHex)) {
      throw const BackupCryptoFormatException(
        'Legacy encrypted backup parameters are invalid or truncated.',
      );
    }

    final keyMaterial = _legacyPbkdf2HmacSha256(
      password: Uint8List.fromList(utf8.encode(passphrase)),
      salt: salt,
      iterations: blob.iterations,
      dkLen: 64,
    );
    try {
      final encKey = Uint8List.sublistView(keyMaterial, 0, 32);
      final macKey = Uint8List.sublistView(keyMaterial, 32, 64);

      final hmac = dart_crypto.Hmac(dart_crypto.sha256, macKey);
      final builder = BytesBuilder(copy: false)
        ..add(_legacyV1MacDomainPrefix)
        ..add(salt)
        ..add(iv)
        ..add(ciphertext);
      final expectedMac = hmac.convert(builder.takeBytes()).toString();
      if (!constantTimeEquals(expectedMac, blob.macHex)) {
        throw const BackupCryptoAuthException(
          'Incorrect backup passphrase or damaged legacy backup file.',
        );
      }
      return _legacyCtrXor(ciphertext, encKey, iv);
    } finally {
      keyMaterial.fillRange(0, keyMaterial.length, 0);
    }
  }

  static Uint8List _legacyCtrXor(
    Uint8List input,
    Uint8List encKey,
    Uint8List iv,
  ) {
    final output = Uint8List(input.length);
    final hmac = dart_crypto.Hmac(dart_crypto.sha256, encKey);
    final counterBlock = Uint8List(iv.length + 4)..setAll(0, iv);
    var offset = 0;
    var counter = 0;
    while (offset < input.length) {
      counterBlock[iv.length] = (counter >> 24) & 0xff;
      counterBlock[iv.length + 1] = (counter >> 16) & 0xff;
      counterBlock[iv.length + 2] = (counter >> 8) & 0xff;
      counterBlock[iv.length + 3] = counter & 0xff;

      final keystream = hmac.convert(counterBlock).bytes;
      final chunkLen = min(keystream.length, input.length - offset);
      for (var i = 0; i < chunkLen; i++) {
        output[offset + i] = input[offset + i] ^ keystream[i];
      }
      offset += chunkLen;
      counter++;
    }
    return output;
  }

  static Uint8List _legacyPbkdf2HmacSha256({
    required Uint8List password,
    required Uint8List salt,
    required int iterations,
    required int dkLen,
  }) {
    final hmac = dart_crypto.Hmac(dart_crypto.sha256, password);
    const hashLen = 32;
    final blocks = (dkLen + hashLen - 1) ~/ hashLen;
    final out = Uint8List(blocks * hashLen);
    final saltAndIndex = Uint8List(salt.length + 4)..setAll(0, salt);

    for (var block = 1; block <= blocks; block++) {
      saltAndIndex[salt.length] = (block >> 24) & 0xff;
      saltAndIndex[salt.length + 1] = (block >> 16) & 0xff;
      saltAndIndex[salt.length + 2] = (block >> 8) & 0xff;
      saltAndIndex[salt.length + 3] = block & 0xff;

      var u = Uint8List.fromList(hmac.convert(saltAndIndex).bytes);
      final t = Uint8List.fromList(u);
      for (var i = 1; i < iterations; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (var j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }
      out.setRange((block - 1) * hashLen, block * hashLen, t);
    }
    return Uint8List.sublistView(out, 0, dkLen);
  }
}

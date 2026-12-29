import 'dart:typed_data';

import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/core/security/credential_hasher.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LkrMoney exact integer arithmetic and formatting', () {
    test(
        'formats Sri Lankan rupee cents identically to Kotlin LkrMoney without double drift',
        () {
      expect(LkrMoney.format(0), 'Rs. 0.00');
      expect(LkrMoney.format(4800), 'Rs. 48.00');
      expect(LkrMoney.format(125050), 'Rs. 1,250.50');
      expect(LkrMoney.format(-2500), '-Rs. 25.00');
      expect(LkrMoney.format(125050, includePrefix: false), '1,250.50');
      expect(LkrMoney.format(-2500, includePrefix: false), '-25.00');
      expect(LkrMoney.format(125050, prefix: 'රු. '), 'රු. 1,250.50');
      expect(LkrMoney.format(125050, prefix: 'ரூ. '), 'ரூ. 1,250.50');

      // Exact formatting at max signed 64-bit integer boundary (impossible with IEEE-754 double)
      expect(
        LkrMoney.format(9223372036854775807),
        'Rs. 92,233,720,368,547,758.07',
      );
    });

    test(
        'parses user decimal strings to exact cents and rejects invalid scale or overflow',
        () {
      expect(LkrMoney.parseToCentsOrNull(''), 0);
      expect(LkrMoney.parseToCentsOrNull('   '), 0);
      expect(LkrMoney.parseToCentsOrNull('1,250.75'), 125075);
      expect(LkrMoney.parseToCentsOrNull('220'), 22000);
      expect(LkrMoney.parseToCentsOrNull('150.5'), 15050);
      expect(LkrMoney.parseToCentsOrNull('.75'), 75);
      expect(LkrMoney.parseToCentsOrNull('150.'), 15000);
      expect(LkrMoney.parseToCentsOrNull('-25.50'), -2550);

      // More than 2 decimal places must be rejected rather than silently truncated
      expect(LkrMoney.parseToCentsOrNull('150.555'), isNull);
      expect(LkrMoney.parseToCentsOrNull('150.500'), isNull);
      expect(LkrMoney.parseToCentsOrNull('abc'), isNull);
      expect(LkrMoney.parseToCentsOrNull('12.3.4'), isNull);
      expect(LkrMoney.parseToCentsOrNull('9999999999999999999999'), isNull);
    });

    test(
        'calculates exact line totals for whole and fractional milli-quantities using HALF_UP',
        () {
      // Reference Kotlin vectors from Phase1CoreFoundationTest.kt:
      // 5 packets * Rs. 170.00 = Rs. 850.00
      expect(LkrMoney.lineTotalCents(17000, 5000), 85000);
      // 0.750 kg * Rs. 310.00/kg = Rs. 232.50
      expect(LkrMoney.lineTotalCents(31000, 750), 23250);
      // 0.333 kg * Rs. 220.00/kg = Rs. 73.26 (73,260,000 / 1000 = 7326)
      expect(LkrMoney.lineTotalCents(22000, 333), 7326);
      // 0.250 kg * Rs. 390.00/kg = Rs. 97.50
      expect(LkrMoney.lineTotalCents(39000, 250), 9750);

      // Exact HALF_UP boundary checks:
      // 100 cents * 5 milli = 500 / 1000 = 0.5 cents -> rounds UP to 1 cent
      expect(LkrMoney.lineTotalCents(100, 5), 1);
      // 100 cents * 4 milli = 400 / 1000 = 0.4 cents -> rounds DOWN to 0 cents
      expect(LkrMoney.lineTotalCents(100, 4), 0);
      // 333 cents * 335 milli = 111,555 / 1000 = 111.555 -> rounds UP to 112 cents
      expect(LkrMoney.lineTotalCents(333, 335), 112);

      expect(() => LkrMoney.lineTotalCents(-1, 1000), throwsArgumentError);
      expect(() => LkrMoney.lineTotalCents(100, -1), throwsArgumentError);
    });

    test('formats and parses milli-unit quantities cleanly', () {
      expect(LkrMoney.formatQuantity(1000), '1');
      expect(LkrMoney.formatQuantity(5000), '5');
      expect(LkrMoney.formatQuantity(1500), '1.5');
      expect(LkrMoney.formatQuantity(750), '0.75');
      expect(LkrMoney.formatQuantity(333), '0.333');
      expect(LkrMoney.formatQuantity(50), '0.05');
      expect(LkrMoney.formatQuantity(5), '0.005');
      expect(LkrMoney.formatQuantity(-1250), '-1.25');

      expect(LkrMoney.parseQuantityToMilliOrNull('5'), 5000);
      expect(LkrMoney.parseQuantityToMilliOrNull('1.5'), 1500);
      expect(LkrMoney.parseQuantityToMilliOrNull('0.75'), 750);
      expect(LkrMoney.parseQuantityToMilliOrNull('0.333'), 333);
      expect(LkrMoney.parseQuantityToMilliOrNull('0'), isNull);
      expect(LkrMoney.parseQuantityToMilliOrNull('-1.5'), isNull);
      expect(LkrMoney.parseQuantityToMilliOrNull('1.2345'), isNull);
      expect(LkrMoney.parseQuantityToMilliOrNull(''), isNull);
    });

    test('enforces safe 64-bit signed integer overflow detection', () {
      const maxInt64 = 9223372036854775807;
      const minInt64 = -9223372036854775808;

      expect(LkrMoney.safeAddCents(10000, 2550), 12550);
      expect(LkrMoney.safeSubtractCents(10000, 2550), 7450);
      expect(LkrMoney.safeMultiplyCents(17000, 5), 85000);

      expect(
        () => LkrMoney.safeAddCents(maxInt64, 1),
        throwsA(isA<MoneyOverflowException>()),
      );
      expect(
        () => LkrMoney.safeSubtractCents(minInt64, 1),
        throwsA(isA<MoneyOverflowException>()),
      );
      expect(
        () => LkrMoney.safeMultiplyCents(maxInt64, 2),
        throwsA(isA<MoneyOverflowException>()),
      );
      expect(
        () => LkrMoney.lineTotalCents(maxInt64, 2000),
        throwsA(isA<MoneyOverflowException>()),
      );
    });
  });

  group('TimeProvider Asia/Colombo business timezone', () {
    test(
        'evaluates dates, receipts, and daily cutoffs in Asia/Colombo (UTC+05:30)',
        () {
      // 2026-12-25T18:47:58.000Z == 2026-12-26T00:17:58.000+05:30
      // Demonstrates midnight boundary crossing where UTC is Dec 25 while Sri Lanka is Dec 26!
      final utcInstant = DateTime.utc(2026, 12, 25, 18, 47, 58);
      final provider = FixedTimeProvider(utcInstant.millisecondsSinceEpoch);

      expect(provider.businessTimezoneId, 'Asia/Colombo');
      expect(
        provider.formatDateTime(utcInstant.millisecondsSinceEpoch),
        '26 Dec 2026, 12:17 AM',
      );
      expect(
        provider.formatDateOnly(utcInstant.millisecondsSinceEpoch),
        '26 Dec 2026',
      );
      expect(
        provider.formatTimeOnly(utcInstant.millisecondsSinceEpoch),
        '12:17 AM',
      );
      expect(
        provider.formatCompactDateForReceipt(utcInstant.millisecondsSinceEpoch),
        '20261226',
      );
      expect(
        provider.formatIso8601Colombo(utcInstant.millisecondsSinceEpoch),
        '2026-12-26T00:17:58.000+05:30',
      );

      // Start of 2026-12-26 in Asia/Colombo is 2026-12-25T18:30:00.000Z
      final expectedStartOfDayUtc =
          DateTime.utc(2026, 12, 25, 18, 30, 0).millisecondsSinceEpoch;
      expect(provider.startOfTodayEpochMs(), expectedStartOfDayUtc);
    });
  });

  group('CredentialHasher PBKDF2-HMAC-SHA256 & Kotlin wire compatibility', () {
    test('generates unique salted PBKDF2 hashes and never leaks plaintext PINs',
        () {
      final hash1 = CredentialHasher.hashSecret('1234');
      final hash2 = CredentialHasher.hashSecret('1234');

      expect(hash1, isNot(equals(hash2)));
      expect(hash1.contains('1234'), isFalse);
      expect(hash1.startsWith('32000:'), isTrue);

      expect(CredentialHasher.verifySecret('1234', hash1), isTrue);
      expect(CredentialHasher.verifySecret('1234', hash2), isTrue);
      expect(CredentialHasher.verifySecret('0000', hash1), isFalse);
    });

    test(
        'verifies real Java/Kotlin SecretKeyFactory PBKDF2WithHmacSHA256 vectors bit-for-bit',
        () {
      // Generated directly via Java 21 javax.crypto.SecretKeyFactory("PBKDF2WithHmacSHA256")
      // using the exact algorithm in Kotlin CredentialHasher.kt:
      const kotlinPin1234Hash =
          '32000:AAECAwQFBgcICQoLDA0ODw:U4nzTjtx2L3r_FdAbiSFHT8JzmUrtPs4fPmDMMYhW3s';
      const kotlinPin0000Hash =
          '32000:8OHSw7Sllod4aVpLPC0eDw:MTwT5TUHvft5_7h_rSMuPY1McLzPw3dNaMk18FOtGHg';
      const kotlinOwnerPasswordHash =
          '32000:qrvM3e7_ABEiM0RVZneImQ:PQJLShXklV6ChNi3fuvKpy-gyIck7RJNA7o7Hl7VBHM';

      expect(CredentialHasher.verifySecret('1234', kotlinPin1234Hash), isTrue);
      expect(CredentialHasher.verifySecret('9999', kotlinPin1234Hash), isFalse);

      expect(CredentialHasher.verifySecret('0000', kotlinPin0000Hash), isTrue);
      expect(CredentialHasher.verifySecret('1234', kotlinPin0000Hash), isFalse);

      expect(
        CredentialHasher.verifySecret('Sampath#2026', kotlinOwnerPasswordHash),
        isTrue,
      );
    });

    test(
        'rejects malformed hashes, empty secrets, and non-URL-safe Base64 tampering',
        () {
      expect(() => CredentialHasher.hashSecret(''), throwsArgumentError);
      expect(
        () => CredentialHasher.deriveKey(
          rawSecret: '1234',
          salt: Uint8List(16),
          iterations: 0,
          derivedKeyLengthBytes: 32,
        ),
        throwsArgumentError,
      );

      expect(CredentialHasher.verifySecret('', '32000:abc:def'), isFalse);
      expect(CredentialHasher.verifySecret('1234', ''), isFalse);
      expect(CredentialHasher.verifySecret('1234', 'invalid-format'), isFalse);
      expect(CredentialHasher.verifySecret('1234', '0:AAEC:U4nz'), isFalse);
      expect(CredentialHasher.verifySecret('1234', '-5:AAEC:U4nz'), isFalse);
      expect(
        CredentialHasher.verifySecret(
          '1234',
          '32000:AAECAwQFBgcICQoLDA0ODw:U4nzTjtx2L3r+FdAbiSFHT8JzmUrtPs4fPmDMMYhW3s',
        ),
        isFalse,
      );
    });

    test(
        'InMemorySecureCredentialStore reads, writes, deletes, and clears tokens safely',
        () async {
      final store = InMemorySecureCredentialStore();
      expect(
        store.securityBacking,
        PlatformSecurityBacking.inMemoryFallback,
      );

      await store.writeSecret(key: 'token', value: 'jwt-123');
      expect(await store.readSecret(key: 'token'), 'jwt-123');

      await store.deleteSecret(key: 'token');
      expect(await store.readSecret(key: 'token'), isNull);

      await store.writeSecret(key: 'k1', value: 'v1');
      await store.clearAll();
      expect(await store.readSecret(key: 'k1'), isNull);
    });
  });
}

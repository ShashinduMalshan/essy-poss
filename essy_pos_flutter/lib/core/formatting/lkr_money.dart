/// Exact monetary and milli-unit quantity utilities for Sri Lankan Rupees (LKR).
///
/// Money is stored strictly in 64-bit signed integer minor units (cents: `100` = `Rs. 1.00`).
/// Quantities are stored strictly in 64-bit signed integer milli-units (`1000` = `1` whole unit).
/// `double` is intentionally never used anywhere in financial calculations or formatting.
library;

class MoneyOverflowException extends RangeError {
  MoneyOverflowException(super.message);
}

abstract final class LkrMoney {
  static const int centsPerRupee = 100;
  static const int milliUnitsPerWhole = 1000;

  static final BigInt _centsPerRupeeBig = BigInt.from(centsPerRupee);
  static final BigInt _milliPerWholeBig = BigInt.from(milliUnitsPerWhole);
  static final BigInt _halfMilliBig = BigInt.from(500);

  /// Exact 64-bit signed integer bounds matching SQLite INTEGER and Dart native VM `int`.
  static final BigInt minInt64Big = BigInt.parse('-9223372036854775808');
  static final BigInt maxInt64Big = BigInt.parse('9223372036854775807');

  static final RegExp _strictDecimalPattern = RegExp(
    r'^([+-])?(?:(\d+)(?:\.(\d*))?|\.(\d+))$',
  );

  /// Safely adds two LKR cent values, throwing [MoneyOverflowException] on 64-bit overflow.
  static int safeAddCents(int leftCents, int rightCents) {
    final sum = BigInt.from(leftCents) + BigInt.from(rightCents);
    return _requireInt64(
        sum, 'LKR addition overflow: $leftCents + $rightCents');
  }

  /// Safely subtracts [rightCents] from [leftCents], throwing [MoneyOverflowException] on 64-bit overflow.
  static int safeSubtractCents(int leftCents, int rightCents) {
    final diff = BigInt.from(leftCents) - BigInt.from(rightCents);
    return _requireInt64(
      diff,
      'LKR subtraction overflow: $leftCents - $rightCents',
    );
  }

  /// Safely multiplies [cents] by an integer [multiplier], throwing [MoneyOverflowException] on 64-bit overflow.
  static int safeMultiplyCents(int cents, int multiplier) {
    final product = BigInt.from(cents) * BigInt.from(multiplier);
    return _requireInt64(
      product,
      'LKR multiplication overflow: $cents * $multiplier',
    );
  }

  /// Calculates exact line total in cents from [unitPriceCents] (per whole unit)
  /// and [quantityMilli] (`1000` = `1.000` unit) using deterministic `HALF_UP` rounding.
  ///
  /// Matches Kotlin `LkrMoney.lineTotalCents` bit-for-bit.
  static int lineTotalCents(int unitPriceCents, int quantityMilli) {
    if (unitPriceCents < 0) {
      throw ArgumentError.value(
        unitPriceCents,
        'unitPriceCents',
        'Unit price cannot be negative',
      );
    }
    if (quantityMilli < 0) {
      throw ArgumentError.value(
        quantityMilli,
        'quantityMilli',
        'Quantity cannot be negative',
      );
    }
    final product = BigInt.from(unitPriceCents) * BigInt.from(quantityMilli);
    final rounded = (product + _halfMilliBig) ~/ _milliPerWholeBig;
    return _requireInt64(
      rounded,
      'Line total overflow for price=$unitPriceCents, qtyMilli=$quantityMilli',
    );
  }

  /// Formats exact LKR cents into Sri Lankan retail display without `double`:
  /// - `0` -> `"Rs. 0.00"`
  /// - `125050` -> `"Rs. 1,250.50"`
  /// - `-2500` -> `"-Rs. 25.00"`
  static String format(
    int cents, {
    bool includePrefix = true,
    String prefix = 'Rs. ',
  }) {
    final bigCents = BigInt.from(cents);
    final isNegative = bigCents.isNegative;
    final absCents = bigCents.abs();

    final wholeRupees = absCents ~/ _centsPerRupeeBig;
    final minorCents = (absCents % _centsPerRupeeBig).toInt();

    final groupedWhole = _groupThousands(wholeRupees.toString());
    final minorDigits = minorCents.toString().padLeft(2, '0');

    final buffer = StringBuffer();
    if (isNegative) {
      buffer.write('-');
    }
    if (includePrefix) {
      buffer.write(prefix);
    }
    buffer
      ..write(groupedWhole)
      ..write('.')
      ..write(minorDigits);
    return buffer.toString();
  }

  /// Parses user-entered decimal LKR text (e.g. `"150"`, `"150.5"`, `"1,250.75"`)
  /// into exact integer cents.
  ///
  /// Returns `0` for blank strings, and `null` if malformed, > 2 decimal places,
  /// or outside signed 64-bit integer range (matching Kotlin `LkrMoney.parseToCentsOrNull`).
  static int? parseToCentsOrNull(String rawInput) {
    final cleaned = rawInput.trim().replaceAll(',', '');
    if (cleaned.isEmpty) {
      return 0;
    }
    final match = _strictDecimalPattern.firstMatch(cleaned);
    if (match == null) {
      return null;
    }

    final sign = match.group(1);
    final wholePart = match.group(2) ?? '0';
    final fractionalPart = match.group(3) ?? match.group(4) ?? '';

    if (fractionalPart.length > 2) {
      return null;
    }

    final paddedFraction = fractionalPart.padRight(2, '0');
    final unsignedCents = BigInt.parse(wholePart) * _centsPerRupeeBig +
        BigInt.parse(paddedFraction);
    final signedCents = sign == '-' ? -unsignedCents : unsignedCents;

    if (signedCents < minInt64Big || signedCents > maxInt64Big) {
      return null;
    }
    return signedCents.toInt();
  }

  /// Formats milli-unit quantity without trailing fractional zeros:
  /// - `1000` -> `"1"`
  /// - `5000` -> `"5"`
  /// - `1500` -> `"1.5"`
  /// - `750` -> `"0.75"`
  /// - `333` -> `"0.333"`
  static String formatQuantity(int quantityMilli) {
    final bigMilli = BigInt.from(quantityMilli);
    if (bigMilli % _milliPerWholeBig == BigInt.zero) {
      return (bigMilli ~/ _milliPerWholeBig).toString();
    }

    final isNegative = bigMilli.isNegative;
    final absMilli = bigMilli.abs();
    final whole = absMilli ~/ _milliPerWholeBig;
    final rem = (absMilli % _milliPerWholeBig).toInt();
    final trimmedFraction =
        rem.toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '');

    final signPrefix = isNegative ? '-' : '';
    return '$signPrefix$whole.$trimmedFraction';
  }

  /// Parses user-entered positive quantity string (e.g. `"5"`, `"0.5"`, `"1.25"`, `"0.333"`)
  /// into exact milli-units.
  ///
  /// Rejects zero, negative values, > 3 decimal places, malformed input, and 64-bit overflow.
  static int? parseQuantityToMilliOrNull(String rawInput) {
    final cleaned = rawInput.trim();
    if (cleaned.isEmpty) {
      return null;
    }
    final match = _strictDecimalPattern.firstMatch(cleaned);
    if (match == null) {
      return null;
    }

    final sign = match.group(1);
    if (sign == '-') {
      return null;
    }

    final wholePart = match.group(2) ?? '0';
    final fractionalPart = match.group(3) ?? match.group(4) ?? '';

    if (fractionalPart.length > 3) {
      return null;
    }

    final paddedFraction = fractionalPart.padRight(3, '0');
    final milli = BigInt.parse(wholePart) * _milliPerWholeBig +
        BigInt.parse(paddedFraction);

    if (milli <= BigInt.zero || milli > maxInt64Big) {
      return null;
    }
    return milli.toInt();
  }

  static int _requireInt64(BigInt value, String errorMessage) {
    if (value < minInt64Big || value > maxInt64Big) {
      throw MoneyOverflowException(errorMessage);
    }
    return value.toInt();
  }

  static String _groupThousands(String digits) {
    if (digits.length <= 3) {
      return digits;
    }
    final buffer = StringBuffer();
    final firstGroupLength = digits.length % 3;
    if (firstGroupLength > 0) {
      buffer.write(digits.substring(0, firstGroupLength));
    }
    for (var i = firstGroupLength; i < digits.length; i += 3) {
      if (buffer.isNotEmpty) {
        buffer.write(',');
      }
      buffer.write(digits.substring(i, i + 3));
    }
    return buffer.toString();
  }
}

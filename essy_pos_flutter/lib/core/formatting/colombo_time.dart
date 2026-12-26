import 'package:intl/intl.dart';

/// Consistent `Asia/Colombo` (`UTC+05:30`) business time utilities.
///
/// Operational timestamps are persisted in SQLite as UTC epoch milliseconds (`int`)
/// so multi-device cloud synchronization remains timezone-safe, while all daily
/// reporting cutoffs, receipts, and display strings evaluate deterministically in
/// Sri Lanka Standard Time (`Asia/Colombo`, fixed `UTC+05:30` with no DST).
abstract class TimeProvider {
  const TimeProvider();

  static const String colomboTimezoneId = 'Asia/Colombo';
  static const Duration colomboUtcOffset = Duration(hours: 5, minutes: 30);

  static final DateFormat _dateTimeFormat =
      DateFormat('dd MMM yyyy, hh:mm a', 'en_US');
  static final DateFormat _dateOnlyFormat = DateFormat('dd MMM yyyy', 'en_US');
  static final DateFormat _timeOnlyFormat = DateFormat('hh:mm a', 'en_US');
  static final DateFormat _receiptDateFormat = DateFormat('yyyyMMdd', 'en_US');

  /// Current UTC epoch timestamp in milliseconds.
  int nowEpochMs();

  /// Business timezone identifier (`"Asia/Colombo"`).
  String get businessTimezoneId => colomboTimezoneId;

  /// Converts a UTC [epochMs] timestamp into a wall-clock [DateTime] whose
  /// `year`, `month`, `day`, `hour`, `minute`, `second`, and `millisecond`
  /// fields represent local Sri Lankan business time (`Asia/Colombo`).
  DateTime toColomboWallDateTime(int epochMs) {
    return DateTime.fromMillisecondsSinceEpoch(epochMs, isUtc: true)
        .add(colomboUtcOffset);
  }

  /// Returns the UTC epoch milliseconds corresponding to `00:00:00.000`
  /// (`Asia/Colombo`) of the current Sri Lankan business day.
  int startOfTodayEpochMs() => startOfBusinessDayEpochMs(nowEpochMs());

  /// Returns the UTC epoch milliseconds corresponding to `00:00:00.000`
  /// (`Asia/Colombo`) for the business day containing [epochMs].
  int startOfBusinessDayEpochMs(int epochMs) {
    final wall = toColomboWallDateTime(epochMs);
    final midnightWall = DateTime.utc(wall.year, wall.month, wall.day);
    return midnightWall.subtract(colomboUtcOffset).millisecondsSinceEpoch;
  }

  /// Formats [epochMs] as `"dd MMM yyyy, hh:mm a"` in `Asia/Colombo`
  /// (matching Kotlin `TimeProvider.formatDateTime`).
  String formatDateTime(int epochMs) {
    return _dateTimeFormat.format(toColomboWallDateTime(epochMs));
  }

  /// Formats [epochMs] as `"dd MMM yyyy"` in `Asia/Colombo`.
  String formatDateOnly(int epochMs) {
    return _dateOnlyFormat.format(toColomboWallDateTime(epochMs));
  }

  /// Formats [epochMs] as `"hh:mm a"` in `Asia/Colombo`
  /// (matching Kotlin `TimeProvider.formatTimeOnly`).
  String formatTimeOnly(int epochMs) {
    return _timeOnlyFormat.format(toColomboWallDateTime(epochMs));
  }

  /// Formats [epochMs] as `"yyyyMMdd"` in `Asia/Colombo` for receipt numbers
  /// (e.g. `C1-20261226-0001`, matching Kotlin `TimeProvider.formatCompactDateForReceipt`).
  String formatCompactDateForReceipt(int epochMs) {
    return _receiptDateFormat.format(toColomboWallDateTime(epochMs));
  }

  /// Formats [epochMs] as an ISO-8601 timestamp with explicit `+05:30` offset
  /// suitable for audit logs and cloud sync payloads.
  String formatIso8601Colombo(int epochMs) {
    final wall = toColomboWallDateTime(epochMs);
    String pad2(int n) => n.toString().padLeft(2, '0');
    String pad3(int n) => n.toString().padLeft(3, '0');
    final y = wall.year.toString().padLeft(4, '0');
    return '$y-${pad2(wall.month)}-${pad2(wall.day)}'
        'T${pad2(wall.hour)}:${pad2(wall.minute)}:${pad2(wall.second)}'
        '.${pad3(wall.millisecond)}+05:30';
  }
}

class SystemTimeProvider extends TimeProvider {
  const SystemTimeProvider();

  @override
  int nowEpochMs() => DateTime.now().toUtc().millisecondsSinceEpoch;
}

class FixedTimeProvider extends TimeProvider {
  FixedTimeProvider(this._fixedEpochMs);

  int _fixedEpochMs;

  @override
  int nowEpochMs() => _fixedEpochMs;

  void setEpochMs(int epochMs) {
    _fixedEpochMs = epochMs;
  }
}

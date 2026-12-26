import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:flutter/foundation.dart';

/// Immutable view of a shop staff member (never exposes plaintext or hashed PIN).
@immutable
class CashierAccountModel {
  const CashierAccountModel({
    required this.membershipId,
    required this.shopId,
    required this.userId,
    required this.fullName,
    required this.phoneOrUsername,
    required this.role,
    required this.isUserActive,
    required this.isMembershipActive,
    required this.failedPinAttempts,
    this.pinLockedUntilEpochMs,
    this.pinUpdatedAtEpochMs,
    required this.createdAtEpochMs,
  });

  final String membershipId;
  final String shopId;
  final String userId;
  final String fullName;
  final String phoneOrUsername;
  final UserRole role;
  final bool isUserActive;
  final bool isMembershipActive;
  final int failedPinAttempts;
  final int? pinLockedUntilEpochMs;
  final int? pinUpdatedAtEpochMs;
  final int createdAtEpochMs;

  bool get isActive => isUserActive && isMembershipActive;
}

@immutable
class CreateCashierInput {
  const CreateCashierInput({
    required this.fullName,
    required this.phoneOrUsername,
    required this.pin,
    required this.role,
  });

  final String fullName;
  final String phoneOrUsername;
  final String pin;
  final UserRole role;
}

@immutable
class UpdateCashierInput {
  const UpdateCashierInput({
    required this.targetUserId,
    this.fullName,
    this.role,
    this.isActive,
  });

  final String targetUserId;
  final String? fullName;
  final UserRole? role;
  final bool? isActive;
}

@immutable
class ResetCashierPinInput {
  const ResetCashierPinInput({
    required this.targetUserId,
    required this.newPin,
  });

  final String targetUserId;
  final String newPin;
}

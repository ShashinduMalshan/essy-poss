import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_models.dart';

/// OWNER-authorized shop staff management repository contract.
///
/// Every operation revalidates [actor] and `PosPermission.manageCashiers` inside
/// a SQLite transaction, enforces strict shop isolation, and protects the last
/// active `OWNER` from deactivation or demotion.
abstract interface class CashierRepository {
  Future<PosResult<List<CashierAccountModel>>> listShopCashiers({
    required AuthActorContext actor,
  });

  Future<PosResult<CashierAccountModel>> createCashier({
    required AuthActorContext actor,
    required CreateCashierInput input,
  });

  Future<PosResult<CashierAccountModel>> updateCashier({
    required AuthActorContext actor,
    required UpdateCashierInput input,
  });

  Future<PosResult<void>> resetCashierPin({
    required AuthActorContext actor,
    required ResetCashierPinInput input,
  });
}

import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_repository.dart';

/// Domain use case for atomic offline cash checkout.
class CompleteCashSaleUseCase {
  const CompleteCashSaleUseCase(this._repository);

  final CheckoutRepository _repository;

  CheckoutValidationResult preValidate(CheckoutRequest request) {
    if (request.clientTransactionId.trim().isEmpty) {
      return const CheckoutValidationResult.invalid(
        errorCode: CheckoutValidationErrorCode.invalidClientTransactionId,
        message: 'Invalid checkout session token.',
      );
    }
    if (request.discountCents < 0) {
      return const CheckoutValidationResult.invalid(
        errorCode: CheckoutValidationErrorCode.invalidDiscount,
        message: 'Discount cannot be negative.',
      );
    }
    if (request.cashReceivedCents <= 0) {
      return const CheckoutValidationResult.invalid(
        errorCode: CheckoutValidationErrorCode.cashReceivedMustBePositive,
        message: 'Cash received must be greater than Rs. 0.00.',
      );
    }
    return const CheckoutValidationResult.valid();
  }

  Future<PosResult<CheckoutResult>> execute({
    required AuthenticatedCheckoutContext context,
    required CheckoutRequest request,
  }) async {
    final preCheck = preValidate(request);
    if (!preCheck.isValid) {
      return PosError(
        preCheck.message!,
        code: preCheck.errorCode!.name,
      );
    }
    return _repository.completeCashSale(
      context: context,
      request: request,
    );
  }
}

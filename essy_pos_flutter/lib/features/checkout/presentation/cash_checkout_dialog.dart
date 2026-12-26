import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Offline cash payment modal with quick Sri Lankan Rupee denominations,
/// live exact-integer change/shortfall calculation, and pinned primary CTA.
class CashCheckoutDialog extends ConsumerStatefulWidget {
  const CashCheckoutDialog({
    super.key,
    required this.totalDueCents,
    required this.itemCount,
  });

  final int totalDueCents;
  final int itemCount;

  static const Key cashInputKey = Key('checkout_cash_input');
  static const Key completeSaleButtonKey = Key('checkout_complete_button');
  static const Key exactCashButtonKey = Key('checkout_exact_button');

  @override
  ConsumerState<CashCheckoutDialog> createState() => _CashCheckoutDialogState();
}

class _CashCheckoutDialogState extends ConsumerState<CashCheckoutDialog> {
  late final TextEditingController _cashController;
  String? _localError;

  static const List<int> _quickDenominationsCents = <int>[
    10000, // Rs. 100
    50000, // Rs. 500
    100000, // Rs. 1,000
    200000, // Rs. 2,000
    500000, // Rs. 5,000
  ];

  @override
  void initState() {
    super.initState();
    _cashController = TextEditingController(
      text: LkrMoney.format(widget.totalDueCents, includePrefix: false),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(checkoutControllerProvider.notifier).ensureSessionToken();
      }
    });
  }

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  int? get _parsedCashCents =>
      LkrMoney.parseToCentsOrNull(_cashController.text);

  void _setCashCents(int cents) {
    setState(() {
      _localError = null;
      _cashController.text = LkrMoney.format(cents, includePrefix: false);
    });
  }

  Future<void> _completeSale() async {
    final l10n = AppLocalizations.of(context);
    final cashCents = _parsedCashCents;
    if (cashCents == null || cashCents <= 0) {
      setState(() => _localError = l10n.checkoutErrorCashPositive);
      return;
    }
    setState(() => _localError = null);

    final result = await ref
        .read(checkoutControllerProvider.notifier)
        .submitCashCheckout(cashReceivedCents: cashCents);

    if (!mounted || result == null) {
      return;
    }

    switch (result) {
      case PosSuccess<CheckoutResult>(data: final completed):
        Navigator.of(context).pop(completed.receipt);
      case PosError<CheckoutResult>(message: final msg):
        setState(() => _localError = msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final checkoutState = ref.watch(checkoutControllerProvider);

    final cashCents = _parsedCashCents ?? 0;
    final diffCents = cashCents - widget.totalDueCents;
    final isSufficient = _parsedCashCents != null &&
        cashCents > 0 &&
        cashCents >= widget.totalDueCents;

    return AlertDialog(
      title: Text(l10n.checkoutTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(spacing.md),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: EssyShapes.borderMedium,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.checkoutTotalDue,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      LkrMoney.format(widget.totalDueCents),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing.md),
              TextField(
                key: CashCheckoutDialog.cashInputKey,
                controller: _cashController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() => _localError = null),
                decoration: InputDecoration(
                  labelText: l10n.checkoutCashReceived,
                  prefixText: '${l10n.currencyPrefix} ',
                ),
              ),
              SizedBox(height: spacing.sm),
              Wrap(
                spacing: spacing.xs,
                runSpacing: spacing.xs,
                children: [
                  OutlinedButton(
                    key: CashCheckoutDialog.exactCashButtonKey,
                    onPressed: checkoutState.isSubmitting
                        ? null
                        : () => _setCashCents(widget.totalDueCents),
                    child: Text(l10n.checkoutExactCash),
                  ),
                  for (final denom in _quickDenominationsCents)
                    OutlinedButton(
                      onPressed: checkoutState.isSubmitting
                          ? null
                          : () => _setCashCents(denom),
                      child: Text(LkrMoney.format(denom)),
                    ),
                ],
              ),
              SizedBox(height: spacing.md),
              Container(
                padding: EdgeInsets.all(spacing.md),
                decoration: BoxDecoration(
                  color: isSufficient
                      ? ext.successContainer
                      : theme.colorScheme.errorContainer,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isSufficient
                            ? l10n.checkoutBalanceChange
                            : l10n.checkoutShortfall,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: isSufficient
                              ? ext.onSuccessContainer
                              : theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    Text(
                      LkrMoney.format(isSufficient ? diffCents : -diffCents),
                      key: const Key('checkout_change_amount'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: isSufficient
                            ? ext.onSuccessContainer
                            : theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
              if (_localError != null) ...[
                SizedBox(height: spacing.sm),
                Text(
                  _localError!,
                  key: const Key('checkout_error_text'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: checkoutState.isSubmitting
              ? null
              : () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: CashCheckoutDialog.completeSaleButtonKey,
          onPressed: (checkoutState.isSubmitting || !isSufficient)
              ? null
              : _completeSale,
          child: Text(
            checkoutState.isSubmitting
                ? l10n.checkoutSaving
                : l10n.checkoutCompleteSale,
          ),
        ),
      ],
    );
  }
}

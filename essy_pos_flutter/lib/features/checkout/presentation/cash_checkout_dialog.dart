import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Modern offline cash payment modal matching the Essy POS Cash Payment design:
/// clean white header, TOTAL PAYABLE card, emerald-bordered CASH RECEIVED input,
/// quick Sri Lankan Rupee denominations + Exact pill, live integer-cent CHANGE
/// DUE card with Sri Lankan note breakdown, built-in numeric keypad, and atomic
/// emerald COMPLETE SALE CTA.
class CashCheckoutDialog extends ConsumerStatefulWidget {
  const CashCheckoutDialog({
    super.key,
    required this.totalDueCents,
    required this.itemCount,
  });

  final int totalDueCents;
  final int itemCount;

  static const Key dialogKey = Key('cash_checkout_dialog');
  static const Key cashInputKey = Key('checkout_cash_input');
  static const Key completeSaleButtonKey = Key('checkout_complete_button');
  static const Key exactCashButtonKey = Key('checkout_exact_button');
  static const Key changeAmountKey = Key('checkout_change_amount');
  static const Key errorTextKey = Key('checkout_error_text');

  static Key denomButtonKey(int cents) => Key('checkout_denom_$cents');

  @override
  ConsumerState<CashCheckoutDialog> createState() => _CashCheckoutDialogState();
}

class _CashCheckoutDialogState extends ConsumerState<CashCheckoutDialog> {
  late final TextEditingController _cashController;
  String? _localError;
  bool _hasEdited = false;

  static const List<int> _quickDenominationsCents = <int>[
    50000, // Rs. 500
    100000, // Rs. 1,000
    200000, // Rs. 2,000
    500000, // Rs. 5,000
  ];

  /// Sri Lankan Rupee note/coin denominations in exact integer cents.
  static const List<int> _sriLankanNotesCents = <int>[
    500000, // Rs. 5,000
    100000, // Rs. 1,000
    50000, // Rs. 500
    10000, // Rs. 100
    5000, // Rs. 50
    2000, // Rs. 20
    1000, // Rs. 10
    500, // Rs. 5
    200, // Rs. 2
    100, // Rs. 1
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
      _hasEdited = false;
      _cashController.text = LkrMoney.format(cents, includePrefix: false);
    });
  }

  void _appendKeypadDigits(String digits) {
    setState(() {
      _localError = null;
      final current =
          _hasEdited ? _cashController.text.replaceAll(',', '').trim() : '';
      final next = '$current$digits';
      if (next.length > 10) {
        return;
      }
      _hasEdited = true;
      _cashController.text = next;
    });
  }

  void _backspaceKeypad() {
    setState(() {
      _localError = null;
      final current = _cashController.text.replaceAll(',', '').trim();
      if (!_hasEdited) {
        _hasEdited = true;
        _cashController.text = '';
        return;
      }
      if (current.isNotEmpty) {
        _cashController.text = current.substring(0, current.length - 1);
      }
    });
  }

  /// Pure integer-cent Sri Lankan Rupee note breakdown string (zero `double`).
  String? _formatNoteBreakdown(int changeCents) {
    if (changeCents < 100) {
      return null;
    }
    var remaining = changeCents;
    final parts = <String>[];
    for (final noteCents in _sriLankanNotesCents) {
      final count = remaining ~/ noteCents;
      if (count > 0) {
        final noteRupees = noteCents ~/ 100;
        final label = _formatWholeRupees(noteRupees);
        parts.add('$count × Rs. $label');
        remaining -= count * noteCents;
      }
      if (parts.length >= 4 || remaining < 100) {
        break;
      }
    }
    if (parts.isEmpty) {
      return null;
    }
    return 'Give ${parts.join(', ')}';
  }

  String _formatWholeRupees(int rupees) {
    final s = rupees.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(s[i]);
    }
    return buf.toString();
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
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final ext = context.essyColors;
    final isDark = theme.brightness == Brightness.dark;
    final checkoutState = ref.watch(checkoutControllerProvider);
    final session = ref.watch(authenticatedSessionContextProvider);

    final cashCents = _parsedCashCents ?? 0;
    final diffCents = cashCents - widget.totalDueCents;
    final isSufficient = _parsedCashCents != null &&
        cashCents > 0 &&
        cashCents >= widget.totalDueCents;
    final noteBreakdown =
        isSufficient && diffCents > 0 ? _formatNoteBreakdown(diffCents) : null;

    return Dialog(
      key: CashCheckoutDialog.dialogKey,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      clipBehavior: Clip.antiAlias,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clean White Header Bar
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(color: colors.outlineVariant),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: checkoutState.isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: colors.onSurface,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          l10n.checkoutTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          session != null
                              ? '${l10n.checkoutTotalBillItems(widget.itemCount)} • ${session.userFullName}'
                              : l10n.checkoutTotalBillItems(widget.itemCount),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Scrollable Payment Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // TOTAL PAYABLE Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.checkoutTotalDue.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            LkrMoney.format(widget.totalDueCents),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w900,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // CASH RECEIVED Emerald-Bordered Card
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: EssyColors.kadeEmeraldLight,
                          width: 1.8,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.checkoutCashReceived.toUpperCase()} (${l10n.currencyPrefix})',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: EssyColors.kadeEmeraldLight,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          TextField(
                            key: CashCheckoutDialog.cashInputKey,
                            controller: _cashController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setState(() {
                              _localError = null;
                              _hasEdited = true;
                            }),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSurface,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 2),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              hintText: '0.00',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Quick Cash Denominations + Exact Pill
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final denom in _quickDenominationsCents)
                          OutlinedButton(
                            key: CashCheckoutDialog.denomButtonKey(denom),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: colors.surface,
                              foregroundColor: colors.onSurface,
                              side: BorderSide(color: colors.outlineVariant),
                              minimumSize: const Size(64, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: checkoutState.isSubmitting
                                ? null
                                : () => _setCashCents(denom),
                            child: Text(
                              LkrMoney.format(denom),
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        OutlinedButton(
                          key: CashCheckoutDialog.exactCashButtonKey,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: isDark
                                ? EssyColors.darkGreen.withOpacity(0.4)
                                : const Color(0xFFECFDF5),
                            foregroundColor: isDark
                                ? const Color(0xFF86EFAC)
                                : EssyColors.darkGreen,
                            side: BorderSide(
                              color:
                                  EssyColors.kadeEmeraldLight.withOpacity(0.4),
                            ),
                            minimumSize: const Size(64, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: checkoutState.isSubmitting
                              ? null
                              : () => _setCashCents(widget.totalDueCents),
                          child: Text(
                            l10n.checkoutExactCash,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Live Change / Shortfall Summary Card with LKR Note Breakdown
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSufficient
                            ? (isDark
                                ? ext.successContainer
                                : const Color(0xFFDCFCE7))
                            : colors.errorContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSufficient
                              ? ext.success.withOpacity(0.45)
                              : colors.error.withOpacity(0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isSufficient
                                    ? Icons.payments_outlined
                                    : Icons.warning_amber_rounded,
                                size: 16,
                                color: isSufficient
                                    ? (isDark
                                        ? ext.onSuccessContainer
                                        : EssyColors.darkGreen)
                                    : colors.onErrorContainer,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                (isSufficient
                                        ? l10n.checkoutBalanceChange
                                        : l10n.checkoutShortfall)
                                    .toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isSufficient
                                      ? (isDark
                                          ? ext.onSuccessContainer
                                          : EssyColors.darkGreen)
                                      : colors.onErrorContainer,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            LkrMoney.format(
                              isSufficient ? diffCents : -diffCents,
                            ),
                            key: CashCheckoutDialog.changeAmountKey,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: isSufficient
                                  ? (isDark
                                      ? ext.onSuccessContainer
                                      : ext.success)
                                  : colors.onErrorContainer,
                              fontWeight: FontWeight.w900,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                          if (noteBreakdown != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              noteBreakdown,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? ext.onSuccessContainer.withOpacity(0.85)
                                    : EssyColors.darkGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ] else if (!isSufficient) ...[
                            const SizedBox(height: 2),
                            Text(
                              l10n.checkoutInsufficientAmount(
                                LkrMoney.format(-diffCents),
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onErrorContainer,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    if (_localError != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.all(spacing.sm),
                        decoration: BoxDecoration(
                          color: colors.errorContainer,
                          borderRadius: EssyShapes.borderSmall,
                        ),
                        child: Text(
                          _localError!,
                          key: CashCheckoutDialog.errorTextKey,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onErrorContainer,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 8),

                    // Built-in Compact Numeric Keypad
                    _CashNumericKeypad(
                      enabled: !checkoutState.isSubmitting,
                      onDigits: _appendKeypadDigits,
                      onBackspace: _backspaceKeypad,
                    ),
                  ],
                ),
              ),
            ),

            // Pinned Bottom Complete Sale CTA + Offline Ledger Caption
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(color: colors.outlineVariant),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                spacing.md,
                spacing.sm,
                spacing.md,
                spacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      key: CashCheckoutDialog.completeSaleButtonKey,
                      style: FilledButton.styleFrom(
                        backgroundColor: EssyColors.kadeEmeraldLight,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: (checkoutState.isSubmitting || !isSufficient)
                          ? null
                          : _completeSale,
                      child: checkoutState.isSubmitting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(l10n.checkoutSaving),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${l10n.checkoutCompleteSale.toUpperCase()} '
                                    '(${LkrMoney.format(widget.totalDueCents)})',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          l10n.statusOfflineReady,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CashNumericKeypad extends StatelessWidget {
  const _CashNumericKeypad({
    required this.enabled,
    required this.onDigits,
    required this.onBackspace,
  });

  final bool enabled;
  final ValueChanged<String> onDigits;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final rows = <List<String>>[
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['00', '0', 'BACK'],
    ];

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: 6),
          Row(
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) const SizedBox(width: 6),
                Expanded(
                  child: _KeypadTile(
                    label: rows[r][c],
                    enabled: enabled,
                    onTap: () {
                      final key = rows[r][c];
                      if (key == 'BACK') {
                        onBackspace();
                      } else {
                        onDigits(key);
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _KeypadTile extends StatelessWidget {
  const _KeypadTile({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isBack = label == 'BACK';

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key('checkout_keypad_${label.toLowerCase()}'),
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? onTap : null,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: isBack
              ? Icon(
                  Icons.backspace_outlined,
                  size: 20,
                  color: colors.onSurface,
                )
              : Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
        ),
      ),
    );
  }
}

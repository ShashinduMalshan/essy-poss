import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:flutter/material.dart';

/// Accessible, large-target numeric PIN keypad optimized for rush-hour billing
/// on 360dp low-end Android phones as well as tablets and desktop counters.
///
/// Never echoes plaintext PIN digits visually or in logs.
class PinKeypadWidget extends StatelessWidget {
  const PinKeypadWidget({
    super.key,
    required this.pinLength,
    required this.onDigitPressed,
    required this.onBackspacePressed,
    required this.onClearPressed,
    required this.onSubmitPressed,
    required this.submitLabel,
    this.minLength = 4,
    this.maxLength = 6,
    this.isBusy = false,
    this.isDisabled = false,
  });

  static const Key dotsKey = Key('pin_pad_dots');
  static const Key clearButtonKey = Key('pin_pad_clear');
  static const Key backspaceButtonKey = Key('pin_pad_backspace');
  static const Key submitButtonKey = Key('pin_pad_submit');

  static Key digitKey(String digit) => Key('pin_pad_digit_$digit');

  final int pinLength;
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspacePressed;
  final VoidCallback onClearPressed;
  final VoidCallback onSubmitPressed;
  final String submitLabel;
  final int minLength;
  final int maxLength;
  final bool isBusy;
  final bool isDisabled;

  bool get _canEnterDigits => !isBusy && !isDisabled && pinLength < maxLength;
  bool get _canEdit => !isBusy && !isDisabled && pinLength > 0;
  bool get _canSubmit => !isBusy && !isDisabled && pinLength >= minLength;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isLargeLayout = width >= EssyBreakpoints.twoPaneBillingWidth;
    final keyHeight = isLargeLayout ? 60.0 : 54.0;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            key: dotsKey,
            label: l10n.authPinDotsSemantics(pinLength, maxLength),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(maxLength, (index) {
                  final filled = index < pinLength;
                  return Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? colors.primary : Colors.transparent,
                      border: Border.all(
                        color: filled ? colors.primary : colors.outline,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildRow(context, const ['1', '2', '3'], keyHeight),
          const SizedBox(height: 10),
          _buildRow(context, const ['4', '5', '6'], keyHeight),
          const SizedBox(height: 10),
          _buildRow(context, const ['7', '8', '9'], keyHeight),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: l10n.authPinClearSemantics,
                  child: SizedBox(
                    height: keyHeight,
                    child: OutlinedButton(
                      key: clearButtonKey,
                      onPressed: _canEdit ? onClearPressed : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(48, keyHeight),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      child: Text(
                        l10n.authPinClearLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DigitButton(
                  digit: '0',
                  height: keyHeight,
                  enabled: _canEnterDigits,
                  onPressed: () => onDigitPressed('0'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  button: true,
                  label: l10n.authPinBackspaceSemantics,
                  child: SizedBox(
                    height: keyHeight,
                    child: OutlinedButton(
                      key: backspaceButtonKey,
                      onPressed: _canEdit ? onBackspacePressed : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(48, keyHeight),
                      ),
                      child: const Icon(Icons.backspace_outlined, size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              key: submitButtonKey,
              onPressed: _canSubmit ? onSubmitPressed : null,
              child: isBusy
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colors.onPrimary,
                      ),
                    )
                  : Text(
                      submitLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<String> digits, double height) {
    return Row(
      children: [
        for (var i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _DigitButton(
              digit: digits[i],
              height: height,
              enabled: _canEnterDigits,
              onPressed: () => onDigitPressed(digits[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _DigitButton extends StatelessWidget {
  const _DigitButton({
    required this.digit,
    required this.height,
    required this.enabled,
    required this.onPressed,
  });

  final String digit;
  final double height;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: l10n.authPinDigitSemantics(digit),
      child: SizedBox(
        height: height,
        child: FilledButton.tonal(
          key: PinKeypadWidget.digitKey(digit),
          onPressed: enabled ? onPressed : null,
          style: FilledButton.styleFrom(
            minimumSize: Size(48, height),
            shape: RoundedRectangleBorder(
              borderRadius: EssyShapes.borderMedium,
            ),
          ),
          child: Text(
            digit,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

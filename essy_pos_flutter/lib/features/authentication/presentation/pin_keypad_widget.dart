import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:flutter/material.dart';

/// Accessible, large-target numeric PIN keypad styled after the Essy POS
/// showcase (clean rounded 3×4 keys, circular PIN dots, emerald submit CTA).
///
/// Supports both light surfaces (`/login`) and dark-emerald surfaces (`/lock`,
/// `onDarkSurface: true`). Never echoes plaintext PIN digits visually or in logs.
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
    this.onDarkSurface = false,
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
  final bool onDarkSurface;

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
    final keyHeight = isLargeLayout ? 58.0 : 52.0;

    final filledDotColor = onDarkSurface ? Colors.white : colors.primary;
    final emptyDotBorder =
        onDarkSurface ? Colors.white.withOpacity(0.55) : colors.outline;
    final keyBg = onDarkSurface
        ? Colors.white
        : colors.surfaceContainerHighest.withOpacity(0.75);
    final keyFg = onDarkSurface ? EssyColors.inkPrimaryLight : colors.onSurface;
    final keyBorder =
        onDarkSurface ? Colors.white.withOpacity(0.9) : colors.outlineVariant;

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
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? filledDotColor : Colors.transparent,
                      border: Border.all(
                        color: filled ? filledDotColor : emptyDotBorder,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildRow(const ['1', '2', '3'], keyHeight, keyBg, keyFg, keyBorder),
          const SizedBox(height: 10),
          _buildRow(const ['4', '5', '6'], keyHeight, keyBg, keyFg, keyBorder),
          const SizedBox(height: 10),
          _buildRow(const ['7', '8', '9'], keyHeight, keyBg, keyFg, keyBorder),
          const SizedBox(height: 10),
          Row(
            children: [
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
                        backgroundColor: keyBg,
                        foregroundColor: keyFg,
                        side: BorderSide(color: keyBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: EssyShapes.borderMedium,
                        ),
                      ),
                      child: const Icon(Icons.backspace_outlined, size: 22),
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
                  backgroundColor: keyBg,
                  foregroundColor: keyFg,
                  borderColor: keyBorder,
                  onPressed: () => onDigitPressed('0'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  button: true,
                  label: submitLabel,
                  child: SizedBox(
                    height: keyHeight,
                    child: FilledButton(
                      key: submitButtonKey,
                      onPressed: _canSubmit ? onSubmitPressed : null,
                      style: FilledButton.styleFrom(
                        minimumSize: Size(48, keyHeight),
                        backgroundColor: EssyColors.kadeEmeraldLight,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: onDarkSurface
                            ? Colors.white.withOpacity(0.2)
                            : colors.surfaceContainerHighest,
                        shape: RoundedRectangleBorder(
                          borderRadius: EssyShapes.borderMedium,
                        ),
                      ),
                      child: isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 26),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Semantics(
              button: true,
              label: l10n.authPinClearSemantics,
              child: TextButton(
                key: clearButtonKey,
                onPressed: _canEdit ? onClearPressed : null,
                style: TextButton.styleFrom(
                  foregroundColor: onDarkSurface
                      ? Colors.white.withOpacity(0.85)
                      : colors.onSurfaceVariant,
                  minimumSize: const Size(48, 40),
                ),
                child: Text(l10n.authPinClearLabel),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    List<String> digits,
    double height,
    Color bg,
    Color fg,
    Color border,
  ) {
    return Row(
      children: [
        for (var i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _DigitButton(
              digit: digits[i],
              height: height,
              enabled: _canEnterDigits,
              backgroundColor: bg,
              foregroundColor: fg,
              borderColor: border,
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
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
    required this.onPressed,
  });

  final String digit;
  final double height;
  final bool enabled;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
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
        child: OutlinedButton(
          key: PinKeypadWidget.digitKey(digit),
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(48, height),
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            side: BorderSide(color: borderColor),
            shape: RoundedRectangleBorder(
              borderRadius: EssyShapes.borderMedium,
            ),
          ),
          child: Text(
            digit,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// High-contrast Sri Lankan commercial palette for Essy POS.
abstract final class EssyColors {
  // Primary — Kade Emerald
  static const Color kadeEmeraldLight = Color(0xFF0B6E4F);
  static const Color kadeEmeraldOnLight = Color(0xFFFFFFFF);
  static const Color kadeEmeraldContainerLight = Color(0xFFC7F2E1);
  static const Color kadeEmeraldOnContainerLight = Color(0xFF002114);

  static const Color kadeEmeraldDark = Color(0xFF5DD6AC);
  static const Color kadeEmeraldOnDark = Color(0xFF003826);
  static const Color kadeEmeraldContainerDark = Color(0xFF005139);
  static const Color kadeEmeraldOnContainerDark = Color(0xFFC7F2E1);

  // Secondary — Harvest Amber
  static const Color harvestAmberLight = Color(0xFFB45309);
  static const Color harvestAmberOnLight = Color(0xFFFFFFFF);
  static const Color harvestAmberContainerLight = Color(0xFFFEF3C7);
  static const Color harvestAmberOnContainerLight = Color(0xFF451A03);

  static const Color harvestAmberDark = Color(0xFFFBBF24);
  static const Color harvestAmberOnDark = Color(0xFF451A03);
  static const Color harvestAmberContainerDark = Color(0xFF78350F);
  static const Color harvestAmberOnContainerDark = Color(0xFFFEF3C7);

  // Tertiary — Slate Teal (preserved from Kotlin reference scheme)
  static const Color slateTealLight = Color(0xFF1F4E5F);
  static const Color slateTealOnLight = Color(0xFFFFFFFF);
  static const Color slateTealContainerLight = Color(0xFFD2E6EE);
  static const Color slateTealOnContainerLight = Color(0xFF081E27);

  static const Color slateTealDark = Color(0xFFA6CFD5);
  static const Color slateTealOnDark = Color(0xFF0D3442);
  static const Color slateTealContainerDark = Color(0xFF284B59);
  static const Color slateTealOnContainerDark = Color(0xFFD2E6EE);

  // Semantic Success — Crisp Green
  static const Color crispGreenLight = Color(0xFF15803D);
  static const Color crispGreenContainerLight = Color(0xFFDCFCE7);
  static const Color crispGreenOnContainerLight = Color(0xFF052E16);

  static const Color crispGreenDark = Color(0xFF4ADE80);
  static const Color crispGreenContainerDark = Color(0xFF064E3B);
  static const Color crispGreenOnContainerDark = Color(0xFFDCFCE7);

  // Surfaces & Ink (Light)
  static const Color backgroundLight = Color(0xFFF4F7F6);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFE7ECEA);
  static const Color inkPrimaryLight = Color(0xFF111827);
  static const Color inkSecondaryLight = Color(0xFF374151);
  static const Color outlineLight = Color(0xFF9CA3AF);
  static const Color outlineVariantLight = Color(0xFFD1D5DB);

  // Surfaces & Ink (Dark)
  static const Color backgroundDark = Color(0xFF0F1513);
  static const Color surfaceDark = Color(0xFF171F1C);
  static const Color surfaceVariantDark = Color(0xFF26312D);
  static const Color inkPrimaryDark = Color(0xFFE5EAE8);
  static const Color inkSecondaryDark = Color(0xFFC1CCC7);
  static const Color outlineDark = Color(0xFF8B9691);
  static const Color outlineVariantDark = Color(0xFF3C4944);

  // Error
  static const Color errorLight = Color(0xFFBA1A1A);
  static const Color onErrorLight = Color(0xFFFFFFFF);
  static const Color errorContainerLight = Color(0xFFFFDAD6);
  static const Color onErrorContainerLight = Color(0xFF410002);

  static const Color errorDark = Color(0xFFFFB4AB);
  static const Color onErrorDark = Color(0xFF690005);
  static const Color errorContainerDark = Color(0xFF93000A);
  static const Color onErrorContainerDark = Color(0xFFFFDAD6);
}

@immutable
class EssyExtendedColors extends ThemeExtension<EssyExtendedColors> {
  const EssyExtendedColors({
    required this.success,
    required this.onSuccessContainer,
    required this.successContainer,
    required this.warning,
    required this.onWarningContainer,
    required this.warningContainer,
  });

  static const EssyExtendedColors light = EssyExtendedColors(
    success: EssyColors.crispGreenLight,
    onSuccessContainer: EssyColors.crispGreenOnContainerLight,
    successContainer: EssyColors.crispGreenContainerLight,
    warning: EssyColors.harvestAmberLight,
    onWarningContainer: EssyColors.harvestAmberOnContainerLight,
    warningContainer: EssyColors.harvestAmberContainerLight,
  );

  static const EssyExtendedColors dark = EssyExtendedColors(
    success: EssyColors.crispGreenDark,
    onSuccessContainer: EssyColors.crispGreenOnContainerDark,
    successContainer: EssyColors.crispGreenContainerDark,
    warning: EssyColors.harvestAmberDark,
    onWarningContainer: EssyColors.harvestAmberOnContainerDark,
    warningContainer: EssyColors.harvestAmberContainerDark,
  );

  final Color success;
  final Color onSuccessContainer;
  final Color successContainer;
  final Color warning;
  final Color onWarningContainer;
  final Color warningContainer;

  @override
  EssyExtendedColors copyWith({
    Color? success,
    Color? onSuccessContainer,
    Color? successContainer,
    Color? warning,
    Color? onWarningContainer,
    Color? warningContainer,
  }) {
    return EssyExtendedColors(
      success: success ?? this.success,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      warningContainer: warningContainer ?? this.warningContainer,
    );
  }

  @override
  EssyExtendedColors lerp(ThemeExtension<EssyExtendedColors>? other, double t) {
    if (other is! EssyExtendedColors) {
      return this;
    }
    return EssyExtendedColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
    );
  }
}

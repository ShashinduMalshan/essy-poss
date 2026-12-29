import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:flutter/material.dart';

/// Responsive layout breakpoints and touch-target spacing tokens for Essy POS.
@immutable
class EssySpacing extends ThemeExtension<EssySpacing> {
  const EssySpacing({
    this.xs = 4.0,
    this.sm = 8.0,
    this.md = 12.0,
    this.lg = 16.0,
    this.xl = 24.0,
    this.minTouchTarget = 48.0,
    this.primaryButtonHeight = 54.0,
  });

  static const EssySpacing standard = EssySpacing();

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double minTouchTarget;
  final double primaryButtonHeight;

  @override
  EssySpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? minTouchTarget,
    double? primaryButtonHeight,
  }) {
    return EssySpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      minTouchTarget: minTouchTarget ?? this.minTouchTarget,
      primaryButtonHeight: primaryButtonHeight ?? this.primaryButtonHeight,
    );
  }

  @override
  EssySpacing lerp(ThemeExtension<EssySpacing>? other, double t) => this;
}

abstract final class EssyBreakpoints {
  /// Switches top-level shell from bottom `NavigationBar` (`< 720dp`)
  /// to desktop/tablet `NavigationRail` (`>= 720dp`).
  static const double desktopShellWidth = 720.0;

  /// Switches `SellScreen` from single-column billing (`< 600dp`)
  /// to side-by-side catalog + cart two-panel layout (`>= 600dp`).
  static const double twoPaneBillingWidth = 600.0;

  static bool useDesktopRail(double width) => width >= desktopShellWidth;

  static bool useTwoPaneBilling(double width) => width >= twoPaneBillingWidth;
}

abstract final class EssyShapes {
  static const double radiusExtraSmall = 6.0;
  static const double radiusSmall = 10.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusExtraLarge = 20.0;

  static final BorderRadius borderExtraSmall =
      BorderRadius.circular(radiusExtraSmall);
  static final BorderRadius borderSmall = BorderRadius.circular(radiusSmall);
  static final BorderRadius borderMedium = BorderRadius.circular(radiusMedium);
  static final BorderRadius borderLarge = BorderRadius.circular(radiusLarge);
  static final BorderRadius borderExtraLarge =
      BorderRadius.circular(radiusExtraLarge);
}

abstract final class EssyTheme {
  static const List<FontFeature> _tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: EssyColors.kadeEmeraldLight,
    onPrimary: EssyColors.kadeEmeraldOnLight,
    primaryContainer: EssyColors.kadeEmeraldContainerLight,
    onPrimaryContainer: EssyColors.kadeEmeraldOnContainerLight,
    secondary: EssyColors.harvestAmberLight,
    onSecondary: EssyColors.harvestAmberOnLight,
    secondaryContainer: EssyColors.harvestAmberContainerLight,
    onSecondaryContainer: EssyColors.harvestAmberOnContainerLight,
    tertiary: EssyColors.slateTealLight,
    onTertiary: EssyColors.slateTealOnLight,
    tertiaryContainer: EssyColors.slateTealContainerLight,
    onTertiaryContainer: EssyColors.slateTealOnContainerLight,
    error: EssyColors.errorLight,
    onError: EssyColors.onErrorLight,
    errorContainer: EssyColors.errorContainerLight,
    onErrorContainer: EssyColors.onErrorContainerLight,
    surface: EssyColors.surfaceLight,
    onSurface: EssyColors.inkPrimaryLight,
    surfaceContainerHighest: EssyColors.surfaceVariantLight,
    onSurfaceVariant: EssyColors.inkSecondaryLight,
    outline: EssyColors.outlineLight,
    outlineVariant: EssyColors.outlineVariantLight,
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: EssyColors.kadeEmeraldDark,
    onPrimary: EssyColors.kadeEmeraldOnDark,
    primaryContainer: EssyColors.kadeEmeraldContainerDark,
    onPrimaryContainer: EssyColors.kadeEmeraldOnContainerDark,
    secondary: EssyColors.harvestAmberDark,
    onSecondary: EssyColors.harvestAmberOnDark,
    secondaryContainer: EssyColors.harvestAmberContainerDark,
    onSecondaryContainer: EssyColors.harvestAmberOnContainerDark,
    tertiary: EssyColors.slateTealDark,
    onTertiary: EssyColors.slateTealOnDark,
    tertiaryContainer: EssyColors.slateTealContainerDark,
    onTertiaryContainer: EssyColors.slateTealOnContainerDark,
    error: EssyColors.errorDark,
    onError: EssyColors.onErrorDark,
    errorContainer: EssyColors.errorContainerDark,
    onErrorContainer: EssyColors.onErrorContainerDark,
    surface: EssyColors.surfaceDark,
    onSurface: EssyColors.inkPrimaryDark,
    surfaceContainerHighest: EssyColors.surfaceVariantDark,
    onSurfaceVariant: EssyColors.inkSecondaryDark,
    outline: EssyColors.outlineDark,
    outlineVariant: EssyColors.outlineVariantDark,
  );

  static TextTheme buildTextTheme(Color primaryInk, Color secondaryInk) {
    // Generous line heights (>= 1.35) prevent vertical clipping of Sinhala and Tamil diacritics.
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: primaryInk,
        fontFeatures: _tabularFigures,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: primaryInk,
        fontFeatures: _tabularFigures,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: primaryInk,
        fontFeatures: _tabularFigures,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryInk,
        fontFeatures: _tabularFigures,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: primaryInk,
        fontFeatures: _tabularFigures,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: primaryInk,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: secondaryInk,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryInk,
        fontFeatures: _tabularFigures,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: secondaryInk,
        fontFeatures: _tabularFigures,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: secondaryInk,
        fontFeatures: _tabularFigures,
      ),
    );
  }

  static ThemeData light() => _buildTheme(
        colorScheme: lightColorScheme,
        scaffoldBackground: EssyColors.backgroundLight,
        extendedColors: EssyExtendedColors.light,
      );

  static ThemeData dark() => _buildTheme(
        colorScheme: darkColorScheme,
        scaffoldBackground: EssyColors.backgroundDark,
        extendedColors: EssyExtendedColors.dark,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required EssyExtendedColors extendedColors,
  }) {
    final textTheme = buildTextTheme(
      colorScheme.onSurface,
      colorScheme.onSurfaceVariant,
    );
    final mediumShape = RoundedRectangleBorder(
      borderRadius: EssyShapes.borderMedium,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      // Disable splash sparkle shader overhead on 2 GB RAM budget Android GPUs.
      splashFactory: InkRipple.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: <ThemeExtension<dynamic>>[
        extendedColors,
        EssySpacing.standard,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardTheme(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: EssyShapes.borderLarge,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        selectedColor: colorScheme.primary,
        checkmarkColor: colorScheme.onPrimary,
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: const StadiumBorder(),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: mediumShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: mediumShape,
          side: BorderSide(color: colorScheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: mediumShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: mediumShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: EssyShapes.borderMedium,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: EssyShapes.borderMedium,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: EssyShapes.borderMedium,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: EssyShapes.borderMedium,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: EssyShapes.borderMedium,
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        labelType: NavigationRailLabelType.all,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

extension EssyThemeContextExtension on BuildContext {
  EssyExtendedColors get essyColors =>
      Theme.of(this).extension<EssyExtendedColors>() ??
      EssyExtendedColors.light;

  EssySpacing get essySpacing =>
      Theme.of(this).extension<EssySpacing>() ?? EssySpacing.standard;
}

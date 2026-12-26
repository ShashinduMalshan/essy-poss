package lk.essypos.app.core.designsystem

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

// High-contrast daylight-readable palette optimized for Sri Lankan small shops
val KadeEmeraldPrimary = Color(0xFF0B6E4F)
val KadeEmeraldOnPrimary = Color(0xFFFFFFFF)
val KadeEmeraldContainer = Color(0xFFC7F2E1)
val KadeEmeraldOnContainer = Color(0xFF002114)

val SlateTealSecondary = Color(0xFF1F4E5F)
val SlateTealOnSecondary = Color(0xFFFFFFFF)
val SlateTealContainer = Color(0xFFD2E6EE)
val SlateTealOnContainer = Color(0xFF081E27)

val WarmAmberWarning = Color(0xFFB45309)
val WarmAmberContainer = Color(0xFFFEF3C7)
val CrispGreenSuccess = Color(0xFF15803D)
val CrispGreenContainer = Color(0xFFDCFCE7)

private val LightColorScheme = lightColorScheme(
    primary = KadeEmeraldPrimary,
    onPrimary = KadeEmeraldOnPrimary,
    primaryContainer = KadeEmeraldContainer,
    onPrimaryContainer = KadeEmeraldOnContainer,
    secondary = SlateTealSecondary,
    onSecondary = SlateTealOnSecondary,
    secondaryContainer = SlateTealContainer,
    onSecondaryContainer = SlateTealOnContainer,
    background = Color(0xFFF4F7F6),
    onBackground = Color(0xFF111827),
    surface = Color(0xFFFFFFFF),
    onSurface = Color(0xFF111827),
    surfaceVariant = Color(0xFFE7ECEA),
    onSurfaceVariant = Color(0xFF374151),
    outline = Color(0xFF9CA3AF),
    outlineVariant = Color(0xFFD1D5DB),
    error = Color(0xFFBA1A1A),
    onError = Color(0xFFFFFFFF),
    errorContainer = Color(0xFFFFDAD6),
    onErrorContainer = Color(0xFF410002)
)

private val DarkColorScheme = darkColorScheme(
    primary = Color(0xFF5DD6AC),
    onPrimary = Color(0xFF003826),
    primaryContainer = Color(0xFF005139),
    onPrimaryContainer = Color(0xFFC7F2E1),
    secondary = Color(0xFFA6CFD5),
    onSecondary = Color(0xFF0D3442),
    secondaryContainer = Color(0xFF284B59),
    onSecondaryContainer = Color(0xFFD2E6EE),
    background = Color(0xFF0F1513),
    onBackground = Color(0xFFE5EAE8),
    surface = Color(0xFF171F1C),
    onSurface = Color(0xFFE5EAE8),
    surfaceVariant = Color(0xFF26312D),
    onSurfaceVariant = Color(0xFFC1CCC7),
    outline = Color(0xFF8B9691),
    outlineVariant = Color(0xFF3C4944),
    error = Color(0xFFFFB4AB),
    onError = Color(0xFF690005),
    errorContainer = Color(0xFF93000A),
    onErrorContainer = Color(0xFFFFDAD6)
)

@Immutable
data class EssyExtendedColors(
    val success: Color,
    val onSuccessContainer: Color,
    val successContainer: Color,
    val warning: Color,
    val onWarningContainer: Color,
    val warningContainer: Color
)

val LocalEssyColors = staticCompositionLocalOf {
    EssyExtendedColors(
        success = CrispGreenSuccess,
        onSuccessContainer = Color(0xFF052E16),
        successContainer = CrispGreenContainer,
        warning = WarmAmberWarning,
        onWarningContainer = Color(0xFF451A03),
        warningContainer = WarmAmberContainer
    )
}

@Immutable
data class EssySpacing(
    val xs: Dp = 4.dp,
    val sm: Dp = 8.dp,
    val md: Dp = 12.dp,
    val lg: Dp = 16.dp,
    val xl: Dp = 24.dp,
    val minTouchTarget: Dp = 48.dp,
    val primaryButtonHeight: Dp = 54.dp
)

val LocalEssySpacing = staticCompositionLocalOf { EssySpacing() }

val EssyTypography = Typography(
    displaySmall = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 30.sp,
        lineHeight = 36.sp,
        fontFeatureSettings = "tnum"
    ),
    headlineSmall = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 20.sp,
        lineHeight = 26.sp,
        fontFeatureSettings = "tnum"
    ),
    titleMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        lineHeight = 22.sp,
        fontFeatureSettings = "tnum"
    ),
    titleSmall = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontFeatureSettings = "tnum"
    ),
    bodyLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Normal,
        fontSize = 15.sp,
        lineHeight = 22.sp
    ),
    bodyMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Normal,
        fontSize = 13.sp,
        lineHeight = 18.sp
    ),
    labelLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.SemiBold,
        fontSize = 14.sp,
        lineHeight = 20.sp,
        fontFeatureSettings = "tnum"
    ),
    labelSmall = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Medium,
        fontSize = 11.sp,
        lineHeight = 15.sp,
        fontFeatureSettings = "tnum"
    )
)

val EssyShapes = Shapes(
    extraSmall = RoundedCornerShape(6.dp),
    small = RoundedCornerShape(10.dp),
    medium = RoundedCornerShape(12.dp),
    large = RoundedCornerShape(16.dp),
    extraLarge = RoundedCornerShape(20.dp)
)

@Composable
fun EssyPosTheme(
    darkTheme: Boolean = false,
    content: @Composable () -> Unit
) {
    val colorScheme = if (darkTheme) DarkColorScheme else LightColorScheme
    val extendedColors = if (darkTheme) {
        EssyExtendedColors(
            success = Color(0xFF4ADE80),
            onSuccessContainer = Color(0xFFDCFCE7),
            successContainer = Color(0xFF064E3B),
            warning = Color(0xFFFBBF24),
            onWarningContainer = Color(0xFFFEF3C7),
            warningContainer = Color(0xFF78350F)
        )
    } else {
        EssyExtendedColors(
            success = CrispGreenSuccess,
            onSuccessContainer = Color(0xFF052E16),
            successContainer = CrispGreenContainer,
            warning = WarmAmberWarning,
            onWarningContainer = Color(0xFF451A03),
            warningContainer = WarmAmberContainer
        )
    }

    CompositionLocalProvider(
        LocalEssyColors provides extendedColors,
        LocalEssySpacing provides EssySpacing()
    ) {
        MaterialTheme(
            colorScheme = colorScheme,
            typography = EssyTypography,
            shapes = EssyShapes,
            content = content
        )
    }
}

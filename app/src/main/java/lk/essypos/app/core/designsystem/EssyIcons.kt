package lk.essypos.app.core.designsystem

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.graphics.vector.path
import androidx.compose.ui.unit.dp

/**
 * Lightweight inline vector icons so we never pull androidx.compose.material:material-icons-extended
 * (~8+ MB DEX overhead on low-end Android devices).
 */
object EssyIcons {
    val Sell: ImageVector by lazy {
        simpleIcon("Sell") {
            moveTo(7f, 18f)
            curveTo(5.9f, 18f, 5.01f, 18.9f, 5.01f, 20f)
            reflectiveCurveTo(5.9f, 22f, 7f, 22f)
            reflectiveCurveTo(9f, 21.1f, 9f, 20f)
            reflectiveCurveTo(8.1f, 18f, 7f, 18f)
            close()
            moveTo(17f, 18f)
            curveTo(15.9f, 18f, 15.01f, 18.9f, 15.01f, 20f)
            reflectiveCurveTo(15.9f, 22f, 17f, 22f)
            reflectiveCurveTo(19f, 21.1f, 19f, 20f)
            reflectiveCurveTo(18.1f, 18f, 17f, 18f)
            close()
            moveTo(7.17f, 14.75f)
            lineTo(7.2f, 14.63f)
            lineTo(8.1f, 13f)
            horizontalLineTo(15.55f)
            curveTo(16.3f, 13f, 16.96f, 12.59f, 17.3f, 11.97f)
            lineTo(21.16f, 4.96f)
            lineTo(19.42f, 4f)
            horizontalLineTo(19.41f)
            lineTo(18.31f, 6f)
            lineTo(15.55f, 11f)
            horizontalLineTo(8.53f)
            lineTo(8.4f, 10.73f)
            lineTo(6.16f, 6f)
            lineTo(5.21f, 4f)
            lineTo(4.27f, 2f)
            horizontalLineTo(1f)
            verticalLineTo(4f)
            horizontalLineTo(3f)
            lineTo(6.6f, 11.59f)
            lineTo(5.25f, 14.04f)
            curveTo(5.09f, 14.32f, 5f, 14.65f, 5f, 15f)
            curveTo(5f, 16.1f, 5.9f, 17f, 7f, 17f)
            horizontalLineTo(19f)
            verticalLineTo(15f)
            horizontalLineTo(7.42f)
            curveTo(7.29f, 15f, 7.17f, 14.89f, 7.17f, 14.75f)
            close()
        }
    }

    val Products: ImageVector by lazy {
        simpleIcon("Products") {
            moveTo(20f, 4f)
            horizontalLineTo(4f)
            verticalLineTo(6f)
            horizontalLineTo(20f)
            verticalLineTo(4f)
            close()
            moveTo(21f, 14f)
            verticalLineTo(12f)
            lineTo(20f, 7f)
            horizontalLineTo(4f)
            lineTo(3f, 12f)
            verticalLineTo(14f)
            horizontalLineTo(4f)
            verticalLineTo(20f)
            horizontalLineTo(14f)
            verticalLineTo(14f)
            horizontalLineTo(18f)
            verticalLineTo(20f)
            horizontalLineTo(20f)
            verticalLineTo(14f)
            horizontalLineTo(21f)
            close()
            moveTo(12f, 18f)
            horizontalLineTo(6f)
            verticalLineTo(14f)
            horizontalLineTo(12f)
            verticalLineTo(18f)
            close()
        }
    }

    val Stock: ImageVector by lazy {
        simpleIcon("Stock") {
            moveTo(19f, 3f)
            horizontalLineTo(5f)
            curveTo(3.9f, 3f, 3f, 3.9f, 3f, 5f)
            verticalLineTo(19f)
            curveTo(3f, 20.1f, 3.9f, 21f, 5f, 21f)
            horizontalLineTo(19f)
            curveTo(20.1f, 21f, 21f, 20.1f, 21f, 19f)
            verticalLineTo(5f)
            curveTo(21f, 3.9f, 20.1f, 3f, 19f, 3f)
            close()
            moveTo(9f, 17f)
            horizontalLineTo(7f)
            verticalLineTo(10f)
            horizontalLineTo(9f)
            verticalLineTo(17f)
            close()
            moveTo(13f, 17f)
            horizontalLineTo(11f)
            verticalLineTo(7f)
            horizontalLineTo(13f)
            verticalLineTo(17f)
            close()
            moveTo(17f, 17f)
            horizontalLineTo(15f)
            verticalLineTo(13f)
            horizontalLineTo(17f)
            verticalLineTo(17f)
            close()
        }
    }

    val Sales: ImageVector by lazy {
        simpleIcon("Sales") {
            moveTo(18f, 17f)
            horizontalLineTo(6f)
            verticalLineTo(15f)
            horizontalLineTo(18f)
            verticalLineTo(17f)
            close()
            moveTo(18f, 13f)
            horizontalLineTo(6f)
            verticalLineTo(11f)
            horizontalLineTo(18f)
            verticalLineTo(13f)
            close()
            moveTo(18f, 9f)
            horizontalLineTo(6f)
            verticalLineTo(7f)
            horizontalLineTo(18f)
            verticalLineTo(9f)
            close()
            moveTo(3f, 22f)
            lineTo(4.5f, 20.5f)
            lineTo(6f, 22f)
            lineTo(7.5f, 20.5f)
            lineTo(9f, 22f)
            lineTo(10.5f, 20.5f)
            lineTo(12f, 22f)
            lineTo(13.5f, 20.5f)
            lineTo(15f, 22f)
            lineTo(16.5f, 20.5f)
            lineTo(18f, 22f)
            lineTo(19.5f, 20.5f)
            lineTo(21f, 22f)
            verticalLineTo(2f)
            lineTo(19.5f, 3.5f)
            lineTo(18f, 2f)
            lineTo(16.5f, 3.5f)
            lineTo(15f, 2f)
            lineTo(13.5f, 3.5f)
            lineTo(12f, 2f)
            lineTo(10.5f, 3.5f)
            lineTo(9f, 2f)
            lineTo(7.5f, 3.5f)
            lineTo(6f, 2f)
            lineTo(4.5f, 3.5f)
            lineTo(3f, 2f)
            verticalLineTo(22f)
            close()
        }
    }

    val More: ImageVector by lazy {
        simpleIcon("More") {
            moveTo(6f, 10f)
            curveTo(4.9f, 10f, 4f, 10.9f, 4f, 12f)
            reflectiveCurveTo(4.9f, 14f, 6f, 14f)
            reflectiveCurveTo(8f, 13.1f, 8f, 12f)
            reflectiveCurveTo(7.1f, 10f, 6f, 10f)
            close()
            moveTo(18f, 10f)
            curveTo(16.9f, 10f, 16f, 10.9f, 16f, 12f)
            reflectiveCurveTo(16.9f, 14f, 18f, 14f)
            reflectiveCurveTo(20f, 13.1f, 20f, 12f)
            reflectiveCurveTo(19.1f, 10f, 18f, 10f)
            close()
            moveTo(12f, 10f)
            curveTo(10.9f, 10f, 10f, 10.9f, 10f, 12f)
            reflectiveCurveTo(10.9f, 14f, 12f, 14f)
            reflectiveCurveTo(14f, 13.1f, 14f, 12f)
            reflectiveCurveTo(13.1f, 10f, 12f, 10f)
            close()
        }
    }

    val Search: ImageVector by lazy {
        simpleIcon("Search") {
            moveTo(15.5f, 14f)
            horizontalLineTo(14.71f)
            lineTo(14.43f, 13.73f)
            curveTo(15.41f, 12.59f, 16f, 11.11f, 16f, 9.5f)
            curveTo(16f, 5.91f, 13.09f, 3f, 9.5f, 3f)
            reflectiveCurveTo(3f, 5.91f, 3f, 9.5f)
            reflectiveCurveTo(5.91f, 16f, 9.5f, 16f)
            curveTo(11.11f, 16f, 12.59f, 15.41f, 13.73f, 14.43f)
            lineTo(14f, 14.71f)
            verticalLineTo(15.5f)
            lineTo(19f, 20.49f)
            lineTo(20.49f, 19f)
            lineTo(15.5f, 14f)
            close()
            moveTo(9.5f, 14f)
            curveTo(7.01f, 14f, 5f, 11.99f, 5f, 9.5f)
            reflectiveCurveTo(7.01f, 5f, 9.5f, 5f)
            reflectiveCurveTo(14f, 7.01f, 14f, 9.5f)
            reflectiveCurveTo(11.99f, 14f, 9.5f, 14f)
            close()
        }
    }

    val Barcode: ImageVector by lazy {
        simpleIcon("Barcode") {
            moveTo(2f, 6f)
            horizontalLineTo(4f)
            verticalLineTo(18f)
            horizontalLineTo(2f)
            verticalLineTo(6f)
            close()
            moveTo(5f, 6f)
            horizontalLineTo(6f)
            verticalLineTo(18f)
            horizontalLineTo(5f)
            verticalLineTo(6f)
            close()
            moveTo(7f, 6f)
            horizontalLineTo(10f)
            verticalLineTo(18f)
            horizontalLineTo(7f)
            verticalLineTo(6f)
            close()
            moveTo(11f, 6f)
            horizontalLineTo(12f)
            verticalLineTo(18f)
            horizontalLineTo(11f)
            verticalLineTo(6f)
            close()
            moveTo(14f, 6f)
            horizontalLineTo(16f)
            verticalLineTo(18f)
            horizontalLineTo(14f)
            verticalLineTo(6f)
            close()
            moveTo(17f, 6f)
            horizontalLineTo(18f)
            verticalLineTo(18f)
            horizontalLineTo(17f)
            verticalLineTo(6f)
            close()
            moveTo(20f, 6f)
            horizontalLineTo(22f)
            verticalLineTo(18f)
            horizontalLineTo(20f)
            verticalLineTo(6f)
            close()
        }
    }

    val Plus: ImageVector by lazy {
        simpleIcon("Plus") {
            moveTo(19f, 13f)
            horizontalLineTo(13f)
            verticalLineTo(19f)
            horizontalLineTo(11f)
            verticalLineTo(13f)
            horizontalLineTo(5f)
            verticalLineTo(11f)
            horizontalLineTo(11f)
            verticalLineTo(5f)
            horizontalLineTo(13f)
            verticalLineTo(11f)
            horizontalLineTo(19f)
            verticalLineTo(13f)
            close()
        }
    }

    val Minus: ImageVector by lazy {
        simpleIcon("Minus") {
            moveTo(19f, 13f)
            horizontalLineTo(5f)
            verticalLineTo(11f)
            horizontalLineTo(19f)
            verticalLineTo(13f)
            close()
        }
    }

    val Close: ImageVector by lazy {
        simpleIcon("Close") {
            moveTo(19f, 6.41f)
            lineTo(17.59f, 5f)
            lineTo(12f, 10.59f)
            lineTo(6.41f, 5f)
            lineTo(5f, 6.41f)
            lineTo(10.59f, 12f)
            lineTo(5f, 17.59f)
            lineTo(6.41f, 19f)
            lineTo(12f, 13.41f)
            lineTo(17.59f, 19f)
            lineTo(19f, 17.59f)
            lineTo(13.41f, 12f)
            close()
        }
    }

    val Delete: ImageVector by lazy {
        simpleIcon("Delete") {
            moveTo(6f, 19f)
            curveTo(6f, 20.1f, 6.9f, 21f, 8f, 21f)
            horizontalLineTo(16f)
            curveTo(17.1f, 21f, 18f, 20.1f, 18f, 19f)
            verticalLineTo(7f)
            horizontalLineTo(6f)
            verticalLineTo(19f)
            close()
            moveTo(19f, 4f)
            horizontalLineTo(15.5f)
            lineTo(14.5f, 3f)
            horizontalLineTo(9.5f)
            lineTo(8.5f, 4f)
            horizontalLineTo(5f)
            verticalLineTo(6f)
            horizontalLineTo(19f)
            verticalLineTo(4f)
            close()
        }
    }

    val CheckCircle: ImageVector by lazy {
        simpleIcon("CheckCircle") {
            moveTo(12f, 2f)
            curveTo(6.48f, 2f, 2f, 6.48f, 2f, 12f)
            reflectiveCurveTo(6.48f, 22f, 12f, 22f)
            reflectiveCurveTo(22f, 17.52f, 22f, 12f)
            reflectiveCurveTo(17.52f, 2f, 12f, 2f)
            close()
            moveTo(10f, 17f)
            lineTo(5f, 12f)
            lineTo(6.41f, 10.59f)
            lineTo(10f, 14.17f)
            lineTo(17.59f, 6.58f)
            lineTo(19f, 8f)
            lineTo(10f, 17f)
            close()
        }
    }

    private inline fun simpleIcon(
        name: String,
        pathBuilder: androidx.compose.ui.graphics.vector.PathBuilder.() -> Unit
    ): ImageVector {
        return ImageVector.Builder(
            name = name,
            defaultWidth = 24.dp,
            defaultHeight = 24.dp,
            viewportWidth = 24f,
            viewportHeight = 24f
        ).path(
            fill = SolidColor(Color.Black),
            fillAlpha = 1f,
            stroke = null,
            strokeAlpha = 1f,
            strokeLineWidth = 1f,
            strokeLineCap = StrokeCap.Butt,
            strokeLineJoin = StrokeJoin.Bevel,
            strokeLineMiter = 1f,
            pathFillType = PathFillType.NonZero,
            pathBuilder = pathBuilder
        ).build()
    }
}

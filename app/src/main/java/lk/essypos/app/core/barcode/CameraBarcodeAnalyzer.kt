package lk.essypos.app.core.barcode

import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import com.google.zxing.BarcodeFormat
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.MultiFormatReader
import com.google.zxing.NotFoundException
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.common.HybridBinarizer
import java.nio.ByteBuffer
import java.util.EnumMap

data class DecodedBarcode(
    val rawValue: String,
    val format: BarcodeFormat
)

/**
 * Pure-JVM offline grocery barcode decoder backed by ZXing MultiFormatReader.
 * Configured strictly for common retail formats (EAN-13, EAN-8, UPC-A, UPC-E, Code 128)
 * to keep per-frame CPU work minimal on 2 GB RAM / Cortex-A53 smartphones.
 */
class GroceryBarcodeDecoder {
    private val hints = EnumMap<DecodeHintType, Any>(DecodeHintType::class.java).apply {
        put(
            DecodeHintType.POSSIBLE_FORMATS,
            listOf(
                BarcodeFormat.EAN_13,
                BarcodeFormat.EAN_8,
                BarcodeFormat.UPC_A,
                BarcodeFormat.UPC_E,
                BarcodeFormat.CODE_128
            )
        )
        put(DecodeHintType.TRY_HARDER, java.lang.Boolean.TRUE)
    }

    private val reader = MultiFormatReader().apply {
        setHints(hints)
    }

    /**
     * Decodes a planar Y-channel (luminance) frame in normal orientation, falling back to a 90-degree
     * rotated center strip when the phone is held in portrait orientation over a horizontal 1D barcode.
     */
    fun decodeLuminance(
        yBytes: ByteArray,
        width: Int,
        height: Int
    ): DecodedBarcode? {
        if (width <= 8 || height <= 8 || yBytes.size < width * height) return null

        // 1. Central horizontal scan band (85% width x 60% height) for fast low-CPU decoding
        decodeRegion(yBytes, width, height)?.let { return it }

        // 2. Portrait 90-degree rotated central band (Android CameraX sensors deliver landscape buffers in portrait)
        val rotated = rotate90Clockwise(yBytes, width, height)
        return decodeRegion(rotated, height, width)
    }

    private fun decodeRegion(
        data: ByteArray,
        dataWidth: Int,
        dataHeight: Int
    ): DecodedBarcode? {
        val cropW = (dataWidth * 85) / 100
        val cropH = (dataHeight * 60) / 100
        val left = (dataWidth - cropW) / 2
        val top = (dataHeight - cropH) / 2

        return try {
            val source = PlanarYUVLuminanceSource(
                data,
                dataWidth,
                dataHeight,
                left,
                top,
                cropW,
                cropH,
                false
            )
            val bitmap = BinaryBitmap(HybridBinarizer(source))
            val result = reader.decodeWithState(bitmap)
            val text = result.text?.trim().orEmpty()
            if (text.isEmpty()) null else DecodedBarcode(text, result.barcodeFormat)
        } catch (_: NotFoundException) {
            null
        } catch (_: Exception) {
            null
        } finally {
            reader.reset()
        }
    }

    private fun rotate90Clockwise(src: ByteArray, width: Int, height: Int): ByteArray {
        val dst = ByteArray(width * height)
        var dstIdx = 0
        for (x in 0 until width) {
            for (y in height - 1 downTo 0) {
                dst[dstIdx++] = src[y * width + x]
            }
        }
        return dst
    }
}

/**
 * Stateful duplicate-scan gate preventing repeated triggers while the same barcode remains in front of the lens.
 */
class BarcodeScanDeduplicator(
    private val duplicateCooldownMs: Long = 2_000L
) {
    private var lastValue: String? = null
    private var lastTimestampMs: Long = Long.MIN_VALUE

    @Synchronized
    fun shouldAccept(barcode: String, nowEpochMs: Long): Boolean {
        val cleaned = barcode.trim()
        if (cleaned.isEmpty()) return false
        if (cleaned == lastValue && (nowEpochMs - lastTimestampMs) in 0 until duplicateCooldownMs) {
            return false
        }
        lastValue = cleaned
        lastTimestampMs = nowEpochMs
        return true
    }

    @Synchronized
    fun reset() {
        lastValue = null
        lastTimestampMs = Long.MIN_VALUE
    }
}

/**
 * CameraX ImageAnalysis.Analyzer that extracts the Y (luminance) plane off the main thread,
 * runs GroceryBarcodeDecoder + BarcodeScanDeduplicator, and ALWAYS closes every ImageProxy in finally.
 */
class CameraBarcodeAnalyzer(
    private val decoder: GroceryBarcodeDecoder = GroceryBarcodeDecoder(),
    private val deduplicator: BarcodeScanDeduplicator = BarcodeScanDeduplicator(),
    private val clockMs: () -> Long = { System.currentTimeMillis() },
    private val onBarcodeDetected: (DecodedBarcode) -> Unit
) : ImageAnalysis.Analyzer {

    private var reusableBuffer = ByteArray(0)

    override fun analyze(image: ImageProxy) {
        try {
            val planes = image.planes
            if (planes.isEmpty()) return
            val yPlane = planes[0]
            val width = image.width
            val height = image.height
            if (width <= 0 || height <= 0) return

            val yBytes = extractContiguousLuminance(
                buffer = yPlane.buffer,
                rowStride = yPlane.rowStride,
                pixelStride = yPlane.pixelStride,
                width = width,
                height = height
            ) ?: return

            val decoded = decoder.decodeLuminance(yBytes, width, height) ?: return
            if (deduplicator.shouldAccept(decoded.rawValue, clockMs())) {
                onBarcodeDetected(decoded)
            }
        } finally {
            // Mandatory contract: close EVERY ImageProxy even if decoding throws, preventing CameraX pipeline stalls
            image.close()
        }
    }

    private fun extractContiguousLuminance(
        buffer: ByteBuffer,
        rowStride: Int,
        pixelStride: Int,
        width: Int,
        height: Int
    ): ByteArray? {
        val needed = width * height
        if (reusableBuffer.size < needed) {
            reusableBuffer = ByteArray(needed)
        }
        buffer.rewind()
        if (rowStride == width && pixelStride == 1 && buffer.remaining() >= needed) {
            buffer.get(reusableBuffer, 0, needed)
            return reusableBuffer
        }
        var outOffset = 0
        for (row in 0 until height) {
            val rowStart = row * rowStride
            if (pixelStride == 1) {
                if (rowStart + width > buffer.limit()) return null
                buffer.position(rowStart)
                buffer.get(reusableBuffer, outOffset, width)
                outOffset += width
            } else {
                for (col in 0 until width) {
                    val idx = rowStart + col * pixelStride
                    if (idx >= buffer.limit()) return null
                    reusableBuffer[outOffset++] = buffer.get(idx)
                }
            }
        }
        return reusableBuffer
    }
}

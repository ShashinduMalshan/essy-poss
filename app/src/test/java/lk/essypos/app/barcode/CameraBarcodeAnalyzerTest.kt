package lk.essypos.app.barcode

import android.graphics.ImageFormat
import android.graphics.Rect
import androidx.camera.core.ImageInfo
import androidx.camera.core.ImageProxy
import androidx.camera.core.impl.TagBundle
import androidx.camera.core.impl.utils.ExifData
import com.google.zxing.BarcodeFormat
import com.google.zxing.MultiFormatWriter
import java.nio.ByteBuffer
import lk.essypos.app.core.barcode.BarcodeScanDeduplicator
import lk.essypos.app.core.barcode.CameraBarcodeAnalyzer
import lk.essypos.app.core.barcode.DecodedBarcode
import lk.essypos.app.core.barcode.GroceryBarcodeDecoder
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CameraBarcodeAnalyzerTest {

    private val decoder = GroceryBarcodeDecoder()
    private val writer = MultiFormatWriter()

    @Test
    fun `decodes EAN-13, EAN-8, UPC-A, and Code 128 grocery barcodes in normal and 90-deg portrait luminance buffers`() {
        val samples = listOf(
            BarcodeFormat.EAN_13 to "4791045001126",
            BarcodeFormat.EAN_8 to "47910164",
            BarcodeFormat.UPC_A to "036000291452",
            BarcodeFormat.CODE_128 to "KADE-ITEM-99"
        )

        for ((format, expectedCode) in samples) {
            val (yBytes, w, h) = renderBarcodeToLuminance(expectedCode, format, width = 420, height = 220)
            val decoded = decoder.decodeLuminance(yBytes, w, h)
            assertNotNull("Expected $format ($expectedCode) to decode", decoded)
            assertEquals(expectedCode, decoded?.rawValue)

            // Rotate 90 degrees counter-clockwise (simulating portrait phone holding horizontal 1D barcode)
            val portraitBytes = rotate90CounterClockwise(yBytes, w, h)
            val portraitDecoded = decoder.decodeLuminance(portraitBytes, h, w)
            assertNotNull("Expected portrait-oriented $format ($expectedCode) to decode", portraitDecoded)
            assertEquals(expectedCode, portraitDecoded?.rawValue)
        }
    }

    @Test
    fun `suppresses duplicate barcode scans within cooldown window and closes every ImageProxy`() {
        var fakeClockMs = 10_000L
        val detected = mutableListOf<DecodedBarcode>()
        val analyzer = CameraBarcodeAnalyzer(
            decoder = decoder,
            deduplicator = BarcodeScanDeduplicator(duplicateCooldownMs = 2_000L),
            clockMs = { fakeClockMs },
            onBarcodeDetected = { detected.add(it) }
        )

        val (eanBytes, w, h) = renderBarcodeToLuminance("4791045001126", BarcodeFormat.EAN_13, 400, 200)

        val frame1 = FakeYuvImageProxy(eanBytes, w, h)
        val frame2Duplicate = FakeYuvImageProxy(eanBytes, w, h)
        val frame3AfterCooldown = FakeYuvImageProxy(eanBytes, w, h)
        val blankFrame = FakeYuvImageProxy(ByteArray(w * h) { 0xFF.toByte() }, w, h)

        analyzer.analyze(frame1)
        assertTrue("Frame 1 ImageProxy must be closed", frame1.isClosed)
        assertEquals(1, detected.size)
        assertEquals("4791045001126", detected.first().rawValue)

        // Same barcode 400ms later -> must NOT emit duplicate event, and MUST still close ImageProxy
        fakeClockMs += 400L
        analyzer.analyze(frame2Duplicate)
        assertTrue("Duplicate frame ImageProxy must be closed", frame2Duplicate.isClosed)
        assertEquals(1, detected.size)

        // Blank frame -> no match, MUST still close ImageProxy
        fakeClockMs += 300L
        analyzer.analyze(blankFrame)
        assertTrue("Blank frame ImageProxy must be closed", blankFrame.isClosed)
        assertEquals(1, detected.size)

        // Same barcode after 2,100ms cooldown -> accepted as intentional second scan
        fakeClockMs += 2_000L
        analyzer.analyze(frame3AfterCooldown)
        assertTrue("Post-cooldown frame ImageProxy must be closed", frame3AfterCooldown.isClosed)
        assertEquals(2, detected.size)
    }

    @Test
    fun `deduplicator accepts distinct consecutive barcodes immediately without waiting for cooldown`() {
        val dedup = BarcodeScanDeduplicator(duplicateCooldownMs = 2_000L)
        assertTrue(dedup.shouldAccept("4791045001123", 1_000L))
        assertFalse(dedup.shouldAccept("4791045001123", 1_500L))
        assertTrue(dedup.shouldAccept("4792022003013", 1_600L))
    }

    private fun renderBarcodeToLuminance(
        contents: String,
        format: BarcodeFormat,
        width: Int,
        height: Int
    ): Triple<ByteArray, Int, Int> {
        // Leave quiet zone padding inside the 85%x60% central scan window
        val innerW = (width * 65) / 100
        val innerH = (height * 40) / 100
        val matrix = writer.encode(contents, format, innerW, innerH)
        val yPlane = ByteArray(width * height) { 245.toByte() } // bright white paper background
        val offsetX = (width - matrix.width) / 2
        val offsetY = (height - matrix.height) / 2
        for (y in 0 until matrix.height) {
            for (x in 0 until matrix.width) {
                if (matrix.get(x, y)) {
                    yPlane[(offsetY + y) * width + (offsetX + x)] = 12.toByte() // dark ink bar
                }
            }
        }
        return Triple(yPlane, width, height)
    }

    private fun rotate90CounterClockwise(src: ByteArray, width: Int, height: Int): ByteArray {
        val dst = ByteArray(width * height)
        for (y in 0 until height) {
            for (x in 0 until width) {
                val newX = y
                val newY = width - 1 - x
                dst[newY * height + newX] = src[y * width + x]
            }
        }
        return dst
    }

    private class FakeYuvImageProxy(
        private val luminance: ByteArray,
        private val w: Int,
        private val h: Int
    ) : ImageProxy {
        var isClosed = false
            private set

        private val yPlane = object : ImageProxy.PlaneProxy {
            override fun getRowStride(): Int = w
            override fun getPixelStride(): Int = 1
            override fun getBuffer(): ByteBuffer = ByteBuffer.wrap(luminance)
        }

        override fun close() {
            isClosed = true
        }

        override fun getCropRect(): Rect = Rect(0, 0, w, h)
        override fun setCropRect(rect: Rect?) {}
        override fun getFormat(): Int = ImageFormat.YUV_420_888
        override fun getHeight(): Int = h
        override fun getWidth(): Int = w
        override fun getPlanes(): Array<ImageProxy.PlaneProxy> = arrayOf(yPlane)
        override fun getImageInfo(): ImageInfo = object : ImageInfo {
            override fun getTagBundle(): TagBundle = TagBundle.emptyBundle()
            override fun getTimestamp(): Long = 0L
            override fun getRotationDegrees(): Int = 0
            override fun populateExifData(exifBuilder: ExifData.Builder) {}
        }
        @androidx.camera.core.ExperimentalGetImage
        override fun getImage(): android.media.Image? = null
    }
}

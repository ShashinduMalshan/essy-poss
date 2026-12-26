package lk.essypos.app.core.common

import java.math.BigDecimal
import java.math.RoundingMode
import java.text.DecimalFormat
import java.text.DecimalFormatSymbols
import java.util.Locale

/**
 * Exact monetary utilities for Sri Lankan Rupees (LKR) stored in minor units (cents: 1 LKR = 100 cents).
 * Float and Double are intentionally absent to prevent IEEE-754 rounding errors in financial records.
 */
object LkrMoney {
    const val CENTS_PER_RUPEE: Long = 100L
    const val MILLI_UNITS_PER_WHOLE: Long = 1_000L

    private val threadLocalFormat = ThreadLocal.withInitial {
        val symbols = DecimalFormatSymbols(Locale.US).apply {
            groupingSeparator = ','
            decimalSeparator = '.'
        }
        DecimalFormat("#,##0.00", symbols)
    }

    /**
     * Formats exact LKR cents into standard Sri Lankan retail display, e.g. 125050L -> "Rs. 1,250.50".
     */
    fun format(cents: Long, includePrefix: Boolean = true): String {
        val isNegative = cents < 0
        val absCents = if (cents == Long.MIN_VALUE) Long.MAX_VALUE else kotlin.math.abs(cents)
        val bd = BigDecimal.valueOf(absCents).divide(BigDecimal.valueOf(CENTS_PER_RUPEE), 2, RoundingMode.UNNECESSARY)
        val formattedNumber = threadLocalFormat.get()!!.format(bd)
        return buildString(formattedNumber.length + 6) {
            if (isNegative) append('-')
            if (includePrefix) append("Rs. ")
            append(formattedNumber)
        }
    }

    /**
     * Parses user-entered decimal LKR text (e.g. "150", "150.5", "1,250.75") into exact cents.
     * Returns null if malformed or has more than 2 decimal places.
     */
    fun parseToCentsOrNull(rawInput: String): Long? {
        val cleaned = rawInput.trim().replace(",", "")
        if (cleaned.isEmpty()) return 0L
        return try {
            val bd = BigDecimal(cleaned)
            if (bd.scale() > 2) return null
            bd.multiply(BigDecimal.valueOf(CENTS_PER_RUPEE))
                .setScale(0, RoundingMode.UNNECESSARY)
                .longValueExact()
        } catch (_: ArithmeticException) {
            null
        } catch (_: NumberFormatException) {
            null
        }
    }

    /**
     * Calculates exact line total in cents from unit price (cents per whole unit) and milli-quantity (1000 = 1 unit).
     * Uses HALF_UP rounding to nearest cent for fractional weight items (e.g. 250g of 390.00/kg).
     */
    fun lineTotalCents(unitPriceCents: Long, quantityMilli: Long): Long {
        require(unitPriceCents >= 0L) { "Unit price cannot be negative" }
        require(quantityMilli >= 0L) { "Quantity cannot be negative" }
        return BigDecimal.valueOf(unitPriceCents)
            .multiply(BigDecimal.valueOf(quantityMilli))
            .divide(BigDecimal.valueOf(MILLI_UNITS_PER_WHOLE), 0, RoundingMode.HALF_UP)
            .longValueExact()
    }

    /**
     * Formats milli-unit quantity cleanly: 1000 -> "1", 5000 -> "5", 1500 -> "1.5", 250 -> "0.25".
     */
    fun formatQuantity(quantityMilli: Long): String {
        if (quantityMilli % MILLI_UNITS_PER_WHOLE == 0L) {
            return (quantityMilli / MILLI_UNITS_PER_WHOLE).toString()
        }
        return BigDecimal.valueOf(quantityMilli)
            .divide(BigDecimal.valueOf(MILLI_UNITS_PER_WHOLE), 3, RoundingMode.UNNECESSARY)
            .stripTrailingZeros()
            .toPlainString()
    }

    /**
     * Parses user-entered quantity string (e.g., "5", "0.5", "1.25") into exact milli-units.
     */
    fun parseQuantityToMilliOrNull(rawInput: String): Long? {
        val cleaned = rawInput.trim()
        if (cleaned.isEmpty()) return null
        return try {
            val bd = BigDecimal(cleaned)
            if (bd <= BigDecimal.ZERO || bd.scale() > 3) return null
            bd.multiply(BigDecimal.valueOf(MILLI_UNITS_PER_WHOLE))
                .setScale(0, RoundingMode.UNNECESSARY)
                .longValueExact()
        } catch (_: ArithmeticException) {
            null
        } catch (_: NumberFormatException) {
            null
        }
    }
}

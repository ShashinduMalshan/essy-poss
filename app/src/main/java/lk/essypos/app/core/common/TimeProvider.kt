package lk.essypos.app.core.common

import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale

interface TimeProvider {
    fun nowEpochMs(): Long
    fun businessZoneId(): ZoneId = COLOMBO_ZONE

    fun startOfTodayEpochMs(): Long {
        val zone = businessZoneId()
        val today = Instant.ofEpochMilli(nowEpochMs()).atZone(zone).toLocalDate()
        return today.atStartOfDay(zone).toInstant().toEpochMilli()
    }

    fun formatDateTime(epochMs: Long): String {
        return DATE_TIME_FORMATTER.withZone(businessZoneId()).format(Instant.ofEpochMilli(epochMs))
    }

    fun formatTimeOnly(epochMs: Long): String {
        return TIME_ONLY_FORMATTER.withZone(businessZoneId()).format(Instant.ofEpochMilli(epochMs))
    }

    fun formatCompactDateForReceipt(epochMs: Long): String {
        return RECEIPT_DATE_FORMATTER.withZone(businessZoneId()).format(Instant.ofEpochMilli(epochMs))
    }

    fun localDate(epochMs: Long): LocalDate {
        return Instant.ofEpochMilli(epochMs).atZone(businessZoneId()).toLocalDate()
    }

    companion object {
        val COLOMBO_ZONE: ZoneId = ZoneId.of("Asia/Colombo")
        private val DATE_TIME_FORMATTER: DateTimeFormatter =
            DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a", Locale.US)
        private val TIME_ONLY_FORMATTER: DateTimeFormatter =
            DateTimeFormatter.ofPattern("hh:mm a", Locale.US)
        private val RECEIPT_DATE_FORMATTER: DateTimeFormatter =
            DateTimeFormatter.ofPattern("yyyyMMdd", Locale.US)
    }
}

class SystemTimeProvider : TimeProvider {
    override fun nowEpochMs(): Long = System.currentTimeMillis()
}

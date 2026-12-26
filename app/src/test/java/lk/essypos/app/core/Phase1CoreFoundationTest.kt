package lk.essypos.app.core

import lk.essypos.app.core.common.LkrMoney
import lk.essypos.app.core.security.CredentialHasher
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class Phase1CoreFoundationTest {

    @Test
    fun `LkrMoney formats and parses Sri Lankan rupee cents without floating point drift`() {
        assertEquals("Rs. 0.00", LkrMoney.format(0L))
        assertEquals("Rs. 48.00", LkrMoney.format(48_00L))
        assertEquals("Rs. 1,250.50", LkrMoney.format(1250_50L))
        assertEquals("-Rs. 25.00", LkrMoney.format(-25_00L))

        assertEquals(1250_75L, LkrMoney.parseToCentsOrNull("1,250.75"))
        assertEquals(220_00L, LkrMoney.parseToCentsOrNull("220"))
        assertEquals(150_50L, LkrMoney.parseToCentsOrNull("150.5"))
        assertNull(LkrMoney.parseToCentsOrNull("150.555"))
        assertNull(LkrMoney.parseToCentsOrNull("abc"))
    }

    @Test
    fun `LkrMoney calculates exact line totals for whole and fractional weight quantities`() {
        // 5 packets * Rs. 170.00 = Rs. 850.00
        assertEquals(850_00L, LkrMoney.lineTotalCents(170_00L, 5_000L))
        // 0.750 kg * Rs. 310.00/kg = Rs. 232.50
        assertEquals(232_50L, LkrMoney.lineTotalCents(310_00L, 750L))
        // 0.333 kg * Rs. 220.00/kg = Rs. 73.26
        assertEquals(73_26L, LkrMoney.lineTotalCents(220_00L, 333L))

        assertEquals("5", LkrMoney.formatQuantity(5_000L))
        assertEquals("0.75", LkrMoney.formatQuantity(750L))
        assertEquals(1_500L, LkrMoney.parseQuantityToMilliOrNull("1.5"))
    }

    @Test
    fun `CredentialHasher salts PBKDF2 PIN hashes and rejects wrong PINs`() {
        val hash1 = CredentialHasher.hashSecret("1234".toCharArray())
        val hash2 = CredentialHasher.hashSecret("1234".toCharArray())

        // Random salt guarantees distinct stored strings for identical PINs
        assertFalse(hash1 == hash2)
        assertFalse(hash1.contains("1234"))

        assertTrue(CredentialHasher.verifySecret("1234".toCharArray(), hash1))
        assertTrue(CredentialHasher.verifySecret("1234".toCharArray(), hash2))
        assertFalse(CredentialHasher.verifySecret("0000".toCharArray(), hash1))
    }
}

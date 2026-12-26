package lk.essypos.app.core.security

import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

/**
 * PBKDF2-HMAC-SHA256 credential hashing for local cashier PINs and owner passwords.
 * Plain-text PINs and passwords are never persisted in SQLite or SharedPreferences.
 */
object CredentialHasher {
    private const val ALGORITHM = "PBKDF2WithHmacSHA256"
    private const val ITERATIONS = 32_000
    private const val KEY_LENGTH_BITS = 256
    private const val SALT_BYTES = 16
    private val secureRandom = SecureRandom()

    fun hashSecret(rawSecret: CharArray): String {
        require(rawSecret.isNotEmpty()) { "Secret must not be empty" }
        val salt = ByteArray(SALT_BYTES).also { secureRandom.nextBytes(it) }
        val derived = derive(rawSecret, salt, ITERATIONS, KEY_LENGTH_BITS)
        val encoder = Base64.getUrlEncoder().withoutPadding()
        return "$ITERATIONS:${encoder.encodeToString(salt)}:${encoder.encodeToString(derived)}"
    }

    fun verifySecret(rawSecret: CharArray, storedHash: String): Boolean {
        if (rawSecret.isEmpty() || storedHash.isBlank()) return false
        val parts = storedHash.split(':')
        if (parts.size != 3) return false
        val iterations = parts[0].toIntOrNull() ?: return false
        return try {
            val decoder = Base64.getUrlDecoder()
            val salt = decoder.decode(parts[1])
            val expected = decoder.decode(parts[2])
            val actual = derive(rawSecret, salt, iterations, expected.size * 8)
            MessageDigest.isEqual(actual, expected)
        } catch (_: IllegalArgumentException) {
            false
        }
    }

    private fun derive(secret: CharArray, salt: ByteArray, iterations: Int, keyLengthBits: Int): ByteArray {
        val spec = PBEKeySpec(secret, salt, iterations, keyLengthBits)
        return try {
            SecretKeyFactory.getInstance(ALGORITHM).generateSecret(spec).encoded
        } finally {
            spec.clearPassword()
        }
    }
}

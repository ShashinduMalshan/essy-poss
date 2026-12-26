package lk.essypos.app.data.backup

import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.net.Uri
import android.util.Base64
import androidx.compose.runtime.Immutable
import androidx.room.withTransaction
import androidx.sqlite.db.SupportSQLiteDatabase
import dagger.hilt.android.qualifiers.ApplicationContext
import java.io.ByteArrayOutputStream
import java.io.InputStream
import java.security.MessageDigest
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.data.local.db.EssyPosDatabase
import org.json.JSONArray
import org.json.JSONObject

@Immutable
data class BackupPreview(
    val shopId: String,
    val shopName: String,
    val createdAtEpochMs: Long,
    val recordCount: Int,
    val fingerprint: String,
    val isCrossShopReplacement: Boolean = false
)

/**
 * Abstraction for backup storage destinations (Android SAF local/USB/SD URI today,
 * optional encrypted Cloud / Google Drive destination later without changing domain logic).
 */
interface BackupStorageDestination {
    suspend fun writeBackupBytes(bytes: ByteArray)
    suspend fun readBackupBytes(): ByteArray
}

class SafUriBackupDestination(
    private val context: Context,
    private val uri: Uri,
    private val maxBytes: Int
) : BackupStorageDestination {
    override suspend fun writeBackupBytes(bytes: ByteArray) = withContext(Dispatchers.IO) {
        val output = context.contentResolver.openOutputStream(uri, "wt")
            ?: throw IllegalStateException("The selected backup destination could not be opened.")
        output.use {
            it.write(bytes)
            it.flush()
        }
    }

    override suspend fun readBackupBytes(): ByteArray = withContext(Dispatchers.IO) {
        val input = context.contentResolver.openInputStream(uri)
            ?: throw InvalidBackupException("The selected backup file could not be opened.")
        LocalBackupManager.readBoundedStream(input, maxBytes)
    }
}

class InvalidBackupException(message: String, cause: Throwable? = null) :
    IllegalArgumentException(message, cause)

@Singleton
class LocalBackupManager @Inject constructor(
    @ApplicationContext private val context: Context,
    private val roomDatabase: EssyPosDatabase,
    private val databaseInitializer: DatabaseInitializer? = null
) {
    constructor(context: Context, roomDatabase: EssyPosDatabase) : this(context, roomDatabase, null)

    suspend fun exportTo(uri: Uri) {
        val destination = SafUriBackupDestination(context, uri, MAX_BACKUP_BYTES)
        exportToDestination(destination)
    }

    suspend fun exportToDestination(destination: BackupStorageDestination) = withContext(Dispatchers.IO) {
        val bytes = createBackupBytesBlocking()
        destination.writeBackupBytes(bytes)
    }

    suspend fun inspect(uri: Uri): BackupPreview {
        val destination = SafUriBackupDestination(context, uri, MAX_BACKUP_BYTES)
        return inspectFromDestination(destination)
    }

    suspend fun inspectFromDestination(destination: BackupStorageDestination): BackupPreview = withContext(Dispatchers.IO) {
        decodeAndValidate(destination.readBackupBytes()).preview
    }

    suspend fun restoreFrom(
        uri: Uri,
        expectedFingerprint: String,
        allowCrossShopRestore: Boolean = false
    ): BackupPreview {
        val destination = SafUriBackupDestination(context, uri, MAX_BACKUP_BYTES)
        return restoreFromDestination(destination, expectedFingerprint, allowCrossShopRestore)
    }

    suspend fun restoreFromDestination(
        destination: BackupStorageDestination,
        expectedFingerprint: String,
        allowCrossShopRestore: Boolean = false
    ): BackupPreview = withContext(Dispatchers.IO) {
        val bytes = destination.readBackupBytes()
        val backup = validateConfirmedBackup(bytes, expectedFingerprint)
        applyRestore(backup, allowCrossShopRestore)
        backup.preview
    }

    internal suspend fun createBackupBytes(): ByteArray = withContext(Dispatchers.IO) {
        createBackupBytesBlocking()
    }

    internal suspend fun validateBackup(bytes: ByteArray): BackupPreview = withContext(Dispatchers.IO) {
        decodeAndValidate(bytes).preview
    }

    internal suspend fun restoreBackup(
        bytes: ByteArray,
        expectedFingerprint: String? = null,
        allowCrossShopRestore: Boolean = false
    ): BackupPreview = withContext(Dispatchers.IO) {
        val backup = if (expectedFingerprint == null) decodeAndValidate(bytes)
        else validateConfirmedBackup(bytes, expectedFingerprint)
        applyRestore(backup, allowCrossShopRestore)
        backup.preview
    }

    private fun validateConfirmedBackup(bytes: ByteArray, expectedFingerprint: String): ValidatedBackup {
        if (!constantTimeEquals(expectedFingerprint, sha256(bytes))) {
            throw InvalidBackupException("The selected backup changed after confirmation. Select it again.")
        }
        return decodeAndValidate(bytes)
    }

    private fun createBackupBytesBlocking(): ByteArray {
        val supportDb = roomDatabase.openHelper.writableDatabase
        val tables = readTables(supportDb)
        val envelope = JSONObject()
            .put("format", FORMAT_NAME)
            .put("backupVersion", BACKUP_VERSION)
            .put("createdAtEpochMs", System.currentTimeMillis())
            .put("databaseVersion", readDatabaseVersion(supportDb))
            .put("tables", tables)
        val checksum = sha256(canonicalJson(envelope))
        val bytes = JSONObject(envelope.toString()).put("sha256", checksum).toString().toByteArray(Charsets.UTF_8)
        require(bytes.size <= MAX_BACKUP_BYTES) { "The business database is too large for a local backup file." }
        return bytes
    }

    private fun readTables(database: SupportSQLiteDatabase): JSONArray {
        val tables = JSONArray()
        database.beginTransaction()
        try {
            val presentTables = readPresentTableNames(database)
            BACKUP_TABLES.forEach { tableName ->
                if (tableName !in presentTables) return@forEach
                val rows = JSONArray()
                database.query("SELECT * FROM \"$tableName\"").use { cursor ->
                    while (cursor.moveToNext()) {
                        val row = JSONArray()
                        for (index in 0 until cursor.columnCount) {
                            row.put(encodeCell(cursor, index))
                        }
                        rows.put(row)
                    }
                    val columns = JSONArray()
                    cursor.columnNames.forEach(columns::put)
                    tables.put(JSONObject().put("name", tableName).put("columns", columns).put("rows", rows))
                }
            }
            database.setTransactionSuccessful()
        } finally {
            database.endTransaction()
        }
        return tables
    }

    private fun encodeCell(cursor: Cursor, index: Int): JSONObject = when (cursor.getType(index)) {
        Cursor.FIELD_TYPE_NULL -> JSONObject().put("type", "null").put("value", JSONObject.NULL)
        Cursor.FIELD_TYPE_INTEGER -> JSONObject().put("type", "integer").put("value", cursor.getLong(index))
        Cursor.FIELD_TYPE_FLOAT -> JSONObject().put("type", "real").put("value", cursor.getDouble(index))
        Cursor.FIELD_TYPE_STRING -> JSONObject().put("type", "text").put("value", cursor.getString(index))
        Cursor.FIELD_TYPE_BLOB -> JSONObject().put("type", "blob").put(
            "value",
            Base64.encodeToString(cursor.getBlob(index), Base64.NO_WRAP)
        )
        else -> throw IllegalStateException("Unsupported SQLite value in backup.")
    }

    private fun decodeAndValidate(bytes: ByteArray): ValidatedBackup {
        if (bytes.isEmpty() || bytes.size > MAX_BACKUP_BYTES) {
            throw InvalidBackupException("The backup file is empty or exceeds the supported size.")
        }
        try {
            val root = JSONObject(bytes.toString(Charsets.UTF_8))
            if (root.keys().asSequence().toSet() != ROOT_KEYS) throw InvalidBackupException("The backup file has an invalid structure.")
            if (root.getString("format") != FORMAT_NAME) throw InvalidBackupException("This is not an Essy POS backup file.")
            val backupVersion = root.getInt("backupVersion")
            if (backupVersion != BACKUP_VERSION) {
                throw InvalidBackupException("Backup version $backupVersion is not supported.")
            }
            val payload = JSONObject()
                .put("format", root.get("format"))
                .put("backupVersion", root.get("backupVersion"))
                .put("createdAtEpochMs", root.get("createdAtEpochMs"))
                .put("databaseVersion", root.get("databaseVersion"))
                .put("tables", root.get("tables"))
            if (!constantTimeEquals(root.getString("sha256"), sha256(canonicalJson(payload)))) {
                throw InvalidBackupException("The backup integrity check failed. The file may be incomplete or damaged.")
            }

            val database = roomDatabase.openHelper.writableDatabase
            val liveDatabaseVersion = readDatabaseVersion(database)
            val fileDatabaseVersion = root.getInt("databaseVersion")
            if (fileDatabaseVersion !in 1..liveDatabaseVersion) {
                throw InvalidBackupException("This backup uses an incompatible database schema.")
            }
            val tables = parseTables(root.getJSONArray("tables"), database, fileDatabaseVersion)
            val (shopId, shopName) = findShop(tables)
            validateShopConsistency(tables, shopId)
            validateRowsAgainstSqlite(tables, database)

            val currentShopId = database.query("SELECT id FROM shops LIMIT 1").use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0) else null
            }
            val isCrossShop = currentShopId != null && currentShopId != shopId
            val totalRows = tables.sumOf { it.rows.length() }
            return ValidatedBackup(
                tables = tables,
                preview = BackupPreview(
                    shopId = shopId,
                    shopName = shopName,
                    createdAtEpochMs = root.getLong("createdAtEpochMs"),
                    recordCount = totalRows,
                    fingerprint = sha256(bytes),
                    isCrossShopReplacement = isCrossShop
                )
            )
        } catch (exception: InvalidBackupException) {
            throw exception
        } catch (exception: Exception) {
            throw InvalidBackupException("The backup file is invalid or incompatible.", exception)
        }
    }

    private fun parseTables(
        encodedTables: JSONArray,
        database: SupportSQLiteDatabase,
        fileDatabaseVersion: Int
    ): List<BackupTable> {
        val requiredTables = if (fileDatabaseVersion == 1) CORE_V1_TABLES else BACKUP_TABLES
        val encodedByName = LinkedHashMap<String, JSONObject>(encodedTables.length())
        for (i in 0 until encodedTables.length()) {
            val encoded = encodedTables.getJSONObject(i)
            if (encoded.keys().asSequence().toSet() != TABLE_KEYS) {
                throw InvalidBackupException("The backup table list is malformed.")
            }
            val name = encoded.getString("name")
            if (name !in BACKUP_TABLES || encodedByName.containsKey(name)) {
                throw InvalidBackupException("The backup table list contains unexpected or duplicate tables.")
            }
            encodedByName[name] = encoded
        }
        if (!encodedByName.keys.containsAll(requiredTables)) {
            throw InvalidBackupException("The backup does not contain all required business records.")
        }

        val expectedOrder = BACKUP_TABLES.filter { it in encodedByName.keys }
        if (encodedByName.keys.toList() != expectedOrder) {
            throw InvalidBackupException("The backup table list is incomplete or out of order.")
        }

        val tables = mutableListOf<BackupTable>()
        expectedOrder.forEach { expectedName ->
            val encoded = encodedByName.getValue(expectedName)
            val columns = encoded.getJSONArray("columns").strings()
            val expectedColumns = readColumnNames(database, expectedName)
            if (columns != expectedColumns || columns.isEmpty()) {
                throw InvalidBackupException("The backup schema for $expectedName is incompatible.")
            }
            val rows = encoded.getJSONArray("rows")
            for (rowIndex in 0 until rows.length()) {
                val row = rows.getJSONArray(rowIndex)
                if (row.length() != columns.size) throw InvalidBackupException("A backup row has an invalid number of fields.")
                for (columnIndex in 0 until row.length()) decodeCell(row.getJSONObject(columnIndex))
            }
            tables += BackupTable(expectedName, columns, rows)
        }
        return tables
    }

    private fun readPresentTableNames(database: SupportSQLiteDatabase): Set<String> =
        database.query("SELECT name FROM sqlite_master WHERE type = 'table'").use { cursor ->
            buildSet {
                while (cursor.moveToNext()) add(cursor.getString(0))
            }
        }

    private fun readColumnNames(database: SupportSQLiteDatabase, tableName: String): List<String> =
        database.query("PRAGMA table_info(\"$tableName\")").use { cursor ->
            val nameIndex = cursor.getColumnIndexOrThrow("name")
            buildList {
                while (cursor.moveToNext()) add(cursor.getString(nameIndex))
            }
        }

    private fun findShop(tables: List<BackupTable>): Pair<String, String> {
        val shopTable = tables.first { it.name == "shops" }
        if (shopTable.rows.length() != 1) throw InvalidBackupException("The backup must contain exactly one shop.")
        val idIndex = shopTable.columns.indexOf("id")
        val nameIndex = shopTable.columns.indexOf("name")
        val row = shopTable.rows.getJSONArray(0)
        val shopId = row.getJSONObject(idIndex).getString("value")
        val shopName = row.getJSONObject(nameIndex).getString("value")
        if (shopId.isBlank() || shopName.isBlank()) throw InvalidBackupException("The backup shop identity is invalid.")
        return shopId to shopName
    }

    private fun validateShopConsistency(tables: List<BackupTable>, shopId: String) {
        tables.forEach { table ->
            val shopIdIndex = table.columns.indexOf("shop_id")
            if (shopIdIndex >= 0) {
                for (rowIndex in 0 until table.rows.length()) {
                    val cell = table.rows.getJSONArray(rowIndex).getJSONObject(shopIdIndex)
                    if (cell.getString("type") != "text" || cell.getString("value") != shopId) {
                        throw InvalidBackupException("The backup contains records from another shop.")
                    }
                }
            }
        }
    }

    private fun validateRowsAgainstSqlite(tables: List<BackupTable>, liveDatabase: SupportSQLiteDatabase) {
        val staging = SQLiteDatabase.create(null)
        try {
            staging.execSQL("PRAGMA foreign_keys = ON")
            val schema = readSchemaStatements(liveDatabase)
            schema.filter { it.first == "table" }.forEach { staging.execSQL(it.second) }
            schema.filter { it.first == "index" }.forEach { staging.execSQL(it.second) }

            staging.beginTransaction()
            try {
                tables.forEach { table -> insertRows(staging, table) }
                staging.setTransactionSuccessful()
            } finally {
                staging.endTransaction()
            }
            staging.rawQuery("PRAGMA foreign_key_check", null).use { cursor ->
                if (cursor.moveToFirst()) throw InvalidBackupException("The backup contains broken record relationships.")
            }
        } catch (exception: InvalidBackupException) {
            throw exception
        } catch (exception: Exception) {
            throw InvalidBackupException("The backup data failed database integrity validation.", exception)
        } finally {
            staging.close()
        }
    }

    private fun readSchemaStatements(database: SupportSQLiteDatabase): List<Pair<String, String>> {
        val presentManagedTables = readPresentTableNames(database).intersect(BACKUP_TABLES.toSet())
        val statements = mutableListOf<Pair<String, String>>()
        database.query("SELECT type, name, tbl_name, sql FROM sqlite_master WHERE type IN ('table', 'index') AND sql IS NOT NULL")
            .use { cursor ->
                while (cursor.moveToNext()) {
                    val type = cursor.getString(0)
                    val name = cursor.getString(1)
                    val tableName = cursor.getString(2)
                    if ((type == "table" && name in presentManagedTables) || (type == "index" && tableName in presentManagedTables)) {
                        statements += type to cursor.getString(3)
                    }
                }
            }
        if (!presentManagedTables.containsAll(CORE_V1_TABLES)) {
            throw InvalidBackupException("The installed database schema is incomplete.")
        }
        return statements.sortedWith(compareBy<Pair<String, String>> { if (it.first == "table") 0 else 1 })
    }

    private suspend fun applyRestore(backup: ValidatedBackup, allowCrossShopRestore: Boolean) {
        roomDatabase.withTransaction {
            val database = roomDatabase.openHelper.writableDatabase
            val currentShopId = database.query("SELECT id FROM shops LIMIT 1").use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0) else null
            }
            if (!allowCrossShopRestore && (currentShopId == null || currentShopId != backup.preview.shopId)) {
                throw InvalidBackupException("Restore is only supported for the same shop currently open on this device.")
            }
            val presentTables = readPresentTableNames(database)
            DELETE_ORDER.forEach { tableName ->
                if (tableName in presentTables) {
                    database.execSQL("DELETE FROM \"$tableName\"")
                }
            }
            backup.tables.forEach { table -> insertRows(database, table) }
        }
        databaseInitializer?.invalidateCachedShopId()
    }

    private fun insertRows(database: SQLiteDatabase, table: BackupTable) {
        insertRowsInternal(table) { sql, values -> database.execSQL(sql, values) }
    }

    private fun insertRows(database: SupportSQLiteDatabase, table: BackupTable) {
        insertRowsInternal(table) { sql, values -> database.execSQL(sql, values) }
    }

    private fun insertRowsInternal(table: BackupTable, execute: (String, Array<Any?>) -> Unit) {
        if (table.rows.length() == 0) return
        val quotedColumns = table.columns.joinToString(",") { "\"$it\"" }
        val placeholders = List(table.columns.size) { "?" }.joinToString(",")
        val sql = "INSERT INTO \"${table.name}\" ($quotedColumns) VALUES ($placeholders)"
        for (rowIndex in 0 until table.rows.length()) {
            val row = table.rows.getJSONArray(rowIndex)
            val values = Array<Any?>(row.length()) { columnIndex -> decodeCell(row.getJSONObject(columnIndex)) }
            execute(sql, values)
        }
    }

    private fun decodeCell(cell: JSONObject): Any? {
        if (cell.keys().asSequence().toSet() != CELL_KEYS) throw InvalidBackupException("A backup field has an invalid structure.")
        return when (cell.getString("type")) {
            "null" -> if (cell.isNull("value")) null else throw InvalidBackupException("A null field has a value.")
            "integer" -> cell.getLong("value")
            "real" -> cell.getDouble("value").takeIf { it.isFinite() }
                ?: throw InvalidBackupException("A numeric field is invalid.")
            "text" -> cell.getString("value")
            "blob" -> try {
                Base64.decode(cell.getString("value"), Base64.DEFAULT)
            } catch (exception: IllegalArgumentException) {
                throw InvalidBackupException("A binary field is invalid.", exception)
            }
            else -> throw InvalidBackupException("A backup field uses an unsupported SQLite type.")
        }
    }

    private fun readDatabaseVersion(database: SupportSQLiteDatabase): Int =
        database.query("PRAGMA user_version").use { cursor ->
            if (cursor.moveToFirst()) cursor.getInt(0) else 0
        }

    private fun JSONArray.strings(): List<String> = buildList {
        for (index in 0 until length()) add(getString(index))
    }

    private fun canonicalJson(value: Any?): String = when (value) {
        is JSONObject -> value.keys().asSequence().toList().sorted().joinToString(",", "{", "}") { key ->
            "${JSONObject.quote(key)}:${canonicalJson(value.get(key))}"
        }
        is JSONArray -> (0 until value.length()).joinToString(",", "[", "]") { canonicalJson(value.get(it)) }
        JSONObject.NULL, null -> "null"
        is String -> JSONObject.quote(value)
        is Number -> value.toString()
        is Boolean -> value.toString()
        else -> throw InvalidBackupException("The backup contains an unsupported value.")
    }

    private fun sha256(value: String): String = sha256(value.toByteArray(Charsets.UTF_8))

    private fun sha256(value: ByteArray): String = MessageDigest.getInstance("SHA-256")
        .digest(value)
        .joinToString("") { byte -> "%02x".format(byte) }

    private fun constantTimeEquals(first: String, second: String): Boolean =
        MessageDigest.isEqual(first.toByteArray(Charsets.US_ASCII), second.toByteArray(Charsets.US_ASCII))

    private data class BackupTable(val name: String, val columns: List<String>, val rows: JSONArray)
    private data class ValidatedBackup(val tables: List<BackupTable>, val preview: BackupPreview)

    internal companion object {
        const val FORMAT_NAME = "essy-pos-local-backup"
        const val BACKUP_VERSION = 1
        const val MAX_BACKUP_BYTES = 16 * 1024 * 1024
        val ROOT_KEYS = setOf("format", "backupVersion", "createdAtEpochMs", "databaseVersion", "tables", "sha256")
        val TABLE_KEYS = setOf("name", "columns", "rows")
        val CELL_KEYS = setOf("type", "value")

        val CORE_V1_TABLES = listOf(
            "shops",
            "users",
            "shop_members",
            "devices",
            "categories",
            "customers",
            "products",
            "sales",
            "sale_items",
            "payments",
            "stock_movements",
            "sync_events",
            "device_sync_cursors",
            "cart_draft_items"
        )

        val BACKUP_TABLES = listOf(
            "shops",
            "users",
            "shop_members",
            "devices",
            "categories",
            "customers",
            "products",
            "sales",
            "sale_items",
            "sale_refunds",
            "sale_refund_items",
            "payments",
            "stock_movements",
            "sync_events",
            "device_sync_cursors",
            "cart_draft_items"
        )

        val DELETE_ORDER = listOf(
            "cart_draft_items",
            "device_sync_cursors",
            "sync_events",
            "stock_movements",
            "payments",
            "sale_refund_items",
            "sale_refunds",
            "sale_items",
            "sales",
            "products",
            "customers",
            "categories",
            "shop_members",
            "devices",
            "users",
            "shops"
        )

        fun readBoundedStream(input: InputStream, maxBytes: Int): ByteArray = input.use { stream ->
            val output = ByteArrayOutputStream()
            val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
            var total = 0
            while (true) {
                val count = stream.read(buffer)
                if (count < 0) break
                total += count
                if (total > maxBytes) throw InvalidBackupException("The backup file is larger than the supported limit.")
                output.write(buffer, 0, count)
            }
            output.toByteArray()
        }
    }
}

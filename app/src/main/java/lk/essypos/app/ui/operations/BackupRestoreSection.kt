package lk.essypos.app.ui.operations

import android.content.Context
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import lk.essypos.app.R
import lk.essypos.app.data.backup.BackupPreview
import lk.essypos.app.data.backup.LocalBackupManager
import lk.essypos.app.domain.model.UserRole
import lk.essypos.app.domain.repository.PosRepository
import java.text.DateFormat
import java.util.Date
import kotlinx.coroutines.flow.first

internal data class BackupRestoreUiState(
    val isWorking: Boolean = false,
    val statusMessage: String? = null,
    val pendingRestore: BackupPreview? = null
)

@HiltViewModel
class BackupRestoreViewModel @Inject constructor(
    private val backupManager: LocalBackupManager,
    private val repository: PosRepository,
    @ApplicationContext private val context: Context
) : ViewModel() {
    private val mutableUiState = MutableStateFlow(BackupRestoreUiState())
    internal val uiState: StateFlow<BackupRestoreUiState> = mutableUiState.asStateFlow()
    private var pendingRestoreUri: Uri? = null

    fun export(uri: Uri) {
        viewModelScope.launch {
            val activeRole = repository.activeCashier.first()?.role
            if (activeRole != UserRole.OWNER) {
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.error_owner_permission_required)
                )
                return@launch
            }
            mutableUiState.value = BackupRestoreUiState(isWorking = true)
            try {
                backupManager.exportTo(uri)
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.backup_export_success)
                )
            } catch (exception: CancellationException) {
                throw exception
            } catch (exception: Exception) {
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.backup_export_error)
                )
            }
        }
    }

    fun inspect(uri: Uri) {
        viewModelScope.launch {
            val activeRole = repository.activeCashier.first()?.role
            if (activeRole != UserRole.OWNER) {
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.error_owner_permission_required)
                )
                return@launch
            }
            mutableUiState.value = BackupRestoreUiState(isWorking = true)
            try {
                val preview = backupManager.inspect(uri)
                pendingRestoreUri = uri
                mutableUiState.value = BackupRestoreUiState(pendingRestore = preview)
            } catch (exception: CancellationException) {
                throw exception
            } catch (exception: Exception) {
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.backup_invalid_error)
                )
            }
        }
    }

    fun cancelRestore() {
        pendingRestoreUri = null
        mutableUiState.value = BackupRestoreUiState()
    }

    fun confirmRestore() {
        val uri = pendingRestoreUri ?: return
        val preview = mutableUiState.value.pendingRestore ?: return
        viewModelScope.launch {
            val activeRole = repository.activeCashier.first()?.role
            if (activeRole != UserRole.OWNER) {
                pendingRestoreUri = null
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.error_owner_permission_required)
                )
                return@launch
            }
            mutableUiState.value = BackupRestoreUiState(isWorking = true)
            try {
                backupManager.restoreFrom(
                    uri = uri,
                    expectedFingerprint = preview.fingerprint,
                    allowCrossShopRestore = preview.isCrossShopReplacement
                )
                pendingRestoreUri = null
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.backup_restore_success)
                )
            } catch (exception: CancellationException) {
                throw exception
            } catch (exception: Exception) {
                mutableUiState.value = BackupRestoreUiState(
                    statusMessage = context.getString(R.string.backup_restore_error)
                )
            }
        }
    }
}

@Composable
fun BackupRestoreSection(
    isOwnerActive: Boolean = true,
    viewModel: BackupRestoreViewModel = hiltViewModel()
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    val exportLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.CreateDocument("application/json"),
        onResult = { uri -> if (uri != null) viewModel.export(uri) }
    )
    val importLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocument(),
        onResult = { uri -> if (uri != null) viewModel.inspect(uri) }
    )

    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = MaterialTheme.shapes.medium,
        color = MaterialTheme.colorScheme.surface,
        tonalElevation = 1.dp
    ) {
        Column(
            modifier = Modifier.padding(14.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Text(stringResource(R.string.settings_title), style = MaterialTheme.typography.titleMedium)
            Text(stringResource(R.string.backup_restore_title), style = MaterialTheme.typography.titleSmall)
            Text(
                stringResource(R.string.backup_restore_description),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
            Text(
                stringResource(R.string.backup_security_warning),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.error
            )
            if (!isOwnerActive) {
                Text(
                    stringResource(R.string.error_owner_permission_required),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.error
                )
            }
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Button(
                    onClick = { exportLauncher.launch("essy-pos-backup.json") },
                    enabled = !state.isWorking && isOwnerActive,
                    modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                ) {
                    Text(stringResource(R.string.backup_create_action))
                }
                OutlinedButton(
                    onClick = { importLauncher.launch(arrayOf("application/json", "text/json")) },
                    enabled = !state.isWorking && isOwnerActive,
                    modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                ) {
                    Text(stringResource(R.string.backup_restore_action))
                }
            }
            if (state.isWorking) {
                Text(stringResource(R.string.backup_working), style = MaterialTheme.typography.bodySmall)
            }
            state.statusMessage?.let { message ->
                Text(message, style = MaterialTheme.typography.bodySmall)
            }
        }
    }

    state.pendingRestore?.let { preview ->
        val createdAt = DateFormat.getDateTimeInstance().format(Date(preview.createdAtEpochMs))
        AlertDialog(
            onDismissRequest = viewModel::cancelRestore,
            title = { Text(stringResource(R.string.backup_restore_confirmation_title)) },
            text = {
                Text(
                    stringResource(
                        R.string.backup_restore_confirmation_message,
                        preview.shopName,
                        preview.recordCount,
                        createdAt
                    )
                )
            },
            confirmButton = {
                TextButton(onClick = viewModel::confirmRestore, enabled = !state.isWorking) {
                    Text(stringResource(R.string.backup_restore_confirm))
                }
            },
            dismissButton = {
                TextButton(onClick = viewModel::cancelRestore, enabled = !state.isWorking) {
                    Text(stringResource(R.string.backup_cancel))
                }
            }
        )
    }
}
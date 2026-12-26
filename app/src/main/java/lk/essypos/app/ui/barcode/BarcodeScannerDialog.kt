package lk.essypos.app.ui.barcode

import android.Manifest
import android.content.pm.PackageManager
import android.util.Size
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.core.content.ContextCompat
import androidx.lifecycle.compose.LocalLifecycleOwner
import java.util.concurrent.Executors
import lk.essypos.app.R
import lk.essypos.app.core.barcode.CameraBarcodeAnalyzer
import lk.essypos.app.core.designsystem.EssyIcons

/**
 * Full offline CameraX live barcode scanner modal with:
 * - Automatic 1D retail barcode detection (EAN-13, EAN-8, UPC-A, UPC-E, Code 128)
 * - Flashlight (torch) toggle when device flash unit is available
 * - Graceful handling of camera permission denial & devices without a camera
 * - Automatic unbinding & background executor shutdown on dismiss / lifecycle exit
 * - Fallback manual / USB-wedge barcode entry field
 */
@Composable
fun BarcodeScannerDialog(
    onDismiss: () -> Unit,
    onBarcodeDetected: (String) -> Unit
) {
    val context = LocalContext.current
    val hasHardwareCamera = remember(context) {
        context.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)
    }
    var hasCameraPermission by remember(context) {
        mutableStateOf(
            ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) ==
                PackageManager.PERMISSION_GRANTED
        )
    }
    var permissionRequestedOnce by remember { mutableStateOf(false) }
    var manualCode by remember { mutableStateOf("") }

    val permissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { granted ->
        hasCameraPermission = granted
        permissionRequestedOnce = true
    }

    LaunchedEffect(hasHardwareCamera, hasCameraPermission) {
        if (hasHardwareCamera && !hasCameraPermission && !permissionRequestedOnce) {
            permissionLauncher.launch(Manifest.permission.CAMERA)
        }
    }

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false)
    ) {
        Surface(
            modifier = Modifier
                .fillMaxWidth(0.95f)
                .padding(vertical = 12.dp),
            shape = MaterialTheme.shapes.large,
            color = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = stringResource(R.string.scanner_title),
                        style = MaterialTheme.typography.headlineSmall
                    )
                    IconButton(
                        onClick = onDismiss,
                        modifier = Modifier.sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                    ) {
                        Icon(
                            imageVector = EssyIcons.Close,
                            contentDescription = stringResource(R.string.action_close)
                        )
                    }
                }

                when {
                    !hasHardwareCamera -> {
                        ScannerStatusBox(
                            message = stringResource(R.string.scanner_no_camera_available),
                            actionLabel = null,
                            onAction = null
                        )
                    }
                    !hasCameraPermission -> {
                        ScannerStatusBox(
                            message = stringResource(R.string.scanner_permission_denied),
                            actionLabel = stringResource(R.string.scanner_grant_permission),
                            onAction = { permissionLauncher.launch(Manifest.permission.CAMERA) }
                        )
                    }
                    else -> {
                        LiveCameraBarcodePreview(
                            onBarcodeDetected = { rawCode ->
                                onBarcodeDetected(rawCode)
                            }
                        )
                    }
                }

                OutlinedTextField(
                    value = manualCode,
                    onValueChange = { manualCode = it },
                    singleLine = true,
                    label = { Text(stringResource(R.string.scanner_manual_label)) },
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                    keyboardActions = KeyboardActions(
                        onDone = {
                            if (manualCode.isNotBlank()) onBarcodeDetected(manualCode.trim())
                        }
                    ),
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("barcode_dialog_input")
                )

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    OutlinedButton(
                        onClick = onDismiss,
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 48.dp)
                    ) {
                        Text(stringResource(R.string.backup_cancel))
                    }
                    Button(
                        onClick = {
                            if (manualCode.isNotBlank()) onBarcodeDetected(manualCode.trim())
                        },
                        enabled = manualCode.isNotBlank(),
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 48.dp)
                            .testTag("barcode_dialog_submit")
                    ) {
                        Text(stringResource(R.string.scanner_submit_code))
                    }
                }
            }
        }
    }
}

@Composable
private fun ScannerStatusBox(
    message: String,
    actionLabel: String?,
    onAction: (() -> Unit)?
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(MaterialTheme.shapes.medium)
            .background(MaterialTheme.colorScheme.surfaceVariant)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Text(
            text = message,
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
        if (actionLabel != null && onAction != null) {
            FilledTonalButton(
                onClick = onAction,
                modifier = Modifier.heightIn(min = 48.dp)
            ) {
                Text(actionLabel)
            }
        }
    }
}

@Composable
private fun LiveCameraBarcodePreview(
    onBarcodeDetected: (String) -> Unit
) {
    val context = LocalContext.current
    val lifecycleOwner = LocalLifecycleOwner.current
    val mainExecutor = remember(context) { ContextCompat.getMainExecutor(context) }

    var boundCamera by remember { mutableStateOf<Camera?>(null) }
    var isTorchEnabled by remember { mutableStateOf(false) }
    var cameraError by remember { mutableStateOf<String?>(null) }

    val previewView = remember(context) {
        PreviewView(context).apply {
            implementationMode = PreviewView.ImplementationMode.COMPATIBLE
            scaleType = PreviewView.ScaleType.FILL_CENTER
        }
    }

    // Bind CameraX lifecycle and strictly unbind + shut down analyzer thread when dialog closes
    DisposableEffect(lifecycleOwner, previewView) {
        val analysisExecutor = Executors.newSingleThreadExecutor()
        val providerFuture = ProcessCameraProvider.getInstance(context)
        var cameraProvider: ProcessCameraProvider? = null
        var isDisposed = false

        providerFuture.addListener(
            {
                if (isDisposed) return@addListener
                try {
                    val provider = providerFuture.get()
                    cameraProvider = provider
                    provider.unbindAll()

                    val selector = when {
                        provider.hasCamera(CameraSelector.DEFAULT_BACK_CAMERA) -> CameraSelector.DEFAULT_BACK_CAMERA
                        provider.hasCamera(CameraSelector.DEFAULT_FRONT_CAMERA) -> CameraSelector.DEFAULT_FRONT_CAMERA
                        else -> null
                    }

                    if (selector == null) {
                        cameraError = context.getString(R.string.scanner_no_camera_available)
                        return@addListener
                    }

                    val previewUseCase = Preview.Builder().build().also {
                        it.surfaceProvider = previewView.surfaceProvider
                    }

                    @Suppress("DEPRECATION")
                    val imageAnalysis = ImageAnalysis.Builder()
                        .setTargetResolution(Size(960, 540))
                        .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                        .build()

                    val analyzer = CameraBarcodeAnalyzer { decoded ->
                        mainExecutor.execute {
                            if (!isDisposed) {
                                onBarcodeDetected(decoded.rawValue)
                            }
                        }
                    }
                    imageAnalysis.setAnalyzer(analysisExecutor, analyzer)

                    boundCamera = provider.bindToLifecycle(
                        lifecycleOwner,
                        selector,
                        previewUseCase,
                        imageAnalysis
                    )
                } catch (_: Exception) {
                    cameraError = context.getString(R.string.scanner_camera_error)
                }
            },
            mainExecutor
        )

        onDispose {
            isDisposed = true
            boundCamera = null
            try {
                cameraProvider?.unbindAll()
            } catch (_: Exception) {
            }
            analysisExecutor.shutdownNow()
        }
    }

    if (cameraError != null) {
        ScannerStatusBox(message = cameraError!!, actionLabel = null, onAction = null)
        return
    }

    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(220.dp)
                .clip(MaterialTheme.shapes.medium)
                .background(Color.Black),
            contentAlignment = Alignment.Center
        ) {
            AndroidView(
                factory = { previewView },
                modifier = Modifier.fillMaxSize()
            )
            // Visual scan reticle guide for 1D grocery barcodes
            Box(
                modifier = Modifier
                    .fillMaxWidth(0.8f)
                    .height(96.dp)
                    .border(2.dp, MaterialTheme.colorScheme.primaryContainer, MaterialTheme.shapes.small)
            )
        }

        val hasFlash = boundCamera?.cameraInfo?.hasFlashUnit() == true
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = stringResource(R.string.scanner_aim_hint),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.weight(1f)
            )
            if (hasFlash) {
                FilledTonalButton(
                    onClick = {
                        val next = !isTorchEnabled
                        isTorchEnabled = next
                        boundCamera?.cameraControl?.enableTorch(next)
                    },
                    modifier = Modifier
                        .heightIn(min = 48.dp)
                        .testTag("scanner_flashlight_toggle")
                ) {
                    Text(
                        text = if (isTorchEnabled) {
                            stringResource(R.string.scanner_flash_off)
                        } else {
                            stringResource(R.string.scanner_flash_on)
                        }
                    )
                }
            }
        }
    }
}

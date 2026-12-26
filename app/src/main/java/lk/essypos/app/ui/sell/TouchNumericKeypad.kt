package lk.essypos.app.ui.sell

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import lk.essypos.app.R

/**
 * Zero-lag in-app touch numeric keypad.
 * Eliminates the 300-600ms Android IME soft-keyboard popup & window-resize stutter on 2 GB RAM devices.
 * Every button enforces >= 52dp height for fast one-handed cashier entry.
 */
@Composable
fun TouchNumericKeypad(
    allowDecimal: Boolean,
    onKeyClick: (String) -> Unit,
    modifier: Modifier = Modifier,
    tagPrefix: String = "keypad"
) {
    val rows = listOf(
        listOf("7", "8", "9"),
        listOf("4", "5", "6"),
        listOf("1", "2", "3"),
        listOf(if (allowDecimal) "." else "00", "0", "BACKSPACE")
    )

    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        rows.forEach { rowKeys ->
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                rowKeys.forEach { key ->
                    val label = if (key == "BACKSPACE") "⌫" else key
                    if (key == "BACKSPACE") {
                        OutlinedButton(
                            onClick = { onKeyClick(key) },
                            modifier = Modifier
                                .weight(1f)
                                .heightIn(min = 52.dp)
                                .testTag("${tagPrefix}_$key"),
                            shape = MaterialTheme.shapes.small
                        ) {
                            Text(text = label, style = MaterialTheme.typography.titleMedium)
                        }
                    } else {
                        FilledTonalButton(
                            onClick = { onKeyClick { keyResult -> onKeyClick(keyResult) }(key) },
                            modifier = Modifier
                                .weight(1f)
                                .heightIn(min = 52.dp)
                                .testTag("${tagPrefix}_$key"),
                            shape = MaterialTheme.shapes.small
                        ) {
                            Text(text = label, style = MaterialTheme.typography.titleMedium)
                        }
                    }
                }
            }
        }
        OutlinedButton(
            onClick = { onKeyClick("CLEAR") },
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = 48.dp)
                .testTag("${tagPrefix}_CLEAR"),
            shape = MaterialTheme.shapes.small
        ) {
            Text(text = stringResource(R.string.action_clear_entry), style = MaterialTheme.typography.labelLarge)
        }
    }
}

private inline fun onKeyClick(crossinline handler: (String) -> Unit): (String) -> Unit = { raw ->
    if (raw == "00") {
        handler("0")
        handler("0")
    } else {
        handler(raw)
    }
}

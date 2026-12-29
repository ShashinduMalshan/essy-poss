import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/backup/domain/backup_models.dart';
import 'package:essy_pos_flutter/features/backup/presentation/backup_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_empty_error_state.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_pos_app_bar.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// OWNER-only offline Local Backup & Restore screen (`/more/backup-restore`).
class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  static const Key screenKey = Key('backup_restore_screen');
  static const Key createBackupButtonKey = Key('backup_create_button');
  static const Key selectRestoreFileButtonKey =
      Key('backup_select_file_button');
  static const Key restoreButtonKey = Key('backup_restore_button');
  static const Key restoreConfirmButtonKey =
      Key('backup_restore_confirm_button');
  static const Key encryptSwitchKey = Key('backup_encrypt_switch');
  static const Key backupPassphraseFieldKey = Key('backup_passphrase_field');
  static const Key restorePassphraseFieldKey = Key('restore_passphrase_field');
  static const Key unlockBackupButtonKey = Key('backup_unlock_button');

  @override
  ConsumerState<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  bool _encryptBackup = false;
  final _backupPassphraseController = TextEditingController();
  final _restorePassphraseController = TextEditingController();

  @override
  void dispose() {
    _backupPassphraseController.dispose();
    _restorePassphraseController.dispose();
    super.dispose();
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }

  Future<void> _onCreateBackup() async {
    final pass =
        _encryptBackup ? _backupPassphraseController.text.trim() : null;
    if (_encryptBackup && (pass == null || pass.length < 4)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a backup passphrase of at least 4 characters.',
          ),
        ),
      );
      return;
    }
    final ok = await ref
        .read(backupRestoreControllerProvider.notifier)
        .createAndSaveBackup(passphrase: pass);
    if (mounted) {
      _backupPassphraseController.clear();
    }
    if (!ok) {
      return;
    }
  }

  Future<void> _onConfirmRestore(BackupPreview preview) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.backupRestoreConfirmationTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.backupRestoreConfirmationMessage(
                preview.shopName,
                preview.recordCount,
                preview.createdAtColombo,
              ),
            ),
            if (preview.isCrossShopReplacement) ...[
              const SizedBox(height: 12),
              Text(
                'Warning: This backup belongs to a different shop ID and will replace the current shop on this device.',
                style: TextStyle(
                  color: Theme.of(ctx).colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.backupCancel),
          ),
          FilledButton(
            key: BackupRestoreScreen.restoreConfirmButtonKey,
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.backupRestoreConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }
    final pass =
        preview.encrypted ? _restorePassphraseController.text.trim() : null;
    try {
      await ref
          .read(backupRestoreControllerProvider.notifier)
          .confirmAndRestore(passphrase: pass);
    } finally {
      if (mounted) {
        _restorePassphraseController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = context.essySpacing;
    final canManageBackup =
        ref.watch(hasPermissionProvider(PosPermission.manageShopSettings));
    final state = ref.watch(backupRestoreControllerProvider);

    if (!canManageBackup) {
      return Scaffold(
        key: BackupRestoreScreen.screenKey,
        appBar: EssyPosAppBar(title: l10n.backupRestoreTitle),
        body: const EssyEmptyErrorState(
          icon: Icons.lock_outline_rounded,
          title: 'Only the shop owner can manage backups.',
          isError: true,
        ),
      );
    }

    return Scaffold(
      key: BackupRestoreScreen.screenKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: EssyPosAppBar(title: l10n.backupRestoreTitle),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Info & Security Notice Card
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.shield_outlined,
                                color: EssyColors.kadeEmeraldLight,
                              ),
                              SizedBox(width: spacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.backupRestoreTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const EssyStatusBadge(
                                label: 'Offline',
                                tone: EssyStatusTone.success,
                                compact: true,
                              ),
                            ],
                          ),
                          SizedBox(height: spacing.sm),
                          Text(
                            l10n.backupRestoreDescription,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          SizedBox(height: spacing.xs),
                          Text(
                            l10n.backupSecurityWarning,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (state.isWorking) ...[
                    SizedBox(height: spacing.md),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(spacing.md),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                            SizedBox(width: spacing.md),
                            Expanded(
                              child: Text(
                                l10n.backupWorking,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  if (state.successMessage != null) ...[
                    SizedBox(height: spacing.md),
                    Container(
                      key: const Key('backup_success_banner'),
                      padding: EdgeInsets.all(spacing.md),
                      decoration: BoxDecoration(
                        color: context.essyColors.successContainer,
                        borderRadius: EssyShapes.borderMedium,
                      ),
                      child: Text(
                        state.successMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.essyColors.onSuccessContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],

                  if (state.errorMessage != null) ...[
                    SizedBox(height: spacing.md),
                    Container(
                      key: const Key('backup_error_banner'),
                      padding: EdgeInsets.all(spacing.md),
                      decoration: BoxDecoration(
                        color: colors.errorContainer,
                        borderRadius: EssyShapes.borderMedium,
                      ),
                      child: Text(
                        state.errorMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: spacing.md),

                  // 1. CREATE BACKUP CARD
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.backupCreateAction,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: spacing.sm),
                          SwitchListTile.adaptive(
                            key: BackupRestoreScreen.encryptSwitchKey,
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Protect backup with passphrase'),
                            subtitle: const Text(
                              'Encrypts backup with AES-256-GCM + PBKDF2-HMAC-SHA256 (600,000 iterations). Lost passphrases cannot be recovered.',
                            ),
                            value: _encryptBackup,
                            onChanged: state.isWorking
                                ? null
                                : (v) => setState(() => _encryptBackup = v),
                          ),
                          if (_encryptBackup) ...[
                            SizedBox(height: spacing.xs),
                            TextField(
                              key: BackupRestoreScreen.backupPassphraseFieldKey,
                              controller: _backupPassphraseController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Backup Passphrase',
                                hintText: 'Minimum 4 characters',
                              ),
                            ),
                            SizedBox(height: spacing.sm),
                          ],
                          SizedBox(height: spacing.sm),
                          SizedBox(
                            height: 50,
                            child: FilledButton.icon(
                              key: BackupRestoreScreen.createBackupButtonKey,
                              style: FilledButton.styleFrom(
                                backgroundColor: EssyColors.kadeEmeraldLight,
                                foregroundColor: Colors.white,
                              ),
                              onPressed:
                                  state.isWorking ? null : _onCreateBackup,
                              icon: const Icon(Icons.backup_outlined),
                              label: Text(l10n.backupCreateAction),
                            ),
                          ),
                          if (state.lastBackup != null) ...[
                            SizedBox(height: spacing.md),
                            const Divider(height: 1),
                            SizedBox(height: spacing.sm),
                            _MetaRow(
                              label: 'Last Backup',
                              value: state.lastBackup!.preview.createdAtColombo,
                            ),
                            _MetaRow(
                              label: 'File',
                              value: state.lastBackup!.suggestedFileName,
                            ),
                            _MetaRow(
                              label: 'Records / Size',
                              value:
                                  '${state.lastBackup!.preview.recordCount} records • ${_formatBytes(state.lastBackup!.preview.byteSize)}',
                            ),
                            _MetaRow(
                              label: 'SHA-256',
                              value:
                                  '${state.lastBackup!.preview.sha256Fingerprint.substring(0, 16)}… (Verified)',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: spacing.md),

                  // 2. RESTORE BACKUP CARD
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.backupRestoreAction,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: spacing.sm),
                          SizedBox(
                            height: 50,
                            child: OutlinedButton.icon(
                              key: BackupRestoreScreen
                                  .selectRestoreFileButtonKey,
                              onPressed: state.isWorking
                                  ? null
                                  : () => ref
                                      .read(backupRestoreControllerProvider
                                          .notifier)
                                      .pickAndInspectBackup(),
                              icon: const Icon(Icons.folder_open_outlined),
                              label: const Text('Select Backup File'),
                            ),
                          ),
                          if (state.requiresPassphrase) ...[
                            SizedBox(height: spacing.md),
                            TextField(
                              key:
                                  BackupRestoreScreen.restorePassphraseFieldKey,
                              controller: _restorePassphraseController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Enter Backup Passphrase',
                              ),
                            ),
                            SizedBox(height: spacing.sm),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                key: BackupRestoreScreen.unlockBackupButtonKey,
                                onPressed: state.isWorking
                                    ? null
                                    : () => ref
                                        .read(backupRestoreControllerProvider
                                            .notifier)
                                        .unlockSelectedBackup(
                                          _restorePassphraseController.text,
                                        ),
                                child: const Text('Verify Passphrase'),
                              ),
                            ),
                          ],
                          if (state.inspectedPreview != null) ...[
                            SizedBox(height: spacing.md),
                            Container(
                              key: const Key('backup_preview_card'),
                              padding: EdgeInsets.all(spacing.md),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest
                                    .withOpacity(0.45),
                                borderRadius: EssyShapes.borderMedium,
                                border: Border.all(
                                  color: EssyColors.kadeEmeraldLight
                                      .withOpacity(0.4),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      EssyStatusBadge(
                                        label: 'SHA-256 & Schema Verified',
                                        tone: EssyStatusTone.success,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: spacing.sm),
                                  _MetaRow(
                                    label: 'Shop',
                                    value: state.inspectedPreview!.shopName,
                                  ),
                                  _MetaRow(
                                    label: 'Created',
                                    value: state
                                        .inspectedPreview!.createdAtColombo,
                                  ),
                                  _MetaRow(
                                    label: 'Version',
                                    value:
                                        'Backup v${state.inspectedPreview!.backupVersion} • Schema v${state.inspectedPreview!.schemaVersion}',
                                  ),
                                  _MetaRow(
                                    label: 'Records',
                                    value:
                                        '${state.inspectedPreview!.recordCount} (${_formatBytes(state.inspectedPreview!.byteSize)})',
                                  ),
                                  SizedBox(height: spacing.md),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: FilledButton.icon(
                                      key: BackupRestoreScreen.restoreButtonKey,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: colors.error,
                                        foregroundColor: colors.onError,
                                      ),
                                      onPressed: state.isWorking
                                          ? null
                                          : () => _onConfirmRestore(
                                                state.inspectedPreview!,
                                              ),
                                      icon: const Icon(
                                        Icons.restore_rounded,
                                      ),
                                      label: Text(l10n.backupRestoreConfirm),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

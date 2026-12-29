import 'dart:io';

import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/backup/data/local_backup_service.dart';
import 'package:essy_pos_flutter/features/backup/domain/backup_models.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform abstraction for saving and selecting backup files via Android SAF
/// or desktop file dialogs. Overridable in tests.
abstract interface class BackupFileGateway {
  Future<String?> saveBackupFile({
    required String suggestedFileName,
    required Uint8List bytes,
  });

  Future<({String fileName, Uint8List bytes})?> pickBackupFile();
}

class PlatformBackupFileGateway implements BackupFileGateway {
  const PlatformBackupFileGateway();

  @override
  Future<String?> saveBackupFile({
    required String suggestedFileName,
    required Uint8List bytes,
  }) async {
    final outputPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Essy POS Backup',
      fileName: suggestedFileName,
      type: FileType.any,
      bytes: bytes,
    );
    if (outputPath == null) {
      return null;
    }
    // On desktop platforms FilePicker.saveFile returns a path without writing bytes;
    // on Android/iOS with `bytes` supplied, SAF writes directly to the chosen URI.
    if (!Platform.isAndroid && !Platform.isIOS) {
      final target = File(outputPath);
      final tmp = File('$outputPath.tmp');
      await target.parent.create(recursive: true);
      final raf = await tmp.open(mode: FileMode.write);
      try {
        await raf.writeFrom(bytes);
        await raf.flush();
      } finally {
        await raf.close();
      }
      await tmp.rename(target.path);
    }
    return outputPath;
  }

  @override
  Future<({String fileName, Uint8List bytes})?> pickBackupFile() async {
    // SEC-43-01: Use withData: false first so oversized non-backup files do not
    // exhaust RAM before we enforce LocalBackupService.maxBackupBytes (50 MB).
    final picked = await FilePicker.platform.pickFiles(
      dialogTitle: 'Select Essy POS Backup',
      type: FileType.any,
      withData: false,
    );
    if (picked == null || picked.files.isEmpty) {
      return null;
    }
    final file = picked.files.first;
    if (file.size > LocalBackupService.maxBackupBytes) {
      throw const FormatException(
        'Selected file exceeds the 50 MB backup size limit.',
      );
    }
    Uint8List? bytes = file.bytes;
    if (bytes == null && file.path != null) {
      final diskFile = File(file.path!);
      final diskLen = await diskFile.length();
      if (diskLen > LocalBackupService.maxBackupBytes) {
        throw const FormatException(
          'Selected file exceeds the 50 MB backup size limit.',
        );
      }
      bytes = await diskFile.readAsBytes();
    }
    if (bytes == null) {
      return null;
    }
    return (fileName: file.name, bytes: bytes);
  }
}

final backupFileGatewayProvider = Provider<BackupFileGateway>((ref) {
  return const PlatformBackupFileGateway();
});

final localBackupServiceProvider = Provider<LocalBackupService>((ref) {
  return LocalBackupService(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

@immutable
class BackupRestoreState {
  const BackupRestoreState({
    this.isWorking = false,
    this.lastBackup,
    this.selectedFileName,
    this.selectedFileBytes,
    this.inspectedPreview,
    this.requiresPassphrase = false,
    this.lastRestore,
    this.successMessage,
    this.errorMessage,
    this.errorCode,
  });

  final bool isWorking;
  final BackupArtifact? lastBackup;
  final String? selectedFileName;
  final Uint8List? selectedFileBytes;
  final BackupPreview? inspectedPreview;
  final bool requiresPassphrase;
  final RestoreResult? lastRestore;
  final String? successMessage;
  final String? errorMessage;
  final String? errorCode;

  BackupRestoreState copyWith({
    bool? isWorking,
    BackupArtifact? lastBackup,
    String? selectedFileName,
    Uint8List? selectedFileBytes,
    BackupPreview? inspectedPreview,
    bool? requiresPassphrase,
    RestoreResult? lastRestore,
    String? successMessage,
    String? errorMessage,
    String? errorCode,
    bool clearSelection = false,
    bool clearPreview = false,
    bool clearMessages = false,
  }) {
    return BackupRestoreState(
      isWorking: isWorking ?? this.isWorking,
      lastBackup: lastBackup ?? this.lastBackup,
      selectedFileName:
          clearSelection ? null : (selectedFileName ?? this.selectedFileName),
      selectedFileBytes:
          clearSelection ? null : (selectedFileBytes ?? this.selectedFileBytes),
      inspectedPreview: (clearSelection || clearPreview)
          ? null
          : (inspectedPreview ?? this.inspectedPreview),
      requiresPassphrase: clearSelection
          ? false
          : (requiresPassphrase ?? this.requiresPassphrase),
      lastRestore: lastRestore ?? this.lastRestore,
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearMessages ? null : (errorCode ?? this.errorCode),
    );
  }
}

class BackupRestoreController extends Notifier<BackupRestoreState> {
  @override
  BackupRestoreState build() => const BackupRestoreState();

  BackupActorContext? _currentActor() {
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return null;
    }
    return BackupActorContext(
      shopId: session.shopId,
      userId: session.userId,
      deviceId: session.deviceId,
    );
  }

  Future<bool> createAndSaveBackup({String? passphrase}) async {
    if (state.isWorking) {
      return false;
    }
    final actor = _currentActor();
    if (actor == null) {
      state = state.copyWith(
        clearMessages: true,
        errorMessage: 'Authenticated owner session is required.',
        errorCode: BackupErrorCode.unauthorized.name,
      );
      return false;
    }

    state = state.copyWith(isWorking: true, clearMessages: true);
    final service = ref.read(localBackupServiceProvider);
    final createRes = await service.createBackup(
      actor: actor,
      passphrase: passphrase,
    );

    if (createRes
        case PosError<BackupArtifact>(message: final m, code: final c)) {
      state = state.copyWith(
        isWorking: false,
        errorMessage: m,
        errorCode: c,
      );
      return false;
    }

    final artifact = (createRes as PosSuccess<BackupArtifact>).data;
    try {
      final savedPath =
          await ref.read(backupFileGatewayProvider).saveBackupFile(
                suggestedFileName: artifact.suggestedFileName,
                bytes: artifact.bytes,
              );
      if (savedPath == null) {
        // User cancelled the system file picker; keep verified artifact preview
        state = state.copyWith(
          isWorking: false,
          errorCode: BackupErrorCode.cancelled.name,
          errorMessage: 'Backup save was cancelled.',
        );
        return false;
      }
      state = state.copyWith(
        isWorking: false,
        lastBackup: artifact.copyWith(savedPath: savedPath),
        successMessage: 'Backup created and verified successfully.',
      );
      return true;
    } on Object {
      state = state.copyWith(
        isWorking: false,
        errorMessage:
            'Could not save backup file. Check storage permissions and available space.',
        errorCode: BackupErrorCode.storageError.name,
      );
      return false;
    }
  }

  Future<void> pickAndInspectBackup() async {
    if (state.isWorking) {
      return;
    }
    final actor = _currentActor();
    if (actor == null) {
      state = state.copyWith(
        clearMessages: true,
        errorMessage: 'Authenticated owner session is required.',
        errorCode: BackupErrorCode.unauthorized.name,
      );
      return;
    }

    state = state.copyWith(
      isWorking: true,
      clearPreview: true,
      clearMessages: true,
    );
    try {
      final picked = await ref.read(backupFileGatewayProvider).pickBackupFile();
      if (picked == null) {
        state = state.copyWith(isWorking: false);
        return;
      }
      await _inspectBytes(
        actor: actor,
        fileName: picked.fileName,
        bytes: picked.bytes,
      );
    } on FormatException catch (e) {
      state = state.copyWith(
        isWorking: false,
        clearSelection: true,
        errorMessage: e.message,
        errorCode: BackupErrorCode.fileTooLarge.name,
      );
    } on Object {
      state = state.copyWith(
        isWorking: false,
        clearSelection: true,
        errorMessage:
            'Could not read the selected backup file. Please verify file access and try again.',
        errorCode: BackupErrorCode.storageError.name,
      );
    }
  }

  Future<void> unlockSelectedBackup(String passphrase) async {
    final bytes = state.selectedFileBytes;
    final fileName = state.selectedFileName;
    final actor = _currentActor();
    if (bytes == null || fileName == null || actor == null || state.isWorking) {
      return;
    }
    state = state.copyWith(isWorking: true, clearMessages: true);
    await _inspectBytes(
      actor: actor,
      fileName: fileName,
      bytes: bytes,
      passphrase: passphrase,
    );
  }

  Future<void> _inspectBytes({
    required BackupActorContext actor,
    required String fileName,
    required Uint8List bytes,
    String? passphrase,
  }) async {
    final res = await ref.read(localBackupServiceProvider).inspectBackup(
          actor: actor,
          bytes: bytes,
          passphrase: passphrase,
        );
    switch (res) {
      case PosSuccess<BackupPreview>(data: final preview):
        state = state.copyWith(
          isWorking: false,
          selectedFileName: fileName,
          selectedFileBytes: bytes,
          inspectedPreview: preview,
          requiresPassphrase: false,
        );
      case PosError<BackupPreview>(message: final m, code: final c):
        if (c == BackupErrorCode.passwordRequired.name ||
            c == BackupErrorCode.invalidPassword.name) {
          // SEC-43-02: Clear any previously verified preview when switching to
          // an encrypted file that still requires passphrase verification.
          state = state.copyWith(
            isWorking: false,
            clearPreview: true,
            selectedFileName: fileName,
            selectedFileBytes: bytes,
            requiresPassphrase: true,
            errorMessage: m,
            errorCode: c,
          );
        } else {
          state = state.copyWith(
            isWorking: false,
            clearSelection: true,
            errorMessage: m,
            errorCode: c,
          );
        }
    }
  }

  Future<bool> confirmAndRestore({String? passphrase}) async {
    final preview = state.inspectedPreview;
    final bytes = state.selectedFileBytes;
    final actor = _currentActor();
    if (preview == null || bytes == null || actor == null || state.isWorking) {
      return false;
    }

    state = state.copyWith(isWorking: true, clearMessages: true);
    final res = await ref.read(localBackupServiceProvider).restoreBackup(
          actor: actor,
          bytes: bytes,
          expectedFingerprint: preview.sha256Fingerprint,
          passphrase: passphrase,
        );

    switch (res) {
      case PosSuccess<RestoreResult>(data: final restoreResult):
        state = state.copyWith(
          isWorking: false,
          clearSelection: true,
          lastRestore: restoreResult,
          successMessage:
              'Shop data restored safely. Please sign in with your PIN.',
        );
        // Refresh dependent providers and require clean re-authentication
        // REC-02: Re-run initializeSession() after logout() so cross-shop restores
        // immediately bind /login to the restored shopId and deviceId.
        ref.invalidate(shopFoundationBootstrapProvider);
        ref.invalidate(activeCartProvider);
        await ref.read(authSessionControllerProvider.notifier).logout();
        await ref
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        return true;
      case PosError<RestoreResult>(message: final m, code: final c):
        state = state.copyWith(
          isWorking: false,
          errorMessage: m,
          errorCode: c,
        );
        return false;
    }
  }

  void clearSelection() {
    state = state.copyWith(clearSelection: true, clearMessages: true);
  }
}

final backupRestoreControllerProvider =
    NotifierProvider<BackupRestoreController, BackupRestoreState>(
  BackupRestoreController.new,
);

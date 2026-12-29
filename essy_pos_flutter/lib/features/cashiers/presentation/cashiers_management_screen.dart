import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_error_localizer.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_models.dart';
import 'package:essy_pos_flutter/features/cashiers/presentation/cashier_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_pos_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _CashierStatusFilter { active, inactive, all }

/// OWNER-only staff & cashier management screen (`/more/cashiers`).
///
/// Uses [CashierRepository] exclusively via [CashierManagementController].
/// Never displays PIN hashes, salts, or internal database identifiers.
class CashiersManagementScreen extends ConsumerStatefulWidget {
  const CashiersManagementScreen({super.key});

  static const Key screenKey = Key('cashiers_management_screen');
  static const Key addButtonKey = Key('cashiers_add_button');
  static const Key filterActiveKey = Key('cashiers_filter_active');
  static const Key filterInactiveKey = Key('cashiers_filter_inactive');
  static const Key filterAllKey = Key('cashiers_filter_all');
  static Key cashierCardKey(String userId) => Key('cashier_card_$userId');
  static Key editButtonKey(String userId) => Key('cashier_edit_$userId');
  static Key resetPinButtonKey(String userId) =>
      Key('cashier_reset_pin_$userId');
  static Key toggleStatusButtonKey(String userId) =>
      Key('cashier_toggle_status_$userId');

  @override
  ConsumerState<CashiersManagementScreen> createState() =>
      _CashiersManagementScreenState();
}

class _CashiersManagementScreenState
    extends ConsumerState<CashiersManagementScreen> {
  _CashierStatusFilter _filter = _CashierStatusFilter.active;

  Future<void> _openCreateDialog() async {
    final l10n = AppLocalizations.of(context);
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _CreateCashierDialog(),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cashiersSavedSuccess)),
      );
    }
  }

  Future<void> _openEditDialog(CashierAccountModel cashier) async {
    final l10n = AppLocalizations.of(context);
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _EditCashierDialog(cashier: cashier),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cashiersUpdatedSuccess)),
      );
    }
  }

  Future<void> _openResetPinDialog(CashierAccountModel cashier) async {
    final l10n = AppLocalizations.of(context);
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _ResetPinDialog(cashier: cashier),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cashiersPinResetSuccess)),
      );
    }
  }

  Future<void> _toggleStatus(CashierAccountModel cashier) async {
    final l10n = AppLocalizations.of(context);
    final nextActive = !cashier.isMembershipActive;

    if (!nextActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.cashiersDeactivateConfirmTitle),
          content: Text(
            l10n.cashiersDeactivateConfirmMessage(cashier.fullName),
          ),
          actions: [
            TextButton(
              key: const Key('cashier_deactivate_cancel'),
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const Key('cashier_deactivate_confirm'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.cashiersActionDeactivate),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }

    final result = await ref
        .read(cashierManagementControllerProvider.notifier)
        .updateCashier(
          UpdateCashierInput(
            targetUserId: cashier.userId,
            isActive: nextActive,
          ),
        );
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case PosSuccess<CashierAccountModel>():
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              nextActive
                  ? l10n.cashiersActivatedSuccess
                  : l10n.cashiersDeactivatedSuccess,
            ),
          ),
        );
      case PosError<CashierAccountModel>(code: final code):
        messenger.showSnackBar(
          SnackBar(content: Text(localizeAuthError(l10n, code))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cashiersAsync = ref.watch(shopCashiersProvider);
    final isSubmitting =
        ref.watch(cashierManagementControllerProvider).isSubmitting;
    final width = MediaQuery.sizeOf(context).width;
    final useTwoColumns = width >= EssyBreakpoints.desktopShellWidth;

    return Scaffold(
      key: CashiersManagementScreen.screenKey,
      appBar: EssyPosAppBar(
        title: l10n.cashiersTitle,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              key: CashiersManagementScreen.addButtonKey,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: colors.primary,
                minimumSize: const Size(40, 40),
              ),
              tooltip: l10n.cashiersAddCta,
              onPressed: isSubmitting ? null : _openCreateDialog,
              icon: const Icon(Icons.add_rounded, size: 22),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterPill(
                  buttonKey: CashiersManagementScreen.filterActiveKey,
                  label: l10n.cashiersFilterActive,
                  selected: _filter == _CashierStatusFilter.active,
                  onTap: () =>
                      setState(() => _filter = _CashierStatusFilter.active),
                ),
                _FilterPill(
                  buttonKey: CashiersManagementScreen.filterInactiveKey,
                  label: l10n.cashiersFilterInactive,
                  selected: _filter == _CashierStatusFilter.inactive,
                  onTap: () =>
                      setState(() => _filter = _CashierStatusFilter.inactive),
                ),
                _FilterPill(
                  buttonKey: CashiersManagementScreen.filterAllKey,
                  label: l10n.cashiersFilterAll,
                  selected: _filter == _CashierStatusFilter.all,
                  onTap: () =>
                      setState(() => _filter = _CashierStatusFilter.all),
                ),
              ],
            ),
          ),
          Expanded(
            child: cashiersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.authErrorGeneric,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ),
              ),
              data: (allCashiers) {
                final filtered = switch (_filter) {
                  _CashierStatusFilter.active =>
                    allCashiers.where((c) => c.isActive).toList(),
                  _CashierStatusFilter.inactive =>
                    allCashiers.where((c) => !c.isActive).toList(),
                  _CashierStatusFilter.all => allCashiers,
                };

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _filter == _CashierStatusFilter.inactive
                            ? l10n.cashiersEmptyInactive
                            : l10n.cashiersEmptyActive,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (useTwoColumns) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      const pad = 16.0;
                      final cardWidth =
                          (constraints.maxWidth - (pad * 2) - gap) / 2;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(pad),
                        child: Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final member in filtered)
                              SizedBox(
                                width: cardWidth,
                                child: _CashierAccountCard(
                                  cashier: member,
                                  isBusy: isSubmitting,
                                  onEdit: () => _openEditDialog(member),
                                  onResetPin: () => _openResetPinDialog(member),
                                  onToggleStatus: () => _toggleStatus(member),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _CashierAccountCard(
                    cashier: filtered[index],
                    isBusy: isSubmitting,
                    onEdit: () => _openEditDialog(filtered[index]),
                    onResetPin: () => _openResetPinDialog(filtered[index]),
                    onToggleStatus: () => _toggleStatus(filtered[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.buttonKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: selected
          ? FilledButton(
              key: buttonKey,
              onPressed: onTap,
              child: Text(label),
            )
          : OutlinedButton(
              key: buttonKey,
              onPressed: onTap,
              child: Text(label),
            ),
    );
  }
}

class _CashierAccountCard extends StatelessWidget {
  const _CashierAccountCard({
    required this.cashier,
    required this.isBusy,
    required this.onEdit,
    required this.onResetPin,
    required this.onToggleStatus,
  });

  final CashierAccountModel cashier;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onResetPin;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final active = cashier.isActive;

    return Card(
      key: CashiersManagementScreen.cashierCardKey(cashier.userId),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cashier.fullName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cashier.phoneOrUsername,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _StatusBadge(
                      label: localizeUserRole(l10n, cashier.role),
                      background: colors.primaryContainer,
                      foreground: colors.onPrimaryContainer,
                    ),
                    _StatusBadge(
                      label: active
                          ? l10n.cashiersStatusActive
                          : l10n.cashiersStatusInactive,
                      background: active
                          ? colors.secondaryContainer
                          : colors.errorContainer,
                      foreground: active
                          ? colors.onSecondaryContainer
                          : colors.onErrorContainer,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    key: CashiersManagementScreen.editButtonKey(cashier.userId),
                    onPressed: isBusy ? null : onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l10n.cashiersActionEdit),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    key: CashiersManagementScreen.resetPinButtonKey(
                      cashier.userId,
                    ),
                    onPressed: isBusy ? null : onResetPin,
                    icon: const Icon(Icons.pin_outlined, size: 18),
                    label: Text(l10n.cashiersActionResetPin),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    key: CashiersManagementScreen.toggleStatusButtonKey(
                      cashier.userId,
                    ),
                    onPressed: isBusy ? null : onToggleStatus,
                    child: Text(
                      active
                          ? l10n.cashiersActionDeactivate
                          : l10n.cashiersActionActivate,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: EssyShapes.borderExtraSmall,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _CreateCashierDialog extends ConsumerStatefulWidget {
  const _CreateCashierDialog();

  @override
  ConsumerState<_CreateCashierDialog> createState() =>
      _CreateCashierDialogState();
}

class _CreateCashierDialogState extends ConsumerState<_CreateCashierDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  UserRole _role = UserRole.CASHIER;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final pin = _pinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (name.isEmpty) {
      setState(() => _error = l10n.validationNameRequired);
      return;
    }
    if (username.isEmpty) {
      setState(() => _error = l10n.cashiersValidationUsernameRequired);
      return;
    }
    if (!PinFormatValidator.isValidPin(pin)) {
      setState(() => _error = l10n.authValidationPinFormat);
      return;
    }
    if (pin != confirmPin) {
      setState(() => _error = l10n.authValidationPinMismatch);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final result = await ref
        .read(cashierManagementControllerProvider.notifier)
        .createCashier(
          CreateCashierInput(
            fullName: name,
            phoneOrUsername: username,
            pin: pin,
            role: _role,
          ),
        );

    if (!mounted) {
      return;
    }
    switch (result) {
      case PosSuccess<CashierAccountModel>():
        _pinController.clear();
        _confirmPinController.clear();
        Navigator.of(context).pop(true);
      case PosError<CashierAccountModel>(code: final code):
        setState(() {
          _saving = false;
          _error = localizeAuthError(l10n, code);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.cashiersCreateTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              Container(
                key: const Key('create_cashier_error'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const Key('create_cashier_name_field'),
              controller: _nameController,
              enabled: !_saving,
              textCapitalization: TextCapitalization.words,
              decoration:
                  InputDecoration(labelText: l10n.cashiersFieldFullName),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('create_cashier_username_field'),
              controller: _usernameController,
              enabled: !_saving,
              decoration:
                  InputDecoration(labelText: l10n.cashiersFieldUsername),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<UserRole>(
              key: const Key('create_cashier_role_field'),
              value: _role,
              decoration: InputDecoration(labelText: l10n.cashiersFieldRole),
              items: [
                for (final role in UserRole.values)
                  DropdownMenuItem(
                    value: role,
                    child: Text(localizeUserRole(l10n, role)),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (next) {
                      if (next != null) {
                        setState(() => _role = next);
                      }
                    },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('create_cashier_pin_field'),
              controller: _pinController,
              enabled: !_saving,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.cashiersFieldPin,
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('create_cashier_confirm_pin_field'),
              controller: _confirmPinController,
              enabled: !_saving,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.cashiersFieldConfirmPin,
                counterText: '',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('create_cashier_submit_button'),
          onPressed: _saving ? null : _submit,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

class _EditCashierDialog extends ConsumerStatefulWidget {
  const _EditCashierDialog({required this.cashier});

  final CashierAccountModel cashier;

  @override
  ConsumerState<_EditCashierDialog> createState() => _EditCashierDialogState();
}

class _EditCashierDialogState extends ConsumerState<_EditCashierDialog> {
  late final TextEditingController _nameController;
  late UserRole _role;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.cashier.fullName);
    _role = widget.cashier.role;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.validationNameRequired);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final result = await ref
        .read(cashierManagementControllerProvider.notifier)
        .updateCashier(
          UpdateCashierInput(
            targetUserId: widget.cashier.userId,
            fullName: name,
            role: _role,
          ),
        );

    if (!mounted) {
      return;
    }
    switch (result) {
      case PosSuccess<CashierAccountModel>():
        Navigator.of(context).pop(true);
      case PosError<CashierAccountModel>(code: final code):
        setState(() {
          _saving = false;
          _error = localizeAuthError(l10n, code);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.cashiersEditTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              Container(
                key: const Key('edit_cashier_error'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const Key('edit_cashier_name_field'),
              controller: _nameController,
              enabled: !_saving,
              textCapitalization: TextCapitalization.words,
              decoration:
                  InputDecoration(labelText: l10n.cashiersFieldFullName),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<UserRole>(
              key: const Key('edit_cashier_role_field'),
              value: _role,
              decoration: InputDecoration(labelText: l10n.cashiersFieldRole),
              items: [
                for (final role in UserRole.values)
                  DropdownMenuItem(
                    value: role,
                    child: Text(localizeUserRole(l10n, role)),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (next) {
                      if (next != null) {
                        setState(() => _role = next);
                      }
                    },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('edit_cashier_submit_button'),
          onPressed: _saving ? null : _submit,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

class _ResetPinDialog extends ConsumerStatefulWidget {
  const _ResetPinDialog({required this.cashier});

  final CashierAccountModel cashier;

  @override
  ConsumerState<_ResetPinDialog> createState() => _ResetPinDialogState();
}

class _ResetPinDialogState extends ConsumerState<_ResetPinDialog> {
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final newPin = _newPinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (!PinFormatValidator.isValidPin(newPin)) {
      setState(() => _error = l10n.authValidationPinFormat);
      return;
    }
    if (newPin != confirmPin) {
      setState(() => _error = l10n.authValidationPinMismatch);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final result = await ref
        .read(cashierManagementControllerProvider.notifier)
        .resetCashierPin(
          ResetCashierPinInput(
            targetUserId: widget.cashier.userId,
            newPin: newPin,
          ),
        );

    if (!mounted) {
      return;
    }
    switch (result) {
      case PosSuccess<void>():
        _newPinController.clear();
        _confirmPinController.clear();
        Navigator.of(context).pop(true);
      case PosError<void>(code: final code):
        setState(() {
          _saving = false;
          _error = localizeAuthError(l10n, code);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.cashiersResetPinTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.cashier.fullName,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Container(
                key: const Key('reset_pin_error'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: EssyShapes.borderSmall,
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const Key('reset_pin_new_field'),
              controller: _newPinController,
              enabled: !_saving,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.cashiersFieldNewPin,
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('reset_pin_confirm_field'),
              controller: _confirmPinController,
              enabled: !_saving,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.cashiersFieldConfirmPin,
                counterText: '',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('reset_pin_submit_button'),
          onPressed: _saving ? null : _submit,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

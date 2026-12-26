import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_validation_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  static const Key screenKey = Key('categories_screen');
  static const Key newCategoryButtonKey = Key('categories_new_button');

  Future<void> _openCategoryDialog(
    BuildContext context,
    WidgetRef ref, {
    CategoryModel? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final bootstrap = ref.read(shopFoundationBootstrapProvider).valueOrNull;
    if (bootstrap == null) {
      return;
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _CategoryEditorDialog(
        shopId: bootstrap.shopId,
        existing: existing,
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? l10n.categoriesSavedSuccess
                : l10n.categoriesUpdatedSuccess,
          ),
        ),
      );
    }
  }

  Future<void> _toggleActive(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
  ) async {
    final l10n = AppLocalizations.of(context);
    final bootstrap = ref.read(shopFoundationBootstrapProvider).valueOrNull;
    if (bootstrap == null) {
      return;
    }

    final result = await ref
        .read(categoryRepositoryProvider)
        .setCategoryActiveStatus(
          shopId: bootstrap.shopId,
          deviceId: bootstrap.deviceId,
          userId: bootstrap.activeUserId,
          categoryId: category.id,
          isActive: !category.isActive,
        );
    if (!context.mounted) {
      return;
    }
    if (result
        case PosError<CategoryModel>(message: final msg, code: final code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizeCatalogError(l10n, code, msg))),
      );
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
  ) async {
    final l10n = AppLocalizations.of(context);
    final bootstrap = ref.read(shopFoundationBootstrapProvider).valueOrNull;
    if (bootstrap == null) {
      return;
    }

    final result = await ref
        .read(categoryRepositoryProvider)
        .deleteCategoryIfEmpty(
          shopId: bootstrap.shopId,
          deviceId: bootstrap.deviceId,
          userId: bootstrap.activeUserId,
          categoryId: category.id,
        );
    if (!context.mounted) {
      return;
    }
    switch (result) {
      case PosSuccess<void>():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.categoriesDeletedSuccess)),
        );
      case PosError<void>(message: final msg, code: final code):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizeCatalogError(l10n, code, msg))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = context.essySpacing;
    final categoriesAsync = ref.watch(allShopCategoriesProvider);

    return Scaffold(
      key: CategoriesScreen.screenKey,
      appBar: AppBar(
        title: Text(
          l10n.categoriesHeaderTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.md,
              spacing.sm,
              spacing.md,
              spacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: CategoriesScreen.newCategoryButtonKey,
                onPressed: () => _openCategoryDialog(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.categoriesNewCta),
              ),
            ),
          ),
          Expanded(
            child: categoriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(child: Text(l10n.statusStartupErrorTitle)),
              data: (categories) {
                if (categories.isEmpty) {
                  return Center(child: Text(l10n.categoriesEmptyMessage));
                }
                return ListView.separated(
                  padding: EdgeInsets.all(spacing.md),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => SizedBox(height: spacing.sm),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return Card(
                      child: Padding(
                        padding: EdgeInsets.all(spacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cat.name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                                if (!cat.isActive)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.errorContainer,
                                      borderRadius: EssyShapes.borderExtraSmall,
                                    ),
                                    child: Text(
                                      l10n.categoriesStatusInactive,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onErrorContainer,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              l10n.categoriesProductCount(
                                cat.activeProductCount,
                                cat.productCount,
                              ),
                              style: theme.textTheme.bodyMedium,
                            ),
                            SizedBox(height: spacing.sm),
                            Wrap(
                              spacing: spacing.sm,
                              runSpacing: spacing.xs,
                              children: [
                                OutlinedButton.icon(
                                  key: Key('category_edit_${cat.id}'),
                                  onPressed: () => _openCategoryDialog(
                                    context,
                                    ref,
                                    existing: cat,
                                  ),
                                  icon:
                                      const Icon(Icons.edit_outlined, size: 18),
                                  label: Text(l10n.actionEdit),
                                ),
                                OutlinedButton(
                                  key: Key('category_toggle_${cat.id}'),
                                  onPressed: () =>
                                      _toggleActive(context, ref, cat),
                                  child: Text(
                                    cat.isActive
                                        ? l10n.productsDeactivate
                                        : l10n.productsActivate,
                                  ),
                                ),
                                TextButton.icon(
                                  key: Key('category_delete_${cat.id}'),
                                  onPressed: () =>
                                      _deleteCategory(context, ref, cat),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                  label: Text(l10n.categoriesDeleteCta),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryEditorDialog extends ConsumerStatefulWidget {
  const _CategoryEditorDialog({
    required this.shopId,
    this.existing,
  });

  final String shopId;
  final CategoryModel? existing;

  @override
  ConsumerState<_CategoryEditorDialog> createState() =>
      _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends ConsumerState<_CategoryEditorDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _sortController;
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _sortController = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.sortOrder.toString()
          : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sortController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final rawSort = _sortController.text.trim();
    final parsedSort = rawSort.isEmpty ? null : int.tryParse(rawSort);

    final bootstrap = ref.read(shopFoundationBootstrapProvider).valueOrNull;
    if (bootstrap == null) {
      return;
    }

    setState(() {
      _saving = true;
      _dialogError = null;
    });

    final repo = ref.read(categoryRepositoryProvider);
    final PosResult<CategoryModel> result;
    if (widget.existing == null) {
      result = await repo.createCategory(
        shopId: bootstrap.shopId,
        deviceId: bootstrap.deviceId,
        userId: bootstrap.activeUserId,
        name: _nameController.text,
        sortOrder: parsedSort,
      );
    } else {
      result = await repo.updateCategory(
        shopId: bootstrap.shopId,
        deviceId: bootstrap.deviceId,
        userId: bootstrap.activeUserId,
        categoryId: widget.existing!.id,
        name: _nameController.text,
        sortOrder: parsedSort,
      );
    }

    if (!mounted) {
      return;
    }

    switch (result) {
      case PosSuccess<CategoryModel>():
        Navigator.of(context).pop(true);
      case PosError<CategoryModel>(message: final msg, code: final code):
        setState(() {
          _saving = false;
          _dialogError = localizeCatalogError(l10n, code, msg);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? l10n.categoriesCreateTitle
            : l10n.categoriesEditTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_dialogError != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _dialogError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
          TextField(
            key: const Key('category_dialog_name'),
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.categoriesFieldName,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('category_dialog_sort_order'),
            controller: _sortController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.categoriesFieldSortOrder,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('category_dialog_save'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

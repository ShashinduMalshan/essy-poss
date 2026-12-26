import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/shared/widgets/phase1_placeholder_view.dart';
import 'package:flutter/material.dart';

/// TEMPORARY PHASE 1 PLACEHOLDER: Replaced by full `ProductsScreen` CRUD workflow in Phase 2/3.
class ProductsFoundationPlaceholderScreen extends StatelessWidget {
  const ProductsFoundationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Phase1PlaceholderView(
      sectionKey: 'products',
      title: l10n.navProducts,
      icon: Icons.inventory_2,
      descriptionBuilder: (loc, snapshot) => loc.placeholderProductsSubtitle(
        snapshot.activeProductCount,
        snapshot.categoryCount,
      ),
    );
  }
}

import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/shared/widgets/phase1_placeholder_view.dart';
import 'package:flutter/material.dart';

/// TEMPORARY PHASE 1 PLACEHOLDER: Replaced by full `StockScreen` ledger & restock UI in Phase 3.
class StockFoundationPlaceholderScreen extends StatelessWidget {
  const StockFoundationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Phase1PlaceholderView(
      sectionKey: 'stock',
      title: l10n.navStock,
      icon: Icons.warehouse,
      descriptionBuilder: (loc, snapshot) => loc.placeholderStockSubtitle(
        snapshot.stockMovementCount,
      ),
    );
  }
}

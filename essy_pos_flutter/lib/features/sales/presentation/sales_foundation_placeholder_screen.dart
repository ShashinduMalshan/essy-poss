import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/shared/widgets/phase1_placeholder_view.dart';
import 'package:flutter/material.dart';

/// TEMPORARY PHASE 1 PLACEHOLDER: Replaced by full `SalesScreen` history, reports & refunds in Phase 3.
class SalesFoundationPlaceholderScreen extends StatelessWidget {
  const SalesFoundationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Phase1PlaceholderView(
      sectionKey: 'sales',
      title: l10n.salesHeaderTitle,
      icon: Icons.receipt_long,
      descriptionBuilder: (loc, _) => loc.placeholderSalesSubtitle,
    );
  }
}

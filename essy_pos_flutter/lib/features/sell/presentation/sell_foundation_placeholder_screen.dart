import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/shared/widgets/phase1_placeholder_view.dart';
import 'package:flutter/material.dart';

/// TEMPORARY PHASE 1 PLACEHOLDER: Replaced by full rush-hour `SellScreen` in Phase 2.
class SellFoundationPlaceholderScreen extends StatelessWidget {
  const SellFoundationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Phase1PlaceholderView(
      sectionKey: 'sell',
      title: l10n.sellHeaderTitle,
      icon: Icons.point_of_sale,
      descriptionBuilder: (loc, snapshot) => loc.placeholderSellSubtitle(
        snapshot.shopName,
        snapshot.deviceCode,
        snapshot.activeProductCount,
      ),
    );
  }
}

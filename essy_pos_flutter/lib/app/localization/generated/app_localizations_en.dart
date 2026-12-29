import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Essy POS';

  @override
  String get navSell => 'Sell';

  @override
  String get navProducts => 'Products';

  @override
  String get navStock => 'Stock';

  @override
  String get navSales => 'Sales';

  @override
  String get navMore => 'More';

  @override
  String get statusOfflineReady => 'Offline Ready';

  @override
  String get statusOnlineReady => 'Online';

  @override
  String statusPendingSync(int count) {
    return '$count pending sync';
  }

  @override
  String get statusInitializingDb => 'Opening local shop database…';

  @override
  String get statusStartupErrorTitle => 'Could not open local database';

  @override
  String get statusRetryAction => 'Retry';

  @override
  String get currencyPrefix => 'Rs.';

  @override
  String get actionOk => 'OK';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionApply => 'Apply';

  @override
  String get actionClearEntry => 'Clear Entry';

  @override
  String get labelNone => 'None';

  @override
  String get themeModeTitle => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSinhala => 'සිංහල';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get placeholderBadge => 'Phase 1 Foundation Placeholder';

  @override
  String placeholderSellSubtitle(String shopName, String deviceCode, int skuCount) {
    return 'Offline Drift v2 database ready ($shopName • Counter $deviceCode • $skuCount starter SKUs). Rush-hour billing UI lands in Phase 2.';
  }

  @override
  String placeholderProductsSubtitle(int skuCount, int categoryCount) {
    return 'Catalog schema and B-Tree barcode/name indexes active ($skuCount SKUs across $categoryCount categories). Product management lands in Phase 2.';
  }

  @override
  String placeholderStockSubtitle(int movementCount) {
    return 'Immutable stock_movements ledger active ($movementCount opening movements verified). Inventory workflows land in Phase 3.';
  }

  @override
  String get placeholderSalesSubtitle => 'Atomic sales, sale_items, payments, and v2 sale_refunds tables active. Sales history and refunds land in Phase 3.';

  @override
  String placeholderMoreSubtitle(int cashierCount) {
    return 'Shop profile, PBKDF2 cashier accounts ($cashierCount members), trilingual localization, and theme controls active.';
  }

  @override
  String get sellHeaderTitle => 'Essy POS • Fast Billing';

  @override
  String get sellDefaultCounter => 'Counter';

  @override
  String get sellSearchPlaceholder => 'Search item name or scan barcode…';

  @override
  String get sellScanBarcode => 'Scan';

  @override
  String get sellFilterFrequent => 'Frequent';

  @override
  String get sellFilterAll => 'All Items';

  @override
  String get sellEmptyCatalog => 'No matching products found offline.';

  @override
  String sellStockLeft(String quantity, String unit) {
    return '$quantity $unit left';
  }

  @override
  String sellPricePerUnit(String unit) {
    return 'per $unit';
  }

  @override
  String get sellLowStock => 'Low';

  @override
  String get sellOutOfStock => 'Out';

  @override
  String sellTapItemsPrompt(String cashierName) {
    return 'Tap items to bill ($cashierName)';
  }

  @override
  String get sellCartTitle => 'Current Bill';

  @override
  String get sellCartEmpty => 'Tap any product to start billing';

  @override
  String get sellClearCart => 'Clear';

  @override
  String get sellSubtotal => 'Subtotal';

  @override
  String get sellDiscount => 'Discount';

  @override
  String get sellAddDiscount => '+ Add Discount';

  @override
  String get sellEditDiscount => 'Edit Discount';

  @override
  String get sellDiscountDialogTitle => 'Bill Discount (LKR)';

  @override
  String sellDiscountMaxSubtotal(String amount) {
    return 'Max subtotal: $amount';
  }

  @override
  String get sellSetQuantity => 'Set Quantity';

  @override
  String get sellTotal => 'Total';

  @override
  String sellCheckoutCta(String amount) {
    return 'Charge $amount';
  }

  @override
  String sellViewCartCta(int count) {
    return 'Cart ($count)';
  }

  @override
  String get checkoutTitle => 'Cash Payment';

  @override
  String checkoutItemsCount(String cashierName, int count) {
    return '$cashierName ($count items)';
  }

  @override
  String get checkoutTotalDue => 'Total Due';

  @override
  String checkoutDiscountApplied(String amount) {
    return 'Discount: -$amount';
  }

  @override
  String get checkoutCashReceived => 'Cash Received';

  @override
  String get checkoutBalanceChange => 'Balance / Change';

  @override
  String get checkoutShortfall => 'Shortfall';

  @override
  String checkoutInsufficientAmount(String amount) {
    return 'Need $amount more';
  }

  @override
  String get checkoutExactCash => 'Exact';

  @override
  String get checkoutCompleteSale => 'Complete Cash Sale';

  @override
  String get checkoutSaving => 'Saving Locally…';

  @override
  String get checkoutSuccessTitle => 'Sale Saved Locally';

  @override
  String checkoutReceiptNumber(String receiptNumber) {
    return 'Receipt #$receiptNumber';
  }

  @override
  String get checkoutChangeToReturn => 'Change to Return';

  @override
  String checkoutTotalBillItems(int count) {
    return 'Total Bill ($count items)';
  }

  @override
  String get checkoutSyncOutboxLabel => 'Sync Outbox';

  @override
  String get checkoutNextCustomer => 'Next Customer';

  @override
  String get scannerTitle => 'Scan Barcode';

  @override
  String get scannerAimHint => 'Align barcode inside the box to scan automatically';

  @override
  String get scannerFlashOn => 'Flash On';

  @override
  String get scannerFlashOff => 'Flash Off';

  @override
  String get scannerPermissionDenied => 'Camera permission is needed to scan barcodes with the camera. You can still type a barcode below.';

  @override
  String get scannerGrantPermission => 'Allow Camera';

  @override
  String get scannerNoCameraAvailable => 'No camera was detected on this device. Enter or scan a barcode below.';

  @override
  String get scannerCameraError => 'Could not start the camera preview. Enter the barcode manually below.';

  @override
  String get scannerManualLabel => 'Or type barcode number';

  @override
  String get scannerSubmitCode => 'Add / Lookup';

  @override
  String get scannerUnknownTitle => 'Barcode Not Found';

  @override
  String scannerUnknownMessage(String barcode) {
    return 'No product matches barcode $barcode. Create a new product with this barcode?';
  }

  @override
  String get scannerCreateProductCta => 'Create Product';

  @override
  String get scannerSaveAndAdd => 'Save & Add';

  @override
  String productsHeaderTitle(int count) {
    return 'Products ($count)';
  }

  @override
  String get productsNewCta => '+ New Product';

  @override
  String get productsEditTitle => 'Edit Product';

  @override
  String get productsSearchPlaceholder => 'Filter products by name or barcode…';

  @override
  String get productsShowInactive => 'Show Inactive';

  @override
  String get productsStatusInactive => 'INACTIVE';

  @override
  String get productsDeactivate => 'Deactivate';

  @override
  String get productsActivate => 'Activate';

  @override
  String get productsFieldName => 'Product Name';

  @override
  String get productsFieldBarcode => 'Barcode (Optional)';

  @override
  String get productsFieldSellingPrice => 'Selling Price (LKR)';

  @override
  String get productsFieldCostPrice => 'Cost Price (Optional LKR)';

  @override
  String get productsFieldOpeningStock => 'Opening Stock';

  @override
  String get productsFieldMinStock => 'Min Stock Alert';

  @override
  String get productsFieldCategory => 'Category';

  @override
  String productsRowSubtitle(String barcode, String quantity, String unit) {
    return 'Barcode: $barcode • Stock: $quantity $unit';
  }

  @override
  String get productsRbacReadonlyNotice => 'Cashier mode: view-only catalog. Switch to Owner or Manager to add or edit products.';

  @override
  String stockHeaderTitle(int count) {
    return 'Stock Ledger ($count alerts)';
  }

  @override
  String get stockLowWarningsTitle => 'Low / Out of Stock Warnings';

  @override
  String stockRemainingLabel(String quantity, String unit) {
    return 'Remaining: $quantity $unit';
  }

  @override
  String get stockPurchaseCta => '+ Purchase';

  @override
  String get stockRecentMovements => 'Recent Ledger Movements';

  @override
  String stockBalanceShort(String balance) {
    return 'Bal: $balance';
  }

  @override
  String stockPurchaseDialogTitle(String productName) {
    return 'Purchase Stock: $productName';
  }

  @override
  String stockQuantityUnitLabel(String unit) {
    return 'Quantity ($unit)';
  }

  @override
  String get stockSaveLedgerCta => 'Save Ledger';

  @override
  String get salesHeaderTitle => 'Today & Sales History';

  @override
  String get salesTodayNetRevenue => 'Today Net Sales';

  @override
  String salesTodayRefunds(String amount) {
    return 'Refunds: $amount';
  }

  @override
  String get salesTodayTransactions => 'Transactions';

  @override
  String salesBillsCount(int count) {
    return '$count bills';
  }

  @override
  String get salesSearchPlaceholder => 'Find receipt number (e.g. C1-)…';

  @override
  String get salesEmptyMessage => 'No matching sales found.';

  @override
  String get salesRefundCta => 'Refund';

  @override
  String get salesRefundedBadge => 'REFUNDED';

  @override
  String get salesPartialRefundBadge => 'PARTIAL REFUND';

  @override
  String refundDialogTitle(String saleNumber) {
    return 'Refund Sale $saleNumber';
  }

  @override
  String get refundReasonLabel => 'Refund Reason (Required)';

  @override
  String get refundReturnToStock => 'Return items to sellable stock';

  @override
  String refundRemainingQty(String soldQty, String refundableQty, String unit) {
    return 'Sold: $soldQty • Refundable: $refundableQty $unit';
  }

  @override
  String get refundFullButton => 'Full Refund';

  @override
  String get refundConfirmCta => 'Confirm Refund';

  @override
  String get moreHeaderTitle => 'Shop, Cashiers & Settings';

  @override
  String get moreOutboxTitle => 'Offline Outbox & Data Safety';

  @override
  String moreOutboxDescription(int count) {
    return 'Pending cloud sync events: $count (stored safely in SQLite WAL outbox; never discarded offline).';
  }

  @override
  String get moreTimezoneCurrencyMeta => 'Timezone: Asia/Colombo • Currency: LKR';

  @override
  String get moreLanguageTitle => 'Display Language / භාෂාව / மொழி';

  @override
  String get moreCashierSwitchTitle => 'Active Cashier & Fast PIN Switch';

  @override
  String moreRoleLabel(String role) {
    return 'Role: $role';
  }

  @override
  String get moreActiveBadge => 'ACTIVE';

  @override
  String get moreSwitchCta => 'Switch';

  @override
  String morePinDialogTitle(String cashierName) {
    return 'Enter PIN for $cashierName';
  }

  @override
  String get morePinFieldLabel => 'Cashier PIN';

  @override
  String get moreVerifyPinCta => 'Verify PIN';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get backupRestoreTitle => 'Local Backup and Restore';

  @override
  String get backupRestoreDescription => 'Export a portable copy of this shop’s catalog, sales, refunds, payments, stock ledger, staff, and sync records. Choose where to save or open the file.';

  @override
  String get backupSecurityWarning => 'Backups include sensitive shop and staff data. Enable passphrase encryption whenever possible and store backup files in a trusted location. Restoring replaces all local records on this device.';

  @override
  String get backupCreateAction => 'Create backup';

  @override
  String get backupRestoreAction => 'Restore backup';

  @override
  String get backupWorking => 'Working with local business data…';

  @override
  String get backupExportSuccess => 'Backup saved successfully.';

  @override
  String get backupExportError => 'Backup could not be saved. Check the selected location and available storage.';

  @override
  String get backupInvalidError => 'This backup could not be validated. No business data was changed.';

  @override
  String get backupRestoreSuccess => 'Backup restored successfully.';

  @override
  String get backupRestoreError => 'Restore failed. Existing business data was kept unchanged.';

  @override
  String get backupRestoreConfirmationTitle => 'Confirm restore';

  @override
  String backupRestoreConfirmationMessage(String shopName, int recordCount, String createdAt) {
    return 'Shop: $shopName\nRecords: $recordCount\nCreated: $createdAt\n\nRestoring replaces all local records on this device. This cannot be undone. Continue only if this is the intended backup.';
  }

  @override
  String get backupRestoreConfirm => 'Replace local data';

  @override
  String get backupCancel => 'Cancel';

  @override
  String get errorOwnerPermissionRequired => 'Owner permission is required for backup and restore.';

  @override
  String get productsSearchModeAuto => 'Auto';

  @override
  String get productsSearchModeName => 'Name';

  @override
  String get productsSearchModeBarcode => 'Barcode';

  @override
  String get productsSearchModeSku => 'SKU';

  @override
  String get productsFilterActive => 'Active';

  @override
  String get productsFilterInactive => 'Inactive';

  @override
  String get productsFilterAll => 'All';

  @override
  String get productsCategoriesCta => 'Categories';

  @override
  String get productsEmptyTitle => 'No matching products';

  @override
  String get productsEmptySubtitle => 'Adjust your search or category filter, or add a new product.';

  @override
  String get productsLoadMore => 'Load More';

  @override
  String get productsCreateTitle => 'New Product';

  @override
  String get productsDetailTitle => 'Product Details';

  @override
  String get productsFieldSku => 'SKU (Optional)';

  @override
  String get productsFieldUnit => 'Unit Type';

  @override
  String get productsSellingPriceLabel => 'Selling Price';

  @override
  String get productsCostPriceLabel => 'Cost Price';

  @override
  String get productsUnitProfitLabel => 'Unit Margin';

  @override
  String get productsCurrentStockLabel => 'Current Stock';

  @override
  String get productsMinStockLabel => 'Min Stock Alert';

  @override
  String get productsCreatedLabel => 'Created';

  @override
  String get productsUpdatedLabel => 'Last Updated';

  @override
  String get productsInactiveCategoryBadge => 'Inactive Category';

  @override
  String get productsDeactivateConfirmTitle => 'Deactivate Product?';

  @override
  String productsDeactivateConfirmMessage(String productName) {
    return '$productName will be hidden from active billing. Historical sales and stock records are kept safely.';
  }

  @override
  String get productsSavedSuccess => 'Product saved locally.';

  @override
  String get productsUpdatedSuccess => 'Product updated locally.';

  @override
  String get productsDeactivateSuccess => 'Product deactivated.';

  @override
  String get productsActivateSuccess => 'Product reactivated.';

  @override
  String get productsNotFoundMessage => 'Product could not be found.';

  @override
  String get categoriesHeaderTitle => 'Categories';

  @override
  String get categoriesNewCta => '+ New Category';

  @override
  String get categoriesCreateTitle => 'New Category';

  @override
  String get categoriesEditTitle => 'Edit Category';

  @override
  String get categoriesFieldName => 'Category Name';

  @override
  String get categoriesFieldSortOrder => 'Sort Order (Optional)';

  @override
  String categoriesProductCount(int active, int total) {
    return '$active active / $total total products';
  }

  @override
  String get categoriesDeleteCta => 'Delete';

  @override
  String get categoriesDeleteBlockedHasProducts => 'Cannot delete a category with assigned products. Deactivate it or reassign products first.';

  @override
  String get categoriesEmptyMessage => 'No categories created yet.';

  @override
  String get categoriesSavedSuccess => 'Category saved locally.';

  @override
  String get categoriesUpdatedSuccess => 'Category updated locally.';

  @override
  String get categoriesDeletedSuccess => 'Empty category deleted.';

  @override
  String get categoriesStatusInactive => 'INACTIVE';

  @override
  String get validationNameRequired => 'Name is required.';

  @override
  String get validationNameTooShort => 'Name must be at least 2 characters.';

  @override
  String get validationInvalidSku => 'SKU must be 2–32 letters, digits, hyphens, dots, or underscores.';

  @override
  String get validationInvalidBarcode => 'Barcode must be 3–64 characters with no spaces.';

  @override
  String get validationSellingPriceInvalid => 'Enter a valid selling price greater than Rs. 0.00.';

  @override
  String get validationCostPriceInvalid => 'Enter a valid non-negative cost price (max 2 decimals).';

  @override
  String get validationOpeningStockInvalid => 'Enter a valid non-negative opening stock quantity.';

  @override
  String get validationMinStockInvalid => 'Enter a valid non-negative minimum stock level.';

  @override
  String get validationDecimalNotAllowed => 'Whole numbers are required for this unit type.';

  @override
  String get validationDuplicateBarcode => 'This barcode is already assigned to another product.';

  @override
  String get validationDuplicateSku => 'This SKU is already assigned to another product.';

  @override
  String get validationCategoryInactive => 'Selected category is inactive. Choose an active category.';

  @override
  String get validationDuplicateCategory => 'A category with this name already exists.';

  @override
  String cartItemCountLabel(int count) {
    return '$count items';
  }

  @override
  String cartTotalQuantityLabel(String quantity) {
    return 'Total Qty: $quantity';
  }

  @override
  String get cartUnavailableBadge => 'UNAVAILABLE';

  @override
  String get cartUnavailableExplanation => 'This product was deactivated and cannot be sold. Remove it before checkout.';

  @override
  String cartPriceChangedBanner(String oldPrice, String newPrice) {
    return 'Price changed: $oldPrice → $newPrice';
  }

  @override
  String get cartConfirmNewPriceCta => 'Apply New Price';

  @override
  String get cartRemoveItemCta => 'Remove';

  @override
  String get cartClearConfirmTitle => 'Clear Entire Cart?';

  @override
  String cartClearConfirmMessage(int count) {
    return 'Remove all $count items from the current bill?';
  }

  @override
  String get cartClearConfirmAction => 'Clear Cart';

  @override
  String cartSetQuantityTitle(String productName) {
    return 'Set Quantity: $productName';
  }

  @override
  String cartQuantityHintDecimal(String unit) {
    return 'Enter quantity in $unit (e.g. 0.5, 1.25)';
  }

  @override
  String cartQuantityHintWhole(String unit) {
    return 'Enter whole quantity in $unit (e.g. 1, 5)';
  }

  @override
  String get cartCheckoutBlockedUnavailable => 'Remove unavailable items before checkout.';

  @override
  String get cartCheckoutBlockedPriceChange => 'Confirm updated prices before checkout.';

  @override
  String get cartReadyForNextPhase => 'Cart saved offline (Cash checkout lands in Phase 2B-2).';

  @override
  String get cartErrorQuantityPositive => 'Quantity must be greater than zero.';

  @override
  String get cartErrorQuantityLimit => 'Quantity exceeds the maximum allowed limit.';

  @override
  String get cartErrorOverflow => 'Amount exceeds the supported numeric limit.';

  @override
  String get cartErrorInactiveProduct => 'Inactive product cannot be added or increased.';

  @override
  String get sellQuickCatalogTitle => 'Quick Add Products';

  @override
  String get receiptDetailTitle => 'Sale Receipt';

  @override
  String get receiptCashierLabel => 'Cashier';

  @override
  String get receiptDateLabel => 'Date & Time';

  @override
  String get receiptItemsHeading => 'Purchased Items';

  @override
  String get receiptNotFoundMessage => 'Receipt could not be found.';

  @override
  String get checkoutErrorCashPositive => 'Enter a valid cash amount greater than Rs. 0.00.';

  @override
  String get inventoryOverviewTitle => 'Inventory & Stock';

  @override
  String get inventoryReceiveStockTitle => 'Receive Stock';

  @override
  String get inventoryAdjustStockTitle => 'Stock Adjustment';

  @override
  String get inventoryMovementHistoryTitle => 'Stock Movement History';

  @override
  String get inventoryLowStockTitle => 'Low & Out of Stock';

  @override
  String get inventoryActiveSkusLabel => 'Active Products';

  @override
  String get inventoryLowStockCountLabel => 'Low Stock';

  @override
  String get inventoryOutOfStockCountLabel => 'Out of Stock';

  @override
  String get inventoryTotalValueLabel => 'Stock Value (Retail)';

  @override
  String get inventoryCategoryTotalsTitle => 'Stock by Category';

  @override
  String get inventorySelectProductLabel => 'Select Product';

  @override
  String get inventoryAdjustmentTypeLabel => 'Adjustment Type';

  @override
  String get inventoryReferenceLabel => 'Invoice / Reference (Optional)';

  @override
  String get inventoryReasonLabel => 'Reason / Note (Optional)';

  @override
  String get inventoryCurrentStockLabel => 'Current Stock';

  @override
  String get inventoryProjectedStockLabel => 'New Stock Balance';

  @override
  String get inventoryTypeOpening => 'Opening Stock';

  @override
  String get inventoryTypePurchaseReceived => 'Purchase Received';

  @override
  String get inventoryTypeManualIn => 'Increase Stock';

  @override
  String get inventoryTypeManualOut => 'Reduce Stock';

  @override
  String get inventoryTypeDamaged => 'Damaged Goods';

  @override
  String get inventoryTypeExpired => 'Expired Goods';

  @override
  String get inventoryTypeSale => 'Sale';

  @override
  String get inventoryTypeReturn => 'Sale Return';

  @override
  String get inventoryFilterAll => 'All';

  @override
  String get inventoryFilterToday => 'Today';

  @override
  String get inventoryFilterLast7Days => 'Last 7 Days';

  @override
  String get inventoryEmptyLowStock => 'All active products are well stocked.';

  @override
  String get inventoryEmptyOutOfStock => 'No out-of-stock products.';

  @override
  String get inventoryEmptyMovements => 'No stock movements recorded yet.';

  @override
  String get inventorySavedMessage => 'Stock ledger updated successfully.';

  @override
  String get inventoryErrorSelectProduct => 'Select an active product first.';

  @override
  String get inventoryErrorInsufficientStock => 'Insufficient stock for this reduction.';

  @override
  String get authSplashInitializing => 'Preparing your shop...';

  @override
  String get authSplashErrorTitle => 'Could not open local shop data';

  @override
  String get authSplashRetryCta => 'Retry';

  @override
  String get authOnboardingTitle => 'Set Up Your Shop';

  @override
  String get authOnboardingSubtitle => 'Works completely offline on this counter device.';

  @override
  String authOnboardingStepIndicator(int step) {
    return 'Step $step of 2';
  }

  @override
  String get authOnboardingStep1Title => 'Owner Account';

  @override
  String get authOnboardingStep2Title => 'Shop Information';

  @override
  String get authOnboardingOwnerNameLabel => 'Owner Full Name';

  @override
  String get authOnboardingOwnerPinLabel => 'Create PIN (4 to 6 digits)';

  @override
  String get authOnboardingConfirmPinLabel => 'Confirm PIN';

  @override
  String get authOnboardingShopNameLabel => 'Shop Name';

  @override
  String get authOnboardingShopPhoneLabel => 'Shop Contact Number (Optional)';

  @override
  String get authOnboardingNextCta => 'Continue';

  @override
  String get authOnboardingBackCta => 'Back';

  @override
  String get authOnboardingCompleteCta => 'Complete Setup';

  @override
  String get authValidationOwnerNameRequired => 'Enter the shop owner\'s name.';

  @override
  String get authValidationPinFormat => 'PIN must be 4 to 6 numeric digits.';

  @override
  String get authValidationPinMismatch => 'PIN and confirmation PIN do not match.';

  @override
  String get authValidationShopNameRequired => 'Enter your shop name.';

  @override
  String get authLoginTitle => 'Cashier Sign In';

  @override
  String get authLoginSelectCashier => 'Select Cashier';

  @override
  String get authLoginEnterPin => 'Enter PIN';

  @override
  String get authLoginSignInCta => 'Sign In';

  @override
  String get authLoginNoCashiers => 'No active staff accounts found for this shop.';

  @override
  String get authLockTitle => 'Counter Locked';

  @override
  String get authLockSubtitle => 'Enter your PIN to resume billing.';

  @override
  String get authLockCartSavedNotice => 'Unfinished cart and checkout records are saved safely.';

  @override
  String get authLockUnlockCta => 'Unlock';

  @override
  String get authLockSwitchCashierCta => 'Switch Cashier';

  @override
  String get authLockSessionExpiredNotice => 'Session is no longer valid. Please sign in again.';

  @override
  String authPinDotsSemantics(int entered, int max) {
    return '$entered of $max PIN digits entered';
  }

  @override
  String get authPinBackspaceSemantics => 'Delete last digit';

  @override
  String get authPinClearSemantics => 'Clear PIN';

  @override
  String authPinDigitSemantics(String digit) {
    return 'Digit $digit';
  }

  @override
  String get authPinClearLabel => 'Clear';

  @override
  String get authRoleOwner => 'Owner';

  @override
  String get authRoleManager => 'Manager';

  @override
  String get authRoleCashier => 'Cashier';

  @override
  String get authErrorInvalidPin => 'Incorrect PIN. Please try again.';

  @override
  String authErrorPinLockedOut(int seconds) {
    return 'Too many incorrect attempts. Try again in ${seconds}s.';
  }

  @override
  String get authErrorPinLockedGeneric => 'Account temporarily locked due to too many incorrect PIN attempts.';

  @override
  String get authErrorUserInactive => 'This account is inactive. Contact the shop owner.';

  @override
  String get authErrorUnauthorized => 'You are not authorized for this shop.';

  @override
  String get authErrorDuplicateUsername => 'This owner account already exists on this device.';

  @override
  String get authErrorSessionExpired => 'Session expired. Please sign in again.';

  @override
  String get authErrorGeneric => 'Could not complete authentication locally. Please try again.';

  @override
  String get moreManageCashiersTitle => 'Manage Cashiers';

  @override
  String get moreManageCashiersSubtitle => 'Add staff, edit roles, and reset PINs';

  @override
  String get moreShopSettingsTitle => 'Shop Settings';

  @override
  String get moreShopSettingsSubtitle => 'Shop name, phone, and auto-lock timeout';

  @override
  String get moreLockCounterCta => 'Lock Counter';

  @override
  String get cashiersTitle => 'Cashier Management';

  @override
  String get cashiersAddCta => 'Add Cashier';

  @override
  String get cashiersFilterActive => 'Active';

  @override
  String get cashiersFilterInactive => 'Inactive';

  @override
  String get cashiersFilterAll => 'All';

  @override
  String get cashiersStatusActive => 'ACTIVE';

  @override
  String get cashiersStatusInactive => 'INACTIVE';

  @override
  String get cashiersEmptyActive => 'No active staff accounts.';

  @override
  String get cashiersEmptyInactive => 'No inactive staff accounts.';

  @override
  String get cashiersCreateTitle => 'Add Cashier';

  @override
  String get cashiersEditTitle => 'Edit Cashier';

  @override
  String get cashiersResetPinTitle => 'Reset Cashier PIN';

  @override
  String get cashiersFieldFullName => 'Full Name';

  @override
  String get cashiersFieldUsername => 'Username or Mobile';

  @override
  String get cashiersFieldRole => 'Role';

  @override
  String get cashiersFieldPin => 'PIN (4 to 6 digits)';

  @override
  String get cashiersFieldConfirmPin => 'Confirm PIN';

  @override
  String get cashiersFieldNewPin => 'New PIN (4 to 6 digits)';

  @override
  String get cashiersActionEdit => 'Edit';

  @override
  String get cashiersActionResetPin => 'Reset PIN';

  @override
  String get cashiersActionDeactivate => 'Deactivate';

  @override
  String get cashiersActionActivate => 'Activate';

  @override
  String get cashiersDeactivateConfirmTitle => 'Deactivate Cashier?';

  @override
  String cashiersDeactivateConfirmMessage(String name) {
    return '$name will no longer be able to sign in to this shop. Past sales records remain preserved.';
  }

  @override
  String get cashiersSavedSuccess => 'Cashier account created.';

  @override
  String get cashiersUpdatedSuccess => 'Cashier details updated.';

  @override
  String get cashiersDeactivatedSuccess => 'Cashier deactivated for this shop.';

  @override
  String get cashiersActivatedSuccess => 'Cashier reactivated for this shop.';

  @override
  String get cashiersPinResetSuccess => 'Cashier PIN updated.';

  @override
  String get cashiersValidationUsernameRequired => 'Enter a username or mobile number.';

  @override
  String get cashiersErrorLastOwnerProtected => 'Cannot deactivate or demote the last active shop owner.';

  @override
  String get cashiersErrorDuplicateUsername => 'This username or mobile number is already in use.';

  @override
  String get shopSettingsTitle => 'Shop Settings';

  @override
  String get shopSettingsShopNameLabel => 'Shop Name';

  @override
  String get shopSettingsPhoneLabel => 'Shop Contact Number (Optional)';

  @override
  String get shopSettingsLockTimeoutLabel => 'Auto-Lock After Inactivity';

  @override
  String get shopSettingsTimeout1Min => '1 min';

  @override
  String get shopSettingsTimeout3Min => '3 min';

  @override
  String get shopSettingsTimeout5Min => '5 min';

  @override
  String get shopSettingsTimeout10Min => '10 min';

  @override
  String get shopSettingsTimeoutNever => 'Never';

  @override
  String get shopSettingsSaveCta => 'Save Settings';

  @override
  String get shopSettingsSavedSuccess => 'Shop settings saved locally.';

  @override
  String get productsLoadSampleCatalogCta => 'Load Sample Catalog (40 items)';

  @override
  String productsSampleCatalogLoaded(int count) {
    return 'Added $count sample items to your shop.';
  }

  @override
  String get cartInsufficientStockBadge => 'NOT ENOUGH STOCK';

  @override
  String cartInsufficientStockExplanation(String productName, String available, String requested, String unit) {
    return '$productName: only $available $unit in stock, but $requested $unit in this bill. Reduce the quantity or remove the item.';
  }

  @override
  String cartInsufficientStockUseAvailableCta(String available, String unit) {
    return 'Use $available $unit';
  }

  @override
  String get cartCheckoutBlockedInsufficientStock => 'Not enough stock for some items. Reduce the quantity before payment.';
}

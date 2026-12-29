import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Essy POS'**
  String get appName;

  /// No description provided for @navSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get navSell;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @navSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @statusOfflineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline Ready'**
  String get statusOfflineReady;

  /// No description provided for @statusOnlineReady.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get statusOnlineReady;

  /// No description provided for @statusPendingSync.
  ///
  /// In en, this message translates to:
  /// **'{count} pending sync'**
  String statusPendingSync(int count);

  /// No description provided for @statusInitializingDb.
  ///
  /// In en, this message translates to:
  /// **'Opening local shop database…'**
  String get statusInitializingDb;

  /// No description provided for @statusStartupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not open local database'**
  String get statusStartupErrorTitle;

  /// No description provided for @statusRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get statusRetryAction;

  /// No description provided for @currencyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Rs.'**
  String get currencyPrefix;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get actionApply;

  /// No description provided for @actionClearEntry.
  ///
  /// In en, this message translates to:
  /// **'Clear Entry'**
  String get actionClearEntry;

  /// No description provided for @labelNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get labelNone;

  /// No description provided for @themeModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeModeTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSinhala.
  ///
  /// In en, this message translates to:
  /// **'සිංහල'**
  String get languageSinhala;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

  /// No description provided for @placeholderBadge.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 Foundation Placeholder'**
  String get placeholderBadge;

  /// No description provided for @placeholderSellSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Drift v2 database ready ({shopName} • Counter {deviceCode} • {skuCount} starter SKUs). Rush-hour billing UI lands in Phase 2.'**
  String placeholderSellSubtitle(String shopName, String deviceCode, int skuCount);

  /// No description provided for @placeholderProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Catalog schema and B-Tree barcode/name indexes active ({skuCount} SKUs across {categoryCount} categories). Product management lands in Phase 2.'**
  String placeholderProductsSubtitle(int skuCount, int categoryCount);

  /// No description provided for @placeholderStockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Immutable stock_movements ledger active ({movementCount} opening movements verified). Inventory workflows land in Phase 3.'**
  String placeholderStockSubtitle(int movementCount);

  /// No description provided for @placeholderSalesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Atomic sales, sale_items, payments, and v2 sale_refunds tables active. Sales history and refunds land in Phase 3.'**
  String get placeholderSalesSubtitle;

  /// No description provided for @placeholderMoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shop profile, PBKDF2 cashier accounts ({cashierCount} members), trilingual localization, and theme controls active.'**
  String placeholderMoreSubtitle(int cashierCount);

  /// No description provided for @sellHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Essy POS • Fast Billing'**
  String get sellHeaderTitle;

  /// No description provided for @sellDefaultCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get sellDefaultCounter;

  /// No description provided for @sellSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search item name or scan barcode…'**
  String get sellSearchPlaceholder;

  /// No description provided for @sellScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get sellScanBarcode;

  /// No description provided for @sellFilterFrequent.
  ///
  /// In en, this message translates to:
  /// **'Frequent'**
  String get sellFilterFrequent;

  /// No description provided for @sellFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All Items'**
  String get sellFilterAll;

  /// No description provided for @sellEmptyCatalog.
  ///
  /// In en, this message translates to:
  /// **'No matching products found offline.'**
  String get sellEmptyCatalog;

  /// No description provided for @sellStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{quantity} {unit} left'**
  String sellStockLeft(String quantity, String unit);

  /// No description provided for @sellPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'per {unit}'**
  String sellPricePerUnit(String unit);

  /// No description provided for @sellLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get sellLowStock;

  /// No description provided for @sellOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get sellOutOfStock;

  /// No description provided for @sellTapItemsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap items to bill ({cashierName})'**
  String sellTapItemsPrompt(String cashierName);

  /// No description provided for @sellCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Bill'**
  String get sellCartTitle;

  /// No description provided for @sellCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap any product to start billing'**
  String get sellCartEmpty;

  /// No description provided for @sellClearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get sellClearCart;

  /// No description provided for @sellSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get sellSubtotal;

  /// No description provided for @sellDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get sellDiscount;

  /// No description provided for @sellAddDiscount.
  ///
  /// In en, this message translates to:
  /// **'+ Add Discount'**
  String get sellAddDiscount;

  /// No description provided for @sellEditDiscount.
  ///
  /// In en, this message translates to:
  /// **'Edit Discount'**
  String get sellEditDiscount;

  /// No description provided for @sellDiscountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill Discount (LKR)'**
  String get sellDiscountDialogTitle;

  /// No description provided for @sellDiscountMaxSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Max subtotal: {amount}'**
  String sellDiscountMaxSubtotal(String amount);

  /// No description provided for @sellSetQuantity.
  ///
  /// In en, this message translates to:
  /// **'Set Quantity'**
  String get sellSetQuantity;

  /// No description provided for @sellTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get sellTotal;

  /// No description provided for @sellCheckoutCta.
  ///
  /// In en, this message translates to:
  /// **'Charge {amount}'**
  String sellCheckoutCta(String amount);

  /// No description provided for @sellViewCartCta.
  ///
  /// In en, this message translates to:
  /// **'Cart ({count})'**
  String sellViewCartCta(int count);

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Payment'**
  String get checkoutTitle;

  /// No description provided for @checkoutItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{cashierName} ({count} items)'**
  String checkoutItemsCount(String cashierName, int count);

  /// No description provided for @checkoutTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total Due'**
  String get checkoutTotalDue;

  /// No description provided for @checkoutDiscountApplied.
  ///
  /// In en, this message translates to:
  /// **'Discount: -{amount}'**
  String checkoutDiscountApplied(String amount);

  /// No description provided for @checkoutCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash Received'**
  String get checkoutCashReceived;

  /// No description provided for @checkoutBalanceChange.
  ///
  /// In en, this message translates to:
  /// **'Balance / Change'**
  String get checkoutBalanceChange;

  /// No description provided for @checkoutShortfall.
  ///
  /// In en, this message translates to:
  /// **'Shortfall'**
  String get checkoutShortfall;

  /// No description provided for @checkoutInsufficientAmount.
  ///
  /// In en, this message translates to:
  /// **'Need {amount} more'**
  String checkoutInsufficientAmount(String amount);

  /// No description provided for @checkoutExactCash.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get checkoutExactCash;

  /// No description provided for @checkoutCompleteSale.
  ///
  /// In en, this message translates to:
  /// **'Complete Cash Sale'**
  String get checkoutCompleteSale;

  /// No description provided for @checkoutSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving Locally…'**
  String get checkoutSaving;

  /// No description provided for @checkoutSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Sale Saved Locally'**
  String get checkoutSuccessTitle;

  /// No description provided for @checkoutReceiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt #{receiptNumber}'**
  String checkoutReceiptNumber(String receiptNumber);

  /// No description provided for @checkoutChangeToReturn.
  ///
  /// In en, this message translates to:
  /// **'Change to Return'**
  String get checkoutChangeToReturn;

  /// No description provided for @checkoutTotalBillItems.
  ///
  /// In en, this message translates to:
  /// **'Total Bill ({count} items)'**
  String checkoutTotalBillItems(int count);

  /// No description provided for @checkoutSyncOutboxLabel.
  ///
  /// In en, this message translates to:
  /// **'Sync Outbox'**
  String get checkoutSyncOutboxLabel;

  /// No description provided for @checkoutNextCustomer.
  ///
  /// In en, this message translates to:
  /// **'Next Customer'**
  String get checkoutNextCustomer;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scannerTitle;

  /// No description provided for @scannerAimHint.
  ///
  /// In en, this message translates to:
  /// **'Align barcode inside the box to scan automatically'**
  String get scannerAimHint;

  /// No description provided for @scannerFlashOn.
  ///
  /// In en, this message translates to:
  /// **'Flash On'**
  String get scannerFlashOn;

  /// No description provided for @scannerFlashOff.
  ///
  /// In en, this message translates to:
  /// **'Flash Off'**
  String get scannerFlashOff;

  /// No description provided for @scannerPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is needed to scan barcodes with the camera. You can still type a barcode below.'**
  String get scannerPermissionDenied;

  /// No description provided for @scannerGrantPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow Camera'**
  String get scannerGrantPermission;

  /// No description provided for @scannerNoCameraAvailable.
  ///
  /// In en, this message translates to:
  /// **'No camera was detected on this device. Enter or scan a barcode below.'**
  String get scannerNoCameraAvailable;

  /// No description provided for @scannerCameraError.
  ///
  /// In en, this message translates to:
  /// **'Could not start the camera preview. Enter the barcode manually below.'**
  String get scannerCameraError;

  /// No description provided for @scannerManualLabel.
  ///
  /// In en, this message translates to:
  /// **'Or type barcode number'**
  String get scannerManualLabel;

  /// No description provided for @scannerSubmitCode.
  ///
  /// In en, this message translates to:
  /// **'Add / Lookup'**
  String get scannerSubmitCode;

  /// No description provided for @scannerUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Barcode Not Found'**
  String get scannerUnknownTitle;

  /// No description provided for @scannerUnknownMessage.
  ///
  /// In en, this message translates to:
  /// **'No product matches barcode {barcode}. Create a new product with this barcode?'**
  String scannerUnknownMessage(String barcode);

  /// No description provided for @scannerCreateProductCta.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get scannerCreateProductCta;

  /// No description provided for @scannerSaveAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Save & Add'**
  String get scannerSaveAndAdd;

  /// No description provided for @productsHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String productsHeaderTitle(int count);

  /// No description provided for @productsNewCta.
  ///
  /// In en, this message translates to:
  /// **'+ New Product'**
  String get productsNewCta;

  /// No description provided for @productsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get productsEditTitle;

  /// No description provided for @productsSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Filter products by name or barcode…'**
  String get productsSearchPlaceholder;

  /// No description provided for @productsShowInactive.
  ///
  /// In en, this message translates to:
  /// **'Show Inactive'**
  String get productsShowInactive;

  /// No description provided for @productsStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'INACTIVE'**
  String get productsStatusInactive;

  /// No description provided for @productsDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get productsDeactivate;

  /// No description provided for @productsActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get productsActivate;

  /// No description provided for @productsFieldName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productsFieldName;

  /// No description provided for @productsFieldBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode (Optional)'**
  String get productsFieldBarcode;

  /// No description provided for @productsFieldSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling Price (LKR)'**
  String get productsFieldSellingPrice;

  /// No description provided for @productsFieldCostPrice.
  ///
  /// In en, this message translates to:
  /// **'Cost Price (Optional LKR)'**
  String get productsFieldCostPrice;

  /// No description provided for @productsFieldOpeningStock.
  ///
  /// In en, this message translates to:
  /// **'Opening Stock'**
  String get productsFieldOpeningStock;

  /// No description provided for @productsFieldMinStock.
  ///
  /// In en, this message translates to:
  /// **'Min Stock Alert'**
  String get productsFieldMinStock;

  /// No description provided for @productsFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productsFieldCategory;

  /// No description provided for @productsRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Barcode: {barcode} • Stock: {quantity} {unit}'**
  String productsRowSubtitle(String barcode, String quantity, String unit);

  /// No description provided for @productsRbacReadonlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Cashier mode: view-only catalog. Switch to Owner or Manager to add or edit products.'**
  String get productsRbacReadonlyNotice;

  /// No description provided for @stockHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Ledger ({count} alerts)'**
  String stockHeaderTitle(int count);

  /// No description provided for @stockLowWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Low / Out of Stock Warnings'**
  String get stockLowWarningsTitle;

  /// No description provided for @stockRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {quantity} {unit}'**
  String stockRemainingLabel(String quantity, String unit);

  /// No description provided for @stockPurchaseCta.
  ///
  /// In en, this message translates to:
  /// **'+ Purchase'**
  String get stockPurchaseCta;

  /// No description provided for @stockRecentMovements.
  ///
  /// In en, this message translates to:
  /// **'Recent Ledger Movements'**
  String get stockRecentMovements;

  /// No description provided for @stockBalanceShort.
  ///
  /// In en, this message translates to:
  /// **'Bal: {balance}'**
  String stockBalanceShort(String balance);

  /// No description provided for @stockPurchaseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase Stock: {productName}'**
  String stockPurchaseDialogTitle(String productName);

  /// No description provided for @stockQuantityUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity ({unit})'**
  String stockQuantityUnitLabel(String unit);

  /// No description provided for @stockSaveLedgerCta.
  ///
  /// In en, this message translates to:
  /// **'Save Ledger'**
  String get stockSaveLedgerCta;

  /// No description provided for @salesHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Today & Sales History'**
  String get salesHeaderTitle;

  /// No description provided for @salesTodayNetRevenue.
  ///
  /// In en, this message translates to:
  /// **'Today Net Sales'**
  String get salesTodayNetRevenue;

  /// No description provided for @salesTodayRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds: {amount}'**
  String salesTodayRefunds(String amount);

  /// No description provided for @salesTodayTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get salesTodayTransactions;

  /// No description provided for @salesBillsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} bills'**
  String salesBillsCount(int count);

  /// No description provided for @salesSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Find receipt number (e.g. C1-)…'**
  String get salesSearchPlaceholder;

  /// No description provided for @salesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No matching sales found.'**
  String get salesEmptyMessage;

  /// No description provided for @salesRefundCta.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get salesRefundCta;

  /// No description provided for @salesRefundedBadge.
  ///
  /// In en, this message translates to:
  /// **'REFUNDED'**
  String get salesRefundedBadge;

  /// No description provided for @salesPartialRefundBadge.
  ///
  /// In en, this message translates to:
  /// **'PARTIAL REFUND'**
  String get salesPartialRefundBadge;

  /// No description provided for @refundDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund Sale {saleNumber}'**
  String refundDialogTitle(String saleNumber);

  /// No description provided for @refundReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Refund Reason (Required)'**
  String get refundReasonLabel;

  /// No description provided for @refundReturnToStock.
  ///
  /// In en, this message translates to:
  /// **'Return items to sellable stock'**
  String get refundReturnToStock;

  /// No description provided for @refundRemainingQty.
  ///
  /// In en, this message translates to:
  /// **'Sold: {soldQty} • Refundable: {refundableQty} {unit}'**
  String refundRemainingQty(String soldQty, String refundableQty, String unit);

  /// No description provided for @refundFullButton.
  ///
  /// In en, this message translates to:
  /// **'Full Refund'**
  String get refundFullButton;

  /// No description provided for @refundConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm Refund'**
  String get refundConfirmCta;

  /// No description provided for @moreHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop, Cashiers & Settings'**
  String get moreHeaderTitle;

  /// No description provided for @moreOutboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Outbox & Data Safety'**
  String get moreOutboxTitle;

  /// No description provided for @moreOutboxDescription.
  ///
  /// In en, this message translates to:
  /// **'Pending cloud sync events: {count} (stored safely in SQLite WAL outbox; never discarded offline).'**
  String moreOutboxDescription(int count);

  /// No description provided for @moreTimezoneCurrencyMeta.
  ///
  /// In en, this message translates to:
  /// **'Timezone: Asia/Colombo • Currency: LKR'**
  String get moreTimezoneCurrencyMeta;

  /// No description provided for @moreLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Display Language / භාෂාව / மொழி'**
  String get moreLanguageTitle;

  /// No description provided for @moreCashierSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Cashier & Fast PIN Switch'**
  String get moreCashierSwitchTitle;

  /// No description provided for @moreRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String moreRoleLabel(String role);

  /// No description provided for @moreActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get moreActiveBadge;

  /// No description provided for @moreSwitchCta.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get moreSwitchCta;

  /// No description provided for @morePinDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN for {cashierName}'**
  String morePinDialogTitle(String cashierName);

  /// No description provided for @morePinFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Cashier PIN'**
  String get morePinFieldLabel;

  /// No description provided for @moreVerifyPinCta.
  ///
  /// In en, this message translates to:
  /// **'Verify PIN'**
  String get moreVerifyPinCta;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Backup and Restore'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Export a portable copy of this shop’s catalog, sales, refunds, payments, stock ledger, staff, and sync records. Choose where to save or open the file.'**
  String get backupRestoreDescription;

  /// No description provided for @backupSecurityWarning.
  ///
  /// In en, this message translates to:
  /// **'Backups include sensitive shop and staff data. Enable passphrase encryption whenever possible and store backup files in a trusted location. Restoring replaces all local records on this device.'**
  String get backupSecurityWarning;

  /// No description provided for @backupCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backupCreateAction;

  /// No description provided for @backupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get backupRestoreAction;

  /// No description provided for @backupWorking.
  ///
  /// In en, this message translates to:
  /// **'Working with local business data…'**
  String get backupWorking;

  /// No description provided for @backupExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup saved successfully.'**
  String get backupExportSuccess;

  /// No description provided for @backupExportError.
  ///
  /// In en, this message translates to:
  /// **'Backup could not be saved. Check the selected location and available storage.'**
  String get backupExportError;

  /// No description provided for @backupInvalidError.
  ///
  /// In en, this message translates to:
  /// **'This backup could not be validated. No business data was changed.'**
  String get backupInvalidError;

  /// No description provided for @backupRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get backupRestoreSuccess;

  /// No description provided for @backupRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Restore failed. Existing business data was kept unchanged.'**
  String get backupRestoreError;

  /// No description provided for @backupRestoreConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm restore'**
  String get backupRestoreConfirmationTitle;

  /// No description provided for @backupRestoreConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Shop: {shopName}\nRecords: {recordCount}\nCreated: {createdAt}\n\nRestoring replaces all local records on this device. This cannot be undone. Continue only if this is the intended backup.'**
  String backupRestoreConfirmationMessage(String shopName, int recordCount, String createdAt);

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace local data'**
  String get backupRestoreConfirm;

  /// No description provided for @backupCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get backupCancel;

  /// No description provided for @errorOwnerPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Owner permission is required for backup and restore.'**
  String get errorOwnerPermissionRequired;

  /// No description provided for @productsSearchModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get productsSearchModeAuto;

  /// No description provided for @productsSearchModeName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productsSearchModeName;

  /// No description provided for @productsSearchModeBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get productsSearchModeBarcode;

  /// No description provided for @productsSearchModeSku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get productsSearchModeSku;

  /// No description provided for @productsFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get productsFilterActive;

  /// No description provided for @productsFilterInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get productsFilterInactive;

  /// No description provided for @productsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get productsFilterAll;

  /// No description provided for @productsCategoriesCta.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get productsCategoriesCta;

  /// No description provided for @productsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching products'**
  String get productsEmptyTitle;

  /// No description provided for @productsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust your search or category filter, or add a new product.'**
  String get productsEmptySubtitle;

  /// No description provided for @productsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get productsLoadMore;

  /// No description provided for @productsCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Product'**
  String get productsCreateTitle;

  /// No description provided for @productsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productsDetailTitle;

  /// No description provided for @productsFieldSku.
  ///
  /// In en, this message translates to:
  /// **'SKU (Optional)'**
  String get productsFieldSku;

  /// No description provided for @productsFieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit Type'**
  String get productsFieldUnit;

  /// No description provided for @productsSellingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Selling Price'**
  String get productsSellingPriceLabel;

  /// No description provided for @productsCostPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost Price'**
  String get productsCostPriceLabel;

  /// No description provided for @productsUnitProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit Margin'**
  String get productsUnitProfitLabel;

  /// No description provided for @productsCurrentStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get productsCurrentStockLabel;

  /// No description provided for @productsMinStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Min Stock Alert'**
  String get productsMinStockLabel;

  /// No description provided for @productsCreatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get productsCreatedLabel;

  /// No description provided for @productsUpdatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get productsUpdatedLabel;

  /// No description provided for @productsInactiveCategoryBadge.
  ///
  /// In en, this message translates to:
  /// **'Inactive Category'**
  String get productsInactiveCategoryBadge;

  /// No description provided for @productsDeactivateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Product?'**
  String get productsDeactivateConfirmTitle;

  /// No description provided for @productsDeactivateConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{productName} will be hidden from active billing. Historical sales and stock records are kept safely.'**
  String productsDeactivateConfirmMessage(String productName);

  /// No description provided for @productsSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product saved locally.'**
  String get productsSavedSuccess;

  /// No description provided for @productsUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product updated locally.'**
  String get productsUpdatedSuccess;

  /// No description provided for @productsDeactivateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product deactivated.'**
  String get productsDeactivateSuccess;

  /// No description provided for @productsActivateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product reactivated.'**
  String get productsActivateSuccess;

  /// No description provided for @productsNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Product could not be found.'**
  String get productsNotFoundMessage;

  /// No description provided for @categoriesHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesHeaderTitle;

  /// No description provided for @categoriesNewCta.
  ///
  /// In en, this message translates to:
  /// **'+ New Category'**
  String get categoriesNewCta;

  /// No description provided for @categoriesCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get categoriesCreateTitle;

  /// No description provided for @categoriesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categoriesEditTitle;

  /// No description provided for @categoriesFieldName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoriesFieldName;

  /// No description provided for @categoriesFieldSortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort Order (Optional)'**
  String get categoriesFieldSortOrder;

  /// No description provided for @categoriesProductCount.
  ///
  /// In en, this message translates to:
  /// **'{active} active / {total} total products'**
  String categoriesProductCount(int active, int total);

  /// No description provided for @categoriesDeleteCta.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get categoriesDeleteCta;

  /// No description provided for @categoriesDeleteBlockedHasProducts.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete a category with assigned products. Deactivate it or reassign products first.'**
  String get categoriesDeleteBlockedHasProducts;

  /// No description provided for @categoriesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No categories created yet.'**
  String get categoriesEmptyMessage;

  /// No description provided for @categoriesSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Category saved locally.'**
  String get categoriesSavedSuccess;

  /// No description provided for @categoriesUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Category updated locally.'**
  String get categoriesUpdatedSuccess;

  /// No description provided for @categoriesDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Empty category deleted.'**
  String get categoriesDeletedSuccess;

  /// No description provided for @categoriesStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'INACTIVE'**
  String get categoriesStatusInactive;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get validationNameRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters.'**
  String get validationNameTooShort;

  /// No description provided for @validationInvalidSku.
  ///
  /// In en, this message translates to:
  /// **'SKU must be 2–32 letters, digits, hyphens, dots, or underscores.'**
  String get validationInvalidSku;

  /// No description provided for @validationInvalidBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode must be 3–64 characters with no spaces.'**
  String get validationInvalidBarcode;

  /// No description provided for @validationSellingPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid selling price greater than Rs. 0.00.'**
  String get validationSellingPriceInvalid;

  /// No description provided for @validationCostPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative cost price (max 2 decimals).'**
  String get validationCostPriceInvalid;

  /// No description provided for @validationOpeningStockInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative opening stock quantity.'**
  String get validationOpeningStockInvalid;

  /// No description provided for @validationMinStockInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative minimum stock level.'**
  String get validationMinStockInvalid;

  /// No description provided for @validationDecimalNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Whole numbers are required for this unit type.'**
  String get validationDecimalNotAllowed;

  /// No description provided for @validationDuplicateBarcode.
  ///
  /// In en, this message translates to:
  /// **'This barcode is already assigned to another product.'**
  String get validationDuplicateBarcode;

  /// No description provided for @validationDuplicateSku.
  ///
  /// In en, this message translates to:
  /// **'This SKU is already assigned to another product.'**
  String get validationDuplicateSku;

  /// No description provided for @validationCategoryInactive.
  ///
  /// In en, this message translates to:
  /// **'Selected category is inactive. Choose an active category.'**
  String get validationCategoryInactive;

  /// No description provided for @validationDuplicateCategory.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists.'**
  String get validationDuplicateCategory;

  /// No description provided for @cartItemCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String cartItemCountLabel(int count);

  /// No description provided for @cartTotalQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Qty: {quantity}'**
  String cartTotalQuantityLabel(String quantity);

  /// No description provided for @cartUnavailableBadge.
  ///
  /// In en, this message translates to:
  /// **'UNAVAILABLE'**
  String get cartUnavailableBadge;

  /// No description provided for @cartUnavailableExplanation.
  ///
  /// In en, this message translates to:
  /// **'This product was deactivated and cannot be sold. Remove it before checkout.'**
  String get cartUnavailableExplanation;

  /// No description provided for @cartPriceChangedBanner.
  ///
  /// In en, this message translates to:
  /// **'Price changed: {oldPrice} → {newPrice}'**
  String cartPriceChangedBanner(String oldPrice, String newPrice);

  /// No description provided for @cartConfirmNewPriceCta.
  ///
  /// In en, this message translates to:
  /// **'Apply New Price'**
  String get cartConfirmNewPriceCta;

  /// No description provided for @cartRemoveItemCta.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cartRemoveItemCta;

  /// No description provided for @cartClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Entire Cart?'**
  String get cartClearConfirmTitle;

  /// No description provided for @cartClearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove all {count} items from the current bill?'**
  String cartClearConfirmMessage(int count);

  /// No description provided for @cartClearConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Clear Cart'**
  String get cartClearConfirmAction;

  /// No description provided for @cartSetQuantityTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Quantity: {productName}'**
  String cartSetQuantityTitle(String productName);

  /// No description provided for @cartQuantityHintDecimal.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity in {unit} (e.g. 0.5, 1.25)'**
  String cartQuantityHintDecimal(String unit);

  /// No description provided for @cartQuantityHintWhole.
  ///
  /// In en, this message translates to:
  /// **'Enter whole quantity in {unit} (e.g. 1, 5)'**
  String cartQuantityHintWhole(String unit);

  /// No description provided for @cartCheckoutBlockedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Remove unavailable items before checkout.'**
  String get cartCheckoutBlockedUnavailable;

  /// No description provided for @cartCheckoutBlockedPriceChange.
  ///
  /// In en, this message translates to:
  /// **'Confirm updated prices before checkout.'**
  String get cartCheckoutBlockedPriceChange;

  /// No description provided for @cartReadyForNextPhase.
  ///
  /// In en, this message translates to:
  /// **'Cart saved offline (Cash checkout lands in Phase 2B-2).'**
  String get cartReadyForNextPhase;

  /// No description provided for @cartErrorQuantityPositive.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero.'**
  String get cartErrorQuantityPositive;

  /// No description provided for @cartErrorQuantityLimit.
  ///
  /// In en, this message translates to:
  /// **'Quantity exceeds the maximum allowed limit.'**
  String get cartErrorQuantityLimit;

  /// No description provided for @cartErrorOverflow.
  ///
  /// In en, this message translates to:
  /// **'Amount exceeds the supported numeric limit.'**
  String get cartErrorOverflow;

  /// No description provided for @cartErrorInactiveProduct.
  ///
  /// In en, this message translates to:
  /// **'Inactive product cannot be added or increased.'**
  String get cartErrorInactiveProduct;

  /// No description provided for @sellQuickCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Add Products'**
  String get sellQuickCatalogTitle;

  /// No description provided for @receiptDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Sale Receipt'**
  String get receiptDetailTitle;

  /// No description provided for @receiptCashierLabel.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get receiptCashierLabel;

  /// No description provided for @receiptDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get receiptDateLabel;

  /// No description provided for @receiptItemsHeading.
  ///
  /// In en, this message translates to:
  /// **'Purchased Items'**
  String get receiptItemsHeading;

  /// No description provided for @receiptNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Receipt could not be found.'**
  String get receiptNotFoundMessage;

  /// No description provided for @checkoutErrorCashPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid cash amount greater than Rs. 0.00.'**
  String get checkoutErrorCashPositive;

  /// No description provided for @inventoryOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory & Stock'**
  String get inventoryOverviewTitle;

  /// No description provided for @inventoryReceiveStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive Stock'**
  String get inventoryReceiveStockTitle;

  /// No description provided for @inventoryAdjustStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Adjustment'**
  String get inventoryAdjustStockTitle;

  /// No description provided for @inventoryMovementHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Movement History'**
  String get inventoryMovementHistoryTitle;

  /// No description provided for @inventoryLowStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Low & Out of Stock'**
  String get inventoryLowStockTitle;

  /// No description provided for @inventoryActiveSkusLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Products'**
  String get inventoryActiveSkusLabel;

  /// No description provided for @inventoryLowStockCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get inventoryLowStockCountLabel;

  /// No description provided for @inventoryOutOfStockCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get inventoryOutOfStockCountLabel;

  /// No description provided for @inventoryTotalValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock Value (Retail)'**
  String get inventoryTotalValueLabel;

  /// No description provided for @inventoryCategoryTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock by Category'**
  String get inventoryCategoryTotalsTitle;

  /// No description provided for @inventorySelectProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Product'**
  String get inventorySelectProductLabel;

  /// No description provided for @inventoryAdjustmentTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Adjustment Type'**
  String get inventoryAdjustmentTypeLabel;

  /// No description provided for @inventoryReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice / Reference (Optional)'**
  String get inventoryReferenceLabel;

  /// No description provided for @inventoryReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason / Note (Optional)'**
  String get inventoryReasonLabel;

  /// No description provided for @inventoryCurrentStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get inventoryCurrentStockLabel;

  /// No description provided for @inventoryProjectedStockLabel.
  ///
  /// In en, this message translates to:
  /// **'New Stock Balance'**
  String get inventoryProjectedStockLabel;

  /// No description provided for @inventoryTypeOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening Stock'**
  String get inventoryTypeOpening;

  /// No description provided for @inventoryTypePurchaseReceived.
  ///
  /// In en, this message translates to:
  /// **'Purchase Received'**
  String get inventoryTypePurchaseReceived;

  /// No description provided for @inventoryTypeManualIn.
  ///
  /// In en, this message translates to:
  /// **'Increase Stock'**
  String get inventoryTypeManualIn;

  /// No description provided for @inventoryTypeManualOut.
  ///
  /// In en, this message translates to:
  /// **'Reduce Stock'**
  String get inventoryTypeManualOut;

  /// No description provided for @inventoryTypeDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged Goods'**
  String get inventoryTypeDamaged;

  /// No description provided for @inventoryTypeExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired Goods'**
  String get inventoryTypeExpired;

  /// No description provided for @inventoryTypeSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get inventoryTypeSale;

  /// No description provided for @inventoryTypeReturn.
  ///
  /// In en, this message translates to:
  /// **'Sale Return'**
  String get inventoryTypeReturn;

  /// No description provided for @inventoryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryFilterAll;

  /// No description provided for @inventoryFilterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get inventoryFilterToday;

  /// No description provided for @inventoryFilterLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get inventoryFilterLast7Days;

  /// No description provided for @inventoryEmptyLowStock.
  ///
  /// In en, this message translates to:
  /// **'All active products are well stocked.'**
  String get inventoryEmptyLowStock;

  /// No description provided for @inventoryEmptyOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'No out-of-stock products.'**
  String get inventoryEmptyOutOfStock;

  /// No description provided for @inventoryEmptyMovements.
  ///
  /// In en, this message translates to:
  /// **'No stock movements recorded yet.'**
  String get inventoryEmptyMovements;

  /// No description provided for @inventorySavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Stock ledger updated successfully.'**
  String get inventorySavedMessage;

  /// No description provided for @inventoryErrorSelectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select an active product first.'**
  String get inventoryErrorSelectProduct;

  /// No description provided for @inventoryErrorInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Insufficient stock for this reduction.'**
  String get inventoryErrorInsufficientStock;

  /// No description provided for @authSplashInitializing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your shop...'**
  String get authSplashInitializing;

  /// No description provided for @authSplashErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not open local shop data'**
  String get authSplashErrorTitle;

  /// No description provided for @authSplashRetryCta.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get authSplashRetryCta;

  /// No description provided for @authOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Your Shop'**
  String get authOnboardingTitle;

  /// No description provided for @authOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Works completely offline on this counter device.'**
  String get authOnboardingSubtitle;

  /// No description provided for @authOnboardingStepIndicator.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 2'**
  String authOnboardingStepIndicator(int step);

  /// No description provided for @authOnboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Owner Account'**
  String get authOnboardingStep1Title;

  /// No description provided for @authOnboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Shop Information'**
  String get authOnboardingStep2Title;

  /// No description provided for @authOnboardingOwnerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner Full Name'**
  String get authOnboardingOwnerNameLabel;

  /// No description provided for @authOnboardingOwnerPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Create PIN (4 to 6 digits)'**
  String get authOnboardingOwnerPinLabel;

  /// No description provided for @authOnboardingConfirmPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get authOnboardingConfirmPinLabel;

  /// No description provided for @authOnboardingShopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get authOnboardingShopNameLabel;

  /// No description provided for @authOnboardingShopPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Contact Number (Optional)'**
  String get authOnboardingShopPhoneLabel;

  /// No description provided for @authOnboardingNextCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authOnboardingNextCta;

  /// No description provided for @authOnboardingBackCta.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get authOnboardingBackCta;

  /// No description provided for @authOnboardingCompleteCta.
  ///
  /// In en, this message translates to:
  /// **'Complete Setup'**
  String get authOnboardingCompleteCta;

  /// No description provided for @authValidationOwnerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the shop owner\'s name.'**
  String get authValidationOwnerNameRequired;

  /// No description provided for @authValidationPinFormat.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4 to 6 numeric digits.'**
  String get authValidationPinFormat;

  /// No description provided for @authValidationPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PIN and confirmation PIN do not match.'**
  String get authValidationPinMismatch;

  /// No description provided for @authValidationShopNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your shop name.'**
  String get authValidationShopNameRequired;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashier Sign In'**
  String get authLoginTitle;

  /// No description provided for @authLoginSelectCashier.
  ///
  /// In en, this message translates to:
  /// **'Select Cashier'**
  String get authLoginSelectCashier;

  /// No description provided for @authLoginEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get authLoginEnterPin;

  /// No description provided for @authLoginSignInCta.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authLoginSignInCta;

  /// No description provided for @authLoginNoCashiers.
  ///
  /// In en, this message translates to:
  /// **'No active staff accounts found for this shop.'**
  String get authLoginNoCashiers;

  /// No description provided for @authLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Counter Locked'**
  String get authLockTitle;

  /// No description provided for @authLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to resume billing.'**
  String get authLockSubtitle;

  /// No description provided for @authLockCartSavedNotice.
  ///
  /// In en, this message translates to:
  /// **'Unfinished cart and checkout records are saved safely.'**
  String get authLockCartSavedNotice;

  /// No description provided for @authLockUnlockCta.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get authLockUnlockCta;

  /// No description provided for @authLockSwitchCashierCta.
  ///
  /// In en, this message translates to:
  /// **'Switch Cashier'**
  String get authLockSwitchCashierCta;

  /// No description provided for @authLockSessionExpiredNotice.
  ///
  /// In en, this message translates to:
  /// **'Session is no longer valid. Please sign in again.'**
  String get authLockSessionExpiredNotice;

  /// No description provided for @authPinDotsSemantics.
  ///
  /// In en, this message translates to:
  /// **'{entered} of {max} PIN digits entered'**
  String authPinDotsSemantics(int entered, int max);

  /// No description provided for @authPinBackspaceSemantics.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get authPinBackspaceSemantics;

  /// No description provided for @authPinClearSemantics.
  ///
  /// In en, this message translates to:
  /// **'Clear PIN'**
  String get authPinClearSemantics;

  /// No description provided for @authPinDigitSemantics.
  ///
  /// In en, this message translates to:
  /// **'Digit {digit}'**
  String authPinDigitSemantics(String digit);

  /// No description provided for @authPinClearLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get authPinClearLabel;

  /// No description provided for @authRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get authRoleOwner;

  /// No description provided for @authRoleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get authRoleManager;

  /// No description provided for @authRoleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get authRoleCashier;

  /// No description provided for @authErrorInvalidPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. Please try again.'**
  String get authErrorInvalidPin;

  /// No description provided for @authErrorPinLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect attempts. Try again in {seconds}s.'**
  String authErrorPinLockedOut(int seconds);

  /// No description provided for @authErrorPinLockedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Account temporarily locked due to too many incorrect PIN attempts.'**
  String get authErrorPinLockedGeneric;

  /// No description provided for @authErrorUserInactive.
  ///
  /// In en, this message translates to:
  /// **'This account is inactive. Contact the shop owner.'**
  String get authErrorUserInactive;

  /// No description provided for @authErrorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized for this shop.'**
  String get authErrorUnauthorized;

  /// No description provided for @authErrorDuplicateUsername.
  ///
  /// In en, this message translates to:
  /// **'This owner account already exists on this device.'**
  String get authErrorDuplicateUsername;

  /// No description provided for @authErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get authErrorSessionExpired;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not complete authentication locally. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @moreManageCashiersTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Cashiers'**
  String get moreManageCashiersTitle;

  /// No description provided for @moreManageCashiersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add staff, edit roles, and reset PINs'**
  String get moreManageCashiersSubtitle;

  /// No description provided for @moreShopSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Settings'**
  String get moreShopSettingsTitle;

  /// No description provided for @moreShopSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shop name, phone, and auto-lock timeout'**
  String get moreShopSettingsSubtitle;

  /// No description provided for @moreLockCounterCta.
  ///
  /// In en, this message translates to:
  /// **'Lock Counter'**
  String get moreLockCounterCta;

  /// No description provided for @cashiersTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashier Management'**
  String get cashiersTitle;

  /// No description provided for @cashiersAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add Cashier'**
  String get cashiersAddCta;

  /// No description provided for @cashiersFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get cashiersFilterActive;

  /// No description provided for @cashiersFilterInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get cashiersFilterInactive;

  /// No description provided for @cashiersFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cashiersFilterAll;

  /// No description provided for @cashiersStatusActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get cashiersStatusActive;

  /// No description provided for @cashiersStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'INACTIVE'**
  String get cashiersStatusInactive;

  /// No description provided for @cashiersEmptyActive.
  ///
  /// In en, this message translates to:
  /// **'No active staff accounts.'**
  String get cashiersEmptyActive;

  /// No description provided for @cashiersEmptyInactive.
  ///
  /// In en, this message translates to:
  /// **'No inactive staff accounts.'**
  String get cashiersEmptyInactive;

  /// No description provided for @cashiersCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Cashier'**
  String get cashiersCreateTitle;

  /// No description provided for @cashiersEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Cashier'**
  String get cashiersEditTitle;

  /// No description provided for @cashiersResetPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Cashier PIN'**
  String get cashiersResetPinTitle;

  /// No description provided for @cashiersFieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get cashiersFieldFullName;

  /// No description provided for @cashiersFieldUsername.
  ///
  /// In en, this message translates to:
  /// **'Username or Mobile'**
  String get cashiersFieldUsername;

  /// No description provided for @cashiersFieldRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get cashiersFieldRole;

  /// No description provided for @cashiersFieldPin.
  ///
  /// In en, this message translates to:
  /// **'PIN (4 to 6 digits)'**
  String get cashiersFieldPin;

  /// No description provided for @cashiersFieldConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get cashiersFieldConfirmPin;

  /// No description provided for @cashiersFieldNewPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN (4 to 6 digits)'**
  String get cashiersFieldNewPin;

  /// No description provided for @cashiersActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get cashiersActionEdit;

  /// No description provided for @cashiersActionResetPin.
  ///
  /// In en, this message translates to:
  /// **'Reset PIN'**
  String get cashiersActionResetPin;

  /// No description provided for @cashiersActionDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get cashiersActionDeactivate;

  /// No description provided for @cashiersActionActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get cashiersActionActivate;

  /// No description provided for @cashiersDeactivateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Cashier?'**
  String get cashiersDeactivateConfirmTitle;

  /// No description provided for @cashiersDeactivateConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to sign in to this shop. Past sales records remain preserved.'**
  String cashiersDeactivateConfirmMessage(String name);

  /// No description provided for @cashiersSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cashier account created.'**
  String get cashiersSavedSuccess;

  /// No description provided for @cashiersUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cashier details updated.'**
  String get cashiersUpdatedSuccess;

  /// No description provided for @cashiersDeactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cashier deactivated for this shop.'**
  String get cashiersDeactivatedSuccess;

  /// No description provided for @cashiersActivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cashier reactivated for this shop.'**
  String get cashiersActivatedSuccess;

  /// No description provided for @cashiersPinResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cashier PIN updated.'**
  String get cashiersPinResetSuccess;

  /// No description provided for @cashiersValidationUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a username or mobile number.'**
  String get cashiersValidationUsernameRequired;

  /// No description provided for @cashiersErrorLastOwnerProtected.
  ///
  /// In en, this message translates to:
  /// **'Cannot deactivate or demote the last active shop owner.'**
  String get cashiersErrorLastOwnerProtected;

  /// No description provided for @cashiersErrorDuplicateUsername.
  ///
  /// In en, this message translates to:
  /// **'This username or mobile number is already in use.'**
  String get cashiersErrorDuplicateUsername;

  /// No description provided for @shopSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop Settings'**
  String get shopSettingsTitle;

  /// No description provided for @shopSettingsShopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopSettingsShopNameLabel;

  /// No description provided for @shopSettingsPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Contact Number (Optional)'**
  String get shopSettingsPhoneLabel;

  /// No description provided for @shopSettingsLockTimeoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-Lock After Inactivity'**
  String get shopSettingsLockTimeoutLabel;

  /// No description provided for @shopSettingsTimeout1Min.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get shopSettingsTimeout1Min;

  /// No description provided for @shopSettingsTimeout3Min.
  ///
  /// In en, this message translates to:
  /// **'3 min'**
  String get shopSettingsTimeout3Min;

  /// No description provided for @shopSettingsTimeout5Min.
  ///
  /// In en, this message translates to:
  /// **'5 min'**
  String get shopSettingsTimeout5Min;

  /// No description provided for @shopSettingsTimeout10Min.
  ///
  /// In en, this message translates to:
  /// **'10 min'**
  String get shopSettingsTimeout10Min;

  /// No description provided for @shopSettingsTimeoutNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get shopSettingsTimeoutNever;

  /// No description provided for @shopSettingsSaveCta.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get shopSettingsSaveCta;

  /// No description provided for @shopSettingsSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shop settings saved locally.'**
  String get shopSettingsSavedSuccess;

  /// No description provided for @productsLoadSampleCatalogCta.
  ///
  /// In en, this message translates to:
  /// **'Load Sample Catalog (40 items)'**
  String get productsLoadSampleCatalogCta;

  /// No description provided for @productsSampleCatalogLoaded.
  ///
  /// In en, this message translates to:
  /// **'Added {count} sample items to your shop.'**
  String productsSampleCatalogLoaded(int count);

  /// No description provided for @cartInsufficientStockBadge.
  ///
  /// In en, this message translates to:
  /// **'NOT ENOUGH STOCK'**
  String get cartInsufficientStockBadge;

  /// No description provided for @cartInsufficientStockExplanation.
  ///
  /// In en, this message translates to:
  /// **'{productName}: only {available} {unit} in stock, but {requested} {unit} in this bill. Reduce the quantity or remove the item.'**
  String cartInsufficientStockExplanation(String productName, String available, String requested, String unit);

  /// No description provided for @cartInsufficientStockUseAvailableCta.
  ///
  /// In en, this message translates to:
  /// **'Use {available} {unit}'**
  String cartInsufficientStockUseAvailableCta(String available, String unit);

  /// No description provided for @cartCheckoutBlockedInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock for some items. Reduce the quantity before payment.'**
  String get cartCheckoutBlockedInsufficientStock;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'si': return AppLocalizationsSi();
    case 'ta': return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

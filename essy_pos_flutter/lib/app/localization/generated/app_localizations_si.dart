import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Sinhala Sinhalese (`si`).
class AppLocalizationsSi extends AppLocalizations {
  AppLocalizationsSi([String locale = 'si']) : super(locale);

  @override
  String get appName => 'Essy POS';

  @override
  String get navSell => 'විකුණුම්';

  @override
  String get navProducts => 'භාණ්ඩ';

  @override
  String get navStock => 'තොග';

  @override
  String get navSales => 'බිල්පත්';

  @override
  String get navMore => 'තවත්';

  @override
  String get statusOfflineReady => 'අන්තර්ජාලය රහිතව සූදානම්';

  @override
  String get statusOnlineReady => 'සම්බන්ධයි';

  @override
  String statusPendingSync(int count) {
    return 'සමමුහුර්ත කිරීමට $count ක් ඇත';
  }

  @override
  String get statusInitializingDb => 'දේශීය වෙළඳසැල් දත්ත ගබඩාව විවෘත කරමින්…';

  @override
  String get statusStartupErrorTitle => 'දේශීය දත්ත ගබඩාව විවෘත කළ නොහැකි විය';

  @override
  String get statusRetryAction => 'නැවත උත්සාහ කරන්න';

  @override
  String get currencyPrefix => 'රු.';

  @override
  String get actionOk => 'හරි';

  @override
  String get actionSave => 'සුරකින්න';

  @override
  String get actionCancel => 'අවලංගු කරන්න';

  @override
  String get actionClose => 'වසන්න';

  @override
  String get actionEdit => 'සංස්කරණය';

  @override
  String get actionApply => 'යොදන්න';

  @override
  String get actionClearEntry => 'මකන්න';

  @override
  String get labelNone => 'නැත';

  @override
  String get themeModeTitle => 'තේමාව';

  @override
  String get themeLight => 'දීප්තිමත්';

  @override
  String get themeDark => 'අඳුරු';

  @override
  String get themeSystem => 'පද්ධතිය';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSinhala => 'සිංහල';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get placeholderBadge => 'අදියර 1 පදනම් තිරය';

  @override
  String placeholderSellSubtitle(String shopName, String deviceCode, int skuCount) {
    return 'දේශීය Drift v2 දත්ත ගබඩාව සූදානම් ($shopName • කවුන්ටරය $deviceCode • ආරම්භක භාණ්ඩ $skuCount). ඉක්මන් බිල්පත් අතුරුමුහුණත අදියර 2 හිදී එක් වේ.';
  }

  @override
  String placeholderProductsSubtitle(int skuCount, int categoryCount) {
    return 'භාණ්ඩ වගුව සහ බාර්කෝඩ් සෙවුම් දර්ශක සක්‍රියයි (කාණ්ඩ $categoryCount ක භාණ්ඩ $skuCount ක්). භාණ්ඩ කළමනාකරණය අදියර 2 හිදී එක් වේ.';
  }

  @override
  String placeholderStockSubtitle(int movementCount) {
    return 'වෙනස් කළ නොහැකි තොග ලේඛනය සක්‍රියයි (ආරම්භක තොග වාර්තා $movementCount ක් තහවුරු කර ඇත). තොග කළමනාකරණය අදියර 3 හිදී එක් වේ.';
  }

  @override
  String get placeholderSalesSubtitle => 'විකුණුම්, ගෙවීම් සහ ආපසු ගෙවීම් (v2) වගු සක්‍රියයි. විකුණුම් ඉතිහාසය අදියර 3 හිදී එක් වේ.';

  @override
  String placeholderMoreSubtitle(int cashierCount) {
    return 'වෙළඳසැල, ආරක්ෂිත PIN අයකැමි ගිණුම් ($cashierCount), භාෂා තේරීම සහ තේමා සැකසුම් සක්‍රියයි.';
  }

  @override
  String get sellHeaderTitle => 'Essy POS • ඉක්මන් බිල්පත්';

  @override
  String get sellDefaultCounter => 'කවුන්ටරය';

  @override
  String get sellSearchPlaceholder => 'භාණ්ඩයේ නම හෝ බාර්කෝඩ් සොයන්න…';

  @override
  String get sellScanBarcode => 'ස්කෑන්';

  @override
  String get sellFilterFrequent => 'නිතර විකිණෙන';

  @override
  String get sellFilterAll => 'සියලු භාණ්ඩ';

  @override
  String get sellEmptyCatalog => 'ගැළපෙන භාණ්ඩ හමු නොවීය.';

  @override
  String sellStockLeft(String quantity, String unit) {
    return '$quantity $unit ඉතිරියි';
  }

  @override
  String sellPricePerUnit(String unit) {
    return '$unit 1ක මිල';
  }

  @override
  String get sellLowStock => 'තොග අඩුයි';

  @override
  String get sellOutOfStock => 'අවසන්';

  @override
  String sellTapItemsPrompt(String cashierName) {
    return 'බිල් කිරීමට භාණ්ඩ තෝරන්න ($cashierName)';
  }

  @override
  String get sellCartTitle => 'වත්මන් බිල්පත';

  @override
  String get sellCartEmpty => 'බිල් කිරීමට ඕනෑම භාණ්ඩයක් ඔබන්න';

  @override
  String get sellClearCart => 'ඉවත් කරන්න';

  @override
  String get sellSubtotal => 'එකතුව';

  @override
  String get sellDiscount => 'වට්ටම';

  @override
  String get sellAddDiscount => '+ වට්ටමක් එක් කරන්න';

  @override
  String get sellEditDiscount => 'වට්ටම වෙනස් කරන්න';

  @override
  String get sellDiscountDialogTitle => 'බිල්පත් වට්ටම (LKR)';

  @override
  String sellDiscountMaxSubtotal(String amount) {
    return 'උපරිම එකතුව: $amount';
  }

  @override
  String get sellSetQuantity => 'ප්‍රමාණය යොදන්න';

  @override
  String get sellTotal => 'මුළු මුදල';

  @override
  String sellCheckoutCta(String amount) {
    return 'ගෙවීම $amount';
  }

  @override
  String sellViewCartCta(int count) {
    return 'බිල ($count)';
  }

  @override
  String get checkoutTitle => 'මුදල් ගෙවීම';

  @override
  String checkoutItemsCount(String cashierName, int count) {
    return '$cashierName (භාණ්ඩ $count)';
  }

  @override
  String get checkoutTotalDue => 'ගෙවිය යුතු මුළු මුදල';

  @override
  String checkoutDiscountApplied(String amount) {
    return 'වට්ටම: -$amount';
  }

  @override
  String get checkoutCashReceived => 'ලැබුණු මුදල';

  @override
  String get checkoutBalanceChange => 'ඉතිරි මුදල';

  @override
  String get checkoutShortfall => 'හිඟ මුදල';

  @override
  String checkoutInsufficientAmount(String amount) {
    return 'තවත් $amount ක් අවශ්‍යයි';
  }

  @override
  String get checkoutExactCash => 'නිවැරදි මුදල';

  @override
  String get checkoutCompleteSale => 'ගනුදෙනුව සම්පූර්ණ කරන්න';

  @override
  String get checkoutSaving => 'සුරකිමින් පවතී…';

  @override
  String get checkoutSuccessTitle => 'විකුණුම සාර්ථකව සුරැකිණි';

  @override
  String checkoutReceiptNumber(String receiptNumber) {
    return 'රිසිට් අංකය #$receiptNumber';
  }

  @override
  String get checkoutChangeToReturn => 'ආපසු දිය යුතු ඉතිරි මුදල';

  @override
  String checkoutTotalBillItems(int count) {
    return 'මුළු බිල (භාණ්ඩ $count)';
  }

  @override
  String get checkoutSyncOutboxLabel => 'සමමුහුර්ත තත්ත්වය';

  @override
  String get checkoutNextCustomer => 'ඊළඟ පාරිභෝගිකයා';

  @override
  String get scannerTitle => 'බාර්කෝඩ් ස්කෑන් කරන්න';

  @override
  String get scannerAimHint => 'ස්වයංක්‍රීයව ස්කෑන් කිරීමට බාර්කෝඩය කොටුව තුළට යොමු කරන්න';

  @override
  String get scannerFlashOn => 'විදුලි පන්දම දල්වන්න';

  @override
  String get scannerFlashOff => 'විදුලි පන්දම නිවන්න';

  @override
  String get scannerPermissionDenied => 'කැමරාවෙන් බාර්කෝඩ් ස්කෑන් කිරීමට කැමරා අවසරය අවශ්‍යයි. පහතින් බාර්කෝඩ් අංකය ඇතුළත් කළ හැක.';

  @override
  String get scannerGrantPermission => 'කැමරාවට ඉඩ දෙන්න';

  @override
  String get scannerNoCameraAvailable => 'මෙම උපාංගයේ කැමරාවක් හමු නොවීය. පහතින් බාර්කෝඩ් අංකය ඇතුළත් කරන්න.';

  @override
  String get scannerCameraError => 'කැමරාව ආරම්භ කළ නොහැකි විය. පහතින් බාර්කෝඩ් අංකය ඇතුළත් කරන්න.';

  @override
  String get scannerManualLabel => 'හෝ බාර්කෝඩ් අංකය ටයිප් කරන්න';

  @override
  String get scannerSubmitCode => 'එක් කරන්න';

  @override
  String get scannerUnknownTitle => 'බාර්කෝඩය හමු නොවීය';

  @override
  String scannerUnknownMessage(String barcode) {
    return '$barcode බාර්කෝඩයට අදාළ භාණ්ඩයක් නැත. නව භාණ්ඩයක් ලෙස එක් කරන්නද?';
  }

  @override
  String get scannerCreateProductCta => 'භාණ්ඩය එක් කරන්න';

  @override
  String get scannerSaveAndAdd => 'සුරකින්න සහ බිලට දමන්න';

  @override
  String productsHeaderTitle(int count) {
    return 'භාණ්ඩ ($count)';
  }

  @override
  String get productsNewCta => '+ නව භාණ්ඩයක්';

  @override
  String get productsEditTitle => 'භාණ්ඩය සංස්කරණය';

  @override
  String get productsSearchPlaceholder => 'නම හෝ බාර්කෝඩ් මගින් සොයන්න…';

  @override
  String get productsShowInactive => 'අක්‍රිය භාණ්ඩ පෙන්වන්න';

  @override
  String get productsStatusInactive => 'අක්‍රියයි';

  @override
  String get productsDeactivate => 'අක්‍රිය කරන්න';

  @override
  String get productsActivate => 'සක්‍රිය කරන්න';

  @override
  String get productsFieldName => 'භාණ්ඩයේ නම';

  @override
  String get productsFieldBarcode => 'බාර්කෝඩ් (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get productsFieldSellingPrice => 'විකුණුම් මිල (LKR)';

  @override
  String get productsFieldCostPrice => 'ගැනුම් මිල (LKR)';

  @override
  String get productsFieldOpeningStock => 'ආරම්භක තොගය';

  @override
  String get productsFieldMinStock => 'අවම තොග සීමාව';

  @override
  String get productsFieldCategory => 'කාණ්ඩය';

  @override
  String productsRowSubtitle(String barcode, String quantity, String unit) {
    return 'බාර්කෝඩ්: $barcode • තොගය: $quantity $unit';
  }

  @override
  String get productsRbacReadonlyNotice => 'අයකැමි ප්‍රකාරය: භාණ්ඩ බැලීමට පමණි. වෙනස් කිරීමට හිමිකරු හෝ කළමනාකරු ගිණුමට මාරු වන්න.';

  @override
  String stockHeaderTitle(int count) {
    return 'තොග ලේඛනය (අවවාද $count)';
  }

  @override
  String get stockLowWarningsTitle => 'අඩු හෝ අවසන් වූ තොග අවවාද';

  @override
  String stockRemainingLabel(String quantity, String unit) {
    return 'ඉතිරි තොගය: $quantity $unit';
  }

  @override
  String get stockPurchaseCta => '+ තොග ගැනීම';

  @override
  String get stockRecentMovements => 'මෑත තොග වෙනස්වීම්';

  @override
  String stockBalanceShort(String balance) {
    return 'ශේෂය: $balance';
  }

  @override
  String stockPurchaseDialogTitle(String productName) {
    return 'තොග එක් කිරීම: $productName';
  }

  @override
  String stockQuantityUnitLabel(String unit) {
    return 'ප්‍රමාණය ($unit)';
  }

  @override
  String get stockSaveLedgerCta => 'තොගය සුරකින්න';

  @override
  String get salesHeaderTitle => 'අද දින සහ විකුණුම් ඉතිහාසය';

  @override
  String get salesTodayNetRevenue => 'අද ශුද්ධ විකුණුම්';

  @override
  String salesTodayRefunds(String amount) {
    return 'ආපසු ගෙවීම්: $amount';
  }

  @override
  String get salesTodayTransactions => 'ගනුදෙනු ගණන';

  @override
  String salesBillsCount(int count) {
    return 'බිල් $count';
  }

  @override
  String get salesSearchPlaceholder => 'රිසිට් අංකය සොයන්න (උදා: C1-)…';

  @override
  String get salesEmptyMessage => 'ගැළපෙන විකුණුම් වාර්තා හමු නොවීය.';

  @override
  String get salesRefundCta => 'ආපසු ගෙවීම';

  @override
  String get salesRefundedBadge => 'ආපසු ගෙවා ඇත';

  @override
  String get salesPartialRefundBadge => 'කොටසක් ආපසු ගෙවා ඇත';

  @override
  String refundDialogTitle(String saleNumber) {
    return 'ආපසු ගෙවීම $saleNumber';
  }

  @override
  String get refundReasonLabel => 'හේතුව (අනිවාර්යයි)';

  @override
  String get refundReturnToStock => 'භාණ්ඩ නැවත විකුණන තොගයට එක් කරන්න';

  @override
  String refundRemainingQty(String soldQty, String refundableQty, String unit) {
    return 'විකිණූ: $soldQty • ආපසු ගත හැකි: $refundableQty $unit';
  }

  @override
  String get refundFullButton => 'සම්පූර්ණ ආපසු ගෙවීම';

  @override
  String get refundConfirmCta => 'ආපසු ගෙවීම තහවුරු කරන්න';

  @override
  String get moreHeaderTitle => 'වෙළඳසැල, අයකැමි සහ සැකසුම්';

  @override
  String get moreOutboxTitle => 'දත්ත ආරක්ෂාව සහ සමමුහුර්තකරණය';

  @override
  String moreOutboxDescription(int count) {
    return 'යැවීමට ඇති සමමුහුර්ත වාර්තා: $count (උපාංගය තුළ ආරක්ෂිතව සුරැකී ඇත).';
  }

  @override
  String get moreTimezoneCurrencyMeta => 'වේලා කලාපය: Asia/Colombo • මුදල්: LKR';

  @override
  String get moreLanguageTitle => 'භාෂාව / Display Language / மொழி';

  @override
  String get moreCashierSwitchTitle => 'සක්‍රිය අයකැමි සහ ඉක්මන් PIN මාරුව';

  @override
  String moreRoleLabel(String role) {
    return 'තනතුර: $role';
  }

  @override
  String get moreActiveBadge => 'සක්‍රියයි';

  @override
  String get moreSwitchCta => 'මාරු වන්න';

  @override
  String morePinDialogTitle(String cashierName) {
    return '$cashierName සඳහා PIN අංකය';
  }

  @override
  String get morePinFieldLabel => 'PIN අංකය';

  @override
  String get moreVerifyPinCta => 'තහවුරු කරන්න';

  @override
  String get settingsTitle => 'සැකසුම්';

  @override
  String get backupRestoreTitle => 'දත්ත උපස්ථ කිරීම සහ ප්‍රතිසාධනය (Backup)';

  @override
  String get backupRestoreDescription => 'වෙළඳසැලේ භාණ්ඩ, විකුණුම්, ආපසු ගෙවීම්, තොග සහ කාර්ය මණ්ඩල වාර්තා ගොනුවකට සුරකින්න හෝ නැවත ලබාගන්න.';

  @override
  String get backupSecurityWarning => 'උපස්ථ ගොනුවල සංවේදී වෙළඳසැල් සහ කාර්ය මණ්ඩල දත්ත අඩංගු වේ. හැකි සෑම විටම මුරපද සංකේතනය සක්‍රීය කර ආරක්ෂිත ස්ථානයක තබාගන්න. ප්‍රතිසාධනය කිරීමෙන් මෙම උපාංගයේ සියලුම දත්ත ප්‍රතිස්ථාපනය වේ.';

  @override
  String get backupCreateAction => 'උපස්ථයක් සාදන්න';

  @override
  String get backupRestoreAction => 'උපස්ථය ප්‍රතිසාධනය';

  @override
  String get backupWorking => 'දත්ත සකසමින් පවතී…';

  @override
  String get backupExportSuccess => 'උපස්ථ ගොනුව සාර්ථකව සුරැකිණි.';

  @override
  String get backupExportError => 'උපස්ථය සුරැකීමට නොහැකි විය. ඉඩකඩ පරීක්ෂා කරන්න.';

  @override
  String get backupInvalidError => 'උපස්ථ ගොනුව වලංගු නොවේ. කිසිදු දත්තයක් වෙනස් නොවීය.';

  @override
  String get backupRestoreSuccess => 'දත්ත සාර්ථකව ප්‍රතිසාධනය කරන ලදී.';

  @override
  String get backupRestoreError => 'ප්‍රතිසාධනය අසාර්ථක විය. පැවති දත්ත ආරක්ෂිතයි.';

  @override
  String get backupRestoreConfirmationTitle => 'ප්‍රතිසාධනය තහවුරු කරන්න';

  @override
  String backupRestoreConfirmationMessage(String shopName, int recordCount, String createdAt) {
    return 'වෙළඳසැල: $shopName\nවාර්තා ගණන: $recordCount\nදිනය: $createdAt\n\nමෙමගින් දැනට උපාංගයේ ඇති සියලුම වාර්තා ප්‍රතිස්ථාපනය වේ. ඉදිරියට යාමට තහවුරු කරන්න.';
  }

  @override
  String get backupRestoreConfirm => 'දත්ත ප්‍රතිස්ථාපනය කරන්න';

  @override
  String get backupCancel => 'අවලංගු කරන්න';

  @override
  String get errorOwnerPermissionRequired => 'උපස්ථ කිරීම සහ ප්‍රතිසාධනය සඳහා හිමිකරු (Owner) අවසරය අවශ්‍ය වේ.';

  @override
  String get productsSearchModeAuto => 'ස්වයං';

  @override
  String get productsSearchModeName => 'නම';

  @override
  String get productsSearchModeBarcode => 'බාර්කෝඩ්';

  @override
  String get productsSearchModeSku => 'SKU';

  @override
  String get productsFilterActive => 'සක්‍රිය';

  @override
  String get productsFilterInactive => 'අක්‍රිය';

  @override
  String get productsFilterAll => 'සියල්ල';

  @override
  String get productsCategoriesCta => 'කාණ්ඩ';

  @override
  String get productsEmptyTitle => 'ගැළපෙන භාණ්ඩ නොමැත';

  @override
  String get productsEmptySubtitle => 'සෙවුම හෝ කාණ්ඩය වෙනස් කරන්න, නැතහොත් නව භාණ්ඩයක් එක් කරන්න.';

  @override
  String get productsLoadMore => 'තව පෙන්වන්න';

  @override
  String get productsCreateTitle => 'නව භාණ්ඩයක්';

  @override
  String get productsDetailTitle => 'භාණ්ඩ විස්තර';

  @override
  String get productsFieldSku => 'SKU කේතය (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get productsFieldUnit => 'මිනුම් ඒකකය';

  @override
  String get productsSellingPriceLabel => 'විකුණුම් මිල';

  @override
  String get productsCostPriceLabel => 'ගැනුම් මිල';

  @override
  String get productsUnitProfitLabel => 'ඒකක ලාභය';

  @override
  String get productsCurrentStockLabel => 'වත්මන් තොගය';

  @override
  String get productsMinStockLabel => 'අවම තොග සීමාව';

  @override
  String get productsCreatedLabel => 'සාදන ලද්දේ';

  @override
  String get productsUpdatedLabel => 'අවසන් යාවත්කාලීනය';

  @override
  String get productsInactiveCategoryBadge => 'අක්‍රිය කාණ්ඩයකි';

  @override
  String get productsDeactivateConfirmTitle => 'භාණ්ඩය අක්‍රිය කරන්නද?';

  @override
  String productsDeactivateConfirmMessage(String productName) {
    return '$productName සක්‍රිය බිල්පත් වලින් ඉවත් වේ. පැරණි විකුණුම් සහ තොග වාර්තා ආරක්ෂිතව පවතී.';
  }

  @override
  String get productsSavedSuccess => 'භාණ්ඩය සාර්ථකව සුරැකිණි.';

  @override
  String get productsUpdatedSuccess => 'භාණ්ඩය යාවත්කාලීන කරන ලදී.';

  @override
  String get productsDeactivateSuccess => 'භාණ්ඩය අක්‍රිය කරන ලදී.';

  @override
  String get productsActivateSuccess => 'භාණ්ඩය නැවත සක්‍රිය කරන ලදී.';

  @override
  String get productsNotFoundMessage => 'භාණ්ඩය සොයාගත නොහැකි විය.';

  @override
  String get categoriesHeaderTitle => 'භාණ්ඩ කාණ්ඩ';

  @override
  String get categoriesNewCta => '+ නව කාණ්ඩයක්';

  @override
  String get categoriesCreateTitle => 'නව කාණ්ඩයක්';

  @override
  String get categoriesEditTitle => 'කාණ්ඩය සංස්කරණය';

  @override
  String get categoriesFieldName => 'කාණ්ඩයේ නම';

  @override
  String get categoriesFieldSortOrder => 'අනුපිළිවෙල අංකය';

  @override
  String categoriesProductCount(int active, int total) {
    return 'සක්‍රිය $active / මුළු භාණ්ඩ $total';
  }

  @override
  String get categoriesDeleteCta => 'මකන්න';

  @override
  String get categoriesDeleteBlockedHasProducts => 'භාණ්ඩ ඇති කාණ්ඩයක් මැකිය නොහැක. එය අක්‍රිය කරන්න හෝ භාණ්ඩ වෙනත් කාණ්ඩයකට මාරු කරන්න.';

  @override
  String get categoriesEmptyMessage => 'තවම කාණ්ඩ කිසිවක් සාදා නැත.';

  @override
  String get categoriesSavedSuccess => 'කාණ්ඩය සාර්ථකව සුරැකිණි.';

  @override
  String get categoriesUpdatedSuccess => 'කාණ්ඩය යාවත්කාලීන කරන ලදී.';

  @override
  String get categoriesDeletedSuccess => 'හිස් කාණ්ඩය මකා දමන ලදී.';

  @override
  String get categoriesStatusInactive => 'අක්‍රියයි';

  @override
  String get validationNameRequired => 'නම අනිවාර්ය වේ.';

  @override
  String get validationNameTooShort => 'නම අවම වශයෙන් අකුරු 2ක් විය යුතුය.';

  @override
  String get validationInvalidSku => 'SKU කේතය අකුරු, ඉලක්කම් හෝ ඉරි 2–32ක් විය යුතුය.';

  @override
  String get validationInvalidBarcode => 'බාර්කෝඩ් අංකය හිස්තැන් නොමැතිව අකුරු 3–64ක් විය යුතුය.';

  @override
  String get validationSellingPriceInvalid => 'රු. 0.00 ට වැඩි වලංගු විකුණුම් මිලක් ඇතුළත් කරන්න.';

  @override
  String get validationCostPriceInvalid => 'වලංගු ගැනුම් මිලක් ඇතුළත් කරන්න.';

  @override
  String get validationOpeningStockInvalid => 'වලංගු ආරම්භක තොග ප්‍රමාණයක් ඇතුළත් කරන්න.';

  @override
  String get validationMinStockInvalid => 'වලංගු අවම තොග සීමාවක් ඇතුළත් කරන්න.';

  @override
  String get validationDecimalNotAllowed => 'මෙම ඒකකය සඳහා පූර්ණ සංඛ්‍යා පමණක් භාවිතා කරන්න.';

  @override
  String get validationDuplicateBarcode => 'මෙම බාර්කෝඩ් අංකය දැනටමත් වෙනත් භාණ්ඩයකට යොදා ඇත.';

  @override
  String get validationDuplicateSku => 'මෙම SKU කේතය දැනටමත් වෙනත් භාණ්ඩයකට යොදා ඇත.';

  @override
  String get validationCategoryInactive => 'තෝරාගත් කාණ්ඩය අක්‍රියයි. සක්‍රිය කාණ්ඩයක් තෝරන්න.';

  @override
  String get validationDuplicateCategory => 'මෙම නමින් කාණ්ඩයක් දැනටමත් පවතී.';

  @override
  String cartItemCountLabel(int count) {
    return 'භාණ්ඩ $count';
  }

  @override
  String cartTotalQuantityLabel(String quantity) {
    return 'මුළු ප්‍රමාණය: $quantity';
  }

  @override
  String get cartUnavailableBadge => 'ලබාගත නොහැක';

  @override
  String get cartUnavailableExplanation => 'මෙම භාණ්ඩය අක්‍රිය කර ඇති බැවින් විකිණිය නොහැක. ගෙවීමට පෙර මෙය ඉවත් කරන්න.';

  @override
  String cartPriceChangedBanner(String oldPrice, String newPrice) {
    return 'මිල වෙනස් වී ඇත: $oldPrice → $newPrice';
  }

  @override
  String get cartConfirmNewPriceCta => 'නව මිල යොදන්න';

  @override
  String get cartRemoveItemCta => 'ඉවත් කරන්න';

  @override
  String get cartClearConfirmTitle => 'සම්පූර්ණ බිල මකන්නද?';

  @override
  String cartClearConfirmMessage(int count) {
    return 'වත්මන් බිලෙහි ඇති භාණ්ඩ $count ම ඉවත් කරන්නද?';
  }

  @override
  String get cartClearConfirmAction => 'බිල මකන්න';

  @override
  String cartSetQuantityTitle(String productName) {
    return 'ප්‍රමාණය: $productName';
  }

  @override
  String cartQuantityHintDecimal(String unit) {
    return '$unit ප්‍රමාණය ඇතුළත් කරන්න (උදා: 0.5, 1.25)';
  }

  @override
  String cartQuantityHintWhole(String unit) {
    return '$unit පූර්ණ සංඛ්‍යාවක් ඇතුළත් කරන්න (උදා: 1, 5)';
  }

  @override
  String get cartCheckoutBlockedUnavailable => 'ගෙවීමට පෙර ලබාගත නොහැකි භාණ්ඩ ඉවත් කරන්න.';

  @override
  String get cartCheckoutBlockedPriceChange => 'ගෙවීමට පෙර වෙනස් වූ මිල ගණන් තහවුරු කරන්න.';

  @override
  String get cartReadyForNextPhase => 'බිල ආරක්ෂිතව සුරැකී ඇත (මුදල් ගෙවීම අදියර 2B-2 හිදී එක් වේ).';

  @override
  String get cartErrorQuantityPositive => 'ප්‍රමාණය බිංදුවට වඩා වැඩි විය යුතුය.';

  @override
  String get cartErrorQuantityLimit => 'ප්‍රමාණය උපරිම සීමාව ඉක්මවා ඇත.';

  @override
  String get cartErrorOverflow => 'මුදල උපරිම ගණනය කිරීමේ සීමාව ඉක්මවා ඇත.';

  @override
  String get cartErrorInactiveProduct => 'අක්‍රිය භාණ්ඩ බිලට එක් කළ නොහැක.';

  @override
  String get sellQuickCatalogTitle => 'ඉක්මනින් භාණ්ඩ එක් කරන්න';

  @override
  String get receiptDetailTitle => 'විකුණුම් රිසිට්පත';

  @override
  String get receiptCashierLabel => 'අයකැමි';

  @override
  String get receiptDateLabel => 'දිනය සහ වේලාව';

  @override
  String get receiptItemsHeading => 'මිලදී ගත් භාණ්ඩ';

  @override
  String get receiptNotFoundMessage => 'රිසිට්පත සොයාගත නොහැකි විය.';

  @override
  String get checkoutErrorCashPositive => 'රු. 0.00 ට වැඩි වලංගු මුදල් ප්‍රමාණයක් ඇතුළත් කරන්න.';

  @override
  String get inventoryOverviewTitle => 'තොග සහ ඉන්වෙන්ටරි';

  @override
  String get inventoryReceiveStockTitle => 'තොග ලබා ගැනීම';

  @override
  String get inventoryAdjustStockTitle => 'තොග සැකසීම';

  @override
  String get inventoryMovementHistoryTitle => 'තොග චලන ඉතිහාසය';

  @override
  String get inventoryLowStockTitle => 'අඩු සහ අවසන් තොග';

  @override
  String get inventoryActiveSkusLabel => 'සක්‍රිය භාණ්ඩ';

  @override
  String get inventoryLowStockCountLabel => 'අඩු තොග';

  @override
  String get inventoryOutOfStockCountLabel => 'තොග අවසන්';

  @override
  String get inventoryTotalValueLabel => 'තොග වටිනාකම';

  @override
  String get inventoryCategoryTotalsTitle => 'වර්ග අනුව තොග';

  @override
  String get inventorySelectProductLabel => 'භාණ්ඩය තෝරන්න';

  @override
  String get inventoryAdjustmentTypeLabel => 'සැකසුම් වර්ගය';

  @override
  String get inventoryReferenceLabel => 'බිල්පත් අංකය (විකල්ප)';

  @override
  String get inventoryReasonLabel => 'හේතුව / සටහන (විකල්ප)';

  @override
  String get inventoryCurrentStockLabel => 'වත්මන් තොගය';

  @override
  String get inventoryProjectedStockLabel => 'නව තොග ශේෂය';

  @override
  String get inventoryTypeOpening => 'ආරම්භක තොගය';

  @override
  String get inventoryTypePurchaseReceived => 'තොග ලැබීම';

  @override
  String get inventoryTypeManualIn => 'තොග වැඩි කිරීම';

  @override
  String get inventoryTypeManualOut => 'තොග අඩු කිරීම';

  @override
  String get inventoryTypeDamaged => 'හානි වූ භාණ්ඩ';

  @override
  String get inventoryTypeExpired => 'කල් ඉකුත් වූ භාණ්ඩ';

  @override
  String get inventoryTypeSale => 'විකුණුම්';

  @override
  String get inventoryTypeReturn => 'ආපසු ලැබුණු';

  @override
  String get inventoryFilterAll => 'සියල්ල';

  @override
  String get inventoryFilterToday => 'අද';

  @override
  String get inventoryFilterLast7Days => 'දින 7';

  @override
  String get inventoryEmptyLowStock => 'සියලු භාණ්ඩ ප්‍රමාණවත් තොග ඇත.';

  @override
  String get inventoryEmptyOutOfStock => 'තොග අවසන් භාණ්ඩ නොමැත.';

  @override
  String get inventoryEmptyMovements => 'තොග චලන තවම නොමැත.';

  @override
  String get inventorySavedMessage => 'තොග ලෙජරය සාර්ථකව යාවත්කාලීන විය.';

  @override
  String get inventoryErrorSelectProduct => 'පළමුව සක්‍රිය භාණ්ඩයක් තෝරන්න.';

  @override
  String get inventoryErrorInsufficientStock => 'මෙම අඩු කිරීමට ප්‍රමාණවත් තොග නොමැත.';

  @override
  String get authSplashInitializing => 'ඔබේ වෙළඳසැල සූදානම් කරමින්...';

  @override
  String get authSplashErrorTitle => 'වෙළඳසැල් දත්ත විවෘත කිරීමට නොහැකි විය';

  @override
  String get authSplashRetryCta => 'නැවත උත්සාහ කරන්න';

  @override
  String get authOnboardingTitle => 'වෙළඳසැල සකසන්න';

  @override
  String get authOnboardingSubtitle => 'අන්තර්ජාලය නොමැතිව සම්පූර්ණයෙන්ම ක්‍රියා කරයි.';

  @override
  String authOnboardingStepIndicator(int step) {
    return 'පියවර $step / 2';
  }

  @override
  String get authOnboardingStep1Title => 'හිමිකරු ගිණුම';

  @override
  String get authOnboardingStep2Title => 'වෙළඳසැල් තොරතුරු';

  @override
  String get authOnboardingOwnerNameLabel => 'හිමිකරුගේ සම්පූර්ණ නම';

  @override
  String get authOnboardingOwnerPinLabel => 'PIN අංකය සාදන්න (ඉලක්කම් 4 - 6)';

  @override
  String get authOnboardingConfirmPinLabel => 'PIN අංකය තහවුරු කරන්න';

  @override
  String get authOnboardingShopNameLabel => 'වෙළඳසැලේ නම';

  @override
  String get authOnboardingShopPhoneLabel => 'දුරකථන අංකය (විකල්ප)';

  @override
  String get authOnboardingNextCta => 'ඉදිරියට';

  @override
  String get authOnboardingBackCta => 'ආපසු';

  @override
  String get authOnboardingCompleteCta => 'සැකසුම අවසන් කරන්න';

  @override
  String get authValidationOwnerNameRequired => 'වෙළඳසැල් හිමිකරුගේ නම ඇතුළත් කරන්න.';

  @override
  String get authValidationPinFormat => 'PIN අංකය ඉලක්කම් 4 සිට 6 දක්වා විය යුතුය.';

  @override
  String get authValidationPinMismatch => 'PIN අංක දෙක නොගැලපේ.';

  @override
  String get authValidationShopNameRequired => 'වෙළඳසැලේ නම ඇතුළත් කරන්න.';

  @override
  String get authLoginTitle => 'මුදල් අයකැමි පිවිසුම';

  @override
  String get authLoginSelectCashier => 'අයකැමි තෝරන්න';

  @override
  String get authLoginEnterPin => 'PIN අංකය ඇතුළත් කරන්න';

  @override
  String get authLoginSignInCta => 'පිවිසෙන්න';

  @override
  String get authLoginNoCashiers => 'සක්‍රිය ගිණුම් කිසිවක් හමු නොවීය.';

  @override
  String get authLockTitle => 'කවුන්ටරය අගුළු දමා ඇත';

  @override
  String get authLockSubtitle => 'බිල්පත් නැවත ආරම්භ කිරීමට PIN ඇතුළත් කරන්න.';

  @override
  String get authLockCartSavedNotice => 'අවසන් නොකළ කූඩය ආරක්ෂිතව සුරැකී ඇත.';

  @override
  String get authLockUnlockCta => 'අගුළු අරින්න';

  @override
  String get authLockSwitchCashierCta => 'අයකැමි මාරු කරන්න';

  @override
  String get authLockSessionExpiredNotice => 'සැසිය වලංගු නොවේ. කරුණාකර නැවත පිවිසෙන්න.';

  @override
  String authPinDotsSemantics(int entered, int max) {
    return 'PIN ඉලක්කම් $max න් $entered ක් ඇතුළත් කර ඇත';
  }

  @override
  String get authPinBackspaceSemantics => 'අවසාන ඉලක්කම මකන්න';

  @override
  String get authPinClearSemantics => 'PIN හිස් කරන්න';

  @override
  String authPinDigitSemantics(String digit) {
    return 'ඉලක්කම $digit';
  }

  @override
  String get authPinClearLabel => 'හිස්';

  @override
  String get authRoleOwner => 'හිමිකරු';

  @override
  String get authRoleManager => 'කළමනාකරු';

  @override
  String get authRoleCashier => 'අයකැමි';

  @override
  String get authErrorInvalidPin => 'වැරදි PIN අංකයකි. නැවත උත්සාහ කරන්න.';

  @override
  String authErrorPinLockedOut(int seconds) {
    return 'වැරදි උත්සාහයන් වැඩියි. තත්පර $seconds කින් නැවත උත්සාහ කරන්න.';
  }

  @override
  String get authErrorPinLockedGeneric => 'වැරදි PIN උත්සාහයන් හේතුවෙන් ගිණුම තාවකාලිකව අගුළු දමා ඇත.';

  @override
  String get authErrorUserInactive => 'මෙම ගිණුම අක්‍රියයි. වෙළඳසැල් හිමිකරු අමතන්න.';

  @override
  String get authErrorUnauthorized => 'මෙම වෙළඳසැල සඳහා ඔබට අවසර නැත.';

  @override
  String get authErrorDuplicateUsername => 'මෙම හිමිකරු ගිණුම දැනටමත් පවතී.';

  @override
  String get authErrorSessionExpired => 'සැසිය කල් ඉකුත් වී ඇත. නැවත පිවිසෙන්න.';

  @override
  String get authErrorGeneric => 'පිවිසුම සම්පූර්ණ කිරීමට නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get moreManageCashiersTitle => 'අයකැමි කළමනාකරණය';

  @override
  String get moreManageCashiersSubtitle => 'සේවකයන් එක් කරන්න, භූමිකා සහ PIN සකසන්න';

  @override
  String get moreShopSettingsTitle => 'වෙළඳසැල් සැකසුම්';

  @override
  String get moreShopSettingsSubtitle => 'වෙළඳසැලේ නම, දුරකථන අංකය සහ ස්වයං-අගුළු කාලය';

  @override
  String get moreLockCounterCta => 'කවුන්ටරය අගුළු දමන්න';

  @override
  String get cashiersTitle => 'අයකැමි කළමනාකරණය';

  @override
  String get cashiersAddCta => 'අයකැමි එක් කරන්න';

  @override
  String get cashiersFilterActive => 'සක්‍රිය';

  @override
  String get cashiersFilterInactive => 'අක්‍රිය';

  @override
  String get cashiersFilterAll => 'සියල්ල';

  @override
  String get cashiersStatusActive => 'සක්‍රිය';

  @override
  String get cashiersStatusInactive => 'අක්‍රිය';

  @override
  String get cashiersEmptyActive => 'සක්‍රිය අයකැමි ගිණුම් නොමැත.';

  @override
  String get cashiersEmptyInactive => 'අක්‍රිය අයකැමි ගිණුම් නොමැත.';

  @override
  String get cashiersCreateTitle => 'නව අයකැමි';

  @override
  String get cashiersEditTitle => 'අයකැමි සංස්කරණය';

  @override
  String get cashiersResetPinTitle => 'PIN අංකය වෙනස් කරන්න';

  @override
  String get cashiersFieldFullName => 'සම්පූර්ණ නම';

  @override
  String get cashiersFieldUsername => 'පරිශීලක නම හෝ දුරකථන අංකය';

  @override
  String get cashiersFieldRole => 'භූමිකාව';

  @override
  String get cashiersFieldPin => 'PIN අංකය (ඉලක්කම් 4 - 6)';

  @override
  String get cashiersFieldConfirmPin => 'PIN අංකය තහවුරු කරන්න';

  @override
  String get cashiersFieldNewPin => 'නව PIN අංකය (ඉලක්කම් 4 - 6)';

  @override
  String get cashiersActionEdit => 'සංස්කරණය';

  @override
  String get cashiersActionResetPin => 'PIN වෙනස් කරන්න';

  @override
  String get cashiersActionDeactivate => 'අක්‍රිය කරන්න';

  @override
  String get cashiersActionActivate => 'සක්‍රිය කරන්න';

  @override
  String get cashiersDeactivateConfirmTitle => 'අයකැමි අක්‍රිය කරන්නද?';

  @override
  String cashiersDeactivateConfirmMessage(String name) {
    return '$name හට මෙම වෙළඳසැලට පිවිසිය නොහැකි වේ. පෙර විකුණුම් වාර්තා සුරැකී පවතී.';
  }

  @override
  String get cashiersSavedSuccess => 'අයකැමි ගිණුම සාදන ලදී.';

  @override
  String get cashiersUpdatedSuccess => 'අයකැමි තොරතුරු යාවත්කාලීන විය.';

  @override
  String get cashiersDeactivatedSuccess => 'අයකැමි මෙම වෙළඳසැල සඳහා අක්‍රිය විය.';

  @override
  String get cashiersActivatedSuccess => 'අයකැමි නැවත සක්‍රිය විය.';

  @override
  String get cashiersPinResetSuccess => 'අයකැමි PIN අංකය යාවත්කාලීන විය.';

  @override
  String get cashiersValidationUsernameRequired => 'පරිශීලක නම හෝ දුරකථන අංකය ඇතුළත් කරන්න.';

  @override
  String get cashiersErrorLastOwnerProtected => 'අවසන් සක්‍රිය හිමිකරු අක්‍රිය කිරීමට හෝ පහත හෙළීමට නොහැක.';

  @override
  String get cashiersErrorDuplicateUsername => 'මෙම පරිශීලක නම දැනටමත් භාවිතයේ ඇත.';

  @override
  String get shopSettingsTitle => 'වෙළඳසැල් සැකසුම්';

  @override
  String get shopSettingsShopNameLabel => 'වෙළඳසැලේ නම';

  @override
  String get shopSettingsPhoneLabel => 'දුරකථන අංකය (විකල්ප)';

  @override
  String get shopSettingsLockTimeoutLabel => 'ස්වයං-අගුළු කාලය';

  @override
  String get shopSettingsTimeout1Min => 'මිනි. 1';

  @override
  String get shopSettingsTimeout3Min => 'මිනි. 3';

  @override
  String get shopSettingsTimeout5Min => 'මිනි. 5';

  @override
  String get shopSettingsTimeout10Min => 'මිනි. 10';

  @override
  String get shopSettingsTimeoutNever => 'නැත';

  @override
  String get shopSettingsSaveCta => 'සැකසුම් සුරකින්න';

  @override
  String get shopSettingsSavedSuccess => 'වෙළඳසැල් සැකසුම් සුරැකිණි.';

  @override
  String get productsLoadSampleCatalogCta => 'නියැදි භාණ්ඩ 40ක් එක් කරන්න';

  @override
  String productsSampleCatalogLoaded(int count) {
    return 'නියැදි භාණ්ඩ $countක් ඔබේ වෙළඳසැලට එක් කරන ලදී.';
  }

  @override
  String get cartInsufficientStockBadge => 'තොගය ප්‍රමාණවත් නැත';

  @override
  String cartInsufficientStockExplanation(String productName, String available, String requested, String unit) {
    return '$productName: තොගයේ ඇත්තේ $available $unit පමණි, නමුත් මෙම බිලේ $requested $unit ඇත. ප්‍රමාණය අඩු කරන්න හෝ භාණ්ඩය ඉවත් කරන්න.';
  }

  @override
  String cartInsufficientStockUseAvailableCta(String available, String unit) {
    return '$available $unit භාවිතා කරන්න';
  }

  @override
  String get cartCheckoutBlockedInsufficientStock => 'සමහර භාණ්ඩ සඳහා තොගය ප්‍රමාණවත් නැත. ගෙවීමට පෙර ප්‍රමාණය අඩු කරන්න.';
}

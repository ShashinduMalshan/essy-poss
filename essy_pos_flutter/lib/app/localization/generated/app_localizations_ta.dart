import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'Essy POS';

  @override
  String get navSell => 'விற்பனை';

  @override
  String get navProducts => 'பொருட்கள்';

  @override
  String get navStock => 'இருப்பு';

  @override
  String get navSales => 'பில்கள்';

  @override
  String get navMore => 'மேலும்';

  @override
  String get statusOfflineReady => 'ஆஃப்லைன் தயார்';

  @override
  String get statusOnlineReady => 'ஆன்லைன்';

  @override
  String statusPendingSync(int count) {
    return '$count ஒத்திசைக்க நிலுவை';
  }

  @override
  String get statusInitializingDb => 'உள்ளூர் கடை தரவுத்தளம் திறக்கப்படுகிறது…';

  @override
  String get statusStartupErrorTitle => 'உள்ளூர் தரவுத்தளத்தைத் திறக்க முடியவில்லை';

  @override
  String get statusRetryAction => 'மீண்டும் முயற்சி';

  @override
  String get currencyPrefix => 'ரூ.';

  @override
  String get actionOk => 'சரி';

  @override
  String get actionSave => 'சேமி';

  @override
  String get actionCancel => 'ரத்து';

  @override
  String get actionClose => 'மூடு';

  @override
  String get actionEdit => 'திருத்து';

  @override
  String get actionApply => 'பயன்படுத்து';

  @override
  String get actionClearEntry => 'அழி';

  @override
  String get labelNone => 'இல்லை';

  @override
  String get themeModeTitle => 'தோற்றம்';

  @override
  String get themeLight => 'வெளிச்சம்';

  @override
  String get themeDark => 'இருள்';

  @override
  String get themeSystem => 'கணினி';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSinhala => 'සිංහල';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get placeholderBadge => 'கட்டம் 1 அடிப்படைத் திரை';

  @override
  String placeholderSellSubtitle(String shopName, String deviceCode, int skuCount) {
    return 'ஆஃப்லைன் Drift v2 தரவுத்தளம் தயார் ($shopName • கவுண்டர் $deviceCode • $skuCount ஆரம்ப பொருட்கள்). விரைவு பில்லிங் திரை கட்டம் 2 இல் சேர்க்கப்படும்.';
  }

  @override
  String placeholderProductsSubtitle(int skuCount, int categoryCount) {
    return 'பொருட்கள் அட்டவணை மற்றும் பார்கோடு தேடல் குறியீடுகள் தயார் ($categoryCount வகைகளில் $skuCount பொருட்கள்). பொருட்கள் நிர்வாகம் கட்டம் 2 இல் சேர்க்கப்படும்.';
  }

  @override
  String placeholderStockSubtitle(int movementCount) {
    return 'மாற்ற முடியாத இருப்புப் பதிவேடு தயார் ($movementCount ஆரம்ப பதிவுகள் சரிபார்க்கப்பட்டன). இருப்பு மேலாண்மை கட்டம் 3 இல் சேர்க்கப்படும்.';
  }

  @override
  String get placeholderSalesSubtitle => 'விற்பனை, கொடுப்பனவு மற்றும் பணம் திருப்பியளிப்பு (v2) அட்டவணைகள் தயார். விற்பனை வரலாறு கட்டம் 3 இல் சேர்க்கப்படும்.';

  @override
  String placeholderMoreSubtitle(int cashierCount) {
    return 'கடை விவரம், பாதுகாப்பான PIN காசாளர் கணக்குகள் ($cashierCount), மும்மொழி ஆதரவு மற்றும் தோற்ற அமைப்புகள் செயலில் உள்ளன.';
  }

  @override
  String get sellHeaderTitle => 'Essy POS • விரைவு பில்லிங்';

  @override
  String get sellDefaultCounter => 'கவுண்டர்';

  @override
  String get sellSearchPlaceholder => 'பொருளின் பெயர் அல்லது பார்கோடு தேடுக…';

  @override
  String get sellScanBarcode => 'ஸ்கேன்';

  @override
  String get sellFilterFrequent => 'அடிக்கடி விற்பவை';

  @override
  String get sellFilterAll => 'அனைத்தும்';

  @override
  String get sellEmptyCatalog => 'பொருந்தும் பொருட்கள் எதுவும் இல்லை.';

  @override
  String sellStockLeft(String quantity, String unit) {
    return '$quantity $unit மீதம்';
  }

  @override
  String sellPricePerUnit(String unit) {
    return '1 $unit விலை';
  }

  @override
  String get sellLowStock => 'குறைவு';

  @override
  String get sellOutOfStock => 'இருப்பு இல்லை';

  @override
  String sellTapItemsPrompt(String cashierName) {
    return 'பில் போட பொருட்களைத் தொடவும் ($cashierName)';
  }

  @override
  String get sellCartTitle => 'தற்போதைய பில்';

  @override
  String get sellCartEmpty => 'பில்லிங் தொடங்க பொருளைத் தொடவும்';

  @override
  String get sellClearCart => 'நீக்கு';

  @override
  String get sellSubtotal => 'கூட்டுத்தொகை';

  @override
  String get sellDiscount => 'தள்ளுபடி';

  @override
  String get sellAddDiscount => '+ தள்ளுபடி சேர்';

  @override
  String get sellEditDiscount => 'தள்ளுபடி மாற்று';

  @override
  String get sellDiscountDialogTitle => 'பில் தள்ளுபடி (LKR)';

  @override
  String sellDiscountMaxSubtotal(String amount) {
    return 'அதிகபட்ச தொகை: $amount';
  }

  @override
  String get sellSetQuantity => 'அளவை அமை';

  @override
  String get sellTotal => 'மொத்தம்';

  @override
  String sellCheckoutCta(String amount) {
    return 'அறவிடு $amount';
  }

  @override
  String sellViewCartCta(int count) {
    return 'பில் ($count)';
  }

  @override
  String get checkoutTitle => 'ரொக்கக் கொடுப்பனவு';

  @override
  String checkoutItemsCount(String cashierName, int count) {
    return '$cashierName ($count பொருட்கள்)';
  }

  @override
  String get checkoutTotalDue => 'செலுத்த வேண்டிய மொத்தம்';

  @override
  String checkoutDiscountApplied(String amount) {
    return 'தள்ளுபடி: -$amount';
  }

  @override
  String get checkoutCashReceived => 'பெற்ற பணம்';

  @override
  String get checkoutBalanceChange => 'மீதிப் பணம்';

  @override
  String get checkoutShortfall => 'பற்றாக்குறை';

  @override
  String checkoutInsufficientAmount(String amount) {
    return 'இன்னும் $amount தேவை';
  }

  @override
  String get checkoutExactCash => 'சரியான தொகை';

  @override
  String get checkoutCompleteSale => 'விற்பனையை முடி';

  @override
  String get checkoutSaving => 'சேமிக்கிறது…';

  @override
  String get checkoutSuccessTitle => 'விற்பனை சேமிக்கப்பட்டது';

  @override
  String checkoutReceiptNumber(String receiptNumber) {
    return 'ரசீது #$receiptNumber';
  }

  @override
  String get checkoutChangeToReturn => 'திருப்பித் தர வேண்டிய மீதி';

  @override
  String checkoutTotalBillItems(int count) {
    return 'மொத்த பில் ($count பொருட்கள்)';
  }

  @override
  String get checkoutSyncOutboxLabel => 'ஒத்திசைவு நிலை';

  @override
  String get checkoutNextCustomer => 'அடுத்த வாடிக்கையாளர்';

  @override
  String get scannerTitle => 'பார்கோடு ஸ்கேன்';

  @override
  String get scannerAimHint => 'தானாக ஸ்கேன் செய்ய பார்கோடை கட்டத்திற்குள் வைக்கவும்';

  @override
  String get scannerFlashOn => 'ஃபிளாஷ் ஆன்';

  @override
  String get scannerFlashOff => 'ஃபிளாஷ் ஆஃப்';

  @override
  String get scannerPermissionDenied => 'கேமரா மூலம் ஸ்கேன் செய்ய அனுமதி தேவை. கீழே பார்கோடு எண்ணை தட்டச்சு செய்யலாம்.';

  @override
  String get scannerGrantPermission => 'கேமராவை அனுமதி';

  @override
  String get scannerNoCameraAvailable => 'இந்த சாதனத்தில் கேமரா இல்லை. கீழே பார்கோடு எண்ணை உள்ளிடவும்.';

  @override
  String get scannerCameraError => 'கேமராவைத் தொடங்க முடியவில்லை. கீழே பார்கோடை உள்ளிடவும்.';

  @override
  String get scannerManualLabel => 'அல்லது பார்கோடு எண்ணை உள்ளிடவும்';

  @override
  String get scannerSubmitCode => 'சேர் / தேடு';

  @override
  String get scannerUnknownTitle => 'பார்கோடு கிடைக்கவில்லை';

  @override
  String scannerUnknownMessage(String barcode) {
    return '$barcode பார்கோடுக்கு பொருள் இல்லை. புதிய பொருளாக உருவாக்கவா?';
  }

  @override
  String get scannerCreateProductCta => 'பொருளை உருவாக்கு';

  @override
  String get scannerSaveAndAdd => 'சேமித்து பில்லில் சேர்';

  @override
  String productsHeaderTitle(int count) {
    return 'பொருட்கள் ($count)';
  }

  @override
  String get productsNewCta => '+ புதிய பொருள்';

  @override
  String get productsEditTitle => 'பொருளைத் திருத்து';

  @override
  String get productsSearchPlaceholder => 'பெயர் அல்லது பார்கோடு மூலம் தேடுக…';

  @override
  String get productsShowInactive => 'செயலற்றவை காட்டு';

  @override
  String get productsStatusInactive => 'செயலற்றது';

  @override
  String get productsDeactivate => 'முடக்கு';

  @override
  String get productsActivate => 'செயல்படுத்து';

  @override
  String get productsFieldName => 'பொருளின் பெயர்';

  @override
  String get productsFieldBarcode => 'பார்கோடு (விருப்பத்தேர்வு)';

  @override
  String get productsFieldSellingPrice => 'விற்பனை விலை (LKR)';

  @override
  String get productsFieldCostPrice => 'கொள்முதல் விலை (LKR)';

  @override
  String get productsFieldOpeningStock => 'ஆரம்ப இருப்பு';

  @override
  String get productsFieldMinStock => 'குறைந்தபட்ச இருப்பு எச்சரிக்கை';

  @override
  String get productsFieldCategory => 'வகை';

  @override
  String productsRowSubtitle(String barcode, String quantity, String unit) {
    return 'பார்கோடு: $barcode • இருப்பு: $quantity $unit';
  }

  @override
  String get productsRbacReadonlyNotice => 'காசாளர் முறை: பார்வைக்கு மட்டும். பொருட்களை மாற்ற உரிமையாளர் அல்லது மேலாளராக மாறவும்.';

  @override
  String stockHeaderTitle(int count) {
    return 'இருப்புப் பதிவேடு ($count எச்சரிக்கை)';
  }

  @override
  String get stockLowWarningsTitle => 'குறைந்த இருப்பு எச்சரிக்கைகள்';

  @override
  String stockRemainingLabel(String quantity, String unit) {
    return 'மீதமுள்ளவை: $quantity $unit';
  }

  @override
  String get stockPurchaseCta => '+ கொள்முதல்';

  @override
  String get stockRecentMovements => 'சமீபத்திய இருப்பு மாற்றங்கள்';

  @override
  String stockBalanceShort(String balance) {
    return 'மீதி: $balance';
  }

  @override
  String stockPurchaseDialogTitle(String productName) {
    return 'இருப்பு சேர்ப்பு: $productName';
  }

  @override
  String stockQuantityUnitLabel(String unit) {
    return 'அளவு ($unit)';
  }

  @override
  String get stockSaveLedgerCta => 'பதிவேட்டில் சேமி';

  @override
  String get salesHeaderTitle => 'இன்றைய & விற்பனை வரலாறு';

  @override
  String get salesTodayNetRevenue => 'இன்றைய நிகர விற்பனை';

  @override
  String salesTodayRefunds(String amount) {
    return 'பணத்தைத் திரும்பப்பெறல்: $amount';
  }

  @override
  String get salesTodayTransactions => 'பரிவர்த்தனைகள்';

  @override
  String salesBillsCount(int count) {
    return '$count பில்கள்';
  }

  @override
  String get salesSearchPlaceholder => 'ரசீது எண்ணைத் தேடுக (உ-ம் C1-)…';

  @override
  String get salesEmptyMessage => 'விற்பனை பதிவுகள் எதுவும் இல்லை.';

  @override
  String get salesRefundCta => 'திரும்பப்பெறு';

  @override
  String get salesRefundedBadge => 'திருப்பியளிக்கப்பட்டது';

  @override
  String get salesPartialRefundBadge => 'பகுதி திருப்பியளிப்பு';

  @override
  String refundDialogTitle(String saleNumber) {
    return 'பணம் திருப்பியளிப்பு $saleNumber';
  }

  @override
  String get refundReasonLabel => 'காரணம் (கட்டாயம்)';

  @override
  String get refundReturnToStock => 'பொருட்களை மீண்டும் விற்பனை இருப்பில் சேர்';

  @override
  String refundRemainingQty(String soldQty, String refundableQty, String unit) {
    return 'விற்றது: $soldQty • திருப்பக்கூடியது: $refundableQty $unit';
  }

  @override
  String get refundFullButton => 'முழு திருப்பியளிப்பு';

  @override
  String get refundConfirmCta => 'திருப்பியளிப்பை உறுதிசெய்';

  @override
  String get moreHeaderTitle => 'கடை, காசாளர் & அமைப்புகள்';

  @override
  String get moreOutboxTitle => 'ஆஃப்லைன் தரவு பாதுகாப்பு';

  @override
  String moreOutboxDescription(int count) {
    return 'நிலுவையிலுள்ள ஒத்திசைவு நிகழ்வுகள்: $count (சாதனத்தில் பாதுகாப்பாக சேமிக்கப்பட்டுள்ளது).';
  }

  @override
  String get moreTimezoneCurrencyMeta => 'நேர மண்டலம்: Asia/Colombo • நாணயம்: LKR';

  @override
  String get moreLanguageTitle => 'மொழி / භාෂාව / Display Language';

  @override
  String get moreCashierSwitchTitle => 'செயலில் உள்ள காசாளர் & PIN மாற்றம்';

  @override
  String moreRoleLabel(String role) {
    return 'பதவி: $role';
  }

  @override
  String get moreActiveBadge => 'செயலில்';

  @override
  String get moreSwitchCta => 'மாற்று';

  @override
  String morePinDialogTitle(String cashierName) {
    return '$cashierName க்கான PIN ஐ உள்ளிடவும்';
  }

  @override
  String get morePinFieldLabel => 'காசாளர் PIN';

  @override
  String get moreVerifyPinCta => 'உறுதிசெய்';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get backupRestoreTitle => 'காப்புப்பிரதி மற்றும் மீட்டமைப்பு (Backup)';

  @override
  String get backupRestoreDescription => 'கடையின் பொருட்கள், விற்பனை, திருப்பியளிப்பு, இருப்பு மற்றும் பணியாளர் தரவுகளை கோப்பாக சேமிக்கவும் அல்லது மீட்டெடுக்கவும்.';

  @override
  String get backupSecurityWarning => 'காப்புப்பிரதி கோப்புகளில் முக்கிய கடை மற்றும் பணியாளர் தரவுகள் உள்ளன. முடிந்தவரை கடவுச்சொல் குறியாக்கத்தை இயக்கி பாதுகாப்பான இடத்தில் வைக்கவும். மீட்டமைத்தல் இந்த சாதனத்தில் உள்ள அனைத்து தரவையும் மாற்றும்.';

  @override
  String get backupCreateAction => 'காப்புப்பிரதி எடு';

  @override
  String get backupRestoreAction => 'மீட்டமை';

  @override
  String get backupWorking => 'தரவு செயலாக்கப்படுகிறது…';

  @override
  String get backupExportSuccess => 'காப்புப்பிரதி வெற்றிகரமாக சேமிக்கப்பட்டது.';

  @override
  String get backupExportError => 'காப்புப்பிரதியை சேமிக்க முடியவில்லை. சேமிப்பக இடத்தைச் சரிபார்க்கவும்.';

  @override
  String get backupInvalidError => 'காப்புப்பிரதி கோப்பு செல்லாதது. எந்த தரவும் மாற்றப்படவில்லை.';

  @override
  String get backupRestoreSuccess => 'தரவு வெற்றிகரமாக மீட்டமைக்கப்பட்டது.';

  @override
  String get backupRestoreError => 'மீட்டமைப்பு தோல்வியடைந்தது. பழைய தரவு பாதுகாப்பாக உள்ளது.';

  @override
  String get backupRestoreConfirmationTitle => 'மீட்டமைப்பை உறுதிசெய்';

  @override
  String backupRestoreConfirmationMessage(String shopName, int recordCount, String createdAt) {
    return 'கடை: $shopName\nபதிவுகள்: $recordCount\nஉருவாக்கியது: $createdAt\n\nமீட்டமைப்பது சாதனத்திலுள்ள அனைத்து தரவையும் மாற்றியமைக்கும். தொடர விரும்புகிறீர்களா?';
  }

  @override
  String get backupRestoreConfirm => 'தரவை மாற்றியமை';

  @override
  String get backupCancel => 'ரத்து';

  @override
  String get errorOwnerPermissionRequired => 'காப்புப்பிரதி மற்றும் மீட்டமைப்பிற்கு உரிமையாளர் (Owner) அனுமதி தேவை.';

  @override
  String get productsSearchModeAuto => 'தானியங்கி';

  @override
  String get productsSearchModeName => 'பெயர்';

  @override
  String get productsSearchModeBarcode => 'பார்கோடு';

  @override
  String get productsSearchModeSku => 'SKU';

  @override
  String get productsFilterActive => 'செயலில்';

  @override
  String get productsFilterInactive => 'செயலற்றவை';

  @override
  String get productsFilterAll => 'அனைத்தும்';

  @override
  String get productsCategoriesCta => 'வகைகள்';

  @override
  String get productsEmptyTitle => 'பொருந்தும் பொருட்கள் இல்லை';

  @override
  String get productsEmptySubtitle => 'தேடல் அல்லது வகையை மாற்றவும், அல்லது புதிய பொருளைச் சேர்க்கவும்.';

  @override
  String get productsLoadMore => 'மேலும் காட்டு';

  @override
  String get productsCreateTitle => 'புதிய பொருள்';

  @override
  String get productsDetailTitle => 'பொருள் விவரங்கள்';

  @override
  String get productsFieldSku => 'SKU குறியீடு (விருப்பத்தேர்வு)';

  @override
  String get productsFieldUnit => 'அலகு வகை';

  @override
  String get productsSellingPriceLabel => 'விற்பனை விலை';

  @override
  String get productsCostPriceLabel => 'கொள்முதல் விலை';

  @override
  String get productsUnitProfitLabel => 'அலகு லாபம்';

  @override
  String get productsCurrentStockLabel => 'தற்போதைய இருப்பு';

  @override
  String get productsMinStockLabel => 'குறைந்தபட்ச இருப்பு';

  @override
  String get productsCreatedLabel => 'உருவாக்கப்பட்டது';

  @override
  String get productsUpdatedLabel => 'கடைசி புதுப்பிப்பு';

  @override
  String get productsInactiveCategoryBadge => 'செயலற்ற வகை';

  @override
  String get productsDeactivateConfirmTitle => 'பொருளை முடக்கவா?';

  @override
  String productsDeactivateConfirmMessage(String productName) {
    return '$productName செயலில் உள்ள பில்லிங்கில் இருந்து மறைக்கப்படும். பழைய விற்பனை மற்றும் இருப்பு பதிவுகள் பாதுகாப்பாக இருக்கும்.';
  }

  @override
  String get productsSavedSuccess => 'பொருள் சேமிக்கப்பட்டது.';

  @override
  String get productsUpdatedSuccess => 'பொருள் புதுப்பிக்கப்பட்டது.';

  @override
  String get productsDeactivateSuccess => 'பொருள் முடக்கப்பட்டது.';

  @override
  String get productsActivateSuccess => 'பொருள் மீண்டும் செயல்படுத்தப்பட்டது.';

  @override
  String get productsNotFoundMessage => 'பொருளைக் கண்டுபிடிக்க முடியவில்லை.';

  @override
  String get categoriesHeaderTitle => 'பொருள் வகைகள்';

  @override
  String get categoriesNewCta => '+ புதிய வகை';

  @override
  String get categoriesCreateTitle => 'புதிய வகை';

  @override
  String get categoriesEditTitle => 'வகையைத் திருத்து';

  @override
  String get categoriesFieldName => 'வகையின் பெயர்';

  @override
  String get categoriesFieldSortOrder => 'வரிசை எண்';

  @override
  String categoriesProductCount(int active, int total) {
    return 'செயலில் $active / மொத்தம் $total பொருட்கள்';
  }

  @override
  String get categoriesDeleteCta => 'நீக்கு';

  @override
  String get categoriesDeleteBlockedHasProducts => 'பொருட்கள் உள்ள வகையை நீக்க முடியாது. அதை முடக்கவும் அல்லது பொருட்களை மாற்றவும்.';

  @override
  String get categoriesEmptyMessage => 'வகைகள் எதுவும் உருவாக்கப்படவில்லை.';

  @override
  String get categoriesSavedSuccess => 'வகை சேமிக்கப்பட்டது.';

  @override
  String get categoriesUpdatedSuccess => 'வகை புதுப்பிக்கப்பட்டது.';

  @override
  String get categoriesDeletedSuccess => 'காலியான வகை நீக்கப்பட்டது.';

  @override
  String get categoriesStatusInactive => 'செயலற்றது';

  @override
  String get validationNameRequired => 'பெயர் கட்டாயம்.';

  @override
  String get validationNameTooShort => 'பெயர் குறைந்தது 2 எழுத்துகள் இருக்க வேண்டும்.';

  @override
  String get validationInvalidSku => 'SKU 2–32 எழுத்துகள், எண்கள் அல்லது கோடுகளாக இருக்க வேண்டும்.';

  @override
  String get validationInvalidBarcode => 'பார்கோடு இடைவெளி இல்லாமல் 3–64 எழுத்துகள் இருக்க வேண்டும்.';

  @override
  String get validationSellingPriceInvalid => 'ரூ. 0.00 ஐ விட அதிகமான விற்பனை விலையை உள்ளிடவும்.';

  @override
  String get validationCostPriceInvalid => 'செல்லுபடியாகும் கொள்முதல் விலையை உள்ளிடவும்.';

  @override
  String get validationOpeningStockInvalid => 'செல்லுபடியாகும் ஆரம்ப இருப்பை உள்ளிடவும்.';

  @override
  String get validationMinStockInvalid => 'செல்லுபடியாகும் குறைந்தபட்ச இருப்பை உள்ளிடவும்.';

  @override
  String get validationDecimalNotAllowed => 'இந்த அலகிற்கு முழு எண்கள் மட்டுமே அனுமதிக்கப்படும்.';

  @override
  String get validationDuplicateBarcode => 'இந்த பார்கோடு ஏற்கனவே வேறொரு பொருளுக்கு பயன்படுத்தப்பட்டுள்ளது.';

  @override
  String get validationDuplicateSku => 'இந்த SKU ஏற்கனவே வேறொரு பொருளுக்கு பயன்படுத்தப்பட்டுள்ளது.';

  @override
  String get validationCategoryInactive => 'தேர்ந்தெடுக்கப்பட்ட வகை செயலற்றது. செயலில் உள்ள வகையைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get validationDuplicateCategory => 'இந்த பெயரில் ஒரு வகை ஏற்கனவே உள்ளது.';

  @override
  String cartItemCountLabel(int count) {
    return '$count பொருட்கள்';
  }

  @override
  String cartTotalQuantityLabel(String quantity) {
    return 'மொத்த அளவு: $quantity';
  }

  @override
  String get cartUnavailableBadge => 'கிடைக்காது';

  @override
  String get cartUnavailableExplanation => 'இந்தப் பொருள் முடக்கப்பட்டுள்ளதால் விற்க முடியாது. கட்டணத்திற்கு முன் இதை நீக்கவும்.';

  @override
  String cartPriceChangedBanner(String oldPrice, String newPrice) {
    return 'விலை மாறியுள்ளது: $oldPrice → $newPrice';
  }

  @override
  String get cartConfirmNewPriceCta => 'புதிய விலையைப் பயன்படுத்து';

  @override
  String get cartRemoveItemCta => 'நீக்கு';

  @override
  String get cartClearConfirmTitle => 'முழு பில்லையும் அழிக்கவா?';

  @override
  String cartClearConfirmMessage(int count) {
    return 'தற்போதைய பில்லில் உள்ள $count பொருட்களையும் நீக்கவா?';
  }

  @override
  String get cartClearConfirmAction => 'பில்லை அழி';

  @override
  String cartSetQuantityTitle(String productName) {
    return 'அளவை அமை: $productName';
  }

  @override
  String cartQuantityHintDecimal(String unit) {
    return '$unit அளவை உள்ளிடவும் (உ-ம் 0.5, 1.25)';
  }

  @override
  String cartQuantityHintWhole(String unit) {
    return '$unit முழு எண்ணை உள்ளிடவும் (உ-ம் 1, 5)';
  }

  @override
  String get cartCheckoutBlockedUnavailable => 'கட்டணத்திற்கு முன் கிடைக்காத பொருட்களை நீக்கவும்.';

  @override
  String get cartCheckoutBlockedPriceChange => 'கட்டணத்திற்கு முன் புதிய விலைகளை உறுதிப்படுத்தவும்.';

  @override
  String get cartReadyForNextPhase => 'பில் ஆஃப்லைனில் சேமிக்கப்பட்டது (ரொக்கக் கட்டணம் கட்டம் 2B-2 இல் சேர்க்கப்படும்).';

  @override
  String get cartErrorQuantityPositive => 'அளவு பூஜ்ஜியத்தை விட அதிகமாக இருக்க வேண்டும்.';

  @override
  String get cartErrorQuantityLimit => 'அளவு அனுமதிக்கப்பட்ட உச்ச வரம்பை மீறுகிறது.';

  @override
  String get cartErrorOverflow => 'தொகை அனுமதிக்கப்பட்ட எண் வரம்பை மீறுகிறது.';

  @override
  String get cartErrorInactiveProduct => 'செயலற்ற பொருளை பில்லில் சேர்க்க முடியாது.';

  @override
  String get sellQuickCatalogTitle => 'பொருட்களை விரைவாகச் சேர்';

  @override
  String get receiptDetailTitle => 'விற்பனை ரசீது';

  @override
  String get receiptCashierLabel => 'காசாளர்';

  @override
  String get receiptDateLabel => 'தேதி & நேரம்';

  @override
  String get receiptItemsHeading => 'வாங்கிய பொருட்கள்';

  @override
  String get receiptNotFoundMessage => 'ரசீதைக் கண்டுபிடிக்க முடியவில்லை.';

  @override
  String get checkoutErrorCashPositive => 'ரூ. 0.00 ஐ விட அதிகமான பணத் தொகையை உள்ளிடவும்.';

  @override
  String get inventoryOverviewTitle => 'சரக்கு & இருப்பு';

  @override
  String get inventoryReceiveStockTitle => 'சரக்கு பெறுக';

  @override
  String get inventoryAdjustStockTitle => 'சரக்கு மாற்றம்';

  @override
  String get inventoryMovementHistoryTitle => 'சரக்கு வரலாறு';

  @override
  String get inventoryLowStockTitle => 'குறைந்த & தீர்ந்த இருப்பு';

  @override
  String get inventoryActiveSkusLabel => 'செயலில் உள்ள பொருட்கள்';

  @override
  String get inventoryLowStockCountLabel => 'குறைந்த இருப்பு';

  @override
  String get inventoryOutOfStockCountLabel => 'இருப்பு இல்லை';

  @override
  String get inventoryTotalValueLabel => 'சரக்கு மதிப்பு';

  @override
  String get inventoryCategoryTotalsTitle => 'வகை வாரியாக இருப்பு';

  @override
  String get inventorySelectProductLabel => 'பொருளைத் தேர்ந்தெடுக்கவும்';

  @override
  String get inventoryAdjustmentTypeLabel => 'மாற்ற வகை';

  @override
  String get inventoryReferenceLabel => 'ரசீது எண் (விருப்பம்)';

  @override
  String get inventoryReasonLabel => 'காரணம் / குறிப்பு (விருப்பம்)';

  @override
  String get inventoryCurrentStockLabel => 'தற்போதைய இருப்பு';

  @override
  String get inventoryProjectedStockLabel => 'புதிய இருப்பு';

  @override
  String get inventoryTypeOpening => 'தொடக்க இருப்பு';

  @override
  String get inventoryTypePurchaseReceived => 'சரக்கு பெறப்பட்டது';

  @override
  String get inventoryTypeManualIn => 'இருப்பு அதிகரிப்பு';

  @override
  String get inventoryTypeManualOut => 'இருப்பு குறைப்பு';

  @override
  String get inventoryTypeDamaged => 'சேதமடைந்தவை';

  @override
  String get inventoryTypeExpired => 'காலாவதியானவை';

  @override
  String get inventoryTypeSale => 'விற்பனை';

  @override
  String get inventoryTypeReturn => 'விற்பனை திருப்பம்';

  @override
  String get inventoryFilterAll => 'அனைத்தும்';

  @override
  String get inventoryFilterToday => 'இன்று';

  @override
  String get inventoryFilterLast7Days => '7 நாட்கள்';

  @override
  String get inventoryEmptyLowStock => 'அனைத்து பொருட்களும் போதுமான இருப்பில் உள்ளன.';

  @override
  String get inventoryEmptyOutOfStock => 'இருப்பு இல்லாத பொருட்கள் எதுவும் இல்லை.';

  @override
  String get inventoryEmptyMovements => 'சரக்கு வரலாறு இன்னும் இல்லை.';

  @override
  String get inventorySavedMessage => 'சரக்கு பதிவேடு புதுப்பிக்கப்பட்டது.';

  @override
  String get inventoryErrorSelectProduct => 'முதலில் ஒரு பொருளைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get inventoryErrorInsufficientStock => 'இந்த குறைப்புக்கு போதுமான இருப்பு இல்லை.';

  @override
  String get authSplashInitializing => 'உங்கள் கடையை தயார் செய்கிறது...';

  @override
  String get authSplashErrorTitle => 'கடைத் தரவைத் திறக்க முடியவில்லை';

  @override
  String get authSplashRetryCta => 'மீண்டும் முயற்சி';

  @override
  String get authOnboardingTitle => 'கடையை அமைக்கவும்';

  @override
  String get authOnboardingSubtitle => 'இணையம் இல்லாமல் முழுமையாக வேலை செய்யும்.';

  @override
  String authOnboardingStepIndicator(int step) {
    return 'படி $step / 2';
  }

  @override
  String get authOnboardingStep1Title => 'உரிமையாளர் கணக்கு';

  @override
  String get authOnboardingStep2Title => 'கடை விவரங்கள்';

  @override
  String get authOnboardingOwnerNameLabel => 'உரிமையாளர் முழுப் பெயர்';

  @override
  String get authOnboardingOwnerPinLabel => 'PIN உருவாக்கவும் (4 - 6 இலக்கங்கள்)';

  @override
  String get authOnboardingConfirmPinLabel => 'PIN உறுதிப்படுத்தவும்';

  @override
  String get authOnboardingShopNameLabel => 'கடையின் பெயர்';

  @override
  String get authOnboardingShopPhoneLabel => 'தொடர்பு எண் (விருப்பம்)';

  @override
  String get authOnboardingNextCta => 'தொடரவும்';

  @override
  String get authOnboardingBackCta => 'பின்செல்';

  @override
  String get authOnboardingCompleteCta => 'அமைப்பை முடி';

  @override
  String get authValidationOwnerNameRequired => 'உரிமையாளரின் பெயரை உள்ளிடவும்.';

  @override
  String get authValidationPinFormat => 'PIN 4 முதல் 6 எண்களைக் கொண்டிருக்க வேண்டும்.';

  @override
  String get authValidationPinMismatch => 'PIN மற்றும் உறுதிப்படுத்தல் PIN பொருந்தவில்லை.';

  @override
  String get authValidationShopNameRequired => 'கடையின் பெயரை உள்ளிடவும்.';

  @override
  String get authLoginTitle => 'காசாளர் உள்நுழைவு';

  @override
  String get authLoginSelectCashier => 'காசாளரைத் தேர்ந்தெடுக்கவும்';

  @override
  String get authLoginEnterPin => 'PIN உள்ளிடவும்';

  @override
  String get authLoginSignInCta => 'உள்நுழை';

  @override
  String get authLoginNoCashiers => 'செயலில் உள்ள கணக்குகள் எதுவும் இல்லை.';

  @override
  String get authLockTitle => 'கவுண்டர் பூட்டப்பட்டுள்ளது';

  @override
  String get authLockSubtitle => 'பில்லிங் தொடர PIN உள்ளிடவும்.';

  @override
  String get authLockCartSavedNotice => 'முடியாத கூடை பாதுகாப்பாக சேமிக்கப்பட்டுள்ளது.';

  @override
  String get authLockUnlockCta => 'திறக்கவும்';

  @override
  String get authLockSwitchCashierCta => 'காசாளரை மாற்று';

  @override
  String get authLockSessionExpiredNotice => 'அமர்வு காலாவதியானது. மீண்டும் உள்நுழையவும்.';

  @override
  String authPinDotsSemantics(int entered, int max) {
    return '$max இல் $entered PIN எண்கள் உள்ளிடப்பட்டன';
  }

  @override
  String get authPinBackspaceSemantics => 'கடைசி எண்ணை அழி';

  @override
  String get authPinClearSemantics => 'PIN அழி';

  @override
  String authPinDigitSemantics(String digit) {
    return 'எண் $digit';
  }

  @override
  String get authPinClearLabel => 'அழி';

  @override
  String get authRoleOwner => 'உரிமையாளர்';

  @override
  String get authRoleManager => 'மேலாளர்';

  @override
  String get authRoleCashier => 'காசாளர்';

  @override
  String get authErrorInvalidPin => 'தவறான PIN. மீண்டும் முயற்சிக்கவும்.';

  @override
  String authErrorPinLockedOut(int seconds) {
    return 'அதிக தவறான முயற்சிகள். $seconds விநாடியில் மீண்டும் முயற்சிக்கவும்.';
  }

  @override
  String get authErrorPinLockedGeneric => 'அதிக தவறான முயற்சிகளால் கணக்கு தற்காலிகமாக பூட்டப்பட்டுள்ளது.';

  @override
  String get authErrorUserInactive => 'இந்த கணக்கு செயலில் இல்லை. உரிமையாளரைத் தொடர்பு கொள்ளவும்.';

  @override
  String get authErrorUnauthorized => 'இந்த கடைக்கு உங்களுக்கு அனுமதி இல்லை.';

  @override
  String get authErrorDuplicateUsername => 'இந்த உரிமையாளர் கணக்கு ஏற்கனவே உள்ளது.';

  @override
  String get authErrorSessionExpired => 'அமர்வு காலாவதியானது. மீண்டும் உள்நுழையவும்.';

  @override
  String get authErrorGeneric => 'உள்நுழைவை முடிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get moreManageCashiersTitle => 'காசாளர் மேலாண்மை';

  @override
  String get moreManageCashiersSubtitle => 'பணியாளர்களை சேர்க்க, திருத்த மற்றும் PIN மாற்ற';

  @override
  String get moreShopSettingsTitle => 'கடை அமைப்புகள்';

  @override
  String get moreShopSettingsSubtitle => 'கடை பெயர், தொலைபேசி மற்றும் தானியங்கி பூட்டு';

  @override
  String get moreLockCounterCta => 'கவுண்டரை பூட்டு';

  @override
  String get cashiersTitle => 'காசாளர் மேலாண்மை';

  @override
  String get cashiersAddCta => 'காசாளரை சேர்';

  @override
  String get cashiersFilterActive => 'செயலில்';

  @override
  String get cashiersFilterInactive => 'செயலற்றவை';

  @override
  String get cashiersFilterAll => 'அனைத்தும்';

  @override
  String get cashiersStatusActive => 'செயலில்';

  @override
  String get cashiersStatusInactive => 'செயலற்றது';

  @override
  String get cashiersEmptyActive => 'செயலில் உள்ள கணக்குகள் இல்லை.';

  @override
  String get cashiersEmptyInactive => 'செயலற்ற கணக்குகள் இல்லை.';

  @override
  String get cashiersCreateTitle => 'புதிய காசாளர்';

  @override
  String get cashiersEditTitle => 'காசாளர் திருத்தம்';

  @override
  String get cashiersResetPinTitle => 'PIN மாற்றவும்';

  @override
  String get cashiersFieldFullName => 'முழுப் பெயர்';

  @override
  String get cashiersFieldUsername => 'பயனர்பெயர் அல்லது மொபைல்';

  @override
  String get cashiersFieldRole => 'பதவி';

  @override
  String get cashiersFieldPin => 'PIN (4 - 6 இலக்கங்கள்)';

  @override
  String get cashiersFieldConfirmPin => 'PIN உறுதிப்படுத்தவும்';

  @override
  String get cashiersFieldNewPin => 'புதிய PIN (4 - 6 இலக்கங்கள்)';

  @override
  String get cashiersActionEdit => 'திருத்து';

  @override
  String get cashiersActionResetPin => 'PIN மாற்று';

  @override
  String get cashiersActionDeactivate => 'செயலிழக்கச் செய்';

  @override
  String get cashiersActionActivate => 'செயல்படுத்து';

  @override
  String get cashiersDeactivateConfirmTitle => 'காசாளரை செயலிழக்கச் செய்யவா?';

  @override
  String cashiersDeactivateConfirmMessage(String name) {
    return '$name இந்த கடையில் உள்நுழைய முடியாது. கடந்த விற்பனை பதிவுகள் பாதுகாப்பாக இருக்கும்.';
  }

  @override
  String get cashiersSavedSuccess => 'காசாளர் கணக்கு உருவாக்கப்பட்டது.';

  @override
  String get cashiersUpdatedSuccess => 'காசாளர் விவரங்கள் புதுப்பிக்கப்பட்டன.';

  @override
  String get cashiersDeactivatedSuccess => 'காசாளர் செயலிழக்கச் செய்யப்பட்டார்.';

  @override
  String get cashiersActivatedSuccess => 'காசாளர் மீண்டும் செயல்படுத்தப்பட்டார்.';

  @override
  String get cashiersPinResetSuccess => 'காசாளர் PIN புதுப்பிக்கப்பட்டது.';

  @override
  String get cashiersValidationUsernameRequired => 'பயனர்பெயர் அல்லது மொபைல் எண்ணை உள்ளிடவும்.';

  @override
  String get cashiersErrorLastOwnerProtected => 'கடைசி செயலில் உள்ள உரிமையாளரை செயலிழக்கச் செய்ய முடியாது.';

  @override
  String get cashiersErrorDuplicateUsername => 'இந்த பயனர்பெயர் ஏற்கனவே பயன்பாட்டில் உள்ளது.';

  @override
  String get shopSettingsTitle => 'கடை அமைப்புகள்';

  @override
  String get shopSettingsShopNameLabel => 'கடையின் பெயர்';

  @override
  String get shopSettingsPhoneLabel => 'தொடர்பு எண் (விருப்பம்)';

  @override
  String get shopSettingsLockTimeoutLabel => 'தானியங்கி பூட்டு நேரம்';

  @override
  String get shopSettingsTimeout1Min => '1 நிமிடம்';

  @override
  String get shopSettingsTimeout3Min => '3 நிமிடம்';

  @override
  String get shopSettingsTimeout5Min => '5 நிமிடம்';

  @override
  String get shopSettingsTimeout10Min => '10 நிமிடம்';

  @override
  String get shopSettingsTimeoutNever => 'இல்லை';

  @override
  String get shopSettingsSaveCta => 'அமைப்புகளை சேமி';

  @override
  String get shopSettingsSavedSuccess => 'கடை அமைப்புகள் சேமிக்கப்பட்டன.';

  @override
  String get productsLoadSampleCatalogCta => 'மாதிரி பொருட்கள் 40 சேர்';

  @override
  String productsSampleCatalogLoaded(int count) {
    return '$count மாதிரி பொருட்கள் கடையில் சேர்க்கப்பட்டன.';
  }

  @override
  String get cartInsufficientStockBadge => 'போதிய இருப்பு இல்லை';

  @override
  String cartInsufficientStockExplanation(String productName, String available, String requested, String unit) {
    return '$productName: இருப்பில் $available $unit மட்டுமே உள்ளது, ஆனால் இந்த பில்லில் $requested $unit உள்ளது. அளவைக் குறைக்கவும் அல்லது பொருளை நீக்கவும்.';
  }

  @override
  String cartInsufficientStockUseAvailableCta(String available, String unit) {
    return '$available $unit பயன்படுத்து';
  }

  @override
  String get cartCheckoutBlockedInsufficientStock => 'சில பொருட்களுக்கு போதிய இருப்பு இல்லை. கட்டணத்திற்கு முன் அளவைக் குறைக்கவும்.';
}

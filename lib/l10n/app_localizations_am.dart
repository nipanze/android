// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'Nipanze';

  @override
  String get welcomeTitle => 'ፈልግ። ያገናኙ። ያድጉ።';

  @override
  String get welcomeTagline => 'የአካባቢ ማስታወቂያዎችን ይመልከቱ';

  @override
  String get welcomeSubtitle => 'በእውነተኛ አቅራቢዎች የተደገፈ የእርስዎ አደላይ ገበያ';

  @override
  String get selectLanguage => 'ቋንቋ ይምረጡ';

  @override
  String get choosePreferredLanguage => 'የሚመርጡትን ቋንቋ ይምረጡ';

  @override
  String get continueWithPhone => 'በስልክ ይቀጥሉ';

  @override
  String get continueWithEmail => 'በኢሜይል ይቀጥሉ';

  @override
  String get getStartedTitle => 'ከNipanze ጋር ይጀምሩ';

  @override
  String get getStartedSubtitle => 'እንዴት መቀጠል እንደሚፈልጉ ይምረጡ';

  @override
  String get createAccount => 'መለያ ይፍጠሩ';

  @override
  String get createAccountSubtitle => 'በNipanze አዲስ ነዎት? በስልክ ይመዝገቡ';

  @override
  String get logIn => 'ግባ';

  @override
  String get logInSubtitle => 'አስቀድሞ መለያ አለዎት? ይግቡ';

  @override
  String get welcomeBack => 'እንኳን ደህና መጡ 👋';

  @override
  String get loginToAccount => 'ወደ መለያዎ ይግቡ';

  @override
  String get phone => 'ስልክ';

  @override
  String get email => 'ኢሜይል';

  @override
  String get phoneNumber => 'ስልክ ቁጥር';

  @override
  String get password => 'የይለፍ ቃል';

  @override
  String get confirmPassword => 'የይለፍ ቃል ያረጋግጡ';

  @override
  String get createPassword => 'የይለፍ ቃል ይፍጠሩ';

  @override
  String get rememberMe => 'አስታውሰኝ';

  @override
  String get forgotPassword => 'የይለፍ ቃል ረሱ?';

  @override
  String get dontHaveAccount => 'መለያ የለዎትም?';

  @override
  String get signUp => 'ይመዝገቡ';

  @override
  String get enterPhoneTitle => 'የስልክ ቁጥርዎን ያስገቡ';

  @override
  String get enterPhoneSubtitle => 'የማረጋገጫ ኮድ እንልክልዎታለን';

  @override
  String get sendCode => 'የማረጋገጫ ኮድ ላክ';

  @override
  String get tellUsAboutYou => 'ስለ እርስዎ ይንገሩን';

  @override
  String get completeProfileSubtitle => 'መገለጫዎን ይፍጠሩ እና የይለፍ ቃል ያዘጋጁ';

  @override
  String get fullName => 'ሙሉ ስም';

  @override
  String get finish => 'ጨርስ';

  @override
  String get termsNotice => 'በመቀጠል፣ የአጠቃቀም ውሎቻችንን እና የግላዊነት ፖሊሲያችንን ይቀበላሉ።';

  @override
  String get phoneSafeTitle => 'ቁጥርዎ ከእኛ ጋር ደህንነቱ የተጠበቀ ነው';

  @override
  String get phoneSafeSubtitle => 'ቁጥርዎን ለማንም አናጋራም።';

  @override
  String get navMarkets => 'ገበያ';

  @override
  String get navWatchlist => 'የክትትል ዝርዝር';

  @override
  String get navRequest => 'ፍላጎት';

  @override
  String get navPositions => 'እንቅስቃሴ';

  @override
  String get navAccount => 'መለያ';

  @override
  String get marketplaceTitle => 'Nipanze';

  @override
  String listingsLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active listings',
      one: '$count active listing',
    );
    return '$_temp0';
  }

  @override
  String get filtered => 'Filtered';

  @override
  String get applyingFilters => 'Applying filters…';

  @override
  String get noListingsFound => 'No listings found';

  @override
  String get noListingsSubtitle =>
      'Check back soon — new listings appear in real time.';

  @override
  String get noMatches => 'ተዛማጅ ውጤት የለም';

  @override
  String get noMatchesSubtitle => 'ከሚፈልጉት ጋር የሚመሳሰል ምንም አልተገኘም።';

  @override
  String get adjustFilters => 'Adjust filters';

  @override
  String get removeFromWatchlist => 'Remove from watchlist';

  @override
  String get saveToWatchlist => 'Save to watchlist';

  @override
  String get months => 'ወራት';

  @override
  String daysLeft(int count) {
    return '${count}d left';
  }

  @override
  String hoursLeft(int count) {
    return '${count}h left';
  }

  @override
  String minutesLeft(int count) {
    return '${count}m left';
  }

  @override
  String get expired => 'ጊዜው አልፏል';

  @override
  String get listingExpiryTitle => 'የዝርዝር ማብቂያ ጊዜ';

  @override
  String get listingExpiryTooltip => 'የቀረውን ጊዜ አሳይ';

  @override
  String listingRemainingDaysHours(int days, int hours) {
    return '$days ቀናት፣ $hours ሰዓታት ቀርተዋል';
  }

  @override
  String listingRemainingHoursMinutes(int hours, int minutes) {
    return '$hours ሰዓታት፣ $minutes ደቂቃዎች ቀርተዋል';
  }

  @override
  String listingRemainingMinutes(int minutes) {
    return '$minutes ደቂቃዎች ቀርተዋል';
  }

  @override
  String listingRemainingSeconds(int seconds) {
    return '$seconds ሰከንዶች ቀርተዋል';
  }

  @override
  String get openToOffers => 'Open to offers';

  @override
  String get marketplaceForYou => 'For You';

  @override
  String get marketplaceAll => 'All';

  @override
  String get marketplaceLoan => 'Loan';

  @override
  String get marketplaceLoans => 'Loans';

  @override
  String get marketplaceForex => 'Forex';

  @override
  String get marketplaceNeeds => 'ፍላጎቶች';

  @override
  String get marketplaceNeeded => 'የተፈለገ';

  @override
  String get declareCapabilityToBidTitle => 'Service Capability Required';

  @override
  String get declareCapabilityToBidMessage =>
      'To submit an offer on this request, you must first declare that you offer services in this category.';

  @override
  String get declareServiceNow => 'Add Service & Continue';

  @override
  String get postServiceAction => 'አገልግሎት ያቅርቡ';

  @override
  String get postServiceSubtitle => 'አገልግሎቶችዎን ይዘርዝሩ እና ከደንበኞች ጥያቄዎች ጋር ይዛመዱ';

  @override
  String get viewDetails => 'ዝርዝሮችን ይመልከቱ';

  @override
  String get proAdvancedFilters => 'Pro advanced filters';

  @override
  String get today => 'ዛሬ';

  @override
  String get weekAgo => '1 week ago';

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String weeksAgo(int count) {
    return '$count weeks ago';
  }

  @override
  String get watchlistTitle => 'የተቆለፉ';

  @override
  String get watchlistSubtitle => 'Listings you\'re tracking';

  @override
  String watchlistSaved(int count) {
    return '$count የተቆለፉ';
  }

  @override
  String get watchlistInfoSubscribed =>
      'Free for all users. Get notified when offers change, rates improve, or a listing is closing.';

  @override
  String get watchlistInfoFree =>
      'Free for all users. Get notified when offers change, rates improve, or a listing is closing. Subscribe to make offers.';

  @override
  String get watchlistError => 'Error loading watchlist';

  @override
  String get watchlistEmpty => 'ምንም የተቆለፉ አልተገኘም';

  @override
  String get watchlistEmptySubtitle =>
      'Browse the marketplace and tap \"Save to watchlist\" on any listing.';

  @override
  String get browseMarketplace => 'ገበያ ይመልከቱ';

  @override
  String get removedFromWatchlist => 'Removed from watchlist';

  @override
  String get undo => 'Undo';

  @override
  String get tryAgain => 'እንደገና ይሞክሩ';

  @override
  String get myActivityTitle => 'የእኔ እንቅስቃሴ';

  @override
  String get myActivitySubtitle => 'Manage your listings and offers';

  @override
  String myActivityStats(int listings, int offers) {
    return '$listings Listings · $offers Active Offers';
  }

  @override
  String get tabMyRequests => 'My Requests';

  @override
  String get tabMyOffers => 'My Offers';

  @override
  String get tabDeals => 'Deals';

  @override
  String get noDealsYet => 'No deals yet';

  @override
  String get noDealsSubtitle =>
      'When an offer is accepted by you or a partner, your active deals and contracts will appear here.';

  @override
  String get noOffersYet => 'No offers yet';

  @override
  String get noOffersSubtitle =>
      'Offers you place on listings will appear here.';

  @override
  String get browseMarketplaceBtn => 'Browse';

  @override
  String get activeOffers => 'Active Offers';

  @override
  String get matchedAccepted => 'Matched / Accepted';

  @override
  String get history => 'History';

  @override
  String get withdrawOffer => 'Withdraw Offer?';

  @override
  String withdrawConfirm(int amount) {
    return 'Are you sure you want to withdraw your offer for UGX $amount?';
  }

  @override
  String get keepOffer => 'Keep Offer';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get myRequestsTitle => 'My Requests';

  @override
  String sectionActive(int count) {
    return 'Active · $count';
  }

  @override
  String sectionContracted(int count) {
    return 'Contracted · $count';
  }

  @override
  String sectionClosed(int count) {
    return 'Closed · $count';
  }

  @override
  String get noRequests => 'No requests yet';

  @override
  String get noRequestsSubtitle =>
      'Post a request and receive offers from Providers who can help.';

  @override
  String get createRequest => 'Create a request';

  @override
  String get cancelListing => 'Cancel listing?';

  @override
  String cancelListingConfirm(String title) {
    return 'This will remove \"$title\" from the marketplace. Any pending offers will be rejected. This cannot be undone.';
  }

  @override
  String get keepIt => 'Keep it';

  @override
  String get cancelListingBtn => 'Cancel listing';

  @override
  String get contractNotGenerated => 'Contract not yet generated.';

  @override
  String get viewOffers => 'View offers';

  @override
  String get viewContract => 'View Deal';

  @override
  String get viewListing => 'View listing';

  @override
  String get offeredAmountLabel => 'Offered amount';

  @override
  String get statusLabel => 'Status';

  @override
  String get interestLabel => 'Interest';

  @override
  String get lateFeeLabel => 'Late fee';

  @override
  String lateFeePerMissedInstallment(String value) {
    return '$value per missed installment';
  }

  @override
  String get repaymentLabel => 'Repayment';

  @override
  String get totalPayableLabel => 'Total payable';

  @override
  String sentDateLabel(String date) {
    return 'Sent $date';
  }

  @override
  String errorLoadingContract(String error) {
    return 'Error loading contract: $error';
  }

  @override
  String listingOfferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'offers',
      one: 'offer',
    );
    return '$count $_temp0';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get settingsTitle => 'ቅንብሮች';

  @override
  String get contactUs => 'ያግኙን';

  @override
  String get community => 'ማህበረሰብ';

  @override
  String get legal => 'ሕጋዊ መረጃ';

  @override
  String get signOut => 'ውጣ';

  @override
  String get signOutConfirm =>
      'Are you sure you want to sign out of your account?';

  @override
  String get cancel => 'ሰርዝ';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get profileSaved => 'መገለጫ ተቀምጧል።';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get profileVerificationTitle => 'መገለጫ እና ማንነት ማረጋገጫ';

  @override
  String get changeProfilePicture => 'የመገለጫ ምስል ቀይር';

  @override
  String get phoneNumberLabel => 'የስልክ ቁጥር';

  @override
  String selectRegionLabel(String label) {
    return 'Select $label';
  }

  @override
  String get incomeTypeLabel => 'Income type';

  @override
  String get selectIncomeType => 'Select income type';

  @override
  String get employerBusinessOptionalLabel =>
      'Employer / Business name (optional)';

  @override
  String monthlyIncomeWithCurrency(String currency) {
    return 'Monthly income ($currency)';
  }

  @override
  String get bankProfessionalTagLabel => 'Bank & Professional Tag';

  @override
  String get preferredDepositBankLabel =>
      'Preferred or deposit bank (optional)';

  @override
  String get preferredDepositBankHint =>
      'e.g. Equity Bank, Bank of Kigali, Stanbic, KCB';

  @override
  String get accountRepresentsLabel => 'Account represents';

  @override
  String get individualPersonalAccountLabel => 'Individual / Personal account';

  @override
  String get bankLabel => 'ባንክ';

  @override
  String get forexExchangeCompanyLabel => 'Forex exchange company';

  @override
  String get saccoLabel => 'SACCO';

  @override
  String get companyLabel => 'ድርጅት';

  @override
  String get bankLoanAgentLabel => 'I am a bank loan agent';

  @override
  String get bankLoanAgentSubtitle =>
      'Shows a bank-agent tag to Pro users seeking bank loans.';

  @override
  String get showProfessionalTagLabel => 'Show my professional tag';

  @override
  String get showProfessionalTagSubtitle =>
      'Turn off to hide bank, forex company, SACCO, or agent labels on offers.';

  @override
  String get saveChanges => 'ለውጦችን አስቀምጥ';

  @override
  String get enterFullName => 'ሙሉ ስምዎን ያስገቡ';

  @override
  String avatarUploadFailed(String error) {
    return 'የመገለጫ ምስሉን መጫን አልተሳካም፦ $error';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'ምስሉን መምረጥ አልተቻለም፦ $error';
  }

  @override
  String get choosePhoto => 'ፎቶ ይምረጡ';

  @override
  String get selectPhotoSource => 'የመገለጫ ፎቶዎን ከየት እንደሚመርጡ ይምረጡ';

  @override
  String get takePhoto => 'ፎቶ አንሳ';

  @override
  String get useCamera => 'ካሜራዎን ይጠቀሙ';

  @override
  String get chooseFromGallery => 'ከጋለሪ ይምረጡ';

  @override
  String get pickExistingPhoto => 'አስቀድሞ ያለ ፎቶ ይምረጡ';

  @override
  String get removePhoto => 'ፎቶ ያስወግዱ';

  @override
  String get removePhotoSubtitle => 'የአሁኑን የመገለጫ ፎቶ ይሰርዙ';

  @override
  String get identityVerification => 'የማንነት ማረጋገጫ';

  @override
  String get security => 'ደህንነት';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String get noNotificationsSubtitle =>
      'You\'ll be notified here when offers arrive, rates change, or contracts are ready.';

  @override
  String get todayLabel => 'TODAY';

  @override
  String get yesterdayLabel => 'YESTERDAY';

  @override
  String get earlierLabel => 'EARLIER';

  @override
  String get tapToView => 'ለማየት ይንኩ';

  @override
  String get justNow => 'just now';

  @override
  String get statListings => 'ንቁ';

  @override
  String get statListingsSubtitle => 'ብድሮች እና ፍላጎቶች';

  @override
  String get statOffers => 'ቅናሾች';

  @override
  String get statOffersSubtitle => 'የቀረቡ ቅናሾች';

  @override
  String get statMatches => 'ተዛማጆች';

  @override
  String get statMatchesSubtitle => 'የተሳኩ ተዛማጆች';

  @override
  String get trustReputation => 'እምነት እና መልካም ስም';

  @override
  String get subscription => 'ደንበኝነት';

  @override
  String get upgradeToPro => 'ወደ Pro ያሳድጉ';

  @override
  String get viewPlansUpgrade => 'ዕቅዶችን ይመልከቱ እና ያሳድጉ';

  @override
  String get adminDashboard => 'Admin dashboard';

  @override
  String memberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get verified => 'የተረጋገጠ';

  @override
  String get districtNotSet => 'District not set';

  @override
  String get nipanzeDisclaimer =>
      'Nipanze ገንዘብ ሳይይዝ ጠያቂዎችን ከአቅራቢዎች ጋር ያገናኛል። ስምምነቶች በተጠቃሚዎች መካከል ብቻ ናቸው።';

  @override
  String get lenderRequired => 'የProvider ዕቅድ ያስፈልጋል';

  @override
  String get lenderRequiredSubtitle =>
      'ቅናሾችን ማቅረብ የአቅራቢ ዕቅድ አካል ነው (በPro ውስጥም ተካትቷል)። በብድር፣ Forex እና ፍላጎቶች ላይ ቅናሽ ለማቅረብ ያሳድጉ።';

  @override
  String get lenderTier => 'የአቅራቢ ዕቅድ';

  @override
  String get lenderTierDesc =>
      'በNipanze ላይ የተዋቀሩ ቅናሾችን ለማቅረብ እና በአቅርቦት ዘርፍ ለመሳተፍ ለሚፈልጉ።';

  @override
  String get everythingInFree => 'በነፃ ዕቅድ ያለው ሁሉ';

  @override
  String get lenderFeature1 => 'ሙሉ ውሎች ያሏቸውን ቅናሾች ያቅርቡ (ወለድ፣ ክፍያ፣ የክፍያ ሰሌዳ)';

  @override
  String get lenderFeature2 => 'ተሳታፊ የሆኑባቸውን የቅናሽ ዝርዝሮች ይመልከቱ';

  @override
  String get chooseLender => 'ለProvider ይመዝገቡ';

  @override
  String get notNow => 'Not now';

  @override
  String get paymentSecurityDisclaimer =>
      'Nipanze ገንዘብ አይይዝም ወይም አያንቀሳቅስም። የደንበኝነት ለውጦች በደህንነቱ በተጠበቀ የክፍያ ሂደት ይፈጸማሉ።';

  @override
  String get proRequired => 'Pro ዕቅድ ያስፈልጋል';

  @override
  String get proRequiredSubtitle =>
      'እንደ ብጁ የውል ሀሳቦች እና የላቁ ማጣሪያዎች ያሉ ባህሪያት ለPro ተጠቃሚዎች ብቻ ናቸው።';

  @override
  String get proTier => 'Pro ዕቅድ';

  @override
  String get proTierDesc => 'ቅድሚያ ያለው ታይነት፣ የተሻለ ማዛመድ እና ጠንካራ የገበያ አፈጻጸም።';

  @override
  String get everythingInLender => 'Everything in Provider';

  @override
  String get proFeature1 => 'የብድር ውሎች እና የForex ተመን ይጠቁሙ';

  @override
  String get proFeature2 => 'ቅድሚያ ያለው ታይነት እና የተሻለ ማዛመድ';

  @override
  String get proFeature3 => 'የተረጋገጠ ምልክት እና የተሻሉ የእምነት መረጃዎች';

  @override
  String get choosePro => 'ለPro ይመዝገቡ';

  @override
  String get plansAndPricing => 'Plans & pricing';

  @override
  String get chooseAccessTitle => 'Choose the access you need';

  @override
  String chooseAccessSubtitle(String flag, String country) {
    return 'One account can post requests and make offers. Prices match your account region ($flag $country).';
  }

  @override
  String get perMonth => 'በወር';

  @override
  String get freePlanSubtitle =>
      'Browse, watch listings, post basic requests, and accept offers.';

  @override
  String get freeFeature1 => 'Browse the marketplace';

  @override
  String get freeFeature2 => 'Post up to 2 active loan requests';

  @override
  String get freeFeature3 => 'Accept offers received';

  @override
  String get currentPlan => 'Current plan';

  @override
  String get useFree => 'Use Free';

  @override
  String choosePlan(String plan) {
    return 'Choose $plan';
  }

  @override
  String planSelectedMessage(String plan) {
    return '$plan selected. Secure payment activation will be available shortly.';
  }

  @override
  String get unlockDealTitle => 'ስምምነቱን ይክፈቱ';

  @override
  String get unlockDealAndContact => 'ስምምነቱን እና እውቂያውን ይክፈቱ';

  @override
  String get dealAgreementLocked => 'የስምምነት ሰነዱ ተቆልፏል';

  @override
  String get dealAgreementLockedSubtitle =>
      'ጠያቂውም አቅራቢውም ስምምነቱን አረጋግጠዋል። አሁን በቀጥታ ለመገናኘት የእውቂያ ዝርዝሮችን መክፈት ይችላሉ።';

  @override
  String includedInPlan(String plan) {
    return 'በ$plan ዕቅድዎ ውስጥ ተካትቷል';
  }

  @override
  String get unlimitedUnlocksSubtitle => 'ያለ ተጨማሪ ክፍያ ያልተገደበ የእውቂያ መክፈቻ።';

  @override
  String welcomeGiftUnlocks(int count) {
    return '🎁 የእንኳን ደህና መጡ ስጦታ — $count ነፃ መክፈቻዎች ቀርተዋል';
  }

  @override
  String get welcomeGiftSubtitle =>
      'ይህ ስምምነት ከነፃ መክፈቻዎችዎ አንዱን ይጠቀማል። ተጨማሪ መክፈቻዎች 5,000 UGX ያስከፍላሉ።';

  @override
  String get unlockFeeApplies => 'የመክፈቻ ክፍያ 5,000 UGX ነው';

  @override
  String get unlockFeeAppliesSubtitle =>
      'የእንኳን ደህና መጡ ነፃ መክፈቻዎን ተጠቅመዋል። ያልተገደቡ ነፃ መክፈቻዎችን ለማግኘት ወደ አቅራቢ ወይም Pro ያሳድጉ።';

  @override
  String get whatHappensNext => 'ቀጥሎ ምን ይሆናል?';

  @override
  String get step1Title => 'የእውቂያ ዝርዝሮች ይታያሉ';

  @override
  String get step1Desc => 'የሁለቱም ወገኖች ሕጋዊ ስም፣ ስልክ እና ኢሜይል ይጋራሉ።';

  @override
  String get step2Title => 'በቀጥታ መገናኘት';

  @override
  String get step2Desc => 'አሁን ከNipanze ውጭ ከተዋዋይዎ ጋር መገናኘት ይችላሉ።';

  @override
  String get step3Title => 'ግብይቱን ያጠናቅቁ';

  @override
  String get step3Desc => 'የብድር ስምምነቱን ያጠናቅቁና ገንዘቡን በቀጥታ ይለዋወጡ።';

  @override
  String get disclaimerNonCustodial =>
      'Nipanze ገንዘብ አይይዝም ወይም አያንቀሳቅስም። ለሁሉም የገንዘብ ግብይቶችና አለመግባባቶች እርስዎና ተዋዋይዎ ብቻ ኃላፊ ናችሁ።';

  @override
  String get payToUnlock => 'ለመክፈት 5,000 UGX ይክፈሉ';

  @override
  String get unlockWithFreeCredit => 'በነፃ ክሬዲት ይክፈቱ';

  @override
  String get unlockContactDetails => 'የእውቂያ ዝርዝሮችን ይክፈቱ';

  @override
  String get upgradeForUnlimited => 'ያልተገደቡ መክፈቻዎችን ለማግኘት ያሳድጉ';

  @override
  String get contactDetailsRevealed => 'የእውቂያ ዝርዝሮች ታይተዋል';

  @override
  String get connectionSuccessful => 'ግንኙነቱ ተሳክቷል። የእውቂያ ዝርዝሮቹ እነሆ፦';

  @override
  String get borrower => 'ተበዳሪ';

  @override
  String get lender => 'አቅራቢ';

  @override
  String get directContactNotice =>
      'ከNipanze ውጭ ግብይቱን ለማጠናቀቅ አሁን በቀጥታ ከተዋዋይዎ ጋር መገናኘት ይችላሉ።';

  @override
  String get done => 'ጨርስ';

  @override
  String planTitle(String plan) {
    return 'የ$plan ዕቅድ';
  }

  @override
  String get nonCustodialAccess => 'ገንዘብ ሳይይዝ መድረስ';

  @override
  String get howTrustWorks => 'How trust works';

  @override
  String get trustExplanation =>
      'Trust signals reflect only activity completed through Nipanze. They do not assess or imply off-platform repayment behaviour.';

  @override
  String get trustScore => 'የእምነት ውጤት';

  @override
  String get trustScoreNew => 'አዲስ';

  @override
  String get completeDealsToBuild => 'የእርስዎን ውጤት ለማሳደግ ውሎችን ያጠናቅቁ';

  @override
  String get noReviewsYet => 'ገና ግምገማ የለም';

  @override
  String successfulDeals(int count) {
    return '$count የተሳኩ ውሎች';
  }

  @override
  String get repeatParticipant => 'ተደጋጋሚ ተሳታፊ';

  @override
  String get notRepeatYet => 'ገና ተደጋጋሚ ተሳታፊ አይደለም';

  @override
  String get phoneVerified => 'ስልክ ተረጋግጧል';

  @override
  String get phoneNotVerified => 'ስልክ አልተረጋገጠም';

  @override
  String get publicTrustSignals =>
      'Public trust signals are based only on activity completed through Nipanze.';

  @override
  String get advancedFilters => 'Advanced Filters';

  @override
  String get advancedFiltersBadge => 'Pro · Narrow the marketplace feed';

  @override
  String get filterReset => 'Reset';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterApply => 'Apply filters';

  @override
  String get filterDone => 'Done';

  @override
  String get filterEmploymentType => 'Employment type';

  @override
  String get filterEmploymentSubtitle =>
      'Filter by the borrower\'s declared employment';

  @override
  String get filterIncomeRange => 'Monthly income range';

  @override
  String get filterIncomeSubtitle =>
      'Coarse brackets — exact income is never shown';

  @override
  String get filterQualitySignals => 'Listing quality signals';

  @override
  String get filterHasSuggestedTerms => 'Has suggested terms';

  @override
  String get filterHasSuggestedTermsSubtitle =>
      'Only Pro-posted listings that carry a locked interest rate, late fee, and repayment schedule';

  @override
  String get filterVerifiedBorrower => 'Verified borrower';

  @override
  String get filterVerifiedBorrowerSubtitle =>
      'Only requests from KYC-approved account holders';

  @override
  String get filterPrivacyNote =>
      'Employer names and exact income are never shown. Income brackets and employment categories are the only signals available, by design.';

  @override
  String get empGovEmployee => 'Government employee';

  @override
  String get empEmployedPrivate => 'Employed (private)';

  @override
  String get empSelfEmployed => 'Self-employed';

  @override
  String get empSmallBusinessOwner => 'Small business owner';

  @override
  String get empBusinessOwner => 'Business owner';

  @override
  String get empStudent => 'Student';

  @override
  String get empOther => 'Other';

  @override
  String get incomeUnder2m => 'Under 2M UGX / month';

  @override
  String get income2m5m => '2M – 5M UGX / month';

  @override
  String get income5m10m => '5M – 10M UGX / month';

  @override
  String get incomeOver10m => 'Over 10M UGX / month';

  @override
  String get iHold => 'I hold';

  @override
  String get rate => 'Rate';

  @override
  String get iNeed => 'I need';

  @override
  String get marketRate => 'Market rate';

  @override
  String get stepIncomeRepayment => 'Income & repayment';

  @override
  String get stepReviewPublish => 'Review & publish';

  @override
  String get requestALoan => 'Request a loan';

  @override
  String stepCounter(int current, int total, String subtitle) {
    return 'Step $current of $total · $subtitle';
  }

  @override
  String get subtitleLoanDetails => 'loan details';

  @override
  String get subtitleRepaymentContext => 'repayment context';

  @override
  String get subtitleReview => 'review';

  @override
  String get panelTheBasics => 'The basics';

  @override
  String get panelTheNumbers => 'The numbers';

  @override
  String get panelLocationDetails => 'Location and details';

  @override
  String get panelRepaymentSource => 'Repayment source';

  @override
  String get panelAbilityToRepay => 'Ability to repay';

  @override
  String get panelPreferredTerms => 'Preferred terms';

  @override
  String get requestTitleLabel => 'Request title';

  @override
  String get requestTitleHint => 'e.g. Delivery van for Kampala route';

  @override
  String get purposeLabel => 'Purpose';

  @override
  String get selectPurposeHint => 'Select purpose';

  @override
  String get describePurposeLabel => 'Describe your purpose';

  @override
  String amountLabelWithCurrency(String currency) {
    return 'መጠን ($currency)';
  }

  @override
  String get amountHintLoan => '7,000,000';

  @override
  String get durationLabel => 'Duration';

  @override
  String get durationHintMonths => '6 months';

  @override
  String get descriptionOptionalLabel => 'Description (optional)';

  @override
  String get descriptionOptionalHint => 'Add any context providers should know';

  @override
  String get incomeSourceLabel => 'Income source';

  @override
  String get incomeSourceHint => 'e.g. Salary, shop income, farming, side work';

  @override
  String get preferredRepaymentPlanLabel => 'Preferred repayment plan';

  @override
  String get selectRepaymentPlanHint => 'Select repayment plan';

  @override
  String repaymentAmountPerPeriodLabel(String currency) {
    return 'Repayment amount per period ($currency)';
  }

  @override
  String get repaymentAmountHint => 'e.g. 250,000';

  @override
  String get repaymentTimelineLabel => 'Repayment timeline & schedule';

  @override
  String get repaymentTimelineHint =>
      'e.g. Paid by the 5th of every month by 5:00 PM for 8 months';

  @override
  String get dueDayLabel => 'Due day / frequency';

  @override
  String get dueDayHint => 'Select due day (e.g. 5th of every month)';

  @override
  String get dueCutoffTimeLabel => 'Due cutoff time (for late fee timing)';

  @override
  String get dueCutoffTimeHint => 'Select due time (e.g. 5:00 PM)';

  @override
  String get timelineHelperText =>
      'Exact day & cutoff time used for late fee calculations';

  @override
  String get suggestedInterestRateLabel => 'Suggested interest rate (%)';

  @override
  String get suggestedLateFeeLabel => 'Suggested late payment fee (%)';

  @override
  String get suggestedRepaymentScheduleLabel => 'Suggested repayment schedule';

  @override
  String suggestedInstallmentAmountLabel(String currency) {
    return 'Suggested installment amount ($currency)';
  }

  @override
  String get validationTitleRequired => 'ርዕስ ያስገቡ';

  @override
  String get validationTitleMinLength => 'ቢያንስ 4 ቁምፊዎችን ይጠቀሙ';

  @override
  String get validationPurposeRequired => 'Select a purpose';

  @override
  String get validationPurposeContinue => 'Select a purpose to continue.';

  @override
  String get validationAmountRequired => 'መጠን ያስገቡ';

  @override
  String get validationValidNumber => 'ትክክለኛ ቁጥር ያስገቡ';

  @override
  String validationMinAmount(String currency, String min) {
    return 'Minimum $currency $min';
  }

  @override
  String validationMaxAmount(String currency, String max) {
    return 'Maximum $currency $max';
  }

  @override
  String get validationDurationRequired => 'Enter duration';

  @override
  String get validationDurationRange => '1 to 60 months';

  @override
  String get validationIncomeSourceRequired => 'Enter your repayment source';

  @override
  String get validationIncomeSourceDetail => 'Add a little more detail';

  @override
  String get validationRepaymentPlanRequired => 'Select a repayment plan';

  @override
  String get validationRepaymentPlanContinue =>
      'Select a repayment plan to continue.';

  @override
  String get validationRepaymentAmountRequired => 'Enter repayment amount';

  @override
  String get validationRepaymentAmountValid => 'Enter a valid amount';

  @override
  String get validationRepaymentTimelineRequired => 'Enter repayment timeline';

  @override
  String get validationRepaymentTimelineDetail => 'Add a clearer timeline';

  @override
  String get validationPercentRange => 'Use 0 to 100';

  @override
  String get btnContinue => 'Continue';

  @override
  String get btnPublishToMarketplace => 'Publish to marketplace';

  @override
  String get btnBack => 'Back';

  @override
  String get reviewYourRequest => 'Review your request';

  @override
  String get reviewConfirmDetails =>
      'Confirm the details before publishing to the marketplace.';

  @override
  String get reviewTitle => 'Title';

  @override
  String get reviewAmount => 'Amount';

  @override
  String get reviewDuration => 'ቆይታ';

  @override
  String get reviewPurpose => 'Purpose';

  @override
  String get reviewIncomeSource => 'Income source';

  @override
  String get reviewPreferredRepaymentPlan => 'Preferred repayment plan';

  @override
  String get reviewRepaymentAmount => 'Repayment amount';

  @override
  String get reviewRepaymentTimeline => 'Repayment timeline';

  @override
  String get reviewDescription => 'Description';

  @override
  String get reviewLockedTerms => 'Locked preferred terms';

  @override
  String get reviewPerPeriod => 'per period';

  @override
  String get reviewContactPrivacyNotice =>
      'Your contact details stay hidden until an offer is accepted and the unlock flow is completed.';

  @override
  String get requestSubmittedTitle => 'ጥያቄው ተልኳል';

  @override
  String get requestSubmittedContent =>
      'Your loan request is now live on the marketplace. Providers can review it and make offers.';

  @override
  String get couldNotPublishRequest => 'ይህን ጥያቄ ማተም አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get kycGateListing =>
      'Complete KYC verification before posting a listing.';

  @override
  String get notAllowedListing => 'መለያዎ ዝርዝር እንዲያትም አልተፈቀደለትም።';

  @override
  String infoBannerText(String currency, String min, String max) {
    return '$currency $min-$max · Up to 60 months · terms lock on publish';
  }

  @override
  String get termsLockedNotice => 'Locked when the request is published.';

  @override
  String get upgradeToProForTerms =>
      'Upgrade to Pro to suggest interest, late fee, and repayment terms.';

  @override
  String get purposeAgri => 'Agricultural equipment';

  @override
  String get purposeBusiness => 'Business expansion';

  @override
  String get purposeEdu => 'Education / School fees';

  @override
  String get purposeMedical => 'Emergency medical';

  @override
  String get purposeFarming => 'Greenhouse / Farming';

  @override
  String get purposeHome => 'Home improvement';

  @override
  String get purposeStock => 'Inventory / Stock';

  @override
  String get purposeLand => 'Land purchase';

  @override
  String get purposeLivestock => 'Livestock';

  @override
  String get purposeEnergy => 'Solar / Energy';

  @override
  String get purposeVehicle => 'Transport / Vehicle';

  @override
  String get purposeWater => 'Water & Sanitation';

  @override
  String get purposeWedding => 'Wedding / Event';

  @override
  String get purposeOther => 'Other';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planWeekly => 'Weekly';

  @override
  String get planOneTime => 'One-time payment';

  @override
  String get createForexRequestTitle => 'Create Forex Request';

  @override
  String get forexCurrencyHeld => 'Currency you hold';

  @override
  String get forexCurrencyNeeded => 'Currency you need';

  @override
  String get forexAmountToExchange => 'Amount to exchange';

  @override
  String get forexAmountHint => 'e.g. 100';

  @override
  String get forexPreferredRate => 'Preferred exchange rate';

  @override
  String get forexRateHint => 'e.g. 3700';

  @override
  String get forexSettlementPreference => 'Settlement preference';

  @override
  String get selectSettlementHint => 'Select settlement';

  @override
  String get forexPublishBtn => 'Publish forex request';

  @override
  String get kycGateForex =>
      'Complete KYC verification before posting a forex request.';

  @override
  String get couldNotPublishForex => 'Could not publish this forex request.';

  @override
  String get forexSettlementInPerson => 'በአካል';

  @override
  String get forexSettlementMobileMoney => 'በሞባይል ገንዘብ';

  @override
  String get forexSettlementBankTransfer => 'Bank transfer';

  @override
  String get forexSettlementOther => 'Other';

  @override
  String get forexRequestTitle => 'Forex details';

  @override
  String get myForexRequestsTitle => 'My forex requests';

  @override
  String get noForexRequestsYet => 'No forex requests yet.';

  @override
  String get listingDetailTitle => 'Loan details';

  @override
  String get needDetailTitle => 'የፍላጎቱ ዝርዝሮች';

  @override
  String get termLabel => 'ውል';

  @override
  String get loanTypeLabel => 'የብድር ዓይነት';

  @override
  String get aboutRequest => 'ስለ ጥያቄው';

  @override
  String get loanInstallmentLabel => 'Installment';

  @override
  String get loanInterestLabel => 'Interest';

  @override
  String get loanMonthlyFrequency => 'every month';

  @override
  String get loanWeeklyFrequency => 'every week';

  @override
  String get loanOneTimeFrequency => 'one time';

  @override
  String get notSpecified => 'አልተገለጸም';

  @override
  String get verifiedRequester => 'ጠያቂው ተረጋግጧል';

  @override
  String get timelineLabel => 'የጊዜ ሰሌዳ';

  @override
  String get trustLabel => 'እምነት';

  @override
  String get categoryDetailsLabel => 'የምድብ ዝርዝሮች';

  @override
  String get aboutNeedLabel => 'ስለ ፍላጎቱ';

  @override
  String get forexHoldLabel => 'ሊይ ያለኝ';

  @override
  String get forexNeedLabel => 'የምፈልገው';

  @override
  String get nearbyLabel => 'አቅራቢያ';

  @override
  String get flexibleLabel => 'ተለዋዋጭ';

  @override
  String offersCount(int count) {
    return '$count ጥቅሞች';
  }

  @override
  String get offersLabel => 'ቅናሾች';

  @override
  String get loanRequestTitle => 'Loan request';

  @override
  String get makeAnOffer => 'ቅናሽ ያቅርቡ';

  @override
  String get makeAnOfferToUnlock => 'Make an offer to unlock full details';

  @override
  String get onlyYourOfferVisible =>
      'Only your offer is visible here. The full bid book is visible to the borrower.';

  @override
  String get securedCollateralLabel => 'Secured';

  @override
  String get noCollateralLabel => 'No collateral';

  @override
  String get hasCollateralLabel => 'Has collateral';

  @override
  String get collateralLabel => 'Collateral';

  @override
  String get collateralPromptText =>
      'Choose whether this request is backed by an asset.';

  @override
  String get collateralDetailsLabel => 'Collateral details';

  @override
  String get collateralDetailsHint =>
      'e.g. Land title, car, electronics, equipment';

  @override
  String get collateralAssetRequired => 'Describe the collateral asset';

  @override
  String get collateralAssetDetailShort => 'Add a little more detail';

  @override
  String collateralValueLabel(String currency) {
    return 'Est. value ($currency)';
  }

  @override
  String get estimatedValueLabel => 'Estimated value';

  @override
  String get locationLabel => 'አካባቢ';

  @override
  String get offerSubmittedReviewNotice =>
      'Offer submitted. You can review your offer above.';

  @override
  String offerCountdownLabel(String time) {
    return '$time left';
  }

  @override
  String get expiredLabel => 'Expired';

  @override
  String get offerSentSuccessfully => 'Offer sent successfully.';

  @override
  String get interestRateLabel => 'Interest rate (%)';

  @override
  String get latePaymentFeeLabel => 'Late payment fee (%)';

  @override
  String get repaymentScheduleLabel => 'Repayment schedule';

  @override
  String get monthly => 'Monthly';

  @override
  String get weekly => 'Weekly';

  @override
  String get daily => 'Daily';

  @override
  String get oneTimePayment => 'One-time payment';

  @override
  String installmentAmountLabel(String currency) {
    return 'Installment amount ($currency)';
  }

  @override
  String get additionalExpectationsLabel => 'Additional expectations';

  @override
  String get optionalBorrowerNotesHint => 'Optional notes for the borrower';

  @override
  String get sendOffer => 'Send Offer';

  @override
  String get couldNotSendOffer => 'Could not send offer.';

  @override
  String get rateOfferedLabel => 'Rate offered';

  @override
  String get amountAvailableLabel => 'Amount available';

  @override
  String get forexAmountToServe => 'Amount to be served';

  @override
  String get forexServesLabel => 'Serves';

  @override
  String get amountToExchangeOut => 'Amount to exchange out';

  @override
  String get settlementTermsLabel => 'Settlement terms';

  @override
  String get activeListingLabel => 'Active listing';

  @override
  String get fundedLabel => 'Funded';

  @override
  String userVerificationStatus(String status) {
    return 'User verification status: $status';
  }

  @override
  String interestPercent(String value) {
    return '$value% interest';
  }

  @override
  String get proposedRepaymentPlanLabel => 'Proposed repayment plan';

  @override
  String get yourOfferLabel => 'Your offer';

  @override
  String lenderNumberLabel(int number) {
    return 'Provider #$number';
  }

  @override
  String lenderTextLabel(String id) {
    return 'Provider #$id';
  }

  @override
  String get fullOfferLabel => 'Full offer';

  @override
  String partialOfferLabel(int coverage) {
    return 'Partial · $coverage%';
  }

  @override
  String vsAskLabel(String value) {
    return '$value vs ask';
  }

  @override
  String get lenderNotesLabel => 'Provider notes';

  @override
  String get acceptOfferLabel => 'Accept offer';

  @override
  String get fullCoverageOfferLabel => 'Full coverage offer';

  @override
  String partialCoverageLabel(int coverage) {
    return 'Partial coverage · $coverage%';
  }

  @override
  String totalPayablePaymentsLabel(int periods) {
    return 'Total payable ($periods payments)';
  }

  @override
  String borrowingCostLabel(String amount) {
    return 'Borrowing cost: $amount';
  }

  @override
  String get mobileMoneyCheckoutTitle => 'ክፍያዎን ያጠናቅቁ';

  @override
  String get orderSummary => 'Order Summary';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get mobileMoney => 'Mobile Money';

  @override
  String get creditOrDebitCard => 'Credit / Debit Card';

  @override
  String get phoneOrAccount => 'Phone / Account Number';

  @override
  String get enterMobileNumber => 'Enter Mobile Money phone number';

  @override
  String payAmount(String amount) {
    return '$amount ይክፈሉ';
  }

  @override
  String get processingPayment => 'ክፍያ በመካሄድ ላይ ነው…';

  @override
  String get paymentSuccessful => 'Payment Successful!';

  @override
  String subscriptionActivated(Object plan) {
    return 'Your $plan subscription is now active.';
  }

  @override
  String get paymentFailed => 'Payment failed. Please try again.';

  @override
  String get paymentStep1 => 'Details';

  @override
  String get paymentStep2 => 'Processing';

  @override
  String get paymentStep3 => 'Done';

  @override
  String get paymentProcessingStep1 => 'ክፍያ በመጀመር ላይ…';

  @override
  String get paymentProcessingStep2 => 'Verifying payment…';

  @override
  String get paymentProcessingStep3 => 'Activating subscription…';

  @override
  String transactionRef(String ref) {
    return 'Ref: $ref';
  }

  @override
  String enterMobileNumberForProvider(String provider) {
    return '$provider phone number';
  }

  @override
  String mobileMoneyPromptHint(String provider) {
    return 'You\'ll receive a $provider prompt on your phone to approve the payment.';
  }

  @override
  String get prefilledFromAccount => 'Pre-filled from your account';

  @override
  String get editPhoneNumber => 'Edit';

  @override
  String get lockPhoneNumber => 'Lock';

  @override
  String get liveCalcTitle => 'Repayment breakdown';

  @override
  String get liveCalcLoanAmount => 'Loan amount';

  @override
  String get liveCalcPlan => 'Repayment plan';

  @override
  String get liveCalcDuration => 'Duration';

  @override
  String get liveCalcInstallment => 'Per period installment';

  @override
  String get liveCalcTotalPayments => 'Total payments';

  @override
  String get liveCalcTotalPayback => 'Total payback';

  @override
  String get liveCalcBorrowingCost => 'Borrowing cost';

  @override
  String get totalAmountPayableLabel => 'Total amount payable';

  @override
  String get totalInterestLabel => 'Total interest';

  @override
  String get liveCalcNoData =>
      'Fill in the fields above to see your repayment breakdown.';

  @override
  String get freeTermsBanner =>
      'Leave this blank — providers will propose their own terms. Upgrade to Pro to suggest rates.';

  @override
  String get offerReadOnlyNotice =>
      'Review the provider\'s proposed terms below. Accept or wait for a better offer.';

  @override
  String get sponsoredLabel => 'Sponsored';

  @override
  String get borrowerTermsMissing => '—';

  @override
  String get repaymentCalcFormula =>
      'installment × number of payments = total payback';

  @override
  String liveCalcWeeklyNote(int months, int count) {
    return 'Weekly plan: $months months × 4 = $count payments';
  }

  @override
  String liveCalcMonthlyNote(int count) {
    return '$count monthly payments';
  }

  @override
  String get liveCalcOneTimeNote => '1 lump-sum payment';

  @override
  String get kycGateTitle => 'Verify your identity first';

  @override
  String get kycGateBody =>
      'To post Loan, Forex or Needs requests and connect with Providers, you need to complete identity verification. It only takes a few minutes.';

  @override
  String get kycGatePendingTitle => 'Verification in review';

  @override
  String get kycGatePendingBody =>
      'Your identity documents are being reviewed. You\'ll be notified as soon as your account is approved.';

  @override
  String get kycGateRejectedTitle => 'Verification rejected';

  @override
  String get kycGateRejectedBody =>
      'Your KYC submission was not approved. Please re-submit with valid documents.';

  @override
  String get kycGateExpiredTitle => 'Verification expired';

  @override
  String get kycGateExpiredBody =>
      'Your KYC verification has expired. Please re-submit to continue posting requests.';

  @override
  String get kycStep1 => 'Submit your national ID or passport';

  @override
  String get kycStep2 => 'Wait for review (usually within 24 hours)';

  @override
  String get kycStep3 => 'Post requests once approved';

  @override
  String get kycGateCta => 'Start verification';

  @override
  String get kycGateResubmitCta => 'Re-submit verification';

  @override
  String get kycPageTitle => 'የማንነት ማረጋገጫ';

  @override
  String get kycStatusApproved => 'KYC ተፈቅዷል';

  @override
  String get kycStatusApprovedDesc => 'ማንነትዎ ተረጋግጧል። አሁን ማስታወቂያዎችን መፍጠር ይችላሉ።';

  @override
  String get kycStatusPending => 'በግምገማ ላይ';

  @override
  String get kycStatusPendingDesc => 'ሰነዶች ቀርበዋል። የአስተዳዳሪ ግምገማ በሂደት ላይ ነው።';

  @override
  String get kycStatusRejected => 'ውድቅ ተደርጓል';

  @override
  String get kycStatusRejectedDesc =>
      'ማመልከቻው ውድቅ ተደርጓል። እባክዎ ሰነዶቹን እንደገና ይጫኑና ያስገቡ።';

  @override
  String get kycStatusExpired => 'ጊዜው አልፏል';

  @override
  String get kycStatusExpiredDesc => 'የKYC ማረጋገጫዎ ጊዜው አልፏል። እባክዎ እንደገና ያረጋግጡ።';

  @override
  String get providerVerificationRequiredTitle => 'ተጨማሪ ማረጋገጫ ያስፈልጋል';

  @override
  String get providerVerificationRequiredDesc =>
      'ይህን አገልግሎት ከማቅረብዎ በፊት የአቅራቢ ማረጋገጫ ማጠናቀቅ ያስፈልጋል።';

  @override
  String get identityVerificationRequiredTitle => 'Nipanzeን ደህንነቱ የተጠበቀ እናድርግ';

  @override
  String get identityVerificationRequiredDesc =>
      'በNipanze ላይ ለመለጠፍ ወይም ለማቅረብ ማንነትዎን ያረጋግጡ።';

  @override
  String get startProviderVerificationBtn => 'የአቅራቢ ማረጋገጫ ጀምር';

  @override
  String get verifyIdentityBtn => 'ማንነትን አረጋግጥ';

  @override
  String get maybeLaterBtn => 'በኋላ ምናልባት';

  @override
  String get kycStatusNotSubmitted => 'አልቀረበም';

  @override
  String get kycStatusNotStarted => 'Not started';

  @override
  String get kycStatusNotSubmittedDesc => 'ዝርዝር ማተምን ለመክፈት ሰነዶችን ያስገቡ።';

  @override
  String get kycRejectionReason => 'የውድቅ ምክንያት';

  @override
  String get kycIdentityVerified => 'Identity verified';

  @override
  String kycExpires(String date) {
    return 'የሚያበቃው $date';
  }

  @override
  String get marketplaceAccessSummary => 'Marketplace access';

  @override
  String marketplaceAccessCount(int count) {
    return '$count of 5';
  }

  @override
  String get accessLoanRequests => 'Loan Requests';

  @override
  String get accessForexRequests => 'Forex Requests';

  @override
  String get accessNeedRequests => 'Need Requests';

  @override
  String get accessMakeOffers => 'Make Offers';

  @override
  String get accessOfferService => 'Offer a Service';

  @override
  String get accessUnlocked => 'Unlocked';

  @override
  String get accessLocked => 'Locked';

  @override
  String get profilePhotoUploading => 'Uploading profile picture';

  @override
  String get avatarImageTooLarge => 'Choose an image that is 5 MB or smaller.';

  @override
  String get avatarImageUnsupported => 'Choose a JPG, PNG, or WebP image.';

  @override
  String get additionalVerificationTitle => 'Additional Verification';

  @override
  String get additionalVerificationSubtitle =>
      'These categories require extra verification before you can offer them.';

  @override
  String get additionalVerificationEmpty =>
      'No provider categories currently require extra verification.';

  @override
  String get manageProviderCapabilities => 'Manage Provider Capabilities';

  @override
  String get kycPendingNotice =>
      'ሰነዶች ቀርበዋል፤ የአስተዳዳሪ ግምገማ በመካሄድ ላይ ነው። ብዙውን ጊዜ 1–2 የሥራ ቀናት ይወስዳል።';

  @override
  String get kycRequiredDocs => 'የሚያስፈልጉ ሰነዶች';

  @override
  String get kycRequiredDocsSubtitle =>
      'ግልጽና በቂ ብርሃን ያላቸውን ፎቶዎች ይስቀሉ። ሰነዶቹ በደህንነት ይቀመጣሉ።';

  @override
  String get kycDocNationalIdFront => 'ብሔራዊ መታወቂያ — ፊት';

  @override
  String get kycDocNationalIdFrontSubtitle => 'የኡጋንዳ ብሔራዊ መታወቂያዎ ፊት ግልጽ ፎቶ';

  @override
  String get kycDocNationalIdBack => 'ብሔራዊ መታወቂያ — ጀርባ';

  @override
  String get kycDocNationalIdBackSubtitle => 'የብሔራዊ መታወቂያዎ ጀርባ ግልጽ ፎቶ';

  @override
  String get kycDocSelfie => 'ከመታወቂያ ጋር የራስ ፎቶ';

  @override
  String get kycDocSelfieSubtitle => 'ብሔራዊ መታወቂያዎን ከፊትዎ ጎን ይያዙ';

  @override
  String get kycDocUploadedTapReplace => 'ተሰቅሏል — ለመተካት ይንኩ';

  @override
  String get kycDocUploadedUnderReview => 'ተሰቅሏል — በግምገማ ላይ';

  @override
  String get kycPrivacyNote =>
      'ማንነትዎ ለሌሎች የገበያ ቦታ ተሳታፊዎች ፈጽሞ አይታይም። ሰነዶቹ በNipanze አስተዳዳሪ ብቻ ይገመገማሉ።';

  @override
  String get kycSubmitForReview => 'ለግምገማ ያስገቡ';

  @override
  String get kycUploadAllDocs => 'ለማስገባት የመገለጫ ፎቶዎንና ሁሉንም አስፈላጊ ሰነዶች ይስቀሉ።';

  @override
  String get kycChooseSource => 'ምንጭ ይምረጡ';

  @override
  String get kycSourceCamera => 'ካሜራ';

  @override
  String get kycSourceLibrary => 'የፎቶ ማዕከል';

  @override
  String get kycDismiss => 'ዝጋ';

  @override
  String get referAndEarn => 'ይጋብዙ እና ያግኙ';

  @override
  String get yourReferralCode => 'የሪፈራል ኮድዎ';

  @override
  String get enterCode => 'Enter Code';

  @override
  String get shareLink => 'አገናኙን አጋራ';

  @override
  String get copyCode => 'ኮዱን ቅዳ';

  @override
  String get enterReferralCode => 'Enter referral code';

  @override
  String get referralCodeSubtitle =>
      'ጓደኛዎ ወደ Nipanze ከጋበዘዎት፣ ከታች የሪፈራል ኮዱን ያስገቡ።';

  @override
  String get referralCodeHint => 'ለምሳሌ JOHN1234';

  @override
  String get referralCodeLabel => 'Referral code';

  @override
  String get referralCodeOptionalLabel => 'የሪፈራል ኮድ (አማራጭ)';

  @override
  String get applyCode => 'Apply Code';

  @override
  String get totalReferrals => 'Total referrals';

  @override
  String get registered => 'Registered';

  @override
  String get qualified => 'Qualified';

  @override
  String get pendingRewards => 'Pending rewards';

  @override
  String get availableRewards => 'Available';

  @override
  String get totalEarned => 'ጠቅላላ ገቢ';

  @override
  String get totalPaid => 'Total paid';

  @override
  String get referralHistory => 'የሪፈራል ታሪክ';

  @override
  String get noReferralsYet => 'No referrals yet';

  @override
  String get noReferralsSubtitle =>
      'Shared referrals will appear here after signup.';

  @override
  String get referralCodeCopied => 'የሪፈራል ኮድ ተቀድቷል';

  @override
  String get referralCodeApplied => 'Referral code applied successfully!';

  @override
  String get privacyAndVisibility => 'Privacy & Visibility';

  @override
  String get blockedUsers => 'የታገዱ ተጠቃሚዎች';

  @override
  String get blockUser => 'Block User';

  @override
  String get blockUserConfirmTitle => 'Block this user?';

  @override
  String get blockUserConfirmBody =>
      'They will no longer be able to see or interact with your future Loan or Forex requests.';

  @override
  String get block => 'Block';

  @override
  String get unblock => 'እገዳውን አንሳ';

  @override
  String get unblockUserConfirmTitle => 'የዚህን ተጠቃሚ እገዳ ያንሱ?';

  @override
  String get unblockUserConfirmBody => 'መደበኛው የገበያ ቦታ ታይነት ደንብ እንደገና ይሠራል።';

  @override
  String get userBlocked => 'User blocked.';

  @override
  String get userUnblocked => 'የተጠቃሚው እገዳ ተነስቷል።';

  @override
  String get noBlockedUsers => 'የታገዱ ተጠቃሚዎች የሉም';

  @override
  String get noBlockedUsersSubtitle => 'የሚያግዷቸው ሰዎች እዚህ ይታያሉ።';

  @override
  String blockedOnDate(String date) {
    return 'በ$date ታግዷል';
  }

  @override
  String get invitePeopleAndTrackRewards => 'ሰዎችን ይጋብዙ እና ሽልማቶችን ይከታተሉ';

  @override
  String get codeGenerating => 'ኮድዎ እየተፈጠረ ነው…';

  @override
  String get inviteEarnDescription =>
      'Invite people to Nipanze and earn rewards when they complete the required qualifying actions.';

  @override
  String get stepShare => 'Share';

  @override
  String get stepSignUp => 'Sign Up';

  @override
  String get stepVerify => 'Verify';

  @override
  String get stepQualify => 'Qualify';

  @override
  String get stepEarn => 'Earn';

  @override
  String get registeredReferrals => 'Registered referrals';

  @override
  String get verifiedReferrals => 'Verified referrals';

  @override
  String get qualifiedReferrals => 'ብቁ ሪፈራሎች';

  @override
  String get notYetAvailable => 'Not yet available';

  @override
  String get readyToClaim => 'Ready to claim';

  @override
  String get lifetimeRewards => 'Lifetime rewards';

  @override
  String get alreadyPaid => 'Already paid';

  @override
  String get qualifiedTooltip =>
      'A qualified referral is someone you invited who completed the actions required for a referral reward.';

  @override
  String get subscriptionCurrency => 'የደንበኝነት ምንዛሬ';

  @override
  String subscriptionCurrencyDesc(
      String currency, String country, String dialCode) {
    return 'የደንበኝነት ምንዛሬዎ በተመዘገበው የስልክ ክልል ($dialCode) መሠረት $currency ($country) ሆኖ ተወስኗል።';
  }

  @override
  String get subscriptionCurrencyLocked =>
      'ለክፍያ ተኳኋኝነት ምንዛሬው በስልክዎ ክልል ይወሰናል፤ በእጅ መቀየር አይቻልም።';

  @override
  String get understood => 'ተረድቻለሁ';

  @override
  String get principalLossWarningTitle => 'Principal Loss Warning';

  @override
  String get belowTargetReturnTitle => 'Below Target Return Warning';

  @override
  String get sendAnyway => 'Send Offer Anyway';

  @override
  String get safetyToolkit => 'Safety Toolkit';

  @override
  String get safetyTips => 'Safety tips';

  @override
  String get reportListingOrUser => 'Report listing or user';

  @override
  String get supportAndHelp => 'Support & help';

  @override
  String get appLock => 'የመተግበሪያ ቁልፍ';

  @override
  String get appLockDescription =>
      'መተግበሪያው ከተዘጋ በኋላ ወይም ከ30 ሰከንድ በላይ ከበስተጀርባ ከቆየ ባዮሜትሪክ ወይም የመሣሪያ ፒን ይጠይቅ።';

  @override
  String get unlockNipanze => 'Unlock Nipanze';

  @override
  String get referralChecking => 'የሪፈራል ኮዱን በማረጋገጥ ላይ...';

  @override
  String get referralAccepted => 'የሪፈራል ኮዱ ተቀብሏል።';

  @override
  String get profilePicture => 'Profile Picture';

  @override
  String get profilePictureKycNote =>
      'Required for identity verification. Upload a clear photo of yourself.';

  @override
  String get affordabilityWarningTitle => 'Repayment may be too low';

  @override
  String affordabilityWarningBody(
      String currency, String total, String shortfall) {
    return 'Your total repayment of $currency $total is $currency $shortfall below the requested amount. Providers require a return — consider increasing your installment.';
  }

  @override
  String get affordabilityDialogTitle => 'Publish anyway?';

  @override
  String get affordabilityDialogBody =>
      'Your repayment terms appear lower than what most providers will accept. You can still publish, but you may not receive offers. Consider increasing your installment amount.';

  @override
  String paymentScheduleTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'instalments',
      one: 'instalment',
    );
    return 'PAYMENT SCHEDULE ($count $_temp0)';
  }

  @override
  String plusMoreCount(int count) {
    return '+$count more';
  }

  @override
  String get quickTermGuideLabel => 'QUICK TERM GUIDE';

  @override
  String get termGuideLow => '💡 Low Interest';

  @override
  String get termGuideFair => '🤝 Fair Terms';

  @override
  String get termGuideNegotiable => '📊 Negotiable';

  @override
  String get offerMeansForYou => 'What this offer means for you';

  @override
  String get totalRepayableLabel => 'Total repayable';

  @override
  String get effectiveInterestLabel => 'Effective interest';

  @override
  String get loanAmountLabel => 'Loan amount';

  @override
  String get highEffectiveRateWarning =>
      'This offer has a relatively high effective rate. Consider negotiating or waiting for a lower offer.';

  @override
  String get allowInstitutionMatchingLabel => 'Allow institution matching';

  @override
  String get allowInstitutionMatchingSubtitle =>
      'Let verified agents from your bank or institution discover your loan requests for tailored offers.';

  @override
  String get filterInstitutionMatches => 'Institution matches';

  @override
  String get filterInstitutionMatchesSubtitle =>
      'Only opted-in loan requests matching your institution.';

  @override
  String get filterInstitutionMatchesIneligible =>
      'Set your institution in Profile → Bank & Professional to enable this filter.';

  @override
  String get filterSmartMatchingSection => 'Smart matching';

  @override
  String get institutionTypeBank => 'Bank';

  @override
  String get institutionTypeSacco => 'SACCO';

  @override
  String get institutionTypeMfi => 'Microfinance (MFI)';

  @override
  String get institutionTypeCreditCompany => 'Credit Company';

  @override
  String get institutionTypeForex => 'Forex exchange';

  @override
  String get institutionTypeCompany => 'Company';

  @override
  String get contactDetailsTitle => 'Contact Details';

  @override
  String get dealAgreementCreated => 'Deal Agreement Created';

  @override
  String get dealAgreementCreatedSubtitle =>
      'You can now contact the other party to move forward with your deal.';

  @override
  String get contactTheOtherParty => 'Contact the Other Party';

  @override
  String get detailsOnlyVisibleToYou =>
      'These details are only visible to you.';

  @override
  String get contactInfoLocked => 'የእውቂያ መረጃው ተቆልፏል';

  @override
  String get contactInfoLockedSubtitle =>
      'ተቃራኒውን ወገን በቀጥታ ለመደወል፣ ኢሜይል ወይም WhatsApp ለመላክ የእውቂያ ዝርዝሮቹን ይክፈቱ።';

  @override
  String get oneTimeUnlockFee => 'One-time unlock fee';

  @override
  String get revealsContactInfoNotice =>
      'Reveals contact info for this deal only.';

  @override
  String get oppositePartyContact => 'Opposite Party Contact';

  @override
  String successfulDealsCount(int count) {
    return '$count Matches';
  }

  @override
  String reviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String get emailAddressLabel => 'የኢሜይል አድራሻ';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get callAction => 'Call';

  @override
  String get emailAction => 'Email';

  @override
  String get chatAction => 'Chat';

  @override
  String get safetyFirstTitle => 'Safety First';

  @override
  String get safetyFirstDesc =>
      'Communicate responsibly. Nipanze is non-custodial and does not mediate or guarantee any transaction.';

  @override
  String get goToMyDeals => 'Go to My Deals';

  @override
  String get backToActivity => 'Back to activity';

  @override
  String get previewDeal => 'Preview Deal';

  @override
  String get reachOutToLenderDirectly => 'Reach out to the provider directly';

  @override
  String get reachOutToBorrowerDirectly => 'Reach out to the borrower directly';

  @override
  String get nipanzeDisclaimerCardText =>
      'Nipanze doesn’t hold funds or mediate the deal.\nConfirm details before you send anything.';

  @override
  String get phoneCopiedToClipboard => 'ስልክ ቁጥሩ ወደ ቅንጥብ ሰሌዳ ተቀድቷል';

  @override
  String get emailCopiedToClipboard => 'የኢሜይል አድራሻው ወደ ቅንጥብ ሰሌዳ ተቀድቷል';

  @override
  String get whatsappCopiedToClipboard => 'የWhatsApp ቁጥሩ ወደ ቅንጥብ ሰሌዳ ተቀድቷል';

  @override
  String get notProvided => 'አልቀረበም';

  @override
  String get viewOppositePartyContact => 'View Opposite Party Contact';

  @override
  String get tapToViewContactDetails =>
      'Tap to view contact details for the opposite party.\nFinal terms are solely between borrower and provider.';

  @override
  String get needsRequestTitle => 'Needs request';

  @override
  String get createNeedsRequestTitle => 'የፍላጎት ጥያቄ ይለጥፉ';

  @override
  String get needsTitleLabel => 'የፍላጎት ርዕስ';

  @override
  String get needsTitleHint => 'e.g. Solar kit for my shop';

  @override
  String get needsTitleReplacePrompt => 'በቅንፍ ውስጥ ያለውን ጽሑፍ በዝርዝሮችዎ ይተኩ።';

  @override
  String get clearInput => 'Clear';

  @override
  String get needsCategoryLabel => 'ምድብ';

  @override
  String get needsSpecificationLabel => 'ዝርዝር መግለጫ';

  @override
  String get needsSpecificationHint =>
      'Describe what you need, quantity, quality, and any delivery expectations.';

  @override
  String get needsSpecificationRequired => 'የሚያስፈልግዎትን ይግለጹ';

  @override
  String get needsSpecificationMinLength => 'ቢያንስ 12 ቁምፊዎችን ይጠቀሙ';

  @override
  String needsBudgetLabel(String currency) {
    return 'በጀት ($currency)';
  }

  @override
  String get needsBudgetHint => 'ለምሳሌ፦ 500000';

  @override
  String get needsBudgetHelper => 'አቅራቢዎች ዋጋ እንዲጠቁሙ ከፈለጉ 0 ያስገቡ።';

  @override
  String get needsLocationRequired => 'አካባቢ ይምረጡ';

  @override
  String get needsCustomLocationLabel => 'Enter custom location';

  @override
  String get needsCustomLocationHint =>
      'e.g. Jinja, Fort Portal, or local area';

  @override
  String get needsUrgencyLabel => 'አስቸኳይነት';

  @override
  String get needsPublishBtn => 'የፍላጎት ጥያቄውን ያትሙ';

  @override
  String get needsPreviewBtn => 'ጥያቄውን ቅድመ እይታ ይመልከቱ';

  @override
  String get needsPreviewTitle => 'ጥያቄዎን ይከልሱ';

  @override
  String get needsPreviewEdit => 'አስተካክል';

  @override
  String get needsRequestSubmittedContent =>
      'የፍላጎት ጥያቄዎ አሁን በገበያ ቦታው ላይ ታይቷል። አቅራቢዎች ገምግመው መልስ ሊሰጡ ይችላሉ።';

  @override
  String needsBudgetPreview(String currency, String amount) {
    return 'በጀት፦ $currency $amount';
  }

  @override
  String get needsCategoryBusinessEquipment => 'መሣሪያዎች ለንግድ';

  @override
  String get needsCategoryInventory => 'የእቃ ክምችት';

  @override
  String get needsCategoryAgriculture => 'ግብርና';

  @override
  String get needsCategoryEducation => 'ትምህርት';

  @override
  String get needsCategoryHealth => 'ጤና';

  @override
  String get needsCategoryHomeEnergy => 'ቤት እና ኃይል';

  @override
  String get needsCategoryCommunity => 'ማህበረሰብ';

  @override
  String get needsCategoryTechnology => 'ቴክኖሎጂ';

  @override
  String get needsCategoryTransport => 'መጓጓዣ';

  @override
  String get needsUrgencyUrgent => 'አስቸኳይ';

  @override
  String get needsUrgencyWithin30Days => 'በ30 ቀናት ውስጥ';

  @override
  String get needsUrgencyThisMonth => 'በዚህ ወር';

  @override
  String get needsUrgencyFlexible => 'ተለዋዋጭ';

  @override
  String get needsCategoryTravelInternational => 'ጉዞ እና ዓለም አቀፍ';

  @override
  String get needsCategoryMachineryEquipment => 'ማሽኖች እና መሣሪያዎች';

  @override
  String get needsCategoryProfessionalServices => 'ሙያዊ አገልግሎቶች';

  @override
  String get needsCategoryTransportLogistics => 'መጓጓዣ እና ሎጂስቲክስ';

  @override
  String get needsCategorySpecializedProducts => 'ልዩ ምርቶች እና ግዥ';

  @override
  String get needsMakeOffer => 'Make an Offer';

  @override
  String get needsProviderOffers => 'Provider Offers';

  @override
  String get needsAcceptOffer => 'Accept Offer';

  @override
  String get providerServicesTitle => 'አቅራቢ አገልግሎቶች';

  @override
  String get providerServicesSubtitle => 'ሰዎች በምን እንደሚረዷቸው ይንገሯቸው።';

  @override
  String get financialServicesCategory => 'ብድር እና ፋይናንስ';

  @override
  String get financialServicesDesc => 'የግል፣ የንግድ፣ የንብረት እና የንብረት ፋይናንስ።';

  @override
  String get bankLoanAgentCapability => 'Bank Loan Agent';

  @override
  String get moneyLenderPrivateLenderCapability => 'የግል የፋይናንስ አገልግሎት አቅራቢ';

  @override
  String get financialAdvisoryCapability => 'Financial Advisory';

  @override
  String get forexCurrencyExchangeCapability => 'የውጭ ምንዛሬ ልውውጥ';

  @override
  String get loanServicesCapability => 'Loan Services';

  @override
  String get saccoMicrofinanceCapability => 'SACCO / Microfinance Services';

  @override
  String get otherFinancialServicesCapability => 'Other Financial Services';

  @override
  String get organisationOptional => 'Your Organisation (optional)';

  @override
  String get organisationSubtitle =>
      'Add your institution, business or organisation and your role so requesters know who you represent.';

  @override
  String get organisationHint => 'e.g. Equity Bank, Hans Finance, ABC Forex';

  @override
  String get organisationLabel => 'Institution / Bank / Organisation';

  @override
  String get roleOptional => 'Your Role (optional)';

  @override
  String get roleHint => 'e.g. Independent Loan Provider, Bank Agent';

  @override
  String get showProfessionalTagProvider => 'Show professional tag';

  @override
  String get showProfessionalTagProviderSubtitle =>
      'Display your services, institution and role label on offers.';

  @override
  String get allowInstitutionMatchingProvider => 'Allow smart matching';

  @override
  String get allowInstitutionMatchingProviderSubtitle =>
      'Let relevant requests find your offers.';

  @override
  String get allowSmartMatchingProvider => 'Allow smart matching';

  @override
  String get allowSmartMatchingProviderSubtitle =>
      'Let relevant requests find your offers.';

  @override
  String servicesCount(int count) {
    return '$count services';
  }

  @override
  String get zeroServicesAdded => '0 አገልግሎቶች ታክለዋል';

  @override
  String get addServices => 'አገልግሎቶች ጨምር';

  @override
  String get addService => 'አገልግሎት ያክሉ';

  @override
  String get providerVerified => 'Provider Verified';

  @override
  String get selfDeclared => 'Self-declared';

  @override
  String get yourServices => 'አገልግሎቶችዎ';

  @override
  String get yourServicesSubtitle => 'Manage the services you offer to others';

  @override
  String get noServicesYet => 'እስካሁን ምንም አገልግሎት አልተጨመረም';

  @override
  String get noServicesYetSubtitle =>
      'ተስማሚ እድሎችን ለማግኘት ሊያቀርቡት የሚችሉትን ያክሉ፤ በፍላጎቶች ላይም ቅናሾች ያቅርቡ።';

  @override
  String get chooseCategory => 'ምድብ ይምረጡ';

  @override
  String get chooseCapabilities => 'Choose Capabilities';

  @override
  String get marketingAndPromotion => 'Marketing & Promotion';

  @override
  String get socialMediaMarketing => 'Social Media Marketing';

  @override
  String get tiktokPromotion => 'TikTok Promotion';

  @override
  String get instagramPromotion => 'Instagram Promotion';

  @override
  String get youtubePromotion => 'YouTube Promotion';

  @override
  String get facebookPromotion => 'Facebook Promotion';

  @override
  String get influencerMarketing => 'Influencer Marketing';

  @override
  String get contentCreation => 'Content Creation';

  @override
  String get productReviews => 'Product Reviews';

  @override
  String get eventPromotion => 'Event Promotion';

  @override
  String get whatsAppCommunityPromotion => 'WhatsApp / Community Promotion';

  @override
  String get affiliateMarketing => 'Affiliate Marketing';

  @override
  String get advertisingCampaigns => 'Advertising Campaigns';

  @override
  String get brandPromotion => 'Brand Promotion';

  @override
  String get otherMarketingServices => 'Other Marketing Services';

  @override
  String get iHaveAnAudience => 'I Have an Audience';

  @override
  String get whereIsYourAudience => 'Where is your audience?';

  @override
  String get selectAudiencePlatforms => 'Select all that apply';

  @override
  String get audiencePlatformTikTok => 'TikTok';

  @override
  String get audiencePlatformInstagram => 'Instagram';

  @override
  String get audiencePlatformYouTube => 'YouTube';

  @override
  String get audiencePlatformFacebook => 'Facebook';

  @override
  String get audiencePlatformWhatsApp => 'WhatsApp';

  @override
  String get audiencePlatformOther => 'Other';

  @override
  String get tellBusinessesAboutYourAudience =>
      'Tell businesses about your audience';

  @override
  String get audienceFollowersMembersCount => 'የተከታዮች / አባላት ብዛት';

  @override
  String get audienceMainLocation => 'የተመልካቾች ዋና አካባቢ';

  @override
  String get audienceMainInterest => 'የተመልካቾች ዋና ፍላጎት / ምድብ';

  @override
  String get declaredAudience => 'Declared audience';

  @override
  String get addSelected => 'Add Selected';

  @override
  String get removeService => 'አገልግሎትን አስወግድ';

  @override
  String get removeServiceConfirm => 'ይህን አገልግሎት ከመገለጫዎ ማስወገድ እርግጠኛ ነዎት?';

  @override
  String get providerOpportunitiesTitle =>
      'People are looking for what you provide';

  @override
  String get workProfileTitle => 'የሥራ መገለጫ';

  @override
  String get workProfileSubtitle => 'የሚፈልጓቸውን ሥራዎች ከሚያቀርቧቸው አገልግሎቶች ለይተው ይግለጹ።';

  @override
  String get workProfilesDisabled => 'የሥራ መገለጫዎች ገና አልነቁም።';

  @override
  String get addWorkProfile => 'የሥራ መገለጫ ያክሉ';

  @override
  String get noWorkProfilesYet =>
      'ገና የሥራ መገለጫ የለም። ሊሰሩት የሚችሉትን ሥራ ሰዎች እንዲያውቁ አንድ ያክሉ።';

  @override
  String get jobOpportunitiesUnavailable =>
      'የሥራ ማዛመድ ገና አይገኝም። መገለጫዎ ለወደፊት ማዛመድ ይቀመጣል፤ የተረጋገጠ ምልክት ግን አይፈጥርም።';

  @override
  String get jobRole => 'የሥራ ሚና';

  @override
  String get workTypes => 'የሥራ አይነቶች';

  @override
  String get qualifications => 'ብቃቶች';

  @override
  String get experience => 'ልምድ';

  @override
  String get availability => 'መገኘት';

  @override
  String get fullTime => 'ሙሉ ጊዜ';

  @override
  String get partTime => 'ከፊል ጊዜ';

  @override
  String get contract => 'ውል';

  @override
  String get weekends => 'ቅዳሜና እሁድ';

  @override
  String get preferredLocation => 'የሚመረጥ አካባቢ';

  @override
  String get flexible => 'ተለዋዋጭ';

  @override
  String get onsite => 'በሥራ ቦታ';

  @override
  String get remote => 'ከርቀት';

  @override
  String get hybrid => 'ድብልቅ';

  @override
  String get expectedPay => 'የሚጠበቀው ክፍያ';

  @override
  String get payOpen => 'ክፍያው በውይይት ይወሰናል';

  @override
  String get per => 'በ';

  @override
  String get payPeriod => 'Period';

  @override
  String get perHour => 'በሰዓት';

  @override
  String get perDay => 'በቀን';

  @override
  String get perWeek => 'በሳምንት';

  @override
  String get perProject => 'በፕሮጀክት';

  @override
  String get languages => 'ቋንቋዎች';

  @override
  String get profileSummary => 'የመገለጫ ማጠቃለያ';

  @override
  String get saveWorkProfile => 'የሥራ መገለጫውን አስቀምጥ';

  @override
  String get deactivateWorkProfile => 'የሥራ መገለጫውን አቦዝን';

  @override
  String get deactivateWorkProfileConfirm =>
      'ይህ የሥራ መገለጫውን ይደብቃል፤ የአገልግሎት ችሎታዎችዎን ግን አያስወግድም።';

  @override
  String get deactivate => 'አቦዝን';

  @override
  String get inactive => 'የቦዘነ';

  @override
  String get edit => 'አስተካክል';

  @override
  String get retry => 'እንደገና ይሞክሩ';

  @override
  String get requiredField => 'Required';

  @override
  String get viewOpportunities => 'View opportunities';

  @override
  String get addYourServices => 'Add your services';

  @override
  String get canYouHelp => 'Can you help people with something?';

  @override
  String get youDontProvideThisService =>
      'You don\'t provide this service yet.';

  @override
  String addCapabilityAction(String capability) {
    return 'Add $capability';
  }

  @override
  String opportunitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opportunities',
      one: '1 opportunity',
    );
    return '$_temp0';
  }

  @override
  String get navHome => 'መነሻ';

  @override
  String get navPost => 'Post';

  @override
  String get navActivity => 'እንቅስቃሴ';

  @override
  String get postChoiceTitle => 'ምን መለጠፍ ይፈልጋሉ?';

  @override
  String get postLoanAction => 'ብድር';

  @override
  String get postLoanSubtitle => 'የብድር ጥያቄ ይፍጠሩ';

  @override
  String get postForexAction => 'የውጭ ምንዛሬ';

  @override
  String get postForexSubtitle => 'የምንዛሬ ልውውጥ ጥያቄ ይፍጠሩ';

  @override
  String get postNeedAction => 'ፍላጎት';

  @override
  String get postNeedSubtitle => 'ፍላጎት ይፍጠሩ';

  @override
  String get forYouTitle => 'For You';

  @override
  String get basedOnInterests => 'በፍላጎቶችዎ ላይ ተመስርቶ';

  @override
  String get peopleLookingForServices => 'ሰዎች የሚያቀርቡትን እየፈለጉ ነው';

  @override
  String get addYourServicesPrompt => 'Can you help people with something?';

  @override
  String get whatCanYouHelpWith => 'ሰዎችን በምን መርዳት ይችላሉ?';

  @override
  String get whatCanYouHelpWithSubtitle =>
      'የሚያቀርቡትን ይንገሩን፤ እርዳታዎን ከሚፈልጉ ሰዎች ጋር እናገናኝዎታለን።';

  @override
  String get addYourServicesCta => 'አገልግሎቶችዎን ያክሉ';

  @override
  String get newCategoriesAvailable => 'አዳዲስ ምድቦች አሉ';

  @override
  String newCategoriesAvailableSubtitle(Object categories) {
    return '$categories አዳዲስ ምድቦችን ጨምረናል። እዚያ ሊያቀርቡት የሚችሉት ነገር ሊኖር ይችላል።';
  }

  @override
  String get exploreNewCategoriesCta => 'አዳዲስ ምድቦችን ያስሱ';

  @override
  String matchingNeedsSubtitle(int count) {
    return '$count አዲስ ጥያቄዎች ከአገልግሎቶችዎ ጋር ይዛመዳሉ።';
  }

  @override
  String get seeOpportunitiesCta => 'እድሎችን ይመልከቱ';

  @override
  String get discoveryQuestionTitle => 'A quick question';

  @override
  String get discoveryBusinessTitle => 'የንግድ ድጋፍ ያግኙ';

  @override
  String get discoveryTravelTitle => 'በNipanze ጉዞ ያቅዱ';

  @override
  String get discoveryEducationTitle => 'የሙያ እድሎችን ያስሱ';

  @override
  String get discoveryFinancialTitle => 'የፋይናንስ አማራጮችን ያስሱ';

  @override
  String get discoveryBusinessQuestion =>
      'ሰዎች የሚያቀርቧቸውን መሣሪያዎች፣ መጓጓዣ፣ ግዥ እና የንግድ አገልግሎቶች ይመልከቱ። ንግድዎ የሚፈልገውን ለመለጠፍ + ይጫኑ።';

  @override
  String get discoveryTravelQuestion =>
      'የጉዞ አገልግሎት ወይም የጉዞ እቅድ እገዛ ለመጠየቅ Nipanzeን ይጠቀሙ፤ ከሚረዱዎት አቅራቢዎች ጋር ይገናኙ።';

  @override
  String get discoveryEducationQuestion =>
      'የሥራ ልምምድና የሙያ እድገት ጥያቄዎችን ይመልከቱ፤ የሚስቡዎትን እድሎች ከሚያቀርቡ ሰዎች ጋር ይገናኙ።';

  @override
  String get discoveryFinancialQuestion =>
      'የብድር ቅናሾችን ያወዳድሩ ወይም በNipanze ምንዛሬ ለመቀየር ሰዎችን ያግኙ።';

  @override
  String get discoveryEquipment => 'Equipment';

  @override
  String get discoveryLogistics => 'Logistics';

  @override
  String get discoveryServices => 'Services';

  @override
  String get discoveryProcurement => 'Procurement';

  @override
  String get discoveryYes => 'Yes';

  @override
  String get discoveryLater => 'Maybe later';

  @override
  String get discoveryNotNow => 'Not now';

  @override
  String get discoveryNo => 'No';

  @override
  String get discoveryLoans => 'Loans';

  @override
  String get discoveryForex => 'Forex';

  @override
  String get discoveryBoth => 'Both';

  @override
  String get discoveryTravelCta => 'የጉዞ እገዛ ያግኙ';

  @override
  String get discoveryEducationCta => 'የሥራ እድሎችን ይመልከቱ';

  @override
  String get discoveryBusinessCta => 'የንግድ አገልግሎቶችን ያግኙ';

  @override
  String get discoveryFinancialCta => 'የፋይናንስ አማራጮችን ያስሱ';

  @override
  String get discoveryOptionsTooltip => 'የግኝት አማራጮች';

  @override
  String get discoveryHideQuestion => 'ይህን ጥያቄ ደብቅ';

  @override
  String get discoveryFewerQuestions => 'እንደዚህ ያሉ ጥያቄዎችን ቀንስ';

  @override
  String get discoverySkip => 'Skip';

  @override
  String get discoveryPostRequest => 'ጥያቄ ይለጥፉ';

  @override
  String get discoveryExploreOpportunities => 'እድሎችን ያስሱ';

  @override
  String get savedPlansTitle => 'ዕቅዶች እና ፍላጎቶች';

  @override
  String get savedPlansEmptyTitle => 'እስካሁን የተቀመጡ ዕቅዶች የሉም';

  @override
  String get savedPlansEmptySubtitle =>
      'ከግኝት ጥያቄዎች የሚያስቀምጧቸው የግል ዕቅዶችና ፍላጎቶች እዚህ ይታያሉ።';

  @override
  String get savedInterestsHeading => 'የተቀመጡ ፍላጎቶች';

  @override
  String get savedPlansHeading => 'የተቀመጡ ዕቅዶች';

  @override
  String get savedInterestRemove => 'ፍላጎቱን አስወግድ';

  @override
  String get savedPlanActions => 'የዕቅድ እርምጃዎች';

  @override
  String get savedPlanEdit => 'አስተካክል';

  @override
  String get savedPlanDelete => 'ሰርዝ';

  @override
  String get savedPlanReminderSet => 'ማስታወሻ ተዘጋጅቷል';

  @override
  String savedPlanUpdated(String date) {
    return 'በ$date ተዘምኗል';
  }

  @override
  String get savedPlanTravel => 'ጉዞ';

  @override
  String get savedPlanEducationCareer => 'ትምህርት እና ሙያ';

  @override
  String get savedPlanBusiness => 'ንግድ';

  @override
  String get savedPlanFinancial => 'ፋይናንስ';

  @override
  String get savedPlanGeneral => 'አጠቃላይ';

  @override
  String get savedPlanNoDetails => 'እስካሁን ዝርዝሮች አልተጨመሩም';

  @override
  String get savedPlanDeleteTitle => 'ዕቅዱን ይሰርዙ?';

  @override
  String get savedPlanDeleteConfirmation => 'ይህ ከመለያዎ የተቀመጠውን የግል ዕቅድ ያስወግዳል።';

  @override
  String get savedPlanCancel => 'ይቅር';

  @override
  String get savedPlanEditTitle => 'ዕቅዱን አስተካክል';

  @override
  String get savedPlanName => 'የዕቅድ ስም';

  @override
  String get savedPlanDestination => 'መድረሻ';

  @override
  String get savedPlanPreferredLocation => 'የሚመረጥ አካባቢ';

  @override
  String get savedPlanTimeframe => 'ግምታዊ የጊዜ ማዕቀፍ';

  @override
  String get savedPlanAddDate => 'የሚጠበቀውን ቀን ያክሉ';

  @override
  String get savedPlanReminder => 'ማስታወሻ';

  @override
  String get savedPlanNoReminder => 'ማስታወሻ የለም';

  @override
  String get savedPlanOneWeekBefore => 'ከአንድ ሳምንት በፊት';

  @override
  String get savedPlanOneMonthBefore => 'ከአንድ ወር በፊት';

  @override
  String get savedPlanSave => 'አስቀምጥ';

  @override
  String get savedPlanStartingLocation => 'መነሻ አካባቢ';

  @override
  String get savedPlanAssistanceNeeded => 'የሚያስፈልገው እገዛ';

  @override
  String get savedPlanWhatWouldHelp => 'ምን ይጠቅማል?';

  @override
  String postDurationActiveDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ለ$days ቀናት ንቁ ነው።',
      one: 'ለ1 ቀን ንቁ ነው።',
    );
    return '$_temp0';
  }

  @override
  String postDurationFullNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your request will be active for $days days.',
      one: 'Your request will be active for 1 day.',
    );
    return '$_temp0';
  }

  @override
  String get postDurationNotice =>
      'Your request will automatically expire after this period.';

  @override
  String get nationalityUgandan => 'ኡጋንዳዊ';

  @override
  String get nationalityKenyan => 'ኬንያዊ';

  @override
  String get nationalityTanzanian => 'ታንዛኒያዊ';

  @override
  String get nationalityRwandan => 'ሩዋንዳዊ';

  @override
  String get nationalityNigerian => 'ናይጄሪያዊ';

  @override
  String get nationalitySouthAfrican => 'ደቡብ አፍሪካዊ';

  @override
  String get nationalityEgyptian => 'ግብፃዊ';

  @override
  String get nationalityCongoleseDrc => 'ኮንጎዊ (DRC)';

  @override
  String get nationalityBurundian => 'ቡሩንዳዊ';

  @override
  String get nationalitySouthSudanese => 'ደቡብ ሱዳናዊ';

  @override
  String get nationalitySomali => 'ሶማሊያዊ';

  @override
  String get iWantJobs => 'I want jobs';

  @override
  String get iWantJobsSubtitle =>
      'Configure a work-seeking profile for this category';

  @override
  String get searchCategories => 'Search categories';

  @override
  String get searchCatalog => 'Search categories, services and roles';

  @override
  String get catalogNoMatch => 'No match';

  @override
  String get requestService => 'Request a service';

  @override
  String get catalogRequestSubmitted => 'Service request submitted';

  @override
  String get reportContent => 'Report content';

  @override
  String get contentReportSubmitted => 'Report submitted';

  @override
  String get providerSafetyMedical =>
      'Nipanze does not provide medical advice or guarantee care. Procedures require a licensed provider, consent, and an emergency referral facility.';

  @override
  String get providerSafetyInvestment =>
      'Nipanze does not hold funds, give investment advice, or guarantee returns.';

  @override
  String get providerSafetyTraditional =>
      'Do not claim to cure illness or guarantee outcomes. Traditional healing is subject to local rules.';

  @override
  String get providerSafetyWellness =>
      'Massage and spa listings are for therapeutic and wellness services only. Sexual services are prohibited.';

  @override
  String get providerSafetyAcademic =>
      'Get guidance and feedback. Submitting someone else\'s work as your own can get you expelled.';

  @override
  String get providerSafetyDomestic =>
      'Never include an exact home address in a public profile or listing.';

  @override
  String get noMatchingJobOpportunities =>
      'ገና የሚስማሙ የሥራ እድሎች የሉም። ጥያቄዎች ሲለጠፉ እድሎች እዚህ ይታያሉ።';

  @override
  String get selectAtLeastOneRole => 'ቢያንስ አንድ የሥራ ሚና ይምረጡ';

  @override
  String qualificationsDeclared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ብቃቶች ታውጇል',
      one: '1 ብቃት ታውጇል',
    );
    return '$_temp0';
  }

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roles',
      one: '1 role',
    );
    return '$_temp0';
  }

  @override
  String get providerTypeChange => 'Change';

  @override
  String get providerIdentityRequiredInfo =>
      'ለመቀጠል የሚታዩ ዝርዝሮችን ያስገቡና የውክልና ሥልጣንዎን ያረጋግጡ።';

  @override
  String get providerIdentitySwitchSuccess => 'የአቅራቢ መለያዎ ተቀይሯል።';

  @override
  String get providerIdentityCurrent => 'አሁን ያለው';

  @override
  String get providerIdentityDisplayHeading => 'How should you be shown?';

  @override
  String get providerIdentityDisplayName => 'Display name';

  @override
  String get providerIdentityCompanyName => 'Company or business name';

  @override
  String get providerIdentityCompanyOnly => 'Company name';

  @override
  String get providerIdentityCompanyRepresentative =>
      'Company with representative';

  @override
  String get providerIdentityRepresentativeName => 'Representative name';

  @override
  String get providerIdentityAuthority =>
      'I am authorized to represent this business';

  @override
  String providerIdentityRepresentedBy(String name) {
    return 'በ$name የተወከለ';
  }

  @override
  String get providerIdentityPublicPreview => 'Preview of your public profile';

  @override
  String get providerIdentityRepresentativeHelper =>
      'Only if you are allowed to act for this business.';

  @override
  String get providerCompanyNameRequired =>
      'Required. Enter your company or business name.';

  @override
  String get providerCompanyNameLocked =>
      'Locked because this name is linked to approved company proof.';

  @override
  String get providerCompanyNameFromPreviousStep =>
      'Company name from the previous step';

  @override
  String get providerCompanyNameEdit => 'Edit';

  @override
  String providerIdentitySwitchTitle(String identity) {
    return 'ወደ $identity መቀየር ይፈልጋሉ?';
  }

  @override
  String get providerIdentitySwitchingCategoryBadge => 'በዚህ ምድብ ውስጥ በመቀየር ላይ';

  @override
  String providerIdentitySwitchCategoryBody(String category) {
    return '$category ብቻ ይቀየራል። ሌሎች ምድቦችዎ ሳይለወጡ ይቆያሉ።';
  }

  @override
  String get providerIdentityKeptSafeHeader => 'የተጠበቁ መረጃዎች';

  @override
  String get providerIdentityKeptServiceInfo => 'የአገልግሎት መረጃዎ። ምንም አይሰረዝም።';

  @override
  String get providerIdentityKeptDealsReviews => 'የተቀበሉ ስምምነቶች፣ ግምገማዎች እና ታሪክ።';

  @override
  String get providerIdentityKeptJobRoles => 'የግል የሥራ ሚናዎችዎ ንቁ ሆነው ይቆያሉ።';

  @override
  String get providerIdentityWhatChangesHeader => 'የሚለወጠው';

  @override
  String providerIdentityChangeServicesInactive(String identity) {
    return 'እዚህ ያሉት የ$identity አገልግሎቶችዎ ይቦዝናሉ። በኋላ እንደገና ማንቃት ይችላሉ።';
  }

  @override
  String providerIdentityChangeNewOffers(String identity) {
    return 'አዲስ ቅናሾችዎ $identity መለያዎን ይጠቀማሉ።';
  }

  @override
  String get providerIdentityChangeVerification =>
      'ማረጋገጫ እንደገና ሊጠየቅ ይችላል፤ በመለያዎች መካከል አይተላለፍም።';

  @override
  String get providerIdentitySwitchBody =>
      'ይህ ለውጥ ይህን ምድብ ብቻ ይነካል። ሌሎች ምድቦችዎ እንዳሉ ይቆያሉ።';

  @override
  String get providerIdentityDataKept => 'የአገልግሎት መረጃዎ ይቀመጣል። ምንም አይሰረዝም።';

  @override
  String providerIdentityOldServicesInactive(String identity) {
    return 'Your $identity services here become inactive and can be restored.';
  }

  @override
  String providerIdentityNewOffers(String identity) {
    return 'New offers will use your $identity identity.';
  }

  @override
  String get providerIdentityVerificationReset =>
      'Verification requirements may change. Verification does not carry over.';

  @override
  String get providerIdentityHistoryKept =>
      'Accepted deals, reviews, history, and personal job roles stay as they are.';

  @override
  String providerIdentityPendingOffers(int count) {
    return '$count በመጠባበቅ ላይ ያሉ ቅናሾች አሉዎት። እንደተላኩ ይቆያሉ፤ እርስዎ ራስዎ ማንሳት ይችላሉ።';
  }

  @override
  String get providerIdentityReviewTitle => 'የመቀየር ለውጡን ይከልሱ';

  @override
  String get providerIdentityCategory => 'Category';

  @override
  String get providerIdentityNewIdentity => 'አዲስ መለያ';

  @override
  String get providerIdentityPublicName => 'የሚታይ ስም';

  @override
  String get providerIdentityReused => 'ከአሁኑ ቅንብርዎ የተወሰደ';

  @override
  String get providerIdentityNeedsAttention => 'ትኩረት የሚፈልግ';

  @override
  String get providerIdentityCompanyVerificationStatus =>
      'Company verification is separate and does not carry over.';

  @override
  String get providerIdentityNoActiveWarning =>
      'No services will be active in this category after the switch.';

  @override
  String get providerIdentityConfirm => 'ለውጡን አረጋግጥ';

  @override
  String get providerTypeWhatWeOffer => 'ድርጅትዎ የሚያቀርባቸው አገልግሎቶች';

  @override
  String get providerTypeWhatRoles => 'ምን ሚናዎችን ይወጣሉ?';

  @override
  String get providerTypeStepOneOfThree => 'STEP 1 OF 3';

  @override
  String get providerTypePickRoles =>
      'የሚያቀርቧቸውን ሚናዎች ወይም ልዩ እውቀት ይምረጡ። በኋላ ተጨማሪ ማከል ይችላሉ።';

  @override
  String get providerTypeNextKind => 'ቀጣይ፦ ዓይነትዎን ይምረጡ';

  @override
  String providerTypeSaveServicesCount(Object count) {
    return 'Save services $count';
  }

  @override
  String get providerTypeSelectService => 'ቢያንስ አንድ አገልግሎት ይምረጡ';

  @override
  String get providerTypeHiddenCompanyOnly => 'ተደብቋል፦ በኩባንያ ብቻ ይቀርባል';

  @override
  String get providerTypeOfferingAs => 'የሚያቀርበው';

  @override
  String get providerTypeOffering => 'በዚህ ምድብ የሚቀርበው';

  @override
  String get providerTypeTitle => 'ማን እያቀረበ ነው?';

  @override
  String get providerTypeSubtitle =>
      'ሰዎች ከእርስዎ ጋር ወይም ከንግድ ድርጅትዎ ጋር እንደሚሰሩ ይገልጻል። ለእያንዳንዱ ምድብ በተለየ ሁኔታ ማዘጋጀት ይችላሉ።';

  @override
  String get providerTypeReviewPrompt =>
      'እንደገና ለማየት ብቻ ነው? አሁኑን አይነት ተመርጦ ይቆይ፣ ምንም ሳይቀይሩ ለመመለስ ይቀጥሉ። ለመቀየር ሌላውን አይነት ይምረጡ እና ያረጋግጡ።';

  @override
  String providerTypeKeepAndReturn(String identity) {
    return 'እንደ $identity አቆይ እና ተመለስ';
  }

  @override
  String get providerTypeIndividual => 'ግለሰብ';

  @override
  String get providerTypeIndividualDesc =>
      'እንደ ፍሪላንሰር ወይም ሠራተኛ የግል ክህሎቶቼን በቀጥታ ለደንበኞች አቀርባለሁ።';

  @override
  String get providerTypeFinancialIndividualDesc =>
      'I provide financing in my own name under my Individual identity.';

  @override
  String get providerTypeCompany => 'ኩባንያ / ድርጅት';

  @override
  String get providerTypeCompanyDesc => 'የተመዘገበ ንግድ፣ ኤጀንሲ፣ ቡድን ወይም ተቋም።';

  @override
  String get providerBusinessOrganization => 'ንግድ / ድርጅት';

  @override
  String get providerBusinessOrganizationDesc =>
      'ኩባንያ፣ ንግድ፣ ተቋም ወይም ትርፍ የማይፈልግ አካል።';

  @override
  String get providerSubtypeQuestion => 'አካልዎ እንዴት እንዲቀርብ ይፈልጋሉ?';

  @override
  String get providerSubtypeCompany => 'ኩባንያ';

  @override
  String get providerSubtypeCompanyDesc =>
      'የተመዘገቡ ኩባንያዎች፣ የግል ንግዶች፣ ተቋራጮች እና የሙያ ድርጅቶች።';

  @override
  String get providerSubtypeOrganization => 'ድርጅት';

  @override
  String get providerSubtypeOrganizationDesc =>
      'መንግሥታዊ ያልሆኑ ድርጅቶች፣ ማህበራት፣ ትምህርት ቤቶች እና የመንግሥት ተቋማት።';

  @override
  String get providerSubtypeCompanyName => 'የኩባንያ / ንግድ ስም';

  @override
  String get providerSubtypeOrganizationName => 'የድርጅት ስም';

  @override
  String get providerTypeNotVerification =>
      'ይህን መምረጥ እርስዎን አያረጋግጥም። ማረጋገጫው የተለየ ሂደት ሲሆን አገልግሎት ሲጠይቅ ብቻ ይጠየቃል።';

  @override
  String get providerTypeChooseOne => 'ለመቀጠል አንድ አማራጭ ይምረጡ';

  @override
  String get providerTypeJobsPersonalNote =>
      'Job profiles are personal and are saved under your own name.';

  @override
  String get providerTypeStepOneOfTwo => 'STEP 1 OF 2';

  @override
  String get providerTypeCompanyServicesHint =>
      'ንግድዎ ለደንበኞች የሚያቀርባቸውን አገልግሎቶች ይምረጡ።';

  @override
  String get providerTypeCompanyRolesHint => 'አማራጭ ሚናዎች';

  @override
  String get providerTypeCompanyRolesSubtitle =>
      'Tick the roles you work in. These job profiles are personal and saved under your own name. Add machines and qualifications later.';

  @override
  String providerTypeCompanySelectionCount(int services, int roles) {
    String _temp0 = intl.Intl.pluralLogic(
      services,
      locale: localeName,
      other: '$services services',
      one: '1 service',
      zero: 'No services',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roles,
      locale: localeName,
      other: '$roles roles',
      one: '1 role',
      zero: 'No roles',
    );
    return '$_temp0 · $_temp1 selected';
  }

  @override
  String get companyStepTwoOfTwo => 'STEP 2 OF 2';

  @override
  String get companyDetailsTitle => 'Tell us about your company';

  @override
  String get companyDetailsSubtitle =>
      'Everything here is optional. These details are private to you and Nipanze administrators.';

  @override
  String get companyName => 'Company or business name';

  @override
  String get companyRegistrationNumber => 'Registration number';

  @override
  String get companyRegistrationPrivate =>
      'Visible only to you and Nipanze administrators.';

  @override
  String get companyTeamSize => 'Team size';

  @override
  String get companyYearsInBusiness => 'Years in business';

  @override
  String get companyServiceAreas => 'Where do you work?';

  @override
  String get companyServiceAreasHint =>
      'District or city only. Your exact address is never shown. Separate areas with commas.';

  @override
  String get companyProofTitle => 'Proof for the verified badge';

  @override
  String get companyProofIntro =>
      'Reviewed by Nipanze. Uploads alone do not verify you.';

  @override
  String get companyNoEvidenceRequirements =>
      'No proof is required for these services right now.';

  @override
  String get companyProofNote =>
      'You can save now and add proof later. JPG, PNG, or PDF, up to 5 MB each.';

  @override
  String get companyEvidenceNotAdded => 'Not uploaded';

  @override
  String get companyEvidenceUploaded => 'Uploaded';

  @override
  String get companyEvidenceUnderReview => 'Under review';

  @override
  String get companyEvidenceRejected => 'Rejected';

  @override
  String get companyEvidenceExpired => 'Expired';

  @override
  String get companyEvidenceApproved => 'Approved';

  @override
  String get companyEvidenceAdd => 'Add proof';

  @override
  String get companyEvidenceReplace => 'Replace';

  @override
  String get companyDocumentRemove => 'Remove';

  @override
  String get providerEvidenceRemoveConfirm =>
      'Remove this uploaded document? This cannot be undone.';

  @override
  String get companyDocumentsTitle => 'Upload company documents';

  @override
  String get companyDocumentsSubtitle =>
      'Upload business registration, trading licences, certificates, and other relevant company documents.';

  @override
  String get companyDocumentTypeLabel => 'Document type';

  @override
  String get companyDocumentTypeCertificate => 'Certificate';

  @override
  String get companyDocumentTypeOther => 'Other';

  @override
  String get companyEvidenceReadError =>
      'Could not read the selected file. Try another file.';

  @override
  String get companyEvidenceTooLarge => 'Choose a file up to 5 MB.';

  @override
  String get companyEvidenceUnsupported => 'Choose a JPG, PNG, or PDF file.';

  @override
  String get companySave => 'Save company profile';

  @override
  String companySelectionCount(int services, int roles) {
    String _temp0 = intl.Intl.pluralLogic(
      services,
      locale: localeName,
      other: '$services services',
      one: '1 service',
      zero: 'No services',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roles,
      locale: localeName,
      other: '$roles roles',
      one: '1 role',
      zero: 'No roles',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get companyTeamOneToFive => '1–5';

  @override
  String get companyTeamSixToTwenty => '6–20';

  @override
  String get companyTeamTwentyOneToFifty => '21–50';

  @override
  String get companyTeamFiftyPlus => '50+';

  @override
  String get companyYearsUnderOne => 'Under 1';

  @override
  String get companyYearsOneToTwo => '1–2';

  @override
  String get companyYearsThreeToFive => '3–5';

  @override
  String get companyYearsSixToTen => '6–10';

  @override
  String get companyYearsTenPlus => '10+';

  @override
  String providerTypeGroupCount(Object selected, Object total) {
    return '$selected of $total';
  }

  @override
  String get companyPersonalProfile => 'Personal profile';

  @override
  String get providerTypeJobNeedsDetails =>
      'Add machines and qualifications to get matched.';

  @override
  String get providerTypeNextCompanyDetails => 'Next: company details';

  @override
  String providerSummaryAll(int count) {
    return 'All $count';
  }

  @override
  String providerSummaryServices(int count) {
    return 'አገልግሎቶች $count';
  }

  @override
  String providerSummaryJobs(int count) {
    return 'ስራዎች $count';
  }

  @override
  String get companyProfileSaved => 'የኩባንያ መገለጫው ተቀምጧል።';

  @override
  String get providerEvidenceTab => 'Provider evidence';

  @override
  String get providerEvidenceHeader =>
      'Provider capability evidence waiting for review';

  @override
  String get providerEvidenceEmpty =>
      'No provider evidence is waiting for review.';

  @override
  String get providerEvidenceCapabilities => 'capabilities';

  @override
  String get providerEvidenceOpenFile => 'Open shared evidence file';

  @override
  String get providerEvidenceCompanyDetails => 'Company details (admin only)';

  @override
  String get providerEvidenceApprove => 'Approve this capability';

  @override
  String get providerEvidenceReject => 'Reject';

  @override
  String get providerEvidenceRejectReason => 'Reject evidence';

  @override
  String get providerEvidenceReason => 'Reason for rejection';

  @override
  String get providerEvidenceReviewSaved => 'Evidence review saved.';

  @override
  String get providerCapabilityActive => 'Active';

  @override
  String get providerCapabilityInactive => 'Inactive';

  @override
  String get providerCapabilityPendingReview => 'Pending review';

  @override
  String get providerCapabilityRejected => 'Rejected';

  @override
  String get providerPolicyNoProof => 'No proof required';

  @override
  String get providerPolicyProofLater =>
      'Add proof to be considered for a Nipanze badge';

  @override
  String get providerPolicyProofRequired =>
      'Proof required before it goes live';

  @override
  String get providerPolicyNeedsProofTag => 'Needs proof';

  @override
  String get providerRoleRequiredProofHint =>
      'Upload this proof before saving the role.';

  @override
  String get providerRoleRequiredProofIncluded => 'Required proof added.';

  @override
  String get providerApprovedProofLocked =>
      'Approved proof is kept and cannot be removed or replaced.';

  @override
  String get providerWorkPreferencesSharedHint =>
      'Same as your other categories. Change anything.';

  @override
  String get providerPolicyUploadDocuments => 'Upload documents';

  @override
  String get providerEvidenceNoRequirements =>
      'No evidence is configured for this capability.';

  @override
  String get providerEvidenceSubmitted => 'ማስረጃው ለግምገማ ተልኳል።';

  @override
  String get companyVerificationTitle => 'የኩባንያ ማረጋገጫ';

  @override
  String get companyVerificationIntro =>
      'Optional. Upload one or both documents for manual review by Nipanze.';

  @override
  String get companyVerificationRegistration =>
      'Business registration certificate';

  @override
  String get companyVerificationLicence =>
      'Licences or authorization documents';

  @override
  String get companyVerificationNotSubmitted => 'Not submitted';

  @override
  String get companyVerificationPending => 'Pending review';

  @override
  String get companyVerificationVerified => 'Verified';

  @override
  String get companyVerificationRejected => 'Rejected';

  @override
  String get companyVerificationSeparateNote =>
      'A registration certificate does not authorize regulated services. Those are verified separately, per service.';

  @override
  String get companyVerificationFileHint =>
      'JPG, PNG or PDF, up to 5 MB each. You can save now and add proof later.';

  @override
  String get companyVerificationUpload => 'Upload document';

  @override
  String get companyVerificationUploaded => 'Document submitted';

  @override
  String get providerTypeEditCompanyDetails => 'Edit company details';

  @override
  String get providerTypeOtherGroup => 'Other';

  @override
  String get providerTypeNoRolesConfigured =>
      'No specific job roles are configured for this category yet.';

  @override
  String get providerNoJobRolesAdded => 'No job roles added';

  @override
  String get providerAvailableForJobs => 'Available for jobs';

  @override
  String providerOpenJobsMatch(int count) {
    return '$count open jobs match';
  }

  @override
  String get companyLeaveTitle => 'Leave company setup?';

  @override
  String get companyLeaveSelectionsMessage =>
      'Your selected services and roles have not been saved.';

  @override
  String get companyLeaveDetailsMessage =>
      'Your company details and selections have not been saved.';

  @override
  String get companyLeaveKeepEditing => 'Keep editing';

  @override
  String get companyLeaveDiscard => 'Discard changes';

  @override
  String get unsavedRequestTitle => 'Leave this request?';

  @override
  String get unsavedRequestMessage =>
      'You have unsaved changes. Save a draft before leaving, or discard them.';

  @override
  String get unsavedRequestStay => 'Stay';

  @override
  String get unsavedRequestDiscard => 'Discard';

  @override
  String get unsavedRequestSaveDraft => 'Save Draft';

  @override
  String get unsavedRequestSaveTitle => 'ይህን ጥያቄ እንደ ረቂቅ ያስቀምጡ?';

  @override
  String get unsavedRequestResumeMessage => 'በኋላ ከረቂቆችዎ መቀጠል ይችላሉ።';

  @override
  String get showMore => 'ተጨማሪ';

  @override
  String get showLess => 'Less';

  @override
  String get authCheckEmailTitle => 'ኢሜይልዎን ይመልከቱ';

  @override
  String get authVerificationMessage =>
      'የማረጋገጫ አገናኝ ወደ ኢሜይልዎ ልከናል። መለያዎን ለማንቃት አገናኙን ይጫኑ።';

  @override
  String get authContinueVerified => 'አረጋግጫለሁ — ቀጥል';

  @override
  String get authVerificationResent => 'የማረጋገጫ ኢሜይሉ እንደገና ተልኳል።';

  @override
  String get authResendEmail => 'ኢሜይሉን እንደገና ላክ';

  @override
  String get authResetPasswordTitle => 'የይለፍ ቃል ዳግም አስጀምር';

  @override
  String get authEmailSentTitle => 'ኢሜይል ተልኳል';

  @override
  String get authResetEmailSentBody =>
      'የይለፍ ቃልዎን ዳግም ለማስጀመር አገናኙን በገቢ መልዕክት ሳጥንዎ ይፈልጉ።';

  @override
  String get authBackToSignIn => 'ወደ መግቢያ ተመለስ';

  @override
  String get authResetPasswordBody =>
      'ኢሜይልዎን ያስገቡ፤ የዳግም ማስጀመሪያ አገናኝ እንልክልዎታለን።';

  @override
  String get authEnterEmail => 'ኢሜይልዎን ያስገቡ';

  @override
  String get authEmailInvalid => 'ትክክለኛ ኢሜይል ያስገቡ';

  @override
  String get authPasswordRequired => 'የይለፍ ቃልዎን ያስገቡ';

  @override
  String get authSendResetLink => 'የዳግም ማስጀመሪያ አገናኙን ላክ';

  @override
  String get authPhoneInvalid => 'ትክክለኛ የስልክ ቁጥር ያስገቡ';

  @override
  String get authSelectCountry => 'አገር ይምረጡ';

  @override
  String get authSearchCountry => 'አገር ፈልግ…';

  @override
  String get authPhoneRegistered => 'ይህ ስልክ ቁጥር አስቀድሞ ተመዝግቧል። እባክዎ ይግቡ።';

  @override
  String get authEmailRegistered =>
      'ይህ ኢሜይል አስቀድሞ ተመዝግቧል። ሌላ ኢሜይል ይጠቀሙ ወይም ይግቡ።';

  @override
  String get authReferralInvalid => 'የሪፈራል ኮዱ ትክክል አይደለም።';

  @override
  String get authRegistrationSuccessTitle => 'ገብተዋል! 🎉';

  @override
  String get authRegistrationSuccessBody => 'መለያዎ በተሳካ ሁኔታ ተፈጥሯል።';

  @override
  String get authExploreLoansTitle => 'የብድር ጥያቄዎችን ይመልከቱ';

  @override
  String get authExploreLoansSubtitle => 'በአገርዎ ውስጥ ጠያቂዎችን እና አቅራቢዎችን ያግኙ።';

  @override
  String get authSafeSecureTitle => 'ደህንነቱ የተጠበቀ';

  @override
  String get authSafeSecureSubtitle => 'ውሂብዎን እና ግብይቶችዎን እንጠብቃለን።';

  @override
  String get authGoMarketplace => 'ወደ ገበያ ሂድ';

  @override
  String get authVerifyNumberTitle => 'ቁጥርዎን ያረጋግጡ';

  @override
  String get authEnterOtpBody => 'ወደዚህ የተላከውን 6 አሃዝ ኮድ ያስገቡ';

  @override
  String get authDemoOtpNotice => 'የሙከራ ሁነታ፦ ነባሪው OTP 123456 ነው (አስቀድሞ ተሞልቷል)።';

  @override
  String get authOtpNotReceived => 'ኮዱ አልደረሰዎትም?';

  @override
  String get authResendCode => 'ኮዱን እንደገና ላክ';

  @override
  String get authVerifyContinue => 'አረጋግጥ እና ቀጥል';

  @override
  String get authEmailOptional => 'ኢሜይል (አማራጭ)';

  @override
  String get authRealEmailRequired => 'የማረጋገጫ መልዕክት ሊቀበል የሚችል ትክክለኛ ኢሜይል ያስገቡ';

  @override
  String get authPasswordMinLength => 'የይለፍ ቃሉ ቢያንስ 8 ቁምፊዎች ሊኖሩት ይገባል';

  @override
  String get authConfirmPasswordPrompt => 'የይለፍ ቃልዎን ያረጋግጡ';

  @override
  String get authPasswordMismatch => 'የይለፍ ቃሎቹ አይዛመዱም';

  @override
  String get authNewHere => 'አዲስ እዚህ ነዎት?';

  @override
  String get authCreateAccountCTA => 'መለያ ፍጠር';

  @override
  String get authFundsDisclaimer =>
      'Nipanze የቴክኖሎጂ ገበያ ነው። ገንዘብዎን አንይዝም፣ አንሰበስብም ወይም አናንቀሳቅስም።';

  @override
  String authResendCountdown(String time) {
    return 'እንደገና ላክ በ$time';
  }

  @override
  String get authSignInFailed => 'መግባት አልተሳካም። የመግቢያ መረጃዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get authRegistrationFailed => 'ምዝገባው አልተሳካም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get authGenericFailure => 'ስህተት ተፈጥሯል። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get accountPlansInterests => 'ፍላጎቶችን አስተዳድር';

  @override
  String get accountManagePlans => 'ፍላጎቶችን እና ዕቅዶችን አስተዳድር';

  @override
  String get accountSupportIntro => 'ጥያቄ አለዎት ወይም እገዛ ይፈልጋሉ? በኢሜይል ያግኙን፦';

  @override
  String get accountSupportResponseTime => 'ብዙውን ጊዜ በ24 ሰዓት ውስጥ እንመልሳለን።';

  @override
  String get accountCommunityIntro =>
      'ውይይቱን ይቀላቀሉ፣ ጥያቄዎችን ይጠይቁ እና ከሌሎች ተጠቃሚዎች ጋር አስተያየት ይለዋወጡ፦';

  @override
  String get accountTelegramCommunity => 'የTelegram ማህበረሰብ';

  @override
  String get accountDiscordServer => 'የDiscord ሰርቨር';

  @override
  String get accountTermsTitle => 'የአገልግሎት ውሎች';

  @override
  String get accountTermsBody =>
      'Nipanze ን በመጠቀም፣ Nipanze ገንዘብ የማይይዝ የማገናኛ መድረክ መሆኑን ይቀበላሉ። ገንዘብ አንይዝም፣ አናንቀሳቅስም ወይም አናስተካክልም። ሁሉም ግብይቶች በተሳታፊዎች መካከል በቀጥታ እና በራሳቸው ኃላፊነት ይፈጸማሉ።';

  @override
  String get accountPrivacyTitle => 'የግላዊነት ፖሊሲ';

  @override
  String get accountPrivacyBody =>
      'ግላዊነትዎን እና የውሂብዎን ባለቤትነት እናከብራለን። የግል መለያዎችን እናመሰጥራለን፣ ያለ ፈቃድዎም የግል ውሂብዎን አንሸጥም።';

  @override
  String get accountAppLockUnavailable => 'የመተግበሪያ ቁልፍ በዚህ መሣሪያ ላይ አይገኝም።';

  @override
  String accountPhoneRegionLocked(Object dialCode) {
    return 'የተመዘገበው የአገር መደወያ ኮድ ($dialCode) ተቆልፏል።';
  }

  @override
  String accountEnterRegion(Object region) {
    return '$region ያስገቡ';
  }

  @override
  String get accountKycUploadHint => 'ሙሉ አገልግሎት ለማግኘት የመታወቂያ ሰነድ ይጫኑ።';

  @override
  String get accountThemeAppearance => 'ገጽታ';

  @override
  String get accountThemeAutomatic => 'ራስ-ሰር ገጽታ';

  @override
  String get accountThemeLight => 'ብሩህ ገጽታ';

  @override
  String get accountThemeDark => 'ጨለማ ገጽታ';

  @override
  String get close => 'ዝጋ';

  @override
  String get homeEmptyAskTitle => 'እገዛ ይጠይቁ';

  @override
  String get homeEmptyAskSubtitle => 'ጥያቄ ያቅርቡ እና ከአቅራቢዎች የሚመጡ ቅናሾችን ያወዳድሩ።';

  @override
  String get homeEmptyOfferTitle => 'አገልግሎት ያቅርቡ';

  @override
  String get homeEmptyOfferSubtitle =>
      'ምን እንደሚያደርጉ ይንገሩን፤ ከሚፈልጉት ጋር እናገናኝዎታለን።';

  @override
  String get homeFeedReadyTitle => 'የእርስዎ የይዘት ዝርዝር እየተዘጋጀ ነው';

  @override
  String get homeFeedReadySubtitle => 'የሚስማሙዎትን ዝርዝሮች እንድናሳይዎ ጥቂት ፍላጎቶችን ይምረጡ።';

  @override
  String get homeChooseInterests => 'ፍላጎቶችን ይምረጡ';

  @override
  String get homeSavedInterestsSubtitle => 'ለወደፊት ምክሮች ፍላጎቶችዎ ተቀምጠዋል።';

  @override
  String get homeCreateNeed => 'ፍላጎት ፍጠር';

  @override
  String get homeRetryServices => 'አገልግሎቶችን እንደገና ሞክር';

  @override
  String providerRoleRemovalTitle(String role) {
    return '$roleን ማስወገድ?';
  }

  @override
  String get providerRoleRemovalHidden => 'ልዩ ችሎታዎቹና ብቃቶቹ ከአሠሪዎች ይደበቃሉ።';

  @override
  String providerRoleRemovalPending(int count) {
    return 'በግምገማ ላይ ያሉ $count ማስረጃዎች ይሰረዛሉ።';
  }

  @override
  String providerRoleRemovalApproved(int count) {
    return 'የተፈቀዱ $count የNipanze ምልክቶች ከእይታ ይወገዳሉ።';
  }

  @override
  String get providerRoleRemovalAnswersKept =>
      'መልሶችዎ ይቀመጣሉ። እነሱን ለመመለስ ሚናውን እንደገና ይምረጡ።';

  @override
  String get providerRoleKeep => 'ሚናውን አቆይ';

  @override
  String get providerRoleRemove => 'ሚናውን አስወግድ';

  @override
  String get providerRoleRemoved => 'ሚናው ተወግዷል። መልሶችዎን ለመመለስ እንደገና ይምረጡት።';

  @override
  String get makePlan => 'ዕቅድ ያዘጋጁ';

  @override
  String get findInterests => 'ፍላጎቶችን ይፈልጉ';

  @override
  String selectedCount(int count) {
    return '$count ተመርጠዋል';
  }

  @override
  String get savedPlanDestinationHint => 'ለምሳሌ፦ ዱባይ፣ ናይሮቢ፣ መካ';

  @override
  String get savedPlanTimeframeHint => 'ለምሳሌ፦ ዲሴምበር፣ በሚቀጥለው ሩብ ዓመት፣ በቅርቡ';

  @override
  String get pricingBrowse => 'ብድሮችን፣ Forex እና ፍላጎቶችን ያስሱ';

  @override
  String pricingRequestLimit(int count) {
    return 'እስከ $count ንቁ ጥያቄዎችን ይለጥፉ';
  }

  @override
  String get pricingRespondNeeds => 'ለፍላጎቶች ሙሉ ውሎችን በመጠቀም ምላሽ ይስጡ';

  @override
  String get pricingNeedAlerts => 'በምድቦችዎ ውስጥ ስለሚኖሩ አዳዲስ ፍላጎቶች ማንቂያዎች';

  @override
  String pricingResponseLimit(int count) {
    return 'በአንድ ጊዜ እስከ $count ንቁ ምላሾች';
  }

  @override
  String get pricingUnlimitedResponses => 'ያልተገደቡ ንቁ ምላሾች';

  @override
  String get pricingFirstResponse => 'ምላሽዎ ለጠያቂው መጀመሪያ ይታያል';

  @override
  String get pricingAdvancedFilters => 'ለብድር እና ፍላጎቶች የላቁ ማጣሪያዎች';

  @override
  String get pricingResponseInsights => 'የምላሽ መረጃ፦ የታዩ፣ የተመረጡ፣ የተሳኩ';

  @override
  String get pricingPreferredTerms => 'ተመራጭ የብድር ውሎች እና የForex ተመን';

  @override
  String get pricingTrustInsights => 'የላቁ የእምነት መረጃዎች';

  @override
  String get pricingVerificationDisclaimer =>
      'ማረጋገጫ በምንም ዕቅድ ውስጥ አይካተትም። የተረጋገጠ ባጅ የሚሰጠው ማስረጃ ከጸደቀ በኋላ ብቻ ነው።';

  @override
  String get providerStatusReady => 'ለማንቃት ዝግጁ';

  @override
  String get providerStatusSubscriptionRequired => 'የደንበኝነት ምዝገባ ጊዜው አልፏል';

  @override
  String get providerStatusSuspended => 'ታግዷል';

  @override
  String get providerStatusNotActivated => 'አልነቃም';

  @override
  String get providerActionActivateCategory => 'Activate category';

  @override
  String get providerHideCategoryTitle => 'Hide this category?';

  @override
  String get providerHideCategoryMessage =>
      'Are you sure you want to remove this category from your active Provider Services? It will be hidden from your active services, but your registration information and verified documents will be safely retained. You can restore it whenever you want.';

  @override
  String get providerHideCategoryConfirm => 'Hide Category';

  @override
  String get providerCategoryHiddenSuccess => 'Category hidden successfully.';

  @override
  String get providerCategoryRestoredSuccess =>
      'Category restored successfully.';

  @override
  String providerSummaryHidden(int count) {
    return 'Hidden $count';
  }

  @override
  String get providerCategoryHiddenState => 'Hidden';

  @override
  String get providerCategorySuspended =>
      'Suspended by an administrator. Contact support to restore.';

  @override
  String get providerCategoryRestore => 'Restore';

  @override
  String get providerHiddenCategoriesEmpty => 'No hidden categories.';

  @override
  String get providerActionActivateServices => 'Activate category';

  @override
  String get providerActionViewStatus => 'ሁኔታውን ይመልከቱ';

  @override
  String get providerActionResubmitEvidence => 'ማስረጃውን እንደገና አስገባ';

  @override
  String get providerActionManageServices => 'አገልግሎቶችን አስተዳድር';

  @override
  String get providerActionManageJobProfile => 'የሥራ መገለጫን አስተዳድር';

  @override
  String get providerActionRenewSubscription => 'የደንበኝነት ምዝገባን አድስ';

  @override
  String get providerActivationActivated => 'የአቅራቢ አገልግሎት ነቅቷል።';

  @override
  String get providerUpgradeExplorePlans => 'እቅዶችን ይመልከቱ';

  @override
  String get providerNotNow => 'አሁን አይደለም';

  @override
  String get providerReturnToRequest => 'ወደ ጥያቄው ተመለስ';

  @override
  String get providerReturnToRequestHint => 'ቅናሽ ለማቅረብ የአገልግሎት ማንቃትዎን ያጠናቅቁ።';

  @override
  String get offerGateRegisterTitle => 'በዚህ ምድብ ውስጥ አቅራቢ ይሁኑ';

  @override
  String get offerGateRegisterMessage =>
      'በዚህ ምድብ ውስጥ እስካሁን አገልግሎት አላስመዘገቡም። ለተመሳሳይ ጥያቄዎች ምላሽ ለመስጠት አገልግሎትዎን ያስመዝግቡ።';

  @override
  String get offerGateRegisterCta => 'እንደ አቅራቢ ይመዝገቡ';

  @override
  String get offerGateActivateTitle => 'አገልግሎቶችዎን ያንቁ';

  @override
  String get offerGateActivateMessage =>
      'አገልግሎትዎ ተመዝግቧል፣ ግን ገና አልነቃም። ቅናሾችን ለማቅረብ የሚያስፈልገውን ማረጋገጫ እና የደንበኝነት ምዝገባ ያጠናቅቁ።';

  @override
  String get offerGatePendingTitle => 'ማረጋገጫ በሂደት ላይ ነው';

  @override
  String get offerGatePendingMessage =>
      'ያስገቧቸው ሰነዶች እየተገመገሙ ነው። አስፈላጊው ማረጋገጫ ሲጸድቅ እና አገልግሎትዎ ሲነቃ ቅናሾችን ማቅረብ ይችላሉ።';

  @override
  String get offerGateExpiredTitle => 'የአቅራቢ አገልግሎቶችዎን እንደገና ያንቁ';

  @override
  String get offerGateExpiredMessage =>
      'የደንበኝነት ምዝገባዎ ጊዜው አልፏል። አዳዲስ ቅናሾችን ማቅረብ ለመቀጠል እቅድዎን ያድሱ።';

  @override
  String get providerPlanFree => 'ነጻ እቅድ';

  @override
  String get providerPlanProvider => 'የአቅራቢ እቅድ';

  @override
  String get providerPlanPro => 'የፕሮ እቅድ';

  @override
  String get providerSafetyTipsDesc => 'ከደንበኞች ጋር በደህንነት እንዴት መስራት እንደሚቻል';

  @override
  String get providerSafetyReportUser => 'ተጠቃሚን ሪፖርት ያድርጉ';

  @override
  String get providerSafetyReportUserDesc => 'ማጭበርበር፣ በደል ወይም አጠራጣሪ ጥያቄዎች';

  @override
  String get providerSafetyReportProblem => 'ችግርን ሪፖርት ያድርጉ';

  @override
  String get providerSafetyReportProblemDesc =>
      'በመተግበሪያው ውስጥ የሆነ ነገር እየሰራ አይደለም';

  @override
  String get providerSafetyContactSupport => 'ድጋፍን ያግኙ';

  @override
  String get providerSafetyContactSupportDesc => 'ከኒፓንዜ ቡድን እርዳታ ያግኙ';

  @override
  String providerSkippedRolesWithoutProof(String roles) {
    return 'አስፈላጊው ማስረጃ ስላልተሰቀለ $roles ታልፏል።';
  }

  @override
  String get providerTypeIndividualServicesTitle => 'የሚያቀርቧቸው አገልግሎቶች';

  @override
  String get providerTypeIndividualServicesHint =>
      'ለደንበኞች የሚያቀርቧቸውን አገልግሎቶች ይምረጡ።';

  @override
  String get travelNextDetails => 'ቀጣይ፦ ዝርዝር ጨምር';

  @override
  String get travelTourQuestion => 'ምን ዓይነት ጉብኝቶች ትመራለህ?';

  @override
  String get travelAlsoDriveGuests => 'እኔም እንግዶችን እነዳለሁ';

  @override
  String get travelVehicleQuestion => 'ምን ዓይነት ተሽከርካሪ?';

  @override
  String get travelAgentQuestion => 'ምን ትይዛለህ?';

  @override
  String get travelRelocationQuestion => 'ሰዎች በውጭ አገር ሥራ እንዲያገኙ ትረዳለህ?';

  @override
  String get travelYes => 'አዎ';

  @override
  String get travelNoOnlyMoving => 'አይ፣ መንቀሳቀስ ብቻ';

  @override
  String get travelOperationsQuestion => 'ምን ትቆጣጠራለህ?';

  @override
  String get travelProofStepTitle => 'ማስረጃ እና ተገኝነት';

  @override
  String get travelProofSubtitle =>
      'አሁን ማስቀመጥ እና ማስረጃ በኋላ መጫን ይችላሉ። ማስረጃው ከተፈቀደ በኋላ ሚናው ይታያል።';

  @override
  String get travelYearsExperience => 'የሥራ ልምድ ዓመታት';

  @override
  String get travelWillingToTravel => 'ለመጓዝ ወይም ለመዛወር ፈቃደኛ';

  @override
  String get travelStepTwoOfThree => 'ደረጃ 2 ከ 3';

  @override
  String get travelStepThreeOfThree => 'ደረጃ 3 ከ 3';

  @override
  String get travelNextProofSave => 'ቀጣይ፦ ማስረጃ እና አስቀምጥ';

  @override
  String get travelUnderOne => 'ከ1 ያነሰ';

  @override
  String get providerStatusActivated => 'ነቅቷል';

  @override
  String providerConfirmActivationTitle(String category) {
    return '$categoryን አንቃ';
  }

  @override
  String get providerActionConfirmActivate => 'ማንቃትን አረጋግጥ';

  @override
  String get providerDeletingToday => 'ዛሬ ይሰረዛል';

  @override
  String providerDeletingInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'በ$days ቀናት ውስጥ ይሰረዛል',
      one: 'በ1 ቀን ውስጥ ይሰረዛል',
    );
    return '$_temp0';
  }

  @override
  String get providerActionCancelRemoval => 'መሰረዝን ሰርዝ';

  @override
  String get removeServiceCountdownConfirm =>
      'ይህ አገልግሎቱን ለጊዜው ያቆመዋል እና ዝርዝሮቹን በቋሚነት ከመሰረዙ በፊት የ7 ቀን ቆጠራ ይጀምራል። ቆጠራው ከማለቁ በፊት ሂደቱን ማቋረጥ ይችላሉ።';

  @override
  String get pricingProviderSubtitle => 'አገልግሎትዎን ለሚፈልጉ ሰዎች ቅናሾችን ያቅርቡ';

  @override
  String get pricingProviderFeatureOffers => 'በነቁ ምድቦችዎ ውስጥ ቅናሾችን ያቅርቡ';

  @override
  String pricingProviderFeatureRequests(int count) {
    return 'እስከ $count ንቁ ጥያቄዎች';
  }

  @override
  String pricingProviderFeatureResponses(int count) {
    return 'እስከ $count ንቁ ምላሾች';
  }

  @override
  String pricingExactPerDay(String amount) {
    return 'በቀን $amount';
  }

  @override
  String pricingAboutPerDay(String amount) {
    return 'በቀን ወደ $amount ገደማ';
  }

  @override
  String pricingSavePercent(int percent) {
    return '$percent% ይቆጥቡ';
  }

  @override
  String get pricingPopularBadge => 'ታዋቂ';

  @override
  String get pricingBestValueBadge => 'ምርጥ ዋጋ';

  @override
  String get pricingUnavailable => 'አይገኝም';

  @override
  String get pricingLoading => 'በመጫን ላይ…';

  @override
  String categoryActivationStepLabel(int step, int total) {
    return 'ደረጃ $step ከ $total';
  }

  @override
  String get categoryActivationTitle => 'ማረጋገጫዎ ተጠናቋል';

  @override
  String get categoryActivationSubtitle =>
      'ዝርዝሮችዎ ተረጋግጠዋል። ተዛማጅ እድሎችን መቀበል እና ቅናሾችን ማቅረብ ለመጀመር ይህን ምድብ ያንቁ።';

  @override
  String get categoryActivationFeeTitle => 'የምድብ ማንቂያ ክፍያ';

  @override
  String get categoryActivationOneTimePayment => 'የአንድ ጊዜ የምድብ ማንቂያ ክፍያ';

  @override
  String get categoryActivationCheckApproved => 'ማረጋገጫ ጸድቋል';

  @override
  String get categoryActivationCheckSubmitted => 'ማረጋገጫ ገብቷል እና ግምገማ ላይ ነው';

  @override
  String categoryActivationCheckServices(String services) {
    return 'የተመረጡ አገልግሎቶች: $services';
  }

  @override
  String get categoryActivationCheckConfirmation => 'ክፍያ ከተረጋገጠ በኋላ ማንቃት ይቻላል';

  @override
  String get categoryActivationPayButton => 'ይክፈሉ እና ምድቡን ያንቁ';

  @override
  String get categoryActivationAlreadyActive => 'ይህ ምድብ ለመለያዎ አስቀድሞ ተከፍሎ ነቅቷል።';

  @override
  String get categoryActivationDoneButton => 'ተጠናቋል';

  @override
  String get categoryActivationPriceUnavailable => 'የማንቂያ ዋጋ ለገበያዎ ገና አልተዘጋጀም።';

  @override
  String get categoryActivationRetry => 'እንደገና ይሞክሩ';

  @override
  String get categoryActivationProcessingStep => 'የክፍያ ሁኔታን በማረጋገጥ ላይ…';

  @override
  String categoryActivationSuccessMessage(Object category) {
    return 'ለ$category ክፍያ ተመዝግቧል። ከተረጋገጠ በኋላ ማንቃቱ ይጠናቀቃል።';
  }

  @override
  String get categoryActivationSeparateFromPlans =>
      'ይህ የአንድ ጊዜ ክፍያ ከProvider Plan እና Pro ምዝገባዎች የተለየ ሲሆን ይህን ምድብ ለመላው መለያዎ ይሸፍናል።';

  @override
  String get categoryActivationNotNow => 'አሁን አይደለም';

  @override
  String get categoryActivationPendingTitle => 'ማረጋገጫ በሂደት ላይ ነው';

  @override
  String get categoryActivationPendingSubtitle =>
      'ዝርዝሮችዎ ተቀምጠዋል። ማረጋገጫዎ ሲጸድቅ የምድብ ማንቃት እና ክፍያ ይከፈታል።';

  @override
  String get categoryActivationCheckPaymentStatus => 'የክፍያ ሁኔታን ያረጋግጡ';

  @override
  String get providerFinalSubmittedTitle => 'የአገልግሎት አቅራቢ ምዝገባ ቀርቧል';

  @override
  String get providerFinalSubmittedMessage =>
      'አገልግሎቶችዎን በ Nipanze ላይ ስለመዘገቡ እናመሰግናለን። የአገልግሎት አቅራቢ መረጃዎ እና የማረጋገጫ ሰነዶችዎ በተሳካ ሁኔታ ደርሰዋል።';

  @override
  String get providerFinalPendingStatus => 'ማረጋገጫ በመጠባበቅ ላይ';

  @override
  String get providerFinalApprovedTitle => 'የአገልግሎት አቅራቢ ማረጋገጫ ጸድቋል';

  @override
  String get providerFinalApprovedMessage =>
      'የአገልግሎት አቅራቢ ሰነዶችዎ በተሳካ ሁኔታ ተረጋግጠዋል። አገልግሎቶችን መስጠት ለመጀመር የምድብ ማንቃት ክፍያዎን ያጠናቅቁ።';

  @override
  String get providerFinalActivatedTitle => 'ምድቡ በተሳካ ሁኔታ ነቅቷል!';

  @override
  String get providerFinalActivatedMessage =>
      'ክፍያዎ ደርሷል እና የአገልግሎት አቅራቢ ምድብዎ አሁን ንቁ ነው። አገልግሎቶችዎን በ Nipanze ላይ መስጠት መጀመር ይችላሉ።';

  @override
  String get providerFinalPaidActivatedStatus => 'ተከፍሏል እና ነቅቷል';

  @override
  String get providerFinalPaidLabel => 'ተከፍሏል';

  @override
  String get providerFinalActivatedLabel => 'ነቅቷል';

  @override
  String get providerFinalReturnToServices => 'ወደ አገልግሎት አቅራቢ አገልግሎቶች ተመለስ';

  @override
  String get providerFinalRefreshStatus => 'ሁኔታን አድስ';

  @override
  String get providerFinalPaymentPending => 'ክፍያ ማረጋገጫ በመጠባበቅ ላይ';

  @override
  String get providerFinalPaymentRequired => 'ክፍያ ያስፈልጋል';

  @override
  String get providerFinalPaymentFailed =>
      'ክፍያ አልተሳካም ወይም ተሰርዟል። ማረጋገጫዎ እንደጸደቀ ይቆያል — በማንኛውም ጊዜ ክፍያ እንደገና መሞከር ይችላሉ።';

  @override
  String get providerFinalPendingTitle => 'የአገልግሎት አቅራቢ ማረጋገጫ በመጠባበቅ ላይ';

  @override
  String get providerFinalPendingMessage =>
      'የአገልግሎት አቅራቢ ሰነዶችዎ ገብተዋል እና በመገምገም ላይ ናቸው። አንዴ ከጸደቁ የምድብ ማስጀመሪያ ክፍያውን መክፈል ይችላሉ።';

  @override
  String get providerFinalNextStep1 => '1. ሰነዶችዎን እንገመግማለን';

  @override
  String get providerFinalNextStep2 => '2. የማስጀመሪያ ክፍያውን ይከፍላሉ';

  @override
  String get providerFinalNextStep3 => '3. አገልግሎቶችን መስጠት ይጀምራሉ';

  @override
  String get providerFinalBackToServices => 'ወደ አገልግሎት አቅራቢ አገልግሎቶች ተመለስ';

  @override
  String get providerStep4UnderReviewTitle => 'ሰነዶችዎን እየገመገምን ነው';

  @override
  String get providerStep4UnderReviewSubtitle => 'አሁን የሚያደርጉት ነገር የለም።';

  @override
  String get providerStep4ApprovedTitle => 'አንድ እርምጃ ቀርቷል';

  @override
  String get providerStep4ApprovedSubtitle => 'ይህን ምድብ ለማስጀመር አንድ ጊዜ ይክፈሉ።';

  @override
  String get providerStep4RejectedTitle => 'ሰነዶችዎ ማስተካከያ ያስፈልጋቸዋል';

  @override
  String providerStep4RejectedSubtitle(String reason) {
    return 'ምክንያት፡ $reason';
  }

  @override
  String get providerStep4ActivatedTitle => 'ምድቡ ተጀምሯል';

  @override
  String providerStep4ActivatedSubtitle(String category) {
    return 'አሁን በ$category ውስጥ አገልግሎቶችን መስጠት ይችላሉ።';
  }

  @override
  String get providerStep4VerificationLabel => 'ማረጋገጫ';

  @override
  String get providerStep4PaymentLabel => 'ክፍያ';

  @override
  String get providerStep4ActivationLabel => 'ማስጀመር';

  @override
  String get providerStep4NotApproved => 'አልጸደቀም';

  @override
  String get providerStep4PriceAfterApproval => 'ዋጋው ከጸደቀ በኋላ ይታያል';

  @override
  String get providerStep4AvailableAfterApproval => 'ከጸደቀ በኋላ ይገኛል';

  @override
  String get providerStep4StartsAfterPayment => 'ከክፍያ በኋላ ይጀምራል';

  @override
  String get providerStep4OneTimeSeparate =>
      'አንድ ጊዜ የሚከፈል ክፍያ፣ ከአቅራቢ ዕቅድ እና ከPro ምዝገባዎች የተለየ።';

  @override
  String providerStep4PaidAmount(String amount) {
    return 'ተከፍሏል · $amount';
  }

  @override
  String get providerStep4Paid => 'ተከፍሏል';

  @override
  String get providerStep4Activated => 'ተጀምሯል';

  @override
  String get providerStep4PayToActivate => 'ለማስጀመር ይክፈሉ';

  @override
  String providerStep4PayAmount(String amount) {
    return 'ይክፈሉ $amount';
  }

  @override
  String get providerStep4UpdateDocuments => 'ሰነዶችን ያዘምኑ';

  @override
  String get pesajetUgandaOnly =>
      'PesaJet Mobile Money በአሁኑ ጊዜ ለዩጋንዳ ክፍያዎች ብቻ ይሰራል።';

  @override
  String get pesajetStartFailed => 'PesaJet የMobile Money ክፍያውን መጀመር አልቻለም።';

  @override
  String get paymentExpiredRetry => 'የክፍያ ጥያቄው ጊዜው አልፏል። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get paymentNotCompletedRetry => 'ክፍያው አልተጠናቀቀም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get paymentStatusUnverified => 'የክፍያው ሁኔታ ሊረጋገጥ አልቻለም።';

  @override
  String get paymentApproveOnPhoneProcessing =>
      'የክፍያ ጥያቄውን በስልክዎ ላይ ያጽድቁ። ሁኔታውን በደህንነት እያረጋገጥን ነው።';

  @override
  String get paymentPendingTitle => 'ክፍያ በመጠባበቅ ላይ';

  @override
  String get paymentPendingBody =>
      'በስልክዎ ላይ የMobile Money ጥያቄውን ያጽድቁ። PesaJet ክፍያውን እስካላረጋገጠ ድረስ Nipanze አገልግሎትዎን አያስጀምርም።';

  @override
  String get paymentCheckStatus => 'የክፍያ ሁኔታን ያረጋግጡ';

  @override
  String get paymentContinueInBackground => 'ከበስተጀርባ ይቀጥሉ';

  @override
  String get paymentCancel => 'ሰርዝ';

  @override
  String get paymentTryAgain => 'እንደገና ይሞክሩ';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appTitle => 'Nipanze';

  @override
  String get welcomeTitle => 'Baahida. Xiriir. Koboc.';

  @override
  String get welcomeTagline => 'Fiiri liiska deegaanka';

  @override
  String get welcomeSubtitle =>
      'Suq aad ku kalsoon tahay oo leh bixiyayaal dhab ah.';

  @override
  String get selectLanguage => 'Dooro luqadda';

  @override
  String get choosePreferredLanguage => 'Dooro luqadda aad doorbidayso';

  @override
  String get continueWithPhone => 'Sii wad taleefanka';

  @override
  String get continueWithEmail => 'Sii wad iimaylka';

  @override
  String get getStartedTitle => 'Ka bilow Nipanze';

  @override
  String get getStartedSubtitle => 'Dooro sida aad rabto inaad ku sii waddo';

  @override
  String get createAccount => 'Abuur akoon';

  @override
  String get createAccountSubtitle =>
      'Ku cusub Nipanze? Iska diiwaangeli telefoonka';

  @override
  String get logIn => 'Gal';

  @override
  String get logInSubtitle => 'Hore ma u leedahay akoon? Gal';

  @override
  String get welcomeBack => 'Soo dhawoow 👋';

  @override
  String get loginToAccount => 'Gal akoonkaaga';

  @override
  String get phone => 'Taleefan';

  @override
  String get email => 'Iimayl';

  @override
  String get phoneNumber => 'Nambarka taleefanka';

  @override
  String get password => 'Furaha sirta ah';

  @override
  String get confirmPassword => 'Xaqiiji furaha sirta ah';

  @override
  String get createPassword => 'Samee eray sir ah';

  @override
  String get rememberMe => 'I xasuuso';

  @override
  String get forgotPassword => 'Ma illowday erayga sirta ah?';

  @override
  String get dontHaveAccount => 'Akoon ma lihid?';

  @override
  String get signUp => 'Isdiiwaangeli';

  @override
  String get enterPhoneTitle => 'Geli lambarkaaga telefoonka';

  @override
  String get enterPhoneSubtitle =>
      'Waxaan kuu soo diri doonnaa koodh xaqiijin ah';

  @override
  String get sendCode => 'Dir koodhka xaqiijinta';

  @override
  String get tellUsAboutYou => 'Wax nooga sheeg naftaada';

  @override
  String get completeProfileSubtitle =>
      'Buuxi astaantaada oo samee eray sir ah';

  @override
  String get fullName => 'Magaca buuxa';

  @override
  String get finish => 'Dhamee';

  @override
  String get termsNotice =>
      'Markaad sii waddo, waxaad aqbashay Shuruudaha Isticmaalka iyo Siyaasadda Asturnaanta.';

  @override
  String get phoneSafeTitle => 'Lambarkaagu waa ammaan';

  @override
  String get phoneSafeSubtitle => 'Lambarkaaga cidna lama wadaagno.';

  @override
  String get navMarkets => 'Suqyada';

  @override
  String get navWatchlist => 'Liiska la socodka';

  @override
  String get navRequest => 'Baahida';

  @override
  String get navPositions => 'Waxqabadka';

  @override
  String get navAccount => 'Akoonka';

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
  String get noMatches => 'Natiijo ma jirto';

  @override
  String get noMatchesSubtitle => 'Wax u dhigma baahidaada lama helin.';

  @override
  String get adjustFilters => 'Adjust filters';

  @override
  String get removeFromWatchlist => 'Remove from watchlist';

  @override
  String get saveToWatchlist => 'Save to watchlist';

  @override
  String get months => 'bilood';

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
  String get expired => 'Waa dhacay';

  @override
  String get listingExpiryTitle => 'Waqtiga dhammaadka liiska';

  @override
  String get listingExpiryTooltip => 'Muuji waqtiga haray';

  @override
  String listingRemainingDaysHours(int days, int hours) {
    return '$days maalmood iyo $hours saacadood ayaa haray';
  }

  @override
  String listingRemainingHoursMinutes(int hours, int minutes) {
    return '$hours saacadood iyo $minutes daqiiqo ayaa haray';
  }

  @override
  String listingRemainingMinutes(int minutes) {
    return '$minutes daqiiqo ayaa haray';
  }

  @override
  String listingRemainingSeconds(int seconds) {
    return '$seconds ilbiriqsi ayaa haray';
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
  String get marketplaceNeeds => 'Baahiyo';

  @override
  String get marketplaceNeeded => 'La baahan yahay';

  @override
  String get declareCapabilityToBidTitle => 'Service Capability Required';

  @override
  String get declareCapabilityToBidMessage =>
      'To submit an offer on this request, you must first declare that you offer services in this category.';

  @override
  String get declareServiceNow => 'Add Service & Continue';

  @override
  String get postServiceAction => 'Bixi adeeg';

  @override
  String get postServiceSubtitle =>
      'Liis garee adeegyadaada si lagugu xiro codsiyada macaamiisha';

  @override
  String get viewDetails => 'Eeg faahfaahinta';

  @override
  String get proAdvancedFilters => 'Pro advanced filters';

  @override
  String get today => 'Maanta';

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
  String get watchlistTitle => 'La ilaalin';

  @override
  String get watchlistSubtitle => 'Listings you\'re tracking';

  @override
  String watchlistSaved(int count) {
    return '$count la kaydiyey';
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
  String get watchlistEmpty => 'Ma jiraan liisaska la kaydiyey';

  @override
  String get watchlistEmptySubtitle =>
      'Browse the marketplace and tap \"Save to watchlist\" on any listing.';

  @override
  String get browseMarketplace => 'Daalac suuga';

  @override
  String get removedFromWatchlist => 'Removed from watchlist';

  @override
  String get undo => 'Undo';

  @override
  String get tryAgain => 'Isku day mar kale';

  @override
  String get myActivityTitle => 'Waxqabadkayga';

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
  String get settingsTitle => 'Dejinta';

  @override
  String get contactUs => 'Nala soo xiriir';

  @override
  String get community => 'Bulshada';

  @override
  String get legal => 'Arrimaha sharciga';

  @override
  String get signOut => 'Ka bax';

  @override
  String get signOutConfirm =>
      'Are you sure you want to sign out of your account?';

  @override
  String get cancel => 'Jooji';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get profileSaved => 'Astaanta waa la kaydiyey.';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get profileVerificationTitle => 'Astaanta iyo xaqiijinta';

  @override
  String get changeProfilePicture => 'Beddel sawirka astaanta';

  @override
  String get phoneNumberLabel => 'Lambarka telefoonka';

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
  String get bankLabel => 'Bangiga';

  @override
  String get forexExchangeCompanyLabel => 'Forex exchange company';

  @override
  String get saccoLabel => 'SACCO';

  @override
  String get companyLabel => 'Shirkad';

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
  String get saveChanges => 'Kaydi isbeddellada';

  @override
  String get enterFullName => 'Geli magacaaga oo buuxa';

  @override
  String avatarUploadFailed(String error) {
    return 'Soo gelinta sawirka astaanta way fashilantay: $error';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'Sawirka lama dooran karin: $error';
  }

  @override
  String get choosePhoto => 'Dooro sawir';

  @override
  String get selectPhotoSource =>
      'Dooro meesha aad ka soo qaadanayso sawirka astaanta';

  @override
  String get takePhoto => 'Sawir qaad';

  @override
  String get useCamera => 'Isticmaal kamaradda';

  @override
  String get chooseFromGallery => 'Ka dooro sawirrada';

  @override
  String get pickExistingPhoto => 'Dooro sawir hore u jiray';

  @override
  String get removePhoto => 'Ka saar sawirka';

  @override
  String get removePhotoSubtitle => 'Tirtir sawirka astaanta hadda jira';

  @override
  String get identityVerification => 'Xaqiijinta aqoonsiga';

  @override
  String get security => 'Amniga';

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
  String get tapToView => 'Taabo si aad u aragto';

  @override
  String get justNow => 'just now';

  @override
  String get statListings => 'Firfircoon';

  @override
  String get statListingsSubtitle => 'Amaah iyo baahiyo';

  @override
  String get statOffers => 'Dalabyo';

  @override
  String get statOffersSubtitle => 'Dalabyada la gudbiyey';

  @override
  String get statMatches => 'Is-waafajin';

  @override
  String get statMatchesSubtitle => 'Is-waafajin guulaysatay';

  @override
  String get trustReputation => 'Kalsooni iyo Sumcad';

  @override
  String get subscription => 'Isdiiwaangelin';

  @override
  String get upgradeToPro => 'U cusboonaysii Pro';

  @override
  String get viewPlansUpgrade => 'Eeg qorshayaasha oo u dallac';

  @override
  String get adminDashboard => 'Admin dashboard';

  @override
  String memberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get verified => 'La xaqiijiyey';

  @override
  String get districtNotSet => 'District not set';

  @override
  String get nipanzeDisclaimer =>
      'Nipanze waxay isku xirtaa codsadayaasha iyo adeeg-bixiyeyaasha iyadoo aan lacag hayn. Heshiisyadu waa kuwo u dhexeeya isticmaalayaasha.';

  @override
  String get lenderRequired => 'Qorshaha adeeg-bixiyaha ayaa loo baahan yahay';

  @override
  String get lenderRequiredSubtitle =>
      'Dalab-bixintu waxay ku jirtaa qorshaha Adeeg-bixiyaha (waxayna ku jirtaa Pro). U cusboonaysii si aad dalab uga bixiso Amaah, Forex iyo Baahiyo.';

  @override
  String get lenderTier => 'Qorshaha Adeeg-bixiyaha';

  @override
  String get lenderTierDesc =>
      'Qof kasta oo raba inuu bixiyo dalabyo habaysan kana qaybqaato dhinaca adeeg-bixinta ee Nipanze.';

  @override
  String get everythingInFree => 'Wax kasta oo ku jira qorshaha Bilaashka';

  @override
  String get lenderFeature1 =>
      'Bixi dalabyo leh shuruudo buuxa (qiime, khidmad, jadwal)';

  @override
  String get lenderFeature2 => 'Arag faahfaahinta dalabyada aad ka qaybqaadato';

  @override
  String get chooseLender => 'Ku biir qorshaha Provider';

  @override
  String get notNow => 'Not now';

  @override
  String get paymentSecurityDisclaimer =>
      'Nipanze lacag ma hayso mana wareejiso. Isbeddellada isdiiwaangelinta waxaa lagu xaqiijiyaa hab lacag-bixin oo ammaan ah.';

  @override
  String get proRequired => 'Qorshaha Pro ayaa loo baahan yahay';

  @override
  String get proRequiredSubtitle =>
      'Astaamaha horumarsan sida soo jeedinta shuruudaha gaarka ah iyo shaandhaynta horumarsan waxaa loogu talagalay macaamiisha Pro.';

  @override
  String get proTier => 'Qorshaha Pro';

  @override
  String get proTierDesc =>
      'Muuqaal mudnaan leh, is-waafajin fiican iyo waxqabad suuqa oo xooggan.';

  @override
  String get everythingInLender => 'Everything in Provider';

  @override
  String get proFeature1 => 'Soo jeedi shuruudaha amaahda iyo qiimaha Forex';

  @override
  String get proFeature2 => 'Muuqaal mudnaan leh iyo is-waafajin fiican';

  @override
  String get proFeature3 =>
      'Astaanta la xaqiijiyey iyo xog kalsooni oo horumarsan';

  @override
  String get choosePro => 'Ku biir qorshaha Pro';

  @override
  String get plansAndPricing => 'Plans & pricing';

  @override
  String get chooseAccessTitle => 'Choose the access you need';

  @override
  String chooseAccessSubtitle(String flag, String country) {
    return 'One account can post requests and make offers. Prices match your account region ($flag $country).';
  }

  @override
  String get perMonth => 'bishii';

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
  String get unlockDealTitle => 'Fur heshiiska';

  @override
  String get unlockDealAndContact => 'Fur heshiiska iyo xiriirka';

  @override
  String get dealAgreementLocked => 'Heshiiska waa xiran yahay';

  @override
  String get dealAgreementLockedSubtitle =>
      'Codsadaha iyo bixiyuhu labaduba way xaqiijiyeen heshiiska. Hadda waad furi kartaa faahfaahinta xiriirka si aad toos ula xiriirto.';

  @override
  String includedInPlan(String plan) {
    return 'Waxa ku jira qorshahaaga $plan';
  }

  @override
  String get unlimitedUnlocksSubtitle =>
      'Fur xiriirro aan xad lahayn adigoon bixin lacag dheeraad ah.';

  @override
  String welcomeGiftUnlocks(int count) {
    return '🎁 Hadiyadda soo dhoweynta — waxaa kuu hadhay $count furitaan oo bilaash ah';
  }

  @override
  String get welcomeGiftSubtitle =>
      'Heshiiskani wuxuu isticmaalayaa mid ka mid ah furitaannadaada bilaashka ah. Furitaan dheeraad ah wuxuu ku kacayaa UGX 5,000.';

  @override
  String get unlockFeeApplies => 'Lacagta furitaanku waa UGX 5,000';

  @override
  String get unlockFeeAppliesSubtitle =>
      'Waxaad isticmaashay furitaankii soo dhoweynta. U dallac qorshaha Bixiye ama Pro si aad u hesho furitaanno bilaash ah oo aan xad lahayn.';

  @override
  String get whatHappensNext => 'Maxaa xiga?';

  @override
  String get step1Title => 'Faahfaahinta xiriirka waa la muujiyey';

  @override
  String get step1Desc =>
      'Magaca sharciga ah, taleefanka iyo iimaylka labada dhinac ayaa la wadaagayaa.';

  @override
  String get step2Title => 'Xiriir toos ah';

  @override
  String get step2Desc =>
      'Hadda waxaad lammaanahaaga kala xiriiri kartaa meel ka baxsan Nipanze.';

  @override
  String get step3Title => 'Dhammaystir macaamilka';

  @override
  String get step3Desc =>
      'Dhammaystir heshiiska amaahda oo lacagta si toos ah isu dhaafsada.';

  @override
  String get disclaimerNonCustodial =>
      'Nipanze ma hayso mana dhaqaajiso lacag. Adiga iyo lammaanahaagu ayaa keliya mas\'uul ka ah dhammaan macaamillada maaliyadeed iyo xalinta khilaafaadka.';

  @override
  String get payToUnlock => 'Bixi UGX 5,000 si aad u furto';

  @override
  String get unlockWithFreeCredit => 'Ku fur dhibco bilaash ah';

  @override
  String get unlockContactDetails => 'Fur faahfaahinta xiriirka';

  @override
  String get upgradeForUnlimited => 'U dallac furitaanno aan xad lahayn';

  @override
  String get contactDetailsRevealed => 'Faahfaahinta xiriirka waa la muujiyey';

  @override
  String get connectionSuccessful =>
      'Xiriirku wuu guulaystay. Waa kuwan faahfaahinta xiriirka:';

  @override
  String get borrower => 'Amaah-qaate';

  @override
  String get lender => 'Adeeg-bixiye';

  @override
  String get directContactNotice =>
      'Hadda si toos ah ayaad ula xiriiri kartaa lammaanahaaga si aad macaamilka uga dhammaystirto meel ka baxsan Nipanze.';

  @override
  String get done => 'Dhammee';

  @override
  String planTitle(String plan) {
    return 'Qorshaha $plan';
  }

  @override
  String get nonCustodialAccess => 'Adeeg aan lacag hayn';

  @override
  String get howTrustWorks => 'How trust works';

  @override
  String get trustExplanation =>
      'Trust signals reflect only activity completed through Nipanze. They do not assess or imply off-platform repayment behaviour.';

  @override
  String get trustScore => 'Dhibcaha kalsoonida';

  @override
  String get trustScoreNew => 'Cusub';

  @override
  String get completeDealsToBuild =>
      'Dhammee heshiisyo si aad dhibcahaaga u kordhiso';

  @override
  String get noReviewsYet => 'Weli faallooyin ma jiraan';

  @override
  String successfulDeals(int count) {
    return '$count heshiis oo guulaystay';
  }

  @override
  String get repeatParticipant => 'Ka qaybgalayaal soo noqnoqda';

  @override
  String get notRepeatYet => 'Weli ma aha ka qaybgalayaal soo noqnoqda';

  @override
  String get phoneVerified => 'Telefoonka waa la xaqiijiyey';

  @override
  String get phoneNotVerified => 'Telefoonka lama xaqiijin';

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
    return 'Qaddarka ($currency)';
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
  String get validationTitleRequired => 'Geli cinwaan';

  @override
  String get validationTitleMinLength => 'Isticmaal ugu yaraan 4 xaraf';

  @override
  String get validationPurposeRequired => 'Select a purpose';

  @override
  String get validationPurposeContinue => 'Select a purpose to continue.';

  @override
  String get validationAmountRequired => 'Geli qaddar';

  @override
  String get validationValidNumber => 'Geli tiro sax ah';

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
  String get reviewDuration => 'Muddada';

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
  String get requestSubmittedTitle => 'Codsiga waa la gudbiyey';

  @override
  String get requestSubmittedContent =>
      'Your loan request is now live on the marketplace. Providers can review it and make offers.';

  @override
  String get couldNotPublishRequest =>
      'Codsigan lama daabici karin. Mar kale isku day.';

  @override
  String get kycGateListing =>
      'Complete KYC verification before posting a listing.';

  @override
  String get notAllowedListing =>
      'Akoonkaaga looma oggola inuu xayeysiis soo geliyo.';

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
  String get forexSettlementInPerson => 'Gacanta iskula wareejiya';

  @override
  String get forexSettlementMobileMoney => 'Lacagta moobilka';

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
  String get needDetailTitle => 'Faahfaahinta baahida';

  @override
  String get termLabel => 'Muddada';

  @override
  String get loanTypeLabel => 'Nooca amaahda';

  @override
  String get aboutRequest => 'Ku saabsan dalabka';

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
  String get notSpecified => 'Lama cayimin';

  @override
  String get verifiedRequester => 'Codsadaha waa la xaqiijiyey';

  @override
  String get timelineLabel => 'Jadwalka';

  @override
  String get trustLabel => 'Kalsooni';

  @override
  String get categoryDetailsLabel => 'FAAHFAAHINTA QAYBTA';

  @override
  String get aboutNeedLabel => 'KU SAABSAN BAAHIDA';

  @override
  String get forexHoldLabel => 'Waxaan haystaa';

  @override
  String get forexNeedLabel => 'Waxaan baahanahay';

  @override
  String get nearbyLabel => 'U dhow';

  @override
  String get flexibleLabel => 'Waqti dabacsan';

  @override
  String offersCount(int count) {
    return '$count dalab';
  }

  @override
  String get offersLabel => 'DALABYO';

  @override
  String get loanRequestTitle => 'Loan request';

  @override
  String get makeAnOffer => 'Gudbi dalab';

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
  String get locationLabel => 'Goobta';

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
  String get mobileMoneyCheckoutTitle => 'Dhameystir lacag bixintaada';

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
    return 'Bixi $amount';
  }

  @override
  String get processingPayment => 'Lacag bixinta waa socotaa…';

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
  String get paymentProcessingStep1 => 'Bilaabidda lacag bixinta…';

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
  String get kycPageTitle => 'Xaqiijinta aqoonsiga';

  @override
  String get kycStatusApproved => 'KYC waa la ansixiyey';

  @override
  String get kycStatusApprovedDesc =>
      'Aqoonsiga waa la xaqiijiyey. Hadda waxaad samayn kartaa liisas.';

  @override
  String get kycStatusPending => 'Dib ayaa loo eegayaa';

  @override
  String get kycStatusPendingDesc =>
      'Dukumentiyada waa la gudbiyey. Dib-u-eegista maamulka ayaa socota.';

  @override
  String get kycStatusRejected => 'Waa la diiday';

  @override
  String get kycStatusRejectedDesc =>
      'Codsiga waa la diiday. Fadlan mar kale soo geli dukumentiyada oo gudbi.';

  @override
  String get kycStatusExpired => 'Wuu dhacay';

  @override
  String get kycStatusExpiredDesc =>
      'Xaqiijinta KYC-gaagu way dhacday. Fadlan mar kale xaqiiji.';

  @override
  String get providerVerificationRequiredTitle =>
      'Xaqiijin dheeraad ah ayaa loo baahan yahay';

  @override
  String get providerVerificationRequiredDesc =>
      'Qaybtani waxay u baahan tahay xaqiijinta adeeg-bixiyaha ka hor intaadan adeeggan bixin.';

  @override
  String get identityVerificationRequiredTitle =>
      'Aan Nipanze ka dhigno mid ammaan ah';

  @override
  String get identityVerificationRequiredDesc =>
      'Xaqiiji aqoonsigaaga ka hor intaadan Nipanze wax ku soo gelin ama dalab ka bixin.';

  @override
  String get startProviderVerificationBtn => 'Bilow xaqiijinta adeeg-bixiyaha';

  @override
  String get verifyIdentityBtn => 'Xaqiiji aqoonsiga';

  @override
  String get maybeLaterBtn => 'Malaha goor dambe';

  @override
  String get kycStatusNotSubmitted => 'Lama gudbin';

  @override
  String get kycStatusNotStarted => 'Not started';

  @override
  String get kycStatusNotSubmittedDesc =>
      'Gudbi dukumiintiyada si aad u furato samaynta liis.';

  @override
  String get kycRejectionReason => 'Sababta loo diiday';

  @override
  String get kycIdentityVerified => 'Identity verified';

  @override
  String kycExpires(String date) {
    return 'Wuxuu dhacayaa $date';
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
      'Dukumiintiyada waa la gudbiyey — maamuluhu wuu eegayaa. Badanaa waxay qaadataa 1–2 maalmood oo shaqo.';

  @override
  String get kycRequiredDocs => 'Dukumiintiyada loo baahan yahay';

  @override
  String get kycRequiredDocsSubtitle =>
      'Soo geli sawirro cad oo iftiin fiican leh. Dukumiintiyada si ammaan ah ayaa loo kaydiyaa.';

  @override
  String get kycDocNationalIdFront => 'Aqoonsiga qaranka — hore';

  @override
  String get kycDocNationalIdFrontSubtitle =>
      'Sawir cad oo dhinaca hore ee aqoonsigaaga qaranka Uganda ah';

  @override
  String get kycDocNationalIdBack => 'Aqoonsiga qaranka — gadaal';

  @override
  String get kycDocNationalIdBackSubtitle =>
      'Sawir cad oo dhinaca dambe ee aqoonsigaaga qaranka ah';

  @override
  String get kycDocSelfie => 'Sawir adiga iyo aqoonsigaaga';

  @override
  String get kycDocSelfieSubtitle =>
      'Aqoonsigaaga qaranka ku qabo wejigaaga agtiisa';

  @override
  String get kycDocUploadedTapReplace =>
      'Waa la soo geliyey — taabo si aad u beddesho';

  @override
  String get kycDocUploadedUnderReview =>
      'Waa la soo geliyey — dib-u-eegis ayuu ku jiraa';

  @override
  String get kycPrivacyNote =>
      'Aqoonsigaaga marnaba looma muujinayo dadka kale ee suuqa isticmaala. Dukumiintiyada waxaa eegaya oo keliya maamulka Nipanze.';

  @override
  String get kycSubmitForReview => 'U gudbi dib-u-eegis';

  @override
  String get kycUploadAllDocs =>
      'Soo geli sawirka astaanta iyo dhammaan dukumiintiyada loo baahan yahay si aad u gudbiso.';

  @override
  String get kycChooseSource => 'Dooro halka laga keenayo';

  @override
  String get kycSourceCamera => 'Kaamirada';

  @override
  String get kycSourceLibrary => 'Maktabadda sawirrada';

  @override
  String get kycDismiss => 'Xir';

  @override
  String get referAndEarn => 'Casuun oo kasbo';

  @override
  String get yourReferralCode => 'Koodhkaaga tixraaca';

  @override
  String get enterCode => 'Enter Code';

  @override
  String get shareLink => 'La wadaag xiriirka';

  @override
  String get copyCode => 'Nuqul ka samee koodhka';

  @override
  String get enterReferralCode => 'Enter referral code';

  @override
  String get referralCodeSubtitle =>
      'Haddii saaxiib kugu casuumay Nipanze, geli koodhkiisa tixraaca hoose.';

  @override
  String get referralCodeHint => 'tusaale JOHN1234';

  @override
  String get referralCodeLabel => 'Referral code';

  @override
  String get referralCodeOptionalLabel => 'Koodhka tixraaca (ikhtiyaari)';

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
  String get totalEarned => 'Wadarta la kasbaday';

  @override
  String get totalPaid => 'Total paid';

  @override
  String get referralHistory => 'Taariikhda tixraacyada';

  @override
  String get noReferralsYet => 'No referrals yet';

  @override
  String get noReferralsSubtitle =>
      'Shared referrals will appear here after signup.';

  @override
  String get referralCodeCopied => 'Koodhka tixraaca waa la koobiyeeyey';

  @override
  String get referralCodeApplied => 'Referral code applied successfully!';

  @override
  String get privacyAndVisibility => 'Privacy & Visibility';

  @override
  String get blockedUsers => 'Isticmaalayaasha la xannibay';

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
  String get unblock => 'Ka qaad xannibaadda';

  @override
  String get unblockUserConfirmTitle =>
      'Ma ka qaadaysaa xannibaadda isticmaalahan?';

  @override
  String get unblockUserConfirmBody =>
      'Xeerarka caadiga ah ee muuqashada suuqa ayaa mar kale dhaqan gelaya.';

  @override
  String get userBlocked => 'User blocked.';

  @override
  String get userUnblocked => 'Xannibaadda isticmaalaha waa laga qaaday.';

  @override
  String get noBlockedUsers => 'Ma jiraan isticmaalayaal la xannibay';

  @override
  String get noBlockedUsersSubtitle =>
      'Dadka aad xannibto halkan ayay ka muuqan doonaan.';

  @override
  String blockedOnDate(String date) {
    return 'La xannibay $date';
  }

  @override
  String get invitePeopleAndTrackRewards =>
      'Dadka casuun oo la soco abaalmarinnada';

  @override
  String get codeGenerating => 'Koodhkaaga ayaa la abuurayaa…';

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
  String get qualifiedReferrals => 'Tixraacyo u qalma';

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
  String get subscriptionCurrency => 'Lacagta isdiiwaangelinta';

  @override
  String subscriptionCurrencyDesc(
      String currency, String country, String dialCode) {
    return 'Lacagta isdiiwaangelintaadu waa $currency ($country) iyadoo lagu salaynayo gobolka lambarka telefoonkaaga ($dialCode).';
  }

  @override
  String get subscriptionCurrencyLocked =>
      'Lacagta isdiiwaangelinta waxaa go’aamiya gobolka lambarkaaga si lacag-bixintu u shaqayso; gacanta laguma beddeli karo.';

  @override
  String get understood => 'Waan fahmay';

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
  String get appLock => 'Qufulka abka';

  @override
  String get appLockDescription =>
      'Weydii aqoonsiga faraha ama lambarka sirta ah ee qalabka marka abka dib loo furo ama uu gadaal ku jiray 30 ilbiriqsi.';

  @override
  String get unlockNipanze => 'Unlock Nipanze';

  @override
  String get referralChecking => 'Hubinaya koodhka tixraaca...';

  @override
  String get referralAccepted => 'Koodhka tixraaca waa la aqbalay.';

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
  String get contactInfoLocked => 'Xogta xiriirka waa xiran tahay';

  @override
  String get contactInfoLockedSubtitle =>
      'Fur faahfaahinta xiriirka dhinaca kale si aad toos ugu wacdo, iimayl ugu dirto ama WhatsApp ula xiriirto.';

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
  String get emailAddressLabel => 'Cinwaanka iimaylka';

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
  String get phoneCopiedToClipboard => 'Lambarka taleefanka waa la koobiyeeyey';

  @override
  String get emailCopiedToClipboard => 'Cinwaanka iimaylka waa la koobiyeeyey';

  @override
  String get whatsappCopiedToClipboard =>
      'Lambarka WhatsApp waa la koobiyeeyey';

  @override
  String get notProvided => 'Lama bixin';

  @override
  String get viewOppositePartyContact => 'View Opposite Party Contact';

  @override
  String get tapToViewContactDetails =>
      'Tap to view contact details for the opposite party.\nFinal terms are solely between borrower and provider.';

  @override
  String get needsRequestTitle => 'Needs request';

  @override
  String get createNeedsRequestTitle => 'Gudbi codsiga baahida';

  @override
  String get needsTitleLabel => 'Cinwaanka baahida';

  @override
  String get needsTitleHint => 'e.g. Solar kit for my shop';

  @override
  String get needsTitleReplacePrompt =>
      'Qoraalka qawlada ku jira ku beddel faahfaahintaada.';

  @override
  String get clearInput => 'Clear';

  @override
  String get needsCategoryLabel => 'Qaybta';

  @override
  String get needsSpecificationLabel => 'Faahfaahin';

  @override
  String get needsSpecificationHint =>
      'Describe what you need, quantity, quality, and any delivery expectations.';

  @override
  String get needsSpecificationRequired => 'Sharax waxa aad u baahan tahay';

  @override
  String get needsSpecificationMinLength => 'Isticmaal ugu yaraan 12 xaraf';

  @override
  String needsBudgetLabel(String currency) {
    return 'Miisaaniyad ($currency)';
  }

  @override
  String get needsBudgetHint => 'Tusaale: 500000';

  @override
  String get needsBudgetHelper =>
      'Geli 0 haddii aad rabto in bixiyeyaashu qiime kuu soo jeediyaan.';

  @override
  String get needsLocationRequired => 'Dooro goob';

  @override
  String get needsCustomLocationLabel => 'Enter custom location';

  @override
  String get needsCustomLocationHint =>
      'e.g. Jinja, Fort Portal, or local area';

  @override
  String get needsUrgencyLabel => 'Degdegga';

  @override
  String get needsPublishBtn => 'Baahi codsi ah daabac';

  @override
  String get needsPreviewBtn => 'Eeg codsiga';

  @override
  String get needsPreviewTitle => 'Dib u eeg codsigaaga';

  @override
  String get needsPreviewEdit => 'Wax ka beddel';

  @override
  String get needsRequestSubmittedContent =>
      'Codsigaaga baahidu hadda suuqa ayuu ka muuqdaa. Bixiyeyaashu way eegi karaan oo ka jawaabi karaan.';

  @override
  String needsBudgetPreview(String currency, String amount) {
    return 'Miisaaniyad: $currency $amount';
  }

  @override
  String get needsCategoryBusinessEquipment => 'Qalabka ganacsiga';

  @override
  String get needsCategoryInventory => 'Alaab kayd ah';

  @override
  String get needsCategoryAgriculture => 'Beeraha';

  @override
  String get needsCategoryEducation => 'Waxbarasho';

  @override
  String get needsCategoryHealth => 'Caafimaad';

  @override
  String get needsCategoryHomeEnergy => 'Guri iyo tamar';

  @override
  String get needsCategoryCommunity => 'Bulsho';

  @override
  String get needsCategoryTechnology => 'Teknoolojiyad';

  @override
  String get needsCategoryTransport => 'Gaadiid';

  @override
  String get needsUrgencyUrgent => 'Degdeg';

  @override
  String get needsUrgencyWithin30Days => '30 maalmood gudahood';

  @override
  String get needsUrgencyThisMonth => 'Bishan gudaheeda';

  @override
  String get needsUrgencyFlexible => 'Waqti dabacsan';

  @override
  String get needsCategoryTravelInternational => 'Safar iyo caalami';

  @override
  String get needsCategoryMachineryEquipment => 'Mashiinno iyo qalab';

  @override
  String get needsCategoryProfessionalServices => 'Adeegyo xirfadeed';

  @override
  String get needsCategoryTransportLogistics => 'Gaadiid iyo saadka';

  @override
  String get needsCategorySpecializedProducts =>
      'Alaabooyin gaar ah iyo soo-iibin';

  @override
  String get needsMakeOffer => 'Make an Offer';

  @override
  String get needsProviderOffers => 'Provider Offers';

  @override
  String get needsAcceptOffer => 'Accept Offer';

  @override
  String get providerServicesTitle => 'Adeegyada Bixiyaha';

  @override
  String get providerServicesSubtitle =>
      'Dadka u sheeg waxa aad ka caawin karto.';

  @override
  String get financialServicesCategory => 'Amaah iyo Maalgelin';

  @override
  String get financialServicesDesc =>
      'Maalgelinta qofka, ganacsiga, hantida iyo guryaha.';

  @override
  String get bankLoanAgentCapability => 'Bank Loan Agent';

  @override
  String get moneyLenderPrivateLenderCapability =>
      'Bixiyaha maalgelinta gaarka ah';

  @override
  String get financialAdvisoryCapability => 'Financial Advisory';

  @override
  String get forexCurrencyExchangeCapability => 'Sarifka lacagaha qalaad';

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
  String get zeroServicesAdded => '0 adeeg ayaa lagu daray';

  @override
  String get addServices => 'Ku dar adeegyo';

  @override
  String get addService => 'Ku dar adeeg';

  @override
  String get providerVerified => 'Provider Verified';

  @override
  String get selfDeclared => 'Self-declared';

  @override
  String get yourServices => 'Adeegyadaada';

  @override
  String get yourServicesSubtitle => 'Manage the services you offer to others';

  @override
  String get noServicesYet => 'Weli Adeegyo Laguma darin';

  @override
  String get noServicesYetSubtitle =>
      'Ku dar adeegyada aad bixin karto si aad u hesho fursado kugu habboon oo aad dalabyo uga gudbiso Baahiyaha.';

  @override
  String get chooseCategory => 'Dooro qaybta';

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
  String get audienceFollowersMembersCount => 'Tirada raacayaasha / xubnaha';

  @override
  String get audienceMainLocation => 'Main audience location';

  @override
  String get audienceMainInterest => 'Main audience interest / category';

  @override
  String get declaredAudience => 'Declared audience';

  @override
  String get addSelected => 'Add Selected';

  @override
  String get removeService => 'Ka saar adeegga';

  @override
  String get removeServiceConfirm =>
      'Ma hubtaa inaad adeeggan ka saarayso astaantaada?';

  @override
  String get providerOpportunitiesTitle =>
      'People are looking for what you provide';

  @override
  String get workProfileTitle => 'Astaanta Shaqada';

  @override
  String get workProfileSubtitle =>
      'Shaqooyinka aad rabto u sharax si gooni ah adeegyada aad bixiso.';

  @override
  String get workProfilesDisabled => 'Astaamaha shaqada weli lama hawlgelin.';

  @override
  String get addWorkProfile => 'Ku dar astaanta shaqada';

  @override
  String get noWorkProfilesYet =>
      'Weli ma jiro astaan shaqo. Ku dar si dadku u ogaadaan shaqada aad u qalanto.';

  @override
  String get jobOpportunitiesUnavailable =>
      'Is-waafajinta shaqadu weli ma diyaarsana. Astaantaada waa la kaydinayaa si mustaqbalka loo waafajiyo, mana abuurayso calaamad la xaqiijiyey.';

  @override
  String get jobRole => 'Doorka shaqada';

  @override
  String get workTypes => 'Noocyada shaqada';

  @override
  String get qualifications => 'Aqoonta iyo shahaadooyinka';

  @override
  String get experience => 'Khibrad';

  @override
  String get availability => 'Goorta aad diyaar tahay';

  @override
  String get fullTime => 'Waqti buuxa';

  @override
  String get partTime => 'Waqti-dhiman';

  @override
  String get contract => 'Qandaraas';

  @override
  String get weekends => 'Dhammaadka usbuuca';

  @override
  String get preferredLocation => 'Goobta la doorbidayo';

  @override
  String get flexible => 'La beddeli karo';

  @override
  String get onsite => 'Goobta shaqada';

  @override
  String get remote => 'Meel fog';

  @override
  String get hybrid => 'Isku-dhafan';

  @override
  String get expectedPay => 'Mushaharka la filayo';

  @override
  String get payOpen => 'Mushaharka waa laga wada xaajoon karaa';

  @override
  String get per => 'Halkii';

  @override
  String get payPeriod => 'Period';

  @override
  String get perHour => 'saacaddii';

  @override
  String get perDay => 'maalintii';

  @override
  String get perWeek => 'usbuucii';

  @override
  String get perProject => 'mashruucii';

  @override
  String get languages => 'Luqadaha';

  @override
  String get profileSummary => 'Soo koobidda astaanta';

  @override
  String get saveWorkProfile => 'Kaydi astaanta shaqada';

  @override
  String get deactivateWorkProfile => 'Dami astaanta shaqada';

  @override
  String get deactivateWorkProfileConfirm =>
      'Tani waxay qarinaysaa astaanta shaqada, balse kama saaraysaa adeegyada aad bixin karto.';

  @override
  String get deactivate => 'Dami';

  @override
  String get inactive => 'Aan shaqaynayn';

  @override
  String get edit => 'Wax ka beddel';

  @override
  String get retry => 'Mar kale';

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
  String get navHome => 'Bogga hore';

  @override
  String get navPost => 'Post';

  @override
  String get navActivity => 'Hawlaha';

  @override
  String get postChoiceTitle => 'Maxaad rabtaa inaad soo geliso?';

  @override
  String get postLoanAction => 'Amaah';

  @override
  String get postLoanSubtitle => 'Samee codsi amaah';

  @override
  String get postForexAction => 'Sarrifka lacagaha';

  @override
  String get postForexSubtitle => 'Samee codsi sarrif lacag';

  @override
  String get postNeedAction => 'Baahi';

  @override
  String get postNeedSubtitle => 'Abuur baahi';

  @override
  String get forYouTitle => 'For You';

  @override
  String get basedOnInterests => 'Ku salaysan danahaaga';

  @override
  String get peopleLookingForServices =>
      'Dadku waxay raadinayaan adeegyada aad bixiso';

  @override
  String get addYourServicesPrompt => 'Can you help people with something?';

  @override
  String get whatCanYouHelpWith => 'Maxaad dadka ka caawin kartaa?';

  @override
  String get whatCanYouHelpWithSubtitle =>
      'Noo sheeg waxa aad bixiso, waxaanan kugu xiri doonaa dadka u baahan.';

  @override
  String get addYourServicesCta => 'Ku dar adeegyadaada';

  @override
  String get newCategoriesAvailable => 'Qaybo cusub ayaa diyaar ah';

  @override
  String newCategoriesAvailableSubtitle(Object categories) {
    return 'Waxaan ku darnay $categories. Waxaa laga yaabaa inaad halkaas wax ka qaban karto.';
  }

  @override
  String get exploreNewCategoriesCta => 'Baadh qaybaha cusub';

  @override
  String matchingNeedsSubtitle(int count) {
    return '$count codsi cusub ayaa la jaanqaadaya adeegyadaada.';
  }

  @override
  String get seeOpportunitiesCta => 'Eeg fursadaha';

  @override
  String get discoveryQuestionTitle => 'A quick question';

  @override
  String get discoveryBusinessTitle => 'Hel taageerada ganacsiga';

  @override
  String get discoveryTravelTitle => 'Safar kula qorshee Nipanze';

  @override
  String get discoveryEducationTitle => 'Sahami fursadaha xirfadeed';

  @override
  String get discoveryFinancialTitle => 'Sahami ikhtiyaarrada maaliyadeed';

  @override
  String get discoveryBusinessQuestion =>
      'Eeg qalabka, gaadiidka, wax-iibsiga iyo adeegyada ganacsi ee dadku bixiyaan. Riix + si aad u baahiso waxa ganacsigaagu u baahan yahay.';

  @override
  String get discoveryTravelQuestion =>
      'Nipanze ka codso adeegyada safarka ama caawimo qorshaynta safarkaaga, dabadeed la xiriir bixiyeyaasha ku caawin kara.';

  @override
  String get discoveryEducationQuestion =>
      'Eeg codsiyada tababarka shaqo iyo horumarinta xirfadda, dabadeed la xiriir dadka bixiya fursadaha ku xiise geliya.';

  @override
  String get discoveryFinancialQuestion =>
      'Isbarbar dhig dalabyada amaahda ama ka hel Nipanze dad aad lacag kula sarifato.';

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
  String get discoveryTravelCta => 'Hel caawimo safar';

  @override
  String get discoveryEducationCta => 'Eeg fursadaha xirfadeed';

  @override
  String get discoveryBusinessCta => 'Hel adeegyada ganacsiga';

  @override
  String get discoveryFinancialCta => 'Sahami ikhtiyaarrada maaliyadeed';

  @override
  String get discoveryOptionsTooltip => 'Ikhtiyaarrada sahaminta';

  @override
  String get discoveryHideQuestion => 'Qari su’aashan';

  @override
  String get discoveryFewerQuestions => 'Yaree su’aalaha sidan oo kale ah';

  @override
  String get discoverySkip => 'Skip';

  @override
  String get discoveryPostRequest => 'Gudbi codsi';

  @override
  String get discoveryExploreOpportunities => 'Sahami fursadaha';

  @override
  String get savedPlansTitle => 'Qorshayaal iyo danaha';

  @override
  String get savedPlansEmptyTitle => 'Weli qorshayaal lama kaydin';

  @override
  String get savedPlansEmptySubtitle =>
      'Qorshayaasha gaarka ah iyo danaha aad ka kaydiso su’aalaha sahaminta ayaa halkan ka muuqan doona.';

  @override
  String get savedInterestsHeading => 'Danaha la kaydiyey';

  @override
  String get savedPlansHeading => 'Qorshayaasha la kaydiyey';

  @override
  String get savedInterestRemove => 'Ka saar xiisaha';

  @override
  String get savedPlanActions => 'Tallaabooyinka qorshaha';

  @override
  String get savedPlanEdit => 'Wax ka beddel';

  @override
  String get savedPlanDelete => 'Tirtir';

  @override
  String get savedPlanReminderSet => 'Xusuusin waa la dejiyey';

  @override
  String savedPlanUpdated(String date) {
    return 'La cusboonaysiiyey $date';
  }

  @override
  String get savedPlanTravel => 'Safar';

  @override
  String get savedPlanEducationCareer => 'Waxbarasho iyo xirfad';

  @override
  String get savedPlanBusiness => 'Ganacsi';

  @override
  String get savedPlanFinancial => 'Maaliyad';

  @override
  String get savedPlanGeneral => 'Guud';

  @override
  String get savedPlanNoDetails => 'Weli faahfaahin laguma darin';

  @override
  String get savedPlanDeleteTitle => 'Ma tirtiraysaa qorshaha?';

  @override
  String get savedPlanDeleteConfirmation =>
      'Tani waxay akoonkaaga ka saaraysaa qorshaha gaarka ah ee kaydsan.';

  @override
  String get savedPlanCancel => 'Jooji';

  @override
  String get savedPlanEditTitle => 'Wax ka beddel qorshaha';

  @override
  String get savedPlanName => 'Magaca qorshaha';

  @override
  String get savedPlanDestination => 'Meesha loo socdo';

  @override
  String get savedPlanPreferredLocation => 'Goobta la doorbidayo';

  @override
  String get savedPlanTimeframe => 'Muddada qiyaasta ah';

  @override
  String get savedPlanAddDate => 'Ku dar taariikhda la filayo';

  @override
  String get savedPlanReminder => 'Xusuusin';

  @override
  String get savedPlanNoReminder => 'Xusuusin ma jirto';

  @override
  String get savedPlanOneWeekBefore => 'Hal usbuuc ka hor';

  @override
  String get savedPlanOneMonthBefore => 'Hal bil ka hor';

  @override
  String get savedPlanSave => 'Kaydi';

  @override
  String get savedPlanStartingLocation => 'Goobta laga bilaabayo';

  @override
  String get savedPlanAssistanceNeeded => 'Caawimada loo baahan yahay';

  @override
  String get savedPlanWhatWouldHelp => 'Maxaa ku anfici lahaa?';

  @override
  String postDurationActiveDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Wuxuu shaqaynayaa $days maalmood.',
      one: 'Wuxuu shaqaynayaa 1 maalin.',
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
  String get nationalityUgandan => 'Ugaandhees';

  @override
  String get nationalityKenyan => 'Kiiniyaan';

  @override
  String get nationalityTanzanian => 'Tansaaniyaan';

  @override
  String get nationalityRwandan => 'Ruwaandhees';

  @override
  String get nationalityNigerian => 'Nayjeeriyaan';

  @override
  String get nationalitySouthAfrican => 'Koonfur Afrikaan';

  @override
  String get nationalityEgyptian => 'Masri';

  @override
  String get nationalityCongoleseDrc => 'Kongoolays (DRC)';

  @override
  String get nationalityBurundian => 'Burundiyaan';

  @override
  String get nationalitySouthSudanese => 'Koonfur Suudaaniis';

  @override
  String get nationalitySomali => 'Soomaali';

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
      'Weli ma jiraan fursado shaqo oo kugu habboon. Fursaduhu halkan ayay ka soo muuqan doonaan marka codsiyo la gudbiyo.';

  @override
  String get selectAtLeastOneRole => 'Fadlan dooro ugu yaraan hal door shaqo';

  @override
  String qualificationsDeclared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aqoon ayaa la sheegay',
      one: '1 aqoon ayaa la sheegay',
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
      'Enter the display details and confirm representation authority to continue.';

  @override
  String get providerIdentitySwitchSuccess =>
      'Aqoonsiga bixiyahaaga waa la beddelay.';

  @override
  String get providerIdentityCurrent => 'Current';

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
    return 'Represented by $name';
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
    return 'Ma u beddelaysaa $identity?';
  }

  @override
  String get providerIdentitySwitchingCategoryBadge =>
      'QAYBTAN AYAA LA BEDDELAYSAA';

  @override
  String providerIdentitySwitchCategoryBody(String category) {
    return '$category oo keliya ayaa isbeddelaya. Qaybaha kale siday yihiin ayay ahaanayaan.';
  }

  @override
  String get providerIdentityKeptSafeHeader => 'Waxyaabaha la ilaalinayo';

  @override
  String get providerIdentityKeptServiceInfo =>
      'Macluumaadka adeeggaaga. Waxba lama tirtirayo.';

  @override
  String get providerIdentityKeptDealsReviews =>
      'Heshiisyada la aqbalay, qiimaynta iyo taariikhda.';

  @override
  String get providerIdentityKeptJobRoles =>
      'Doorarkaaga shaqo ee gaarka ahi way sii shaqaynayaan.';

  @override
  String get providerIdentityWhatChangesHeader => 'Waxa isbeddelaya';

  @override
  String providerIdentityChangeServicesInactive(String identity) {
    return 'Adeegyadaada $identity ee halkan way damayaan. Mar dambe ayaad dib u hawlgelin kartaa.';
  }

  @override
  String providerIdentityChangeNewOffers(String identity) {
    return 'Dalabyada cusub waxay adeegsan doonaan aqoonsigaaga $identity.';
  }

  @override
  String get providerIdentityChangeVerification =>
      'Waxaa laga yaabaa in mar kale lagu weydiiyo xaqiijin. Xaqiijintu uma gudubto aqoonsi kale.';

  @override
  String get providerIdentitySwitchBody =>
      'Tani waxay beddelaysaa qaybtan oo keliya. Qaybaha kale sidii ay yihiin ayay ahaanayaan.';

  @override
  String get providerIdentityDataKept =>
      'Macluumaadka adeeggaaga waa la haynayaa. Waxba lama tirtirayo.';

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
    return 'Waxaad haysataa $count dalab oo sugaya. Sidii loo diray ayay ahaanayaan; adiga ayaa ka noqon kara.';
  }

  @override
  String get providerIdentityReviewTitle => 'Dib u eeg beddelkaaga';

  @override
  String get providerIdentityCategory => 'Category';

  @override
  String get providerIdentityNewIdentity => 'Aqoonsi cusub';

  @override
  String get providerIdentityPublicName => 'Magaca dadweynaha';

  @override
  String get providerIdentityReused => 'Waxaa laga soo qaatay dejintaada hadda';

  @override
  String get providerIdentityNeedsAttention => 'U baahan fiiro gaar ah';

  @override
  String get providerIdentityCompanyVerificationStatus =>
      'Company verification is separate and does not carry over.';

  @override
  String get providerIdentityNoActiveWarning =>
      'No services will be active in this category after the switch.';

  @override
  String get providerIdentityConfirm => 'Xaqiiji beddelka';

  @override
  String get providerTypeWhatWeOffer => 'Adeegyada ay shirkaddaadu bixiso';

  @override
  String get providerTypeWhatRoles => 'Doorarkee ayaad qabataa?';

  @override
  String get providerTypeStepOneOfThree => 'STEP 1 OF 3';

  @override
  String get providerTypePickRoles =>
      'Dooro doorarka ama khibradda aad bixiso. Wax badan ayaad gadaal ku dari kartaa.';

  @override
  String get providerTypeNextKind => 'Xiga: dooro noocaaga';

  @override
  String providerTypeSaveServicesCount(Object count) {
    return 'Save services $count';
  }

  @override
  String get providerTypeSelectService => 'Dooro ugu yaraan hal adeeg';

  @override
  String get providerTypeHiddenCompanyOnly =>
      'Qarsoon: shirkad ahaan oo keliya ayaa loo bixiyaa';

  @override
  String get providerTypeOfferingAs => 'Waxaan u adeegayaa anigoo ah';

  @override
  String get providerTypeOffering => 'Waxa qaybtan lagu bixinayo';

  @override
  String get providerTypeTitle => 'Yaa adeegga bixinaya?';

  @override
  String get providerTypeSubtitle =>
      'Tani waxay dadka u sheegaysaa inay adiga kula macaamilayaan ama ganacsigaaga. Qayb kasta si gaar ah ayaad ugu dejin kartaa.';

  @override
  String get providerTypeReviewPrompt =>
      'Ma dib baad u eegaysaa oo keliya? Ka tag nooca hadda jira oo la doortay, dabadeed sii wad si aad ugu noqoto adigoon waxba beddelin. Si aad u beddesho, dooro nooca kale oo xaqiiji.';

  @override
  String providerTypeKeepAndReturn(String identity) {
    return 'Hay $identity oo ku noqo';
  }

  @override
  String get providerTypeIndividual => 'Qof gaar ah';

  @override
  String get providerTypeIndividualDesc =>
      'Waxaan xirfadahayga gaarka ah si toos ah ugu bixiyaa macaamiisha anigoo ah qof iskii u shaqeysta ama shaqaale.';

  @override
  String get providerTypeFinancialIndividualDesc =>
      'I provide financing in my own name under my Individual identity.';

  @override
  String get providerTypeCompany => 'Shirkad / Urur';

  @override
  String get providerTypeCompanyDesc =>
      'Ganacsi, wakaalad, koox ama hay\'ad diiwaangashan.';

  @override
  String get providerBusinessOrganization => 'Ganacsi / Urur';

  @override
  String get providerBusinessOrganizationDesc =>
      'Shirkad, ganacsi, hay’ad ama urur aan faa’iido doon ahayn.';

  @override
  String get providerSubtypeQuestion => 'Sidee loo soo bandhigaa hay’addaada?';

  @override
  String get providerSubtypeCompany => 'Shirkad';

  @override
  String get providerSubtypeCompanyDesc =>
      'Shirkado diiwaangashan, ganacsiyo qof keli leeyahay, qandaraaslayaal iyo shirkado xirfadeed.';

  @override
  String get providerSubtypeOrganization => 'Urur';

  @override
  String get providerSubtypeOrganizationDesc =>
      'NGO-yo, SACCO-yo, iskaashatooyin, ururro, dugsiyo iyo hay’ado dowladeed.';

  @override
  String get providerSubtypeCompanyName => 'Magaca shirkadda / ganacsiga';

  @override
  String get providerSubtypeOrganizationName => 'Magaca ururka';

  @override
  String get providerTypeNotVerification =>
      'Doorashadani kuma xaqiijinayso. Xaqiijintu waa tallaabo gooni ah waxaana la codsadaa oo keliya marka adeeggu u baahdo.';

  @override
  String get providerTypeChooseOne => 'Dooro hal ikhtiyaar si aad u sii wadato';

  @override
  String get providerTypeJobsPersonalNote =>
      'Job profiles are personal and are saved under your own name.';

  @override
  String get providerTypeStepOneOfTwo => 'STEP 1 OF 2';

  @override
  String get providerTypeCompanyServicesHint =>
      'Dooro adeegyada ganacsigaagu macaamiisha siiyo.';

  @override
  String get providerTypeCompanyRolesHint => 'Doorarro ikhtiyaari ah';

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
    return 'Adeegyo $count';
  }

  @override
  String providerSummaryJobs(int count) {
    return 'Shaqooyin $count';
  }

  @override
  String get companyProfileSaved => 'Astaanta shirkadda waa la kaydiyey.';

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
  String get providerEvidenceSubmitted =>
      'Caddeynta waxaa loo diray dib-u-eegis.';

  @override
  String get companyVerificationTitle => 'Xaqiijinta shirkadda';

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
  String get unsavedRequestSaveTitle =>
      'Ma codsigan qabyo ahaan ayaad u kaydinaysaa?';

  @override
  String get unsavedRequestResumeMessage =>
      'Gadaal ayaad uga sii wadi kartaa qabyooyinkaaga.';

  @override
  String get showMore => 'Wax dheeraad ah';

  @override
  String get showLess => 'Less';

  @override
  String get authCheckEmailTitle => 'Hubi iimaylkaaga';

  @override
  String get authVerificationMessage =>
      'Waxaan xiriir xaqiijin ah u dirnay iimaylkaaga. Guji xiriirka si aad akoonkaaga u hawlgeliso.';

  @override
  String get authContinueVerified => 'Waan xaqiijiyey — sii wad';

  @override
  String get authVerificationResent =>
      'Iimaylka xaqiijinta mar kale ayaa la diray.';

  @override
  String get authResendEmail => 'Dib u dir iimaylka';

  @override
  String get authResetPasswordTitle => 'Dib u deji erayga sirta ah';

  @override
  String get authEmailSentTitle => 'Iimaylka waa la diray';

  @override
  String get authResetEmailSentBody =>
      'Ka eeg sanduuqaaga fariimaha xiriirka dib loogu dejinayo erayga sirta ah.';

  @override
  String get authBackToSignIn => 'Ku noqo gelitaanka';

  @override
  String get authResetPasswordBody =>
      'Geli iimaylkaaga, waxaana kuu soo diri doonnaa xiriir dib-u-dejin ah.';

  @override
  String get authEnterEmail => 'Geli iimaylkaaga';

  @override
  String get authEmailInvalid => 'Geli iimayl sax ah';

  @override
  String get authPasswordRequired => 'Geli eraygaaga sirta ah';

  @override
  String get authSendResetLink => 'Dir xiriirka dib-u-dejinta';

  @override
  String get authPhoneInvalid => 'Geli lambar telefoon oo sax ah';

  @override
  String get authSelectCountry => 'Dooro waddan';

  @override
  String get authSearchCountry => 'Raadi waddan…';

  @override
  String get authPhoneRegistered =>
      'Lambarkan telefoon hore ayaa loo diiwaangeliyey. Fadlan gal akoonkaaga.';

  @override
  String get authEmailRegistered =>
      'Cinwaankan iimaylka hore ayaa loo diiwaangeliyey. Isticmaal mid kale ama gal.';

  @override
  String get authReferralInvalid => 'Koodhka tixraacu sax ma aha.';

  @override
  String get authRegistrationSuccessTitle => 'Waad ku guulaysatay! 🎉';

  @override
  String get authRegistrationSuccessBody =>
      'Akoonkaaga si guul leh ayaa loo sameeyey.';

  @override
  String get authExploreLoansTitle => 'Baadh codsiyada amaahda';

  @override
  String get authExploreLoansSubtitle =>
      'Ka hel codsadayaasha iyo adeeg-bixiyeyaasha dalkaaga.';

  @override
  String get authSafeSecureTitle => 'Ammaan ah oo sugan';

  @override
  String get authSafeSecureSubtitle =>
      'Waxaan ilaalinnaa xogtaada iyo macaamilladaada.';

  @override
  String get authGoMarketplace => 'Aad suuqa';

  @override
  String get authVerifyNumberTitle => 'Xaqiiji lambarkaaga';

  @override
  String get authEnterOtpBody => 'Geli koodhka 6-god ah ee loo diray';

  @override
  String get authDemoOtpNotice =>
      'Habka tijaabada: OTP-ga caadiga ah waa 123456 (hore ayaa loo buuxiyey).';

  @override
  String get authOtpNotReceived => 'Miyaadan helin koodhka?';

  @override
  String get authResendCode => 'Dib u dir koodhka';

  @override
  String get authVerifyContinue => 'Xaqiiji oo sii wad';

  @override
  String get authEmailOptional => 'Iimayl (ikhtiyaari)';

  @override
  String get authRealEmailRequired =>
      'Geli iimayl sax ah oo heli kara farriinta xaqiijinta';

  @override
  String get authPasswordMinLength =>
      'Erayga sirta ahi waa inuu ka koobnaadaa ugu yaraan 8 xaraf';

  @override
  String get authConfirmPasswordPrompt => 'Xaqiiji eraygaaga sirta ah';

  @override
  String get authPasswordMismatch => 'Erayada sirta ahi isma laha';

  @override
  String get authNewHere => 'Halkan ma ku cusub tahay?';

  @override
  String get authCreateAccountCTA => 'Abuur akoon';

  @override
  String get authFundsDisclaimer =>
      'Nipanze waa suuq tignoolajiyadeed. Ma hayno, ma ururinno, mana wareejinno lacagtaada.';

  @override
  String authResendCountdown(String time) {
    return 'Dib u dir $time kadib';
  }

  @override
  String get authSignInFailed =>
      'Gelitaanku wuu fashilmay. Hubi xogta gelitaanka oo mar kale isku day.';

  @override
  String get authRegistrationFailed =>
      'Diiwaangelintu way fashilantay. Fadlan mar kale isku day.';

  @override
  String get authGenericFailure =>
      'Khalad ayaa dhacay. Fadlan mar kale isku day.';

  @override
  String get accountPlansInterests => 'Maamul waxyaabaha aad xiisayso';

  @override
  String get accountManagePlans =>
      'Maamul waxyaabaha aad xiisayso iyo qorshayaasha';

  @override
  String get accountSupportIntro =>
      'Su’aalo ma qabtaa ama caawimo ma u baahan tahay? Iimayl nagala soo xiriir:';

  @override
  String get accountSupportResponseTime =>
      'Badanaa waxaan ku jawaabnaa 24 saacadood gudahood.';

  @override
  String get accountCommunityIntro =>
      'Ka qaybgal wada sheekaysiga, su’aalo weydii, fikradahana la wadaag isticmaalayaasha kale:';

  @override
  String get accountTelegramCommunity => 'Bulshada Telegram';

  @override
  String get accountDiscordServer => 'Seerfarka Discord';

  @override
  String get accountTermsTitle => 'Shuruudaha Adeegga';

  @override
  String get accountTermsBody =>
      'Markaad Nipanze isticmaasho, waxaad aqbashay inay tahay madal dadka isku xirta oo aan lacag hayn. Lacag ma hayno, ma wareejinno, mana maamulno. Macaamil kasta si toos ah ayay uga dhex dhacaan ka qaybgalayaasha, iyaga ayaana masuul ka ah.';

  @override
  String get accountPrivacyTitle => 'Siyaasadda Asturnaanta';

  @override
  String get accountPrivacyBody =>
      'Waxaan ixtiraamnaa asturnaantaada iyo lahaanshaha xogtaada. Waxaan sirgelinnaa aqoonsiyada gaarka ah mana iibinno xogtaada gaarka ah oggolaanshahaaga la’aantiis.';

  @override
  String get accountAppLockUnavailable =>
      'Qufulka abka lagama heli karo qalabkan.';

  @override
  String accountPhoneRegionLocked(Object dialCode) {
    return 'Koodhka waddanka ee diiwaangashan ($dialCode) waa xiran yahay.';
  }

  @override
  String accountEnterRegion(Object region) {
    return 'Geli $region';
  }

  @override
  String get accountKycUploadHint =>
      'Soo geli dukumenti aqoonsi si aad u hesho marin buuxa.';

  @override
  String get accountThemeAppearance => 'Muuqaalka';

  @override
  String get accountThemeAutomatic => 'Muuqaal toos ah';

  @override
  String get accountThemeLight => 'Muuqaal iftiin leh';

  @override
  String get accountThemeDark => 'Muuqaal mugdi ah';

  @override
  String get close => 'Xir';

  @override
  String get homeEmptyAskTitle => 'Codso caawimo';

  @override
  String get homeEmptyAskSubtitle =>
      'Soo gudbi codsi oo isbarbar dhig dalabyada adeeg-bixiyeyaasha.';

  @override
  String get homeEmptyOfferTitle => 'Bixi adeeg';

  @override
  String get homeEmptyOfferSubtitle =>
      'Noo sheeg waxa aad qabato si aan kuugu xirno dadka u baahan.';

  @override
  String get homeFeedReadyTitle => 'Quudintaada ayaa la diyaarinayaa';

  @override
  String get homeFeedReadySubtitle =>
      'Dooro waxyaabo aad xiisayso si aan kuugu tusno liisaska kugu habboon.';

  @override
  String get homeChooseInterests => 'Dooro waxyaabaha aad xiisayso';

  @override
  String get homeSavedInterestsSubtitle =>
      'Waxyaabaha aad xiisayso waa la kaydiyey si talooyin dambe loogu isticmaalo.';

  @override
  String get homeCreateNeed => 'Abuur Baahi';

  @override
  String get homeRetryServices => 'Mar kale isku day adeegyada';

  @override
  String providerRoleRemovalTitle(String role) {
    return 'Ka saar $role?';
  }

  @override
  String get providerRoleRemovalHidden =>
      'Xirfadaha gaarka ah iyo aqoonta shaqada waxay ka qarsoomayaan loo-shaqeeyayaasha.';

  @override
  String providerRoleRemovalPending(int count) {
    return '$count caddeyn oo dib-u-eegis ku jirta ayaa laga noqonayaa.';
  }

  @override
  String providerRoleRemovalApproved(int count) {
    return '$count calaamadood oo Nipanze la ansixiyey mar dambe lama muujinayo.';
  }

  @override
  String get providerRoleRemovalAnswersKept =>
      'Jawaabahaaga waa la haynayaa. Dooro doorka mar kale si aad u soo celiso.';

  @override
  String get providerRoleKeep => 'Hay doorka';

  @override
  String get providerRoleRemove => 'Ka saar doorka';

  @override
  String get providerRoleRemoved =>
      'Doorka waa laga saaray. Mar kale dooro si aad jawaabahaaga u soo celiso.';

  @override
  String get makePlan => 'Samee qorshe';

  @override
  String get findInterests => 'Raadi waxyaabaha aad xiisayso';

  @override
  String selectedCount(int count) {
    return '$count la doortay';
  }

  @override
  String get savedPlanDestinationHint => 'Tusaale: Dubai, Nairobi, Makkah';

  @override
  String get savedPlanTimeframeHint =>
      'Tusaale: Diseembar, rubuca xiga, dhowaan';

  @override
  String get pricingBrowse => 'Baadh amaahda, Forex iyo baahiyaha';

  @override
  String pricingRequestLimit(int count) {
    return 'Daabac ilaa $count codsi oo firfircoon';
  }

  @override
  String get pricingRespondNeeds => 'Baahiyaha kaga jawaab shuruudo buuxa';

  @override
  String get pricingNeedAlerts =>
      'Digniino ku saabsan baahiyo cusub oo qaybahaaga ah';

  @override
  String pricingResponseLimit(int count) {
    return 'Ilaa $count jawaabood oo firfircoon hal mar';
  }

  @override
  String get pricingUnlimitedResponses =>
      'Jawaabo firfircoon oo aan xad lahayn';

  @override
  String get pricingFirstResponse =>
      'Jawaabtaada ayaa codsadaha marka hore loo tusayaa';

  @override
  String get pricingAdvancedFilters =>
      'Shaandhooyin horumarsan oo amaahda iyo baahiyaha ah';

  @override
  String get pricingResponseInsights =>
      'Xogta jawaabaha: la arkay, la xushay, lagu guulaystay';

  @override
  String get pricingPreferredTerms =>
      'Shuruudaha amaahda iyo qiimaha Forex ee aad doorbidayso';

  @override
  String get pricingTrustInsights => 'Xog kalsooni oo horumarsan';

  @override
  String get pricingVerificationDisclaimer =>
      'Xaqiijintu kuma jirto qorshe kasta. Calaamadda la xaqiijiyey waxaa la bixiyaa keliya marka caddaynta la ansixiyo.';

  @override
  String get providerStatusReady => 'Diyaar u ah hawlgelin';

  @override
  String get providerStatusSubscriptionRequired =>
      'Isdiiwaangelintu way dhacday';

  @override
  String get providerStatusSuspended => 'La hakiyay';

  @override
  String get providerStatusNotActivated => 'Lama hawlgelin';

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
  String get providerActionViewStatus => 'Eeg Xaaladda';

  @override
  String get providerActionResubmitEvidence => 'Dib u soo dir Caddaynta';

  @override
  String get providerActionManageServices => 'Maamul Adeegyada';

  @override
  String get providerActionManageJobProfile => 'Maamul Xogta Shaqada';

  @override
  String get providerActionRenewSubscription => 'Cusbooneysii Isdiiwaangelinta';

  @override
  String get providerActivationActivated =>
      'Adeegga bixiyaha waa la hawlgeliyay.';

  @override
  String get providerUpgradeExplorePlans => 'Eeg Qorshooyinka';

  @override
  String get providerNotNow => 'Hadda maaha';

  @override
  String get providerReturnToRequest => 'Ku noqo Codsiga';

  @override
  String get providerReturnToRequestHint =>
      'Dhammaystir hawlgelinta adeeggaaga si aad u sii waddo bixinta.';

  @override
  String get offerGateRegisterTitle => 'Noqo Adeeg-bixiye Qaybtan ah';

  @override
  String get offerGateRegisterMessage =>
      'Weli ma diiwaangelin adeeg qaybtan. Diiwaangeli adeeggaaga si aad u bilowdo ka jawaabista codsiyada.';

  @override
  String get offerGateRegisterCta => 'Isku Diiwaangeli Adeeg-bixiye';

  @override
  String get offerGateActivateTitle => 'Hawlgeli Adeegyadaada';

  @override
  String get offerGateActivateMessage =>
      'Adeeggaagu waa diiwaangashan yahay, laakiin weli lama hawlgelin. Dhammaystir xaqiijinta iyo isdiiwaangelinta loo baahan yahay.';

  @override
  String get offerGatePendingTitle => 'Xaqiijintu Way Socotaa';

  @override
  String get offerGatePendingMessage =>
      'Dukumeentiyadaada la soo diray waa la eegayaa. Waxaad bixin kartaa marka xaqiijinta la ansixiyo oo adeeggaaga la hawlgeliyo.';

  @override
  String get offerGateExpiredTitle => 'Dib u Hawlgeli Adeegyadaada Bixiyaha';

  @override
  String get offerGateExpiredMessage =>
      'Isdiiwaangelintaadu way dhacday. Cusbooneysii qorshahaaga si aad u sii waddo bixinta.';

  @override
  String get providerPlanFree => 'Qorshaha bilaashka ah';

  @override
  String get providerPlanProvider => 'Qorshaha Bixiyaha';

  @override
  String get providerPlanPro => 'Qorshaha Pro';

  @override
  String get providerSafetyTipsDesc =>
      'Sida si badbaado leh loola macaamilo macaamiisha';

  @override
  String get providerSafetyReportUser => 'Ka warbixi isticmaale';

  @override
  String get providerSafetyReportUserDesc =>
      'Khiyaano, xadgudub ama codsiyo shaki leh';

  @override
  String get providerSafetyReportProblem => 'Ka warbixi dhibaato';

  @override
  String get providerSafetyReportProblemDesc =>
      'Wax ka mid ah abka ma shaqeynayo';

  @override
  String get providerSafetyContactSupport => 'La xiriir taageerada';

  @override
  String get providerSafetyContactSupportDesc =>
      'Ka hel caawimaad kooxda Nipanze';

  @override
  String providerSkippedRolesWithoutProof(String roles) {
    return 'Waxaa laga booday $roles maxaa yeelay caddayntii loo baahnaa lama soo gelin.';
  }

  @override
  String get providerTypeIndividualServicesTitle => 'Adeegyada aad bixiso';

  @override
  String get providerTypeIndividualServicesHint =>
      'Dooro adeegyada aad macaamiisha siiso.';

  @override
  String get travelNextDetails => 'Xiga: ku dar faahfaahin';

  @override
  String get travelTourQuestion => 'Dalxiisyo noocee ah ayaad qabataa?';

  @override
  String get travelAlsoDriveGuests => 'Sidoo kale martida waan wadaa';

  @override
  String get travelVehicleQuestion => 'Gaari noocee ah?';

  @override
  String get travelAgentQuestion => 'Maxaad qabataa?';

  @override
  String get travelRelocationQuestion =>
      'Ma ka caawisaa dadka inay shaqo dibadda ka helaan?';

  @override
  String get travelYes => 'Haa';

  @override
  String get travelNoOnlyMoving => 'Maya, guuritaan keliya';

  @override
  String get travelOperationsQuestion => 'Maxaad maamushaa?';

  @override
  String get travelProofStepTitle => 'Caddeyn iyo helitaan';

  @override
  String get travelProofSubtitle =>
      'Hadda waad kaydin kartaa oo caddeynta waad soo gelin kartaa mar dambe. Doorku wuu muuqanayaa marka caddeynta la ansixiyo.';

  @override
  String get travelYearsExperience => 'Sannadaha waayo-aragnimada';

  @override
  String get travelWillingToTravel => 'Diyaar u ah safar ama guuritaan';

  @override
  String get travelStepTwoOfThree => 'TALLAABADA 2 EE 3';

  @override
  String get travelStepThreeOfThree => 'TALLAABADA 3 EE 3';

  @override
  String get travelNextProofSave => 'Xiga: caddeyn oo kaydi';

  @override
  String get travelUnderOne => 'Ka yar 1';

  @override
  String get providerStatusActivated => 'La hawlgeliyay';

  @override
  String providerConfirmActivationTitle(String category) {
    return 'Hawlgeli $category';
  }

  @override
  String get providerActionConfirmActivate => 'Xaqiiji Hawlgelinta';

  @override
  String get providerDeletingToday => 'Maanta waa la tirtirayaa';

  @override
  String providerDeletingInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Waxaa la tirtirayaa $days maalmood gudahood',
      one: 'Waxaa la tirtirayaa 1 maalin gudaheed',
    );
    return '$_temp0';
  }

  @override
  String get providerActionCancelRemoval => 'Jooji Tirtiridda';

  @override
  String get removeServiceCountdownConfirm =>
      'Tani waxay hakad gelin doontaa adeegga waxayna bilaabi doontaa tirinta 7 maalmood ka hor inta aan si joogto ah loo tirtirin faahfaahintiisa. Waad joojin kartaa tirtiridda wakhti kasta ka hor inta uusan dhammaan.';

  @override
  String get pricingProviderSubtitle =>
      'U soo bandhig dalabyo dadka u baahan adeegyadaada';

  @override
  String get pricingProviderFeatureOffers =>
      'Dalabyo ka samee qaybaha aad hawlgelisay';

  @override
  String pricingProviderFeatureRequests(int count) {
    return 'Ilaa $count codsi oo firfircoon';
  }

  @override
  String pricingProviderFeatureResponses(int count) {
    return 'Ilaa $count jawaabood oo firfircoon';
  }

  @override
  String pricingExactPerDay(String amount) {
    return '$amount maalintii';
  }

  @override
  String pricingAboutPerDay(String amount) {
    return 'qiyaastii $amount maalintii';
  }

  @override
  String pricingSavePercent(int percent) {
    return 'Keydi $percent%';
  }

  @override
  String get pricingPopularBadge => 'Caan ah';

  @override
  String get pricingBestValueBadge => 'Qiimaha ugu fiican';

  @override
  String get pricingUnavailable => 'Lama heli karo';

  @override
  String get pricingLoading => 'Waa la rarayaa…';

  @override
  String categoryActivationStepLabel(int step, int total) {
    return 'TALLAABADA $step EE $total';
  }

  @override
  String get categoryActivationTitle => 'Xaqiijintaadu way dhammaatay';

  @override
  String get categoryActivationSubtitle =>
      'Faahfaahintaada waa la xaqiijiyay. Hawlgeli qaybtan si aad u bilowdo helitaanka fursadaha ku habboon iyo bixinta dalabyada.';

  @override
  String get categoryActivationFeeTitle => 'Khidmadda hawlgelinta qaybta';

  @override
  String get categoryActivationOneTimePayment =>
      'Lacag-bixin hal mar ah oo hawlgelinta qaybta';

  @override
  String get categoryActivationCheckApproved => 'Xaqiijinta waa la ansixiyay';

  @override
  String get categoryActivationCheckSubmitted =>
      'Xaqiijinta waa la gudbiyay waxayna sugaysaa dib u eegis';

  @override
  String categoryActivationCheckServices(String services) {
    return 'Adeegyada la doortay: $services';
  }

  @override
  String get categoryActivationCheckConfirmation =>
      'Hawlgelintu waxay diyaar noqonaysaa marka lacag-bixinta la xaqiijiyo';

  @override
  String get categoryActivationPayButton => 'Bixi oo hawlgeli qaybta';

  @override
  String get categoryActivationAlreadyActive =>
      'Qaybtan horay ayaa looga bixiyay loona hawlgeliyay koontadaada.';

  @override
  String get categoryActivationDoneButton => 'La dhammeeyay';

  @override
  String get categoryActivationPriceUnavailable =>
      'Qiimaha hawlgelinta wali diyaar uma aha suuqaaga.';

  @override
  String get categoryActivationRetry => 'Isku day mar kale';

  @override
  String get categoryActivationProcessingStep =>
      'Waa la hubinayaa xaaladda lacag-bixinta…';

  @override
  String categoryActivationSuccessMessage(Object category) {
    return 'Lacag-bixinta $category waa la diiwaangeliyay. Hawlgelintu waxay dhammaanaysaa marka la xaqiijiyo.';
  }

  @override
  String get categoryActivationSeparateFromPlans =>
      'Lacag-bixintan hal mar ah way ka gooni tahay rukunka Provider Plan iyo Pro waxayna dabooshaa qaybtan koontadaada oo dhan.';

  @override
  String get categoryActivationNotNow => 'Hadda maaha';

  @override
  String get categoryActivationPendingTitle => 'Xaqiijinta way socotaa';

  @override
  String get categoryActivationPendingSubtitle =>
      'Faahfaahintaada waa la kaydiyay. Hawlgelinta qaybta iyo lacag-bixintu waxay furmi doonaan marka xaqiijintaada la ansixiyo.';

  @override
  String get categoryActivationCheckPaymentStatus =>
      'Hubi xaaladda lacag-bixinta';

  @override
  String get providerFinalSubmittedTitle =>
      'Diiwaangelinta Bixiyaha Adeegga waa la gudbiyey';

  @override
  String get providerFinalSubmittedMessage =>
      'Waad ku mahadsan tahay diiwaangelinta adeegyadaada Nipanze. Macluumaadkaaga bixiyaha iyo dukumeentiyada xaqiijinta si guul leh ayaa loo helay.';

  @override
  String get providerFinalPendingStatus => 'Xaqiijin la sugayo';

  @override
  String get providerFinalApprovedTitle =>
      'Xaqiijinta Bixiyaha Adeegga waa la ansixiyey';

  @override
  String get providerFinalApprovedMessage =>
      'Dukumeentiyadaada bixiyaha si guul leh ayaa loo xaqiijiyey. Dhammaystir lacag-bixinta hawlgelinta qaybta si aad u bilowdo bixinta adeegyada.';

  @override
  String get providerFinalActivatedTitle =>
      'Qaybta si guul leh ayaa loo hawlgeliyey!';

  @override
  String get providerFinalActivatedMessage =>
      'Lacag-bixintaada waa la helay qaybtaada bixiyahana hadda way shaqaynaysaa. Waxaad ku bilaabi kartaa bixinta adeegyadaada Nipanze.';

  @override
  String get providerFinalPaidActivatedStatus => 'LA BIXIYEY & LA HAWLGELIYEY';

  @override
  String get providerFinalPaidLabel => 'La bixiyey';

  @override
  String get providerFinalActivatedLabel => 'La hawlgeliyey';

  @override
  String get providerFinalReturnToServices => 'Ku noqo Adeegyada Bixiyaha';

  @override
  String get providerFinalRefreshStatus => 'Cusboonaysii xaaladda';

  @override
  String get providerFinalPaymentPending => 'Lacag-bixin sugaysa xaqiijin';

  @override
  String get providerFinalPaymentRequired =>
      'Lacag-bixin ayaa loo baahan yahay';

  @override
  String get providerFinalPaymentFailed =>
      'Lacag-bixintu way fashilantay ama waa la joojiyey. Xaqiijintaadu way ansaxsan tahay — waxaad mar kale isku dayi kartaa lacag-bixinta wakhti kasta.';

  @override
  String get providerFinalPendingTitle => 'Xaqiijinta Bixiyaha Waa La Sugayaa';

  @override
  String get providerFinalPendingMessage =>
      'Dukumentiyadaada bixiyaha waa la gudbiyey waana la dib u eegayaa. Waxaad bixin kartaa khidmadda hawlgelinta qaybta marka la ansixiyo.';

  @override
  String get providerFinalNextStep1 =>
      '1. Waxaan dib u eegnaa dukumentiyadaada';

  @override
  String get providerFinalNextStep2 =>
      '2. Waxaad bixisaa khidmadda hawlgelinta';

  @override
  String get providerFinalNextStep3 => '3. Waxaad bilowdaa bixinta adeegyada';

  @override
  String get providerFinalBackToServices => 'Ku noqo Adeegyada Bixiyaha';

  @override
  String get providerStep4UnderReviewTitle =>
      'Waxaan dib u eegaynaa dukumentiyadaada';

  @override
  String get providerStep4UnderReviewSubtitle =>
      'Wax la qabto ma jiraan hadda.';

  @override
  String get providerStep4ApprovedTitle => 'Hal tallaabo ayaa hartay';

  @override
  String get providerStep4ApprovedSubtitle =>
      'Hal mar bixi si aad u hawlgeliso qaybtan.';

  @override
  String get providerStep4RejectedTitle =>
      'Dukumentiyadaadu waxay u baahan yihiin isbeddel';

  @override
  String providerStep4RejectedSubtitle(String reason) {
    return 'Sababta: $reason';
  }

  @override
  String get providerStep4ActivatedTitle => 'Qaybta waa la hawlgeliyay';

  @override
  String providerStep4ActivatedSubtitle(String category) {
    return 'Hadda waxaad adeegyo ku bixin kartaa $category.';
  }

  @override
  String get providerStep4VerificationLabel => 'Xaqiijinta';

  @override
  String get providerStep4PaymentLabel => 'Lacag-bixinta';

  @override
  String get providerStep4ActivationLabel => 'Hawlgelinta';

  @override
  String get providerStep4NotApproved => 'Lama ansixin';

  @override
  String get providerStep4PriceAfterApproval =>
      'Qiimaha waxaa la muujinayaa ansixinta ka dib';

  @override
  String get providerStep4AvailableAfterApproval =>
      'Waxaa la heli karaa ansixinta ka dib';

  @override
  String get providerStep4StartsAfterPayment =>
      'Waxay bilaabataa lacag-bixinta ka dib';

  @override
  String get providerStep4OneTimeSeparate =>
      'Lacag-bixin hal mar ah, oo ka gooni ah qorshaha Bixiyaha iyo rukummada Pro.';

  @override
  String providerStep4PaidAmount(String amount) {
    return 'LA BIXIYAY · $amount';
  }

  @override
  String get providerStep4Paid => 'LA BIXIYAY';

  @override
  String get providerStep4Activated => 'LA HAWLGELIYAY';

  @override
  String get providerStep4PayToActivate => 'Bixi si aad u Hawlgeliso';

  @override
  String providerStep4PayAmount(String amount) {
    return 'Bixi $amount';
  }

  @override
  String get providerStep4UpdateDocuments => 'Cusboonaysii Dukumentiyada';

  @override
  String get pesajetUgandaOnly =>
      'PesaJet Mobile Money hadda waxay ka shaqaysaa lacag-bixinta Uganda oo keliya.';

  @override
  String get pesajetStartFailed =>
      'PesaJet ma bilaabin lacag-bixinta Mobile Money.';

  @override
  String get paymentExpiredRetry =>
      'Codsiga lacag-bixinta wuu dhacay. Fadlan mar kale isku day.';

  @override
  String get paymentNotCompletedRetry =>
      'Lacag-bixinta ma dhammaystirmin. Fadlan mar kale isku day.';

  @override
  String get paymentStatusUnverified =>
      'Xaaladda lacag-bixinta lama xaqiijin karin.';

  @override
  String get paymentApproveOnPhoneProcessing =>
      'Ku ansixi codsiga lacag-bixinta taleefankaaga. Waxaan si ammaan ah u hubinaynaa xaaladdiisa.';

  @override
  String get paymentPendingTitle => 'Lacag-bixinta way sugaysaa';

  @override
  String get paymentPendingBody =>
      'Ku ansixi ogeysiiska Mobile Money taleefankaaga. Nipanze ma hawlgelin doonto adeeggaaga ilaa PesaJet ay xaqiijiso lacag-bixinta.';

  @override
  String get paymentCheckStatus => 'Hubi xaaladda lacag-bixinta';

  @override
  String get paymentContinueInBackground => 'Sii wad gadaal';

  @override
  String get paymentCancel => 'Jooji';

  @override
  String get paymentTryAgain => 'Mar kale isku day';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swahili (`sw`).
class AppLocalizationsSw extends AppLocalizations {
  AppLocalizationsSw([String locale = 'sw']) : super(locale);

  @override
  String get appTitle => 'Nipanze';

  @override
  String get welcomeTitle => 'Kopa. Kopesha. Kua.';

  @override
  String get welcomeTagline => 'Tazama matangazo ya eneo lako';

  @override
  String get welcomeSubtitle =>
      'Soko lako linaloaminika lenye watoa huduma halisi.';

  @override
  String get selectLanguage => 'Chagua Lugha';

  @override
  String get choosePreferredLanguage => 'Chagua lugha unayopendelea';

  @override
  String get continueWithPhone => 'Endelea na Nambari ya Simu';

  @override
  String get continueWithEmail => 'Endelea na Barua Pepe';

  @override
  String get getStartedTitle => 'Anza na Nipanze';

  @override
  String get getStartedSubtitle => 'Chagua jinsi ungependa kuendelea';

  @override
  String get createAccount => 'Fungua Akaunti';

  @override
  String get createAccountSubtitle =>
      'Mpya kwenye Nipanze? Jiandikishe kwa nambari ya simu';

  @override
  String get logIn => 'Ingia';

  @override
  String get logInSubtitle => 'Tayari una akaunti? Ingia';

  @override
  String get welcomeBack => 'Karibu tena 👋';

  @override
  String get loginToAccount => 'Ingia kwenye akaunti yako';

  @override
  String get phone => 'Simu';

  @override
  String get email => 'Barua Pepe';

  @override
  String get phoneNumber => 'Nambari ya Simu';

  @override
  String get password => 'Nenosiri';

  @override
  String get confirmPassword => 'Thibitisha nenosiri';

  @override
  String get createPassword => 'Tengeneza nenosiri';

  @override
  String get rememberMe => 'Nikumbuke';

  @override
  String get forgotPassword => 'Umesahau nenosiri?';

  @override
  String get dontHaveAccount => 'Huna akaunti?';

  @override
  String get signUp => 'Jiandikishe';

  @override
  String get enterPhoneTitle => 'Weka nambari yako ya simu';

  @override
  String get enterPhoneSubtitle => 'Tutakutumia nambari ya uhakiki';

  @override
  String get sendCode => 'Tuma Nambari ya Uhakiki';

  @override
  String get tellUsAboutYou => 'Twambie kuhusu wewe';

  @override
  String get completeProfileSubtitle =>
      'Kamilisha wasifu wako na uweke nenosiri';

  @override
  String get fullName => 'Jina kamili';

  @override
  String get finish => 'Maliza';

  @override
  String get termsNotice =>
      'Kwa kuendelea, unakubali Masharti yetu ya Matumizi na Sera yetu ya Faragha.';

  @override
  String get phoneSafeTitle => 'Nambari yako iko salama nasi';

  @override
  String get phoneSafeSubtitle => 'Hatushirikishi nambari yako na mtu yeyote.';

  @override
  String get navMarkets => 'Soko';

  @override
  String get navWatchlist => 'Fuatilia';

  @override
  String get navRequest => 'Omba';

  @override
  String get navPositions => 'Shughuli';

  @override
  String get navAccount => 'Akaunti';

  @override
  String get marketplaceTitle => 'Nipanze';

  @override
  String listingsLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orodha zinazopatikana',
      one: '$count orodha inayopatikana',
    );
    return '$_temp0';
  }

  @override
  String get filtered => 'Imechujwa';

  @override
  String get applyingFilters => 'Inachuja…';

  @override
  String get noListingsFound => 'Hakuna orodha iliyopatikana';

  @override
  String get noListingsSubtitle =>
      'Angalia tena hivi karibuni — orodha mpya hutokea wakati huo huo.';

  @override
  String get noMatches => 'Hakuna matokeo';

  @override
  String get noMatchesSubtitle =>
      'Hakuna orodha inayolingana na vichujio vyako vya Pro.\nJaribu kubadilisha au kufuta vichujio.';

  @override
  String get adjustFilters => 'Badilisha vichujio';

  @override
  String get removeFromWatchlist => 'Odosha kwenye watchlist';

  @override
  String get saveToWatchlist => 'Hifadhi kwenye watchlist';

  @override
  String get months => 'miezi';

  @override
  String daysLeft(int count) {
    return '${count}s imebaki';
  }

  @override
  String hoursLeft(int count) {
    return '${count}s imebaki';
  }

  @override
  String minutesLeft(int count) {
    return '${count}d imebaki';
  }

  @override
  String get expired => 'Imemalizika';

  @override
  String get listingExpiryTitle => 'Muda wa tangazo';

  @override
  String get listingExpiryTooltip => 'Onyesha muda uliosalia';

  @override
  String listingRemainingDaysHours(int days, int hours) {
    return 'Siku $days, saa $hours zimebaki';
  }

  @override
  String listingRemainingHoursMinutes(int hours, int minutes) {
    return 'Saa $hours, dakika $minutes zimebaki';
  }

  @override
  String listingRemainingMinutes(int minutes) {
    return 'Dakika $minutes zimebaki';
  }

  @override
  String listingRemainingSeconds(int seconds) {
    return 'Sekunde $seconds zimebaki';
  }

  @override
  String get openToOffers => 'Inapokea ofa';

  @override
  String get marketplaceForYou => 'Kwa Ajili Yako';

  @override
  String get marketplaceAll => 'Zote';

  @override
  String get marketplaceLoan => 'Mkopo';

  @override
  String get marketplaceLoans => 'Mikopo';

  @override
  String get marketplaceForex => 'Forex';

  @override
  String get marketplaceNeeds => 'Mahitaji';

  @override
  String get marketplaceNeeded => 'Inahitajika';

  @override
  String get declareCapabilityToBidTitle =>
      'Taja huduma kabla ya kutoa pendekezo';

  @override
  String get declareCapabilityToBidMessage =>
      'Ili kutuma pendekezo kwa ombi hili, thibitisha kwanza kuwa unatoa huduma katika kundi hili.';

  @override
  String get declareServiceNow => 'Ongeza huduma uendelee';

  @override
  String get postServiceAction => 'Toa Huduma';

  @override
  String get postServiceSubtitle =>
      'Orodhesha huduma zako na ulinganishwe na maombi ya wateja';

  @override
  String get viewDetails => 'Tazama maelezo';

  @override
  String get proAdvancedFilters => 'Vichujio vya juu vya Pro';

  @override
  String get today => 'Leo';

  @override
  String get weekAgo => 'Wiki 1 iliyopita';

  @override
  String daysAgo(int count) {
    return 'Siku $count zilizopita';
  }

  @override
  String weeksAgo(int count) {
    return 'Wiki $count zilizopita';
  }

  @override
  String get watchlistTitle => 'Orodha ya Ufuatiliaji';

  @override
  String get watchlistSubtitle => 'Orodha unazofuatilia';

  @override
  String watchlistSaved(int count) {
    return '$count zilizohifadhiwa';
  }

  @override
  String get watchlistInfoSubscribed =>
      'Bure kwa watumiaji wote. Pokea arifa wakati orodha inabadilika, viwango vinavyoboreka, au orodha inafunga.';

  @override
  String get watchlistInfoFree =>
      'Bure kwa watumiaji wote. Pokea arifa wakati orodha inabadilika. Jiandikishe kutoa mapendekezo.';

  @override
  String get watchlistError => 'Hitilafu kupakia orodha ya ufuatiliaji';

  @override
  String get watchlistEmpty => 'Hakuna orodha zilizohifadhiwa';

  @override
  String get watchlistEmptySubtitle =>
      'Vinjari soko na bonyeza \"Hifadhi kwenye watchlist\" kwenye orodha yoyote.';

  @override
  String get browseMarketplace => 'Vinjari soko';

  @override
  String get removedFromWatchlist => 'Imeondolewa kwenye watchlist';

  @override
  String get undo => 'Tendua';

  @override
  String get tryAgain => 'Jaribu tena';

  @override
  String get myActivityTitle => 'Shughuli Zangu';

  @override
  String get myActivitySubtitle => 'Simamia orodha na maombi yako';

  @override
  String myActivityStats(int listings, int offers) {
    return '$listings Orodha · $offers Maombi Yanayoendelea';
  }

  @override
  String get tabMyRequests => 'Maombi Yangu';

  @override
  String get tabMyOffers => 'Mapendekezo Yangu';

  @override
  String get tabDeals => 'Mikataba';

  @override
  String get noDealsYet => 'Hakuna mikataba bado';

  @override
  String get noDealsSubtitle =>
      'Ombi au dau likikubaliwa na wewe au mshirika wako, mikataba yenu amilifu itaonekana hapa.';

  @override
  String get noOffersYet => 'Hakuna mapendekezo bado';

  @override
  String get noOffersSubtitle =>
      'Mapendekezo unayotoa kwenye orodha za soko yataonekana hapa.';

  @override
  String get browseMarketplaceBtn => 'Vinjari';

  @override
  String get activeOffers => 'Mapendekezo Yanayoendelea';

  @override
  String get matchedAccepted => 'Yaliyolingana / Kukubaliwa';

  @override
  String get history => 'Historia';

  @override
  String get withdrawOffer => 'Ondoa Pendekezo?';

  @override
  String withdrawConfirm(int amount) {
    return 'Una uhakika unataka kuondoa pendekezo lako la UGX $amount?';
  }

  @override
  String get keepOffer => 'Weka Pendekezo';

  @override
  String get withdraw => 'Ondoa';

  @override
  String get myRequestsTitle => 'Maombi Yangu';

  @override
  String sectionActive(int count) {
    return 'Yanayoendelea · $count';
  }

  @override
  String sectionContracted(int count) {
    return 'Yaliyosainiwa · $count';
  }

  @override
  String sectionClosed(int count) {
    return 'Yaliyofungwa · $count';
  }

  @override
  String get noRequests => 'Bado hakuna maombi';

  @override
  String get noRequestsSubtitle =>
      'Tuma ombi na upokee matoleo kutoka kwa Watoa Huduma wanaoweza kukusaidia.';

  @override
  String get createRequest => 'Tuma ombi';

  @override
  String get cancelListing => 'Futa orodha?';

  @override
  String cancelListingConfirm(String title) {
    return 'Hii itaondoa \"$title\" kutoka sokoni. Maombi yote yanayosubiri yatakataliwa.';
  }

  @override
  String get keepIt => 'Iacha';

  @override
  String get cancelListingBtn => 'Futa orodha';

  @override
  String get contractNotGenerated => 'Mkataba bado haujatengenezwa.';

  @override
  String get viewOffers => 'Tazama bei';

  @override
  String get viewContract => 'Tazama mkataba';

  @override
  String get viewListing => 'Tazama ombi';

  @override
  String get offeredAmountLabel => 'Kiasi kilichotolewa';

  @override
  String get statusLabel => 'Hali';

  @override
  String get interestLabel => 'Riba';

  @override
  String get lateFeeLabel => 'Ada ya kuchelewa';

  @override
  String lateFeePerMissedInstallment(String value) {
    return '$value kwa awamu iliyokosekana';
  }

  @override
  String get repaymentLabel => 'Marejesho';

  @override
  String get totalPayableLabel => 'Jumla ya kulipa';

  @override
  String sentDateLabel(String date) {
    return 'Ilitumwa $date';
  }

  @override
  String errorLoadingContract(String error) {
    return 'Hitilafu kupakia mkataba: $error';
  }

  @override
  String listingOfferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bei',
      one: 'bei',
    );
    return '$count $_temp0';
  }

  @override
  String get accountTitle => 'Akaunti';

  @override
  String get settingsTitle => 'Mipangilio';

  @override
  String get contactUs => 'Wasiliana Nasi';

  @override
  String get community => 'Jumuiya';

  @override
  String get legal => 'Kisheria';

  @override
  String get signOut => 'Toka';

  @override
  String get signOutConfirm =>
      'Una uhakika unataka kutoka kwenye akaunti yako?';

  @override
  String get cancel => 'Ghairi';

  @override
  String get profileUpdated => 'Wasifu umesasishwa.';

  @override
  String get profileSaved => 'Wasifu umehifadhiwa.';

  @override
  String get editProfile => 'Hariri Wasifu';

  @override
  String get profileVerificationTitle => 'Wasifu na Uthibitishaji';

  @override
  String get changeProfilePicture => 'Badilisha picha ya wasifu';

  @override
  String get phoneNumberLabel => 'Nambari ya Simu';

  @override
  String selectRegionLabel(String label) {
    return 'Chagua $label';
  }

  @override
  String get incomeTypeLabel => 'Aina ya mapato';

  @override
  String get selectIncomeType => 'Chagua aina ya mapato';

  @override
  String get employerBusinessOptionalLabel =>
      'Mwajiri / jina la biashara (si lazima)';

  @override
  String monthlyIncomeWithCurrency(String currency) {
    return 'Mapato ya mwezi ($currency)';
  }

  @override
  String get bankProfessionalTagLabel => 'Benki & Lebo ya Kitaalamu';

  @override
  String get preferredDepositBankLabel =>
      'Benki unayopendelea au ya kuweka pesa (si lazima)';

  @override
  String get preferredDepositBankHint =>
      'mf. Equity Bank, Bank of Kigali, Stanbic, KCB';

  @override
  String get accountRepresentsLabel => 'Akaunti inawakilisha';

  @override
  String get individualPersonalAccountLabel => 'Mtu binafsi / akaunti binafsi';

  @override
  String get bankLabel => 'Benki';

  @override
  String get forexExchangeCompanyLabel => 'Kampuni ya ubadilishaji fedha';

  @override
  String get saccoLabel => 'SACCO';

  @override
  String get companyLabel => 'Kampuni';

  @override
  String get bankLoanAgentLabel => 'Mimi ni wakala wa mikopo wa benki';

  @override
  String get bankLoanAgentSubtitle =>
      'Huonyesha lebo ya wakala wa benki kwa watumiaji wa Pro wanaotafuta mikopo ya benki.';

  @override
  String get showProfessionalTagLabel => 'Onyesha lebo yangu ya kitaalamu';

  @override
  String get showProfessionalTagSubtitle =>
      'Zima ili kuficha lebo za benki, kampuni ya forex, SACCO, au wakala kwenye bei.';

  @override
  String get saveChanges => 'Hifadhi mabadiliko';

  @override
  String get enterFullName => 'Weka jina lako kamili';

  @override
  String avatarUploadFailed(String error) {
    return 'Kupakia picha kumeshindikana: $error';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'Haikuweza kuchagua picha: $error';
  }

  @override
  String get choosePhoto => 'Chagua picha';

  @override
  String get selectPhotoSource =>
      'Chagua mahali pa kupata picha yako ya wasifu';

  @override
  String get takePhoto => 'Piga picha';

  @override
  String get useCamera => 'Tumia kamera yako';

  @override
  String get chooseFromGallery => 'Chagua kutoka kwenye nyumba ya picha';

  @override
  String get pickExistingPhoto => 'Chagua picha iliyopo';

  @override
  String get removePhoto => 'Ondoa picha';

  @override
  String get removePhotoSubtitle => 'Futa picha ya sasa ya wasifu';

  @override
  String get identityVerification => 'Uthibitisho wa Utambulisho';

  @override
  String get security => 'Usalama';

  @override
  String get notifications => 'Arifa';

  @override
  String get markAllRead => 'Weka zote kuwa zimesomwa';

  @override
  String get noNotificationsYet => 'Hakuna arifa bado';

  @override
  String get noNotificationsSubtitle =>
      'Utaarifiwa hapa bei zikifika, viwango vikibadilika, au mikataba ikiwa tayari.';

  @override
  String get todayLabel => 'LEO';

  @override
  String get yesterdayLabel => 'JANA';

  @override
  String get earlierLabel => 'ZAMANI';

  @override
  String get tapToView => 'Gusa kutazama';

  @override
  String get justNow => 'sasa hivi';

  @override
  String get statListings => 'Yanayoendelea';

  @override
  String get statListingsSubtitle => 'Mikopo na mahitaji';

  @override
  String get statOffers => 'Mapendekezo';

  @override
  String get statOffersSubtitle => 'Mapendekezo yaliyotolewa';

  @override
  String get statMatches => 'Mechi';

  @override
  String get statMatchesSubtitle => 'Mechi zilizofanikiwa';

  @override
  String get trustReputation => 'Uaminifu & Sifa';

  @override
  String get subscription => 'Usajili';

  @override
  String get upgradeToPro => 'Panda hadi Pro';

  @override
  String get viewPlansUpgrade => 'Angalia mipango & panda';

  @override
  String get adminDashboard => 'Dashibodi ya Msimamizi';

  @override
  String memberSince(String date) {
    return 'Mwanachama tangu $date';
  }

  @override
  String get verified => 'Waliothibitishwa';

  @override
  String get districtNotSet => 'Wilaya haijawekwa';

  @override
  String get nipanzeDisclaimer =>
      'Nipanze ni jukwaa la kuoanisha tu. Hatushikili, hatuhamishe, wala hatutatuliwe fedha. Miamala yote hutokea moja kwa moja kati ya washiriki.';

  @override
  String get lenderRequired => 'Mpango wa Provider unahitajika';

  @override
  String get lenderRequiredSubtitle =>
      'Kutoa ofa ni sehemu ya mpango wa Provider (pia unapatikana kwenye Pro). Boresha ili uweze kutoa ofa.';

  @override
  String get lenderTier => 'Mpango wa Provider';

  @override
  String get lenderTierDesc =>
      'Kwa yeyote aliye tayari kutoa dau zilizoingizwa kwa muundo na kupata faida kwenye Nipanze.';

  @override
  String get everythingInFree => 'Kila kitu kwenye Bure';

  @override
  String get lenderFeature1 =>
      'Toa dau zilizo na vigezo kamili (kiwango, ada, ratiba)';

  @override
  String get lenderFeature2 => 'Ona maelezo ya dau mahali unaposhiriki';

  @override
  String get chooseLender => 'Jisajili Provider';

  @override
  String get notNow => 'Sio sasa';

  @override
  String get paymentSecurityDisclaimer =>
      'Nipanze haishikili wala kuhamisha fedha. Mabadiliko ya usajili yanathibitishwa kupitia mfumo salama wa malipo.';

  @override
  String get proRequired => 'Mpango wa Pro unahitajika';

  @override
  String get proRequiredSubtitle =>
      'Vipengele vya hali ya juu kama mapendekezo ya masharti maalum na vichungi vya hali ya juu vimetengwa kwa wanachama wa Pro.';

  @override
  String get proTier => 'Mpango wa Pro';

  @override
  String get proTierDesc =>
      'Mwonekano wa kipaumbele, ulinganishaji bora na utendaji imara sokoni.';

  @override
  String get everythingInLender => 'Kila kitu kwenye Provider';

  @override
  String get proFeature1 =>
      'Pendekeza viwango, ada za kuchelewa na masharti ya marejesho';

  @override
  String get proFeature2 =>
      'Vichungi vya hali ya juu (kipato, ajira, iliyothibitishwa)';

  @override
  String get proFeature3 =>
      'Kibaji kilichothibitishwa, alama ya uaminifu na uonekano wa kipaumbele';

  @override
  String get choosePro => 'Jisajili Pro';

  @override
  String get plansAndPricing => 'Mipango & Bei';

  @override
  String get chooseAccessTitle => 'Chagua ufikiaji unaohitaji';

  @override
  String chooseAccessSubtitle(String flag, String country) {
    return 'Akaunti moja inaweza kuchapisha maombi na kutoa dau. Bei zinarandana na eneo la akaunti yako ($flag $country).';
  }

  @override
  String get perMonth => 'mwezi';

  @override
  String get freePlanSubtitle =>
      'Vinjari, fuatilia orodha, chapisha maombi ya msingi, na ukubali dau.';

  @override
  String get freeFeature1 => 'Vinjari soko';

  @override
  String get freeFeature2 => 'Chapisha maombi ya msingi ya mkopo';

  @override
  String get freeFeature3 => 'Kukubali dau zilizopokelewa';

  @override
  String get currentPlan => 'Mpango wa sasa';

  @override
  String get useFree => 'Tumia Bure';

  @override
  String choosePlan(String plan) {
    return 'Chagua $plan';
  }

  @override
  String planSelectedMessage(String plan) {
    return '$plan imechaguliwa. Uwashaji wa malipo salama utapatikana hivi karibuni.';
  }

  @override
  String get unlockDealTitle => 'Fungua mkataba';

  @override
  String get unlockDealAndContact => 'Fungua mkataba & mawasiliano';

  @override
  String get dealAgreementLocked => 'Mkataba umefungwa';

  @override
  String get dealAgreementLockedSubtitle =>
      'Mwombaji na mtoa huduma wote wamethibitisha mkataba. Sasa unaweza kufungua mawasiliano ili kuungana moja kwa moja.';

  @override
  String includedInPlan(String plan) {
    return 'Imejumuishwa kwenye mpango wako wa $plan';
  }

  @override
  String get unlimitedUnlocksSubtitle =>
      'Ufunguzi wa mawasiliano bila kikomo bila ada ya ziada.';

  @override
  String welcomeGiftUnlocks(int count) {
    return '🎁 Zawadi ya kuwakaribisha — zimebaki fursa $count za kufungua bure';
  }

  @override
  String get welcomeGiftSubtitle =>
      'Mkataba huu unatumia moja ya fursa zako za bure. Fursa za ziada zinagharimu UGX 5,000.';

  @override
  String get unlockFeeApplies => 'Ada ya kufungua ya UGX 5,000 inatumika';

  @override
  String get unlockFeeAppliesSubtitle =>
      'Fursa yako ya bure imetumika. Boresha kwenda Provider au Pro kwa fursa zisizo na kikomo za bure.';

  @override
  String get whatHappensNext => 'Nini kinafuata';

  @override
  String get step1Title => 'Maelezo ya mawasiliano yanawekwa wazi';

  @override
  String get step1Desc =>
      'Jina halali, nambari ya simu na barua pepe ya pande zote mbili zitashirikiwa.';

  @override
  String get step2Title => 'Muunganisho wa moja kwa moja';

  @override
  String get step2Desc =>
      'Sasa unaweza kuwasiliana na mshirika wako nje ya jukwaa la Nipanze.';

  @override
  String get step3Title => 'Kamilisha muamala';

  @override
  String get step3Desc =>
      'Kamilisha mkataba wa mkopo na ubadilishane fedha moja kwa moja.';

  @override
  String get disclaimerNonCustodial =>
      'Nipanze haishikili wala kuhamisha fedha zozote. Wewe na mshirika wako mnahusika kikamilifu na miamala yote ya kifedha na utatuzi wa migogoro.';

  @override
  String get payToUnlock => 'Lipa UGX 5,000 Ili Kufungua';

  @override
  String get unlockWithFreeCredit => 'Fungua kwa Salio la Bure';

  @override
  String get unlockContactDetails => 'Fungua maelezo ya mawasiliano';

  @override
  String get upgradeForUnlimited => 'Boresha kwa ufunguzi usio na kikomo';

  @override
  String get contactDetailsRevealed => 'Maelezo ya mawasiliano yamewekwa wazi';

  @override
  String get connectionSuccessful =>
      'Muunganisho umefanikiwa. Hapa kuna maelezo ya mawasiliano:';

  @override
  String get borrower => 'Mkopaji';

  @override
  String get lender => 'Mtoa huduma';

  @override
  String get directContactNotice =>
      'Sasa unaweza kuwasiliana na mshirika wako moja kwa moja ili kukamilisha muamala nje ya jukwaa la Nipanze.';

  @override
  String get done => 'Imekamilika';

  @override
  String planTitle(String plan) {
    return 'Mpango wa $plan';
  }

  @override
  String get nonCustodialAccess => 'Ufikiaji usioshikilia fedha';

  @override
  String get howTrustWorks => 'Jinsi uaminifu unavyofanya kazi';

  @override
  String get trustExplanation =>
      'Ishara za uaminifu zinaonyesha tu shughuli zilizokamilishwa kupitia Nipanze. Hazipimi au kudokeza tabia ya urejeshaji ya nje ya jukwaa.';

  @override
  String get trustScore => 'Alama ya uaminifu';

  @override
  String get trustScoreNew => 'Mpya';

  @override
  String get completeDealsToBuild =>
      'Kamilisha mikataba ili kujenga alama yako';

  @override
  String get noReviewsYet => 'Bado hakuna maoni';

  @override
  String successfulDeals(int count) {
    return 'Mikataba $count iliyofanikiwa';
  }

  @override
  String get repeatParticipant => 'Mshiriki wa kurudia';

  @override
  String get notRepeatYet => 'Bado si mshiriki wa kurudia';

  @override
  String get phoneVerified => 'Simu imethibitishwa';

  @override
  String get phoneNotVerified => 'Simu haijathibitishwa';

  @override
  String get publicTrustSignals =>
      'Ishara za uaminifu za umma zinatokana tu na shughuli zilizokamilishwa kupitia Nipanze.';

  @override
  String get advancedFilters => 'Vichujio vya Hali ya Juu';

  @override
  String get advancedFiltersBadge => 'Pro · Punguza matokeo ya soko';

  @override
  String get filterReset => 'Weka upya';

  @override
  String get filterClear => 'Futa';

  @override
  String get filterApply => 'Tumia vichujio';

  @override
  String get filterDone => 'Imekamilika';

  @override
  String get filterEmploymentType => 'Aina ya ajira';

  @override
  String get filterEmploymentSubtitle =>
      'Chuja kulingana na ajira iliyotangazwa na mkopaji';

  @override
  String get filterIncomeRange => 'Kiwango cha mapato ya kila mwezi';

  @override
  String get filterIncomeSubtitle =>
      'Viwango vya jumla — mapato halisi hayaonyeshwi kamwe';

  @override
  String get filterQualitySignals => 'Dalili za ubora wa orodha';

  @override
  String get filterHasSuggestedTerms => 'Ina masharti yaliyopendekezwa';

  @override
  String get filterHasSuggestedTermsSubtitle =>
      'Orodha za Pro tu zenye kiwango cha riba kilichofungwa, ada ya kuchelewa, na ratiba ya malipo';

  @override
  String get filterVerifiedBorrower => 'Mkopaji aliyethibitishwa';

  @override
  String get filterVerifiedBorrowerSubtitle =>
      'Maombi tu kutoka kwa wamiliki wa akaunti walioidhinishwa na KYC';

  @override
  String get filterPrivacyNote =>
      'Majina ya waajiri na mapato halisi hayaonyeshwi kamwe. Viwango vya mapato na vikundi vya ajira ndivyo ishara pekee zinazopatikana, kwa muundo.';

  @override
  String get empGovEmployee => 'Mfanyakazi wa serikali';

  @override
  String get empEmployedPrivate => 'Mfanyakazi (binafsi)';

  @override
  String get empSelfEmployed => 'Mfanyabiashara binafsi';

  @override
  String get empSmallBusinessOwner => 'Mmiliki wa biashara ndogo';

  @override
  String get empBusinessOwner => 'Mmiliki wa biashara';

  @override
  String get empStudent => 'Mwanafunzi';

  @override
  String get empOther => 'Nyingine';

  @override
  String get incomeUnder2m => 'Chini ya 2M UGX / mwezi';

  @override
  String get income2m5m => '2M – 5M UGX / mwezi';

  @override
  String get income5m10m => '5M – 10M UGX / mwezi';

  @override
  String get incomeOver10m => 'Zaidi ya 10M UGX / mwezi';

  @override
  String get iHold => 'Ninazo';

  @override
  String get rate => 'Kiwango';

  @override
  String get iNeed => 'Nahitaji';

  @override
  String get marketRate => 'Kiwango cha soko';

  @override
  String get stepIncomeRepayment => 'Mapato na marejesho';

  @override
  String get stepReviewPublish => 'Kagua na uchapishe';

  @override
  String get requestALoan => 'Omba mkopo';

  @override
  String stepCounter(int current, int total, String subtitle) {
    return 'Hatua ya $current kati ya $total · $subtitle';
  }

  @override
  String get subtitleLoanDetails => 'maelezo ya mkopo';

  @override
  String get subtitleRepaymentContext => 'muktadha wa marejesho';

  @override
  String get subtitleReview => 'uhakiki';

  @override
  String get panelTheBasics => 'Mambo ya msingi';

  @override
  String get panelTheNumbers => 'Nambari';

  @override
  String get panelLocationDetails => 'Mahali na maelezo';

  @override
  String get panelRepaymentSource => 'Chanzo cha marejesho';

  @override
  String get panelAbilityToRepay => 'Uwezo wa kulipa';

  @override
  String get panelPreferredTerms => 'Vigezo unavyopendelea';

  @override
  String get requestTitleLabel => 'Kichwa cha ombi';

  @override
  String get requestTitleHint => 'mfano: Gari la biashara ya Kampala';

  @override
  String get purposeLabel => 'Dhumuni';

  @override
  String get selectPurposeHint => 'Chagua dhumuni';

  @override
  String get describePurposeLabel => 'Eleza dhumuni lako';

  @override
  String amountLabelWithCurrency(String currency) {
    return 'Kiasi ($currency)';
  }

  @override
  String get amountHintLoan => '7,000,000';

  @override
  String get durationLabel => 'Muda';

  @override
  String get durationHintMonths => 'Miezi 6';

  @override
  String get descriptionOptionalLabel => 'Maelezo (hiari)';

  @override
  String get descriptionOptionalHint =>
      'Ongeza maelezo zaidi kwa watoa huduma za ufadhili';

  @override
  String get incomeSourceLabel => 'Chanzo cha mapato';

  @override
  String get incomeSourceHint => 'mfano: Mshahara, duka, kilimo, kazi za kando';

  @override
  String get preferredRepaymentPlanLabel => 'Mpango wa marejesho unaopendelea';

  @override
  String get selectRepaymentPlanHint => 'Chagua mpango wa marejesho';

  @override
  String repaymentAmountPerPeriodLabel(String currency) {
    return 'Kiasi cha marejesho kwa kila kipindi ($currency)';
  }

  @override
  String get repaymentAmountHint => 'mfano: 250,000';

  @override
  String get repaymentTimelineLabel => 'Ratiba na muda wa marejesho';

  @override
  String get repaymentTimelineHint =>
      'mfano: Kulipwa tarehe 5 ya kila mwezi saa 11:00 jioni kwa miezi 8';

  @override
  String get dueDayLabel => 'Siku ya malipo / marudio';

  @override
  String get dueDayHint =>
      'Chagua siku ya malipo (mfano: tarehe 5 ya kila mwezi)';

  @override
  String get dueCutoffTimeLabel =>
      'Muda wa mwisho wa malipo (kwa ada ya kuchelewa)';

  @override
  String get dueCutoffTimeHint => 'Chagua muda wa mwisho (mfano: 11:00 jioni)';

  @override
  String get timelineHelperText =>
      'Tarehe na muda kamili unaotumika kukokotoa ada za kuchelewa';

  @override
  String get suggestedInterestRateLabel =>
      'Kiwango cha riba kinachopendekezwa (%)';

  @override
  String get suggestedLateFeeLabel => 'Ada ya kuchelewa inayopendekezwa (%)';

  @override
  String get suggestedRepaymentScheduleLabel => 'Ratiba inayopendekezwa';

  @override
  String suggestedInstallmentAmountLabel(String currency) {
    return 'Kiasi cha awamu kinachopendekezwa ($currency)';
  }

  @override
  String get validationTitleRequired => 'Weka kichwa';

  @override
  String get validationTitleMinLength => 'Tumia angalau herufi 4';

  @override
  String get validationPurposeRequired => 'Chagua dhumuni';

  @override
  String get validationPurposeContinue => 'Chagua dhumuni ili kuendelea.';

  @override
  String get validationAmountRequired => 'Weka kiasi';

  @override
  String get validationValidNumber => 'Weka nambari sahihi';

  @override
  String validationMinAmount(String currency, String min) {
    return 'Kiwango cha chini $currency $min';
  }

  @override
  String validationMaxAmount(String currency, String max) {
    return 'Kiwango cha juu $currency $max';
  }

  @override
  String get validationDurationRequired => 'Weka muda';

  @override
  String get validationDurationRange => 'Miezi 1 hadi 60';

  @override
  String get validationIncomeSourceRequired =>
      'Weka chanzo chako cha marejesho';

  @override
  String get validationIncomeSourceDetail => 'Ongeza maelezo zaidi';

  @override
  String get validationRepaymentPlanRequired => 'Chagua mpango wa marejesho';

  @override
  String get validationRepaymentPlanContinue =>
      'Chagua mpango wa marejesho ili kuendelea.';

  @override
  String get validationRepaymentAmountRequired => 'Weka kiasi cha marejesho';

  @override
  String get validationRepaymentAmountValid => 'Weka kiasi sahihi';

  @override
  String get validationRepaymentTimelineRequired => 'Weka ratiba ya marejesho';

  @override
  String get validationRepaymentTimelineDetail =>
      'Weka ratiba inayoeleweka zaidi';

  @override
  String get validationPercentRange => 'Tumia 0 hadi 100';

  @override
  String get btnContinue => 'Endelea';

  @override
  String get btnPublishToMarketplace => 'Chapishe kwenye soko';

  @override
  String get btnBack => 'Nyuma';

  @override
  String get reviewYourRequest => 'Kagua ombi lako';

  @override
  String get reviewConfirmDetails =>
      'Thibitisha maelezo kabla ya kuchapisha sokoni.';

  @override
  String get reviewTitle => 'Kichwa';

  @override
  String get reviewAmount => 'Kiasi';

  @override
  String get reviewDuration => 'Muda';

  @override
  String get reviewPurpose => 'Dhumuni';

  @override
  String get reviewIncomeSource => 'Chanzo cha mapato';

  @override
  String get reviewPreferredRepaymentPlan => 'Mpango wa marejesho unaopendelea';

  @override
  String get reviewRepaymentAmount => 'Kiasi cha marejesho';

  @override
  String get reviewRepaymentTimeline => 'Ratiba ya marejesho';

  @override
  String get reviewDescription => 'Maelezo';

  @override
  String get reviewLockedTerms => 'Vigezo vilivyofungwa';

  @override
  String get reviewPerPeriod => 'kwa kila kipindi';

  @override
  String get reviewContactPrivacyNotice =>
      'Maelezo yako ya mawasiliano yanasalia kufichwa hadi ofa ikubaliwe.';

  @override
  String get requestSubmittedTitle => 'Ombi limewasilishwa';

  @override
  String get requestSubmittedContent =>
      'Ombi lako la mkopo sasa liko sokoni. Wakopeshi wanaweza kulikagua na kutoa ofa.';

  @override
  String get couldNotPublishRequest =>
      'Haikuweza kuchapisha ombi hili. Jaribu tena.';

  @override
  String get kycGateListing =>
      'Kamilisha uhakiki wa KYC kabla ya kuchapisha ombi.';

  @override
  String get notAllowedListing => 'Akaunti yako hairuhusiwi kuchapisha ombi.';

  @override
  String infoBannerText(String currency, String min, String max) {
    return '$currency $min-$max · Hadi miezi 60 · vigezo vinafungwa ukichapisha';
  }

  @override
  String get termsLockedNotice => 'Vimfungwa wakati ombi linapochapishwa.';

  @override
  String get upgradeToProForTerms =>
      'Boresha hadi Pro ili kupendekeza riba, ada ya kuchelewa, na ratiba.';

  @override
  String get purposeAgri => 'Vifaa vya kilimo';

  @override
  String get purposeBusiness => 'Kupanua biashara';

  @override
  String get purposeEdu => 'Elimu / Karo za shule';

  @override
  String get purposeMedical => 'Matibabu ya dharura';

  @override
  String get purposeFarming => 'Kilimo / Nyumba ya kijani';

  @override
  String get purposeHome => 'Uboreshaji wa nyumba';

  @override
  String get purposeStock => 'Bidhaa za duka';

  @override
  String get purposeLand => 'Kununua ardhi';

  @override
  String get purposeLivestock => 'Mifugo';

  @override
  String get purposeEnergy => 'Umeme wa jua / Nishati';

  @override
  String get purposeVehicle => 'Usafiri / Gari';

  @override
  String get purposeWater => 'Maji na usafi';

  @override
  String get purposeWedding => 'Harusi / Sherehe';

  @override
  String get purposeOther => 'Nyingine';

  @override
  String get planMonthly => 'Kila mwezi';

  @override
  String get planWeekly => 'Kila wiki';

  @override
  String get planOneTime => 'Malipo ya mara moja';

  @override
  String get createForexRequestTitle => 'Tengeneza Ombi la Forex';

  @override
  String get forexCurrencyHeld => 'Sarafu uliyo nayo';

  @override
  String get forexCurrencyNeeded => 'Sarafu unayohitaji';

  @override
  String get forexAmountToExchange => 'Kiasi cha kubadilisha';

  @override
  String get forexAmountHint => 'mfano: 100';

  @override
  String get forexPreferredRate => 'Kiwango cha kubadilisha unachopendelea';

  @override
  String get forexRateHint => 'mfano: 3700';

  @override
  String get forexSettlementPreference => 'Urasimu wa malipo';

  @override
  String get selectSettlementHint => 'Chagua njia ya malipo';

  @override
  String get forexPublishBtn => 'Chapishe ombi la forex';

  @override
  String get kycGateForex =>
      'Kamilisha uhakiki wa KYC kabla ya kuchapisha ombi la forex.';

  @override
  String get couldNotPublishForex => 'Haikuweza kuchapisha ombi hili la forex.';

  @override
  String get forexSettlementInPerson => 'Ana kwa ana';

  @override
  String get forexSettlementMobileMoney => 'Pesa za simu';

  @override
  String get forexSettlementBankTransfer => 'Benki';

  @override
  String get forexSettlementOther => 'Nyingine';

  @override
  String get forexRequestTitle => 'Maelezo ya forex';

  @override
  String get myForexRequestsTitle => 'Maombi yangu ya forex';

  @override
  String get noForexRequestsYet => 'Hujawa na maombi ya forex.';

  @override
  String get listingDetailTitle => 'Maelezo ya ombi';

  @override
  String get needDetailTitle => 'Maelezo ya hitaji';

  @override
  String get termLabel => 'Muda';

  @override
  String get loanTypeLabel => 'Aina ya mkopo';

  @override
  String get aboutRequest => 'KWA NINI ANAIHITAJI';

  @override
  String get loanInstallmentLabel => 'Awamu';

  @override
  String get loanInterestLabel => 'Riba';

  @override
  String get loanMonthlyFrequency => 'kila mwezi';

  @override
  String get loanWeeklyFrequency => 'kila wiki';

  @override
  String get loanOneTimeFrequency => 'mara moja';

  @override
  String get notSpecified => 'Haijabainishwa';

  @override
  String get verifiedRequester => 'Mwombaji aliyethibitishwa';

  @override
  String get timelineLabel => 'Muda wa utekelezaji';

  @override
  String get trustLabel => 'Uaminifu';

  @override
  String get categoryDetailsLabel => 'MAELEZO YA KATEGORIA';

  @override
  String get aboutNeedLabel => 'KUHUSU HITAJI';

  @override
  String get forexHoldLabel => 'Ninacho';

  @override
  String get forexNeedLabel => 'Ninachohitaji';

  @override
  String get nearbyLabel => 'Karibu';

  @override
  String get flexibleLabel => 'Rahisi';

  @override
  String offersCount(int count) {
    return 'Bei $count';
  }

  @override
  String get offersLabel => 'ORODHA ZA BEI';

  @override
  String get loanRequestTitle => 'Ombi la mkopo';

  @override
  String get makeAnOffer => 'Toa bei';

  @override
  String get makeAnOfferToUnlock => 'Toa bei ili ufikie maelezo kamili';

  @override
  String get onlyYourOfferVisible =>
      'Bei yako pekee inaonekana hapa. Orodha kamili ya bei inaonekana kwa mkopaji.';

  @override
  String get securedCollateralLabel => 'Imewekewa dhamana';

  @override
  String get noCollateralLabel => 'Hakuna dhamana';

  @override
  String get hasCollateralLabel => 'Ina dhamana';

  @override
  String get collateralLabel => 'Dhamana';

  @override
  String get collateralPromptText =>
      'Chagua kama ombi hili limetegemezwa na mali.';

  @override
  String get collateralDetailsLabel => 'Maelezo ya dhamana';

  @override
  String get collateralDetailsHint =>
      'mfano: hati ya ardhi, gari, vifaa vya elektroniki, vifaa';

  @override
  String get collateralAssetRequired => 'Eleza mali ya dhamana';

  @override
  String get collateralAssetDetailShort => 'Ongeza maelezo zaidi';

  @override
  String collateralValueLabel(String currency) {
    return 'Thamani ya kukadiria ($currency)';
  }

  @override
  String get estimatedValueLabel => 'Thamani iliyokadiriwa';

  @override
  String get locationLabel => 'Mahali';

  @override
  String get offerSubmittedReviewNotice =>
      'Bei imetumwa. Unaweza kuikagua hapo juu.';

  @override
  String offerCountdownLabel(String time) {
    return '$time zimesalia';
  }

  @override
  String get expiredLabel => 'Imeisha';

  @override
  String get offerSentSuccessfully => 'Bei imetumwa kikamilifu.';

  @override
  String get interestRateLabel => 'Riba (%)';

  @override
  String get latePaymentFeeLabel => 'Ada ya kuchelewa (%)';

  @override
  String get repaymentScheduleLabel => 'Ratiba ya marejesho';

  @override
  String get monthly => 'Kila mwezi';

  @override
  String get weekly => 'Kila wiki';

  @override
  String get daily => 'Kila siku';

  @override
  String get oneTimePayment => 'Malipo ya mara moja';

  @override
  String installmentAmountLabel(String currency) {
    return 'Kiasi cha awamu ($currency)';
  }

  @override
  String get additionalExpectationsLabel => 'Matarajio ya ziada';

  @override
  String get optionalBorrowerNotesHint => 'Maelezo ya hiari kwa mkopaji';

  @override
  String get sendOffer => 'Tuma bei';

  @override
  String get couldNotSendOffer => 'Haikuweza kutuma bei.';

  @override
  String get rateOfferedLabel => 'Bei inayotolewa';

  @override
  String get amountAvailableLabel => 'Kiasi kinachopatikana';

  @override
  String get forexAmountToServe => 'Kiasi cha kuhudumiwa';

  @override
  String get forexServesLabel => 'Inahudumia';

  @override
  String get amountToExchangeOut => 'Kiasi cha kutoa';

  @override
  String get settlementTermsLabel => 'Masharti ya makubaliano';

  @override
  String get activeListingLabel => 'Ombi linaloendelea';

  @override
  String get fundedLabel => 'Imefadhiliwa';

  @override
  String userVerificationStatus(String status) {
    return 'Hali ya uthibitisho wa mtumiaji: $status';
  }

  @override
  String interestPercent(String value) {
    return '$value% riba';
  }

  @override
  String get proposedRepaymentPlanLabel => 'Mpango wa malipo uliopendekezwa';

  @override
  String get yourOfferLabel => 'Bei yako';

  @override
  String lenderNumberLabel(int number) {
    return 'Mtoa huduma #$number';
  }

  @override
  String lenderTextLabel(String id) {
    return 'Mtoa huduma #$id';
  }

  @override
  String get fullOfferLabel => 'Bei kamili';

  @override
  String partialOfferLabel(int coverage) {
    return 'Sehemu · $coverage%';
  }

  @override
  String vsAskLabel(String value) {
    return '$value dhidi ya ombi';
  }

  @override
  String get lenderNotesLabel => 'Maelezo ya mtoa huduma';

  @override
  String get acceptOfferLabel => 'Kubali bei';

  @override
  String get fullCoverageOfferLabel => 'Bei ya kufadhili yote';

  @override
  String partialCoverageLabel(int coverage) {
    return 'Ufadhili wa sehemu · $coverage%';
  }

  @override
  String totalPayablePaymentsLabel(int periods) {
    return 'Jumla ya kulipa ($periods malipo)';
  }

  @override
  String borrowingCostLabel(String amount) {
    return 'Gharama ya mkopo: $amount';
  }

  @override
  String get mobileMoneyCheckoutTitle => 'Kamilisha malipo yako';

  @override
  String get orderSummary => 'Muhtasari wa Agizo';

  @override
  String get paymentMethod => 'Njia ya Malipo';

  @override
  String get mobileMoney => 'Pesa za Simu (Mobile Money)';

  @override
  String get creditOrDebitCard => 'Kadi ya Benki';

  @override
  String get phoneOrAccount => 'Nambari ya Simu / Akaunti';

  @override
  String get enterMobileNumber => 'Weka nambari ya simu ya Mobile Money';

  @override
  String payAmount(String amount) {
    return 'Lipa $amount';
  }

  @override
  String get processingPayment => 'Inashughulikia malipo…';

  @override
  String get paymentSuccessful => 'Malipo Yamefanikiwa!';

  @override
  String subscriptionActivated(Object plan) {
    return 'Usajili wako wa $plan sasa ni amilifu.';
  }

  @override
  String get paymentFailed => 'Malipo yameshindikana. Tafadhali jaribu tena.';

  @override
  String get paymentStep1 => 'Maelezo';

  @override
  String get paymentStep2 => 'Inashughulikia';

  @override
  String get paymentStep3 => 'Imekamilika';

  @override
  String get paymentProcessingStep1 => 'Inaanzisha malipo…';

  @override
  String get paymentProcessingStep2 => 'Kuthibitisha malipo…';

  @override
  String get paymentProcessingStep3 => 'Kuamilisha usajili…';

  @override
  String transactionRef(String ref) {
    return 'Kumb: $ref';
  }

  @override
  String enterMobileNumberForProvider(String provider) {
    return 'Nambari ya simu ya $provider';
  }

  @override
  String mobileMoneyPromptHint(String provider) {
    return 'Utapokea arifa ya $provider kwenye simu yako ili kuthibitisha malipo.';
  }

  @override
  String get prefilledFromAccount => 'Imejazwa kutoka kwa akaunti yako';

  @override
  String get editPhoneNumber => 'Hariri';

  @override
  String get lockPhoneNumber => 'Funga';

  @override
  String get liveCalcTitle => 'Muhtasari wa malipo';

  @override
  String get liveCalcLoanAmount => 'Kiasi cha mkopo';

  @override
  String get liveCalcPlan => 'Mpango wa malipo';

  @override
  String get liveCalcDuration => 'Muda';

  @override
  String get liveCalcInstallment => 'Malipo kwa kila kipindi';

  @override
  String get liveCalcTotalPayments => 'Jumla ya malipo';

  @override
  String get liveCalcTotalPayback => 'Jumla ya kulipa';

  @override
  String get liveCalcBorrowingCost => 'Gharama ya kukopa';

  @override
  String get totalAmountPayableLabel => 'Total amount payable';

  @override
  String get totalInterestLabel => 'Total interest';

  @override
  String get liveCalcNoData =>
      'Jaza sehemu zilizo juu ili uone muhtasari wa malipo yako.';

  @override
  String get freeTermsBanner =>
      'Acha wazi — watoa huduma watapendekeza masharti yao. Boresha hadi Pro ili upendekeze viwango.';

  @override
  String get offerReadOnlyNotice =>
      'Angalia masharti yanayopendekezwa na mtoa huduma hapa chini. Kubali au subiri ofa bora.';

  @override
  String get sponsoredLabel => 'Imesponsorwa';

  @override
  String get borrowerTermsMissing => '—';

  @override
  String get repaymentCalcFormula =>
      'malipo × idadi ya malipo = jumla ya kulipa';

  @override
  String liveCalcWeeklyNote(int months, int count) {
    return 'Mpango wa wiki: miezi $months × 4 = malipo $count';
  }

  @override
  String liveCalcMonthlyNote(int count) {
    return 'Malipo $count ya kila mwezi';
  }

  @override
  String get liveCalcOneTimeNote => 'Malipo 1 ya mara moja';

  @override
  String get kycGateTitle => 'Thibitisha kitambulisho chako kwanza';

  @override
  String get kycGateBody =>
      'Ili kuchapisha maombi ya mkopo au sarafu na kuungana na wakopeshaji, unahitaji kukamilisha uhakiki wa kitambulisho. Inachukua dakika chache tu.';

  @override
  String get kycGatePendingTitle => 'Uhakiki unakaguliwa';

  @override
  String get kycGatePendingBody =>
      'Stakabadhi zako za kitambulisho zinakaguliwa. Utaarifiwa mara tu akaunti yako itakapoidhinishwa.';

  @override
  String get kycGateRejectedTitle => 'Uhakiki umekataliwa';

  @override
  String get kycGateRejectedBody =>
      'Stakabadhi zako za KYC hazikuidhinishwa. Tafadhali tuma tena na stakabadhi halali.';

  @override
  String get kycGateExpiredTitle => 'Uhakiki umepita muda';

  @override
  String get kycGateExpiredBody =>
      'Uhakiki wako wa KYC umepita muda. Tafadhali tuma tena ili kuendelea kuchapisha maombi.';

  @override
  String get kycStep1 => 'Tuma kitambulisho cha taifa au pasipoti';

  @override
  String get kycStep2 => 'Subiri ukaguzi (kawaida ndani ya masaa 24)';

  @override
  String get kycStep3 => 'Chapisha maombi mara tu unapoidhinishwa';

  @override
  String get kycGateCta => 'Anza uhakiki';

  @override
  String get kycGateResubmitCta => 'Tuma tena uhakiki';

  @override
  String get kycPageTitle => 'Uthibitisho wa kitambulisho';

  @override
  String get kycStatusApproved => 'KYC Imeidhinishwa';

  @override
  String get kycStatusApprovedDesc =>
      'Kitambulisho kimethibitishwa. Sasa unaweza kuunda matangazo.';

  @override
  String get kycStatusPending => 'Inakaguliwa';

  @override
  String get kycStatusPendingDesc =>
      'Stakabadhi zimewasilishwa. Ukaguzi wa msimamizi unaendelea.';

  @override
  String get kycStatusRejected => 'Imekataliwa';

  @override
  String get kycStatusRejectedDesc =>
      'Ombi limekataliwa. Tafadhali pakia tena na uwasilishe upya.';

  @override
  String get kycStatusExpired => 'Imepita muda';

  @override
  String get kycStatusExpiredDesc =>
      'KYC yako imepita muda. Tafadhali thibitisha upya.';

  @override
  String get providerVerificationRequiredTitle =>
      'Uthibitisho wa mtoa huduma unahitajika';

  @override
  String get providerVerificationRequiredDesc =>
      'Kamilisha uthibitisho wa mtoa huduma kabla ya kutoa huduma katika aina hii.';

  @override
  String get identityVerificationRequiredTitle => 'Tuilinde Nipanze';

  @override
  String get identityVerificationRequiredDesc =>
      'Thibitisha kitambulisho chako kabla ya kuchapisha au kutoa huduma kwenye Nipanze.';

  @override
  String get startProviderVerificationBtn => 'Anza Uthibitisho wa Mtoa Huduma';

  @override
  String get verifyIdentityBtn => 'Thibitisha Kitambulisho';

  @override
  String get maybeLaterBtn => 'Labda Baadaye';

  @override
  String get kycStatusNotSubmitted => 'Haijwasilishwa';

  @override
  String get kycStatusNotStarted => 'Haijaanza';

  @override
  String get kycStatusNotSubmittedDesc =>
      'Wasilisha hati zako ili kufungua uwezo wa kuunda matangazo.';

  @override
  String get kycRejectionReason => 'Sababu ya kukataliwa';

  @override
  String get kycIdentityVerified => 'Kitambulisho kimethibitishwa';

  @override
  String kycExpires(String date) {
    return 'Inaisha tarehe $date';
  }

  @override
  String get marketplaceAccessSummary => 'Ufikiaji wa soko';

  @override
  String marketplaceAccessCount(int count) {
    return '$count kati ya 5';
  }

  @override
  String get accessLoanRequests => 'Maombi ya mikopo';

  @override
  String get accessForexRequests => 'Maombi ya Forex';

  @override
  String get accessNeedRequests => 'Maombi ya mahitaji';

  @override
  String get accessMakeOffers => 'Toa ofa';

  @override
  String get accessOfferService => 'Toa huduma';

  @override
  String get accessUnlocked => 'Imefunguliwa';

  @override
  String get accessLocked => 'Imefungwa';

  @override
  String get profilePhotoUploading => 'Picha ya wasifu inapakiwa';

  @override
  String get avatarImageTooLarge =>
      'Chagua picha yenye ukubwa wa MB 5 au chini.';

  @override
  String get avatarImageUnsupported => 'Chagua picha ya JPG, PNG au WebP.';

  @override
  String get additionalVerificationTitle => 'Uthibitishaji wa Ziada';

  @override
  String get additionalVerificationSubtitle =>
      'Aina hizi zinahitaji uthibitishaji wa ziada kabla ya kutoa huduma.';

  @override
  String get additionalVerificationEmpty =>
      'Hakuna aina ya mtoa huduma inayohitaji uthibitishaji wa ziada kwa sasa.';

  @override
  String get manageProviderCapabilities => 'Dhibiti uwezo wa mtoa huduma';

  @override
  String get kycPendingNotice =>
      'Stakabadhi zimewasilishwa — ukaguzi wa msimamizi unaendelea. Hii kawaida huchukua siku 1–2 za kazi.';

  @override
  String get kycRequiredDocs => 'Hati zinazohitajika';

  @override
  String get kycRequiredDocsSubtitle =>
      'Pakia picha wazi na zenye mwanga mzuri. Hati zote zimehifadhiwa kwa usalama.';

  @override
  String get kycDocNationalIdFront => 'Kitambulisho cha taifa — mbele';

  @override
  String get kycDocNationalIdFrontSubtitle =>
      'Picha wazi ya upande wa mbele wa kitambulisho chako cha taifa cha Uganda';

  @override
  String get kycDocNationalIdBack => 'Kitambulisho cha taifa — nyuma';

  @override
  String get kycDocNationalIdBackSubtitle =>
      'Picha wazi ya upande wa nyuma wa kitambulisho chako cha taifa';

  @override
  String get kycDocSelfie => 'Selfie na kitambulisho';

  @override
  String get kycDocSelfieSubtitle =>
      'Shikilia kitambulisho chako cha taifa karibu na uso wako';

  @override
  String get kycDocUploadedTapReplace => 'Imepakiwa — gusa ili kubadilisha';

  @override
  String get kycDocUploadedUnderReview => 'Imepakiwa — inakaguliwa';

  @override
  String get kycPrivacyNote =>
      'Utambulisho wako hauonyeshwi kwa washiriki wengine wa soko. Hati zinakaguliwa na wasimamizi wa Nipanze peke yao.';

  @override
  String get kycSubmitForReview => 'Wasilisha kwa ukaguzi';

  @override
  String get kycUploadAllDocs =>
      'Pakia picha ya Wasifu na hati zote zinazohitajika kuwezesha uwasilishaji.';

  @override
  String get kycChooseSource => 'Chagua chanzo';

  @override
  String get kycSourceCamera => 'Kamera';

  @override
  String get kycSourceLibrary => 'Maktaba ya picha';

  @override
  String get kycDismiss => 'Ondoa';

  @override
  String get referAndEarn => 'Alika na Upate';

  @override
  String get yourReferralCode => 'Kodi yako ya rufaa';

  @override
  String get enterCode => 'Weka Kodi';

  @override
  String get shareLink => 'Shiriki Kiungo';

  @override
  String get copyCode => 'Nakili Kodi';

  @override
  String get enterReferralCode => 'Weka kodi ya rufaa';

  @override
  String get referralCodeSubtitle =>
      'Ikiwa rafiki alikualika kwenye Nipanze, weka kodi yao ya rufaa hapa chini.';

  @override
  String get referralCodeHint => 'mfano: JOHN1234';

  @override
  String get referralCodeLabel => 'Kodi ya rufaa';

  @override
  String get referralCodeOptionalLabel => 'Namba ya rufaa (si lazima)';

  @override
  String get applyCode => 'Weka Kodi';

  @override
  String get totalReferrals => 'Jumla ya rufaa';

  @override
  String get registered => 'Waliosajiliwa';

  @override
  String get qualified => 'Waliostahili';

  @override
  String get pendingRewards => 'Zawadi zinazosubiri';

  @override
  String get availableRewards => 'Zinazopatikana';

  @override
  String get totalEarned => 'Jumla uliyopata';

  @override
  String get totalPaid => 'Jumla iliyolipwa';

  @override
  String get referralHistory => 'Historia ya rufaa';

  @override
  String get noReferralsYet => 'Hakuna rufaa bado';

  @override
  String get noReferralsSubtitle =>
      'Rufaa zilizoshirikishwa zitaonekana hapa baada ya kujisajili.';

  @override
  String get referralCodeCopied => 'Kodi ya rufaa imenakiliwa';

  @override
  String get referralCodeApplied => 'Kodi ya rufaa imewekwa kikamilifu!';

  @override
  String get privacyAndVisibility => 'Faragha na Uonekano';

  @override
  String get blockedUsers => 'Watumiaji Waliowekewa Vikwazo';

  @override
  String get blockUser => 'Mwekee Vikwazo Mtumiaji';

  @override
  String get blockUserConfirmTitle => 'Unataka kumwekea vikwazo mtumiaji huyu?';

  @override
  String get blockUserConfirmBody =>
      'Hawatakuwa na uwezo wa kuona au kushirikiana na maombi yako ya baadaye ya Mkopo au Sarafu.';

  @override
  String get block => 'Weka Vikwazo';

  @override
  String get unblock => 'Ondoa Vikwazo';

  @override
  String get unblockUserConfirmTitle => 'Ondoa vikwazo kwa mtumiaji huyu?';

  @override
  String get unblockUserConfirmBody =>
      'Sheria za kawaida za kuonekana sokoni zitaanza kutumika tena.';

  @override
  String get userBlocked => 'Mtumiaji amewekewa vikwazo.';

  @override
  String get userUnblocked => 'Vikwazo vya mtumiaji vimeondolewa.';

  @override
  String get noBlockedUsers => 'Hakuna watumiaji waliowekewa vikwazo';

  @override
  String get noBlockedUsersSubtitle => 'Watu unaowasitisha wataonekana hapa.';

  @override
  String blockedOnDate(String date) {
    return 'Aliwekewa vikwazo $date';
  }

  @override
  String get invitePeopleAndTrackRewards => 'Alika watu na ufuatilie zawadi';

  @override
  String get codeGenerating => 'Kodi yako inatengenezwa…';

  @override
  String get inviteEarnDescription =>
      'Alika watu kwenye Nipanze na upate zawadi wanapokamilisha vitendo vinavyohitajika.';

  @override
  String get stepShare => 'Shiriki';

  @override
  String get stepSignUp => 'Jiunge';

  @override
  String get stepVerify => 'Thibitisha';

  @override
  String get stepQualify => 'Fuzu';

  @override
  String get stepEarn => 'Pata';

  @override
  String get registeredReferrals => 'Rufaa zilizosajiliwa';

  @override
  String get verifiedReferrals => 'Rufaa zilizothibitishwa';

  @override
  String get qualifiedReferrals => 'Rufaa zilizofuzu';

  @override
  String get notYetAvailable => 'Bado haijapatikana';

  @override
  String get readyToClaim => 'Tayari kuchukua';

  @override
  String get lifetimeRewards => 'Zawadi za maisha';

  @override
  String get alreadyPaid => 'Tayari imelipwa';

  @override
  String get qualifiedTooltip =>
      'Rufaa iliyofuzu ni mtu uliyemwalika aliyekamilisha vitendo vinavyohitajika kupata zawadi.';

  @override
  String get subscriptionCurrency => 'Sarafu ya Usajili';

  @override
  String subscriptionCurrencyDesc(
      String currency, String country, String dialCode) {
    return 'Sarafu yako ya usajili imewekwa kuwa $currency ($country) kulingana na eneo la nambari yako ya simu ($dialCode).';
  }

  @override
  String get subscriptionCurrencyLocked =>
      'Sarafu ya usajili imefungwa kwenye eneo la nambari yako ya simu kwa utangamano wa malipo na haiwezi kubadilishwa.';

  @override
  String get understood => 'Elewa';

  @override
  String get principalLossWarningTitle => 'Onyo la Hasara ya Mtaji';

  @override
  String get belowTargetReturnTitle => 'Onyo: Faida iko chini ya lengo';

  @override
  String get sendAnyway => 'Tuma Ofa Hata Hivyo';

  @override
  String get safetyToolkit => 'Kifaa cha Usalama';

  @override
  String get safetyTips => 'Vidokezo vya usalama';

  @override
  String get reportListingOrUser => 'Ripoti tangazo au mtumiaji';

  @override
  String get supportAndHelp => 'Msaada na usaidizi';

  @override
  String get appLock => 'Kufunga App';

  @override
  String get appLockDescription =>
      'Hitaji biometrics au PIN ya kifaa baada ya kuanza au baada ya sekunde 30 kwenye background.';

  @override
  String get unlockNipanze => 'Fungua Nipanze';

  @override
  String get referralChecking => 'Inakagua namba ya rufaa...';

  @override
  String get referralAccepted => 'Namba ya rufaa imekubaliwa.';

  @override
  String get profilePicture => 'Picha ya Wasifu';

  @override
  String get profilePictureKycNote =>
      'Inahitajika kwa uhakiki wa kitambulisho. Pakia picha iliyo wazi yako mwenyewe.';

  @override
  String get affordabilityWarningTitle =>
      'Marejesho yanaweza kuwa ya chini sana';

  @override
  String affordabilityWarningBody(
      String currency, String total, String shortfall) {
    return 'Jumla ya marejesho yako ya $currency $total iko chini kwa $currency $shortfall ya kiasi unachoomba. Watoa huduma za ufadhili wanahitaji kupata faida — fikiria kuongeza kiasi cha awamu yako.';
  }

  @override
  String get affordabilityDialogTitle => 'Chapisha hata hivyo?';

  @override
  String get affordabilityDialogBody =>
      'Vigezo vyako vya marejesho vinaonekana kuwa chini kuliko vile watoa huduma za ufadhili wengi watakubali. Unaweza kuchapisha, lakini huenda usipokee matoleo. Fikiria kuongeza kiasi cha awamu.';

  @override
  String paymentScheduleTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'awamu',
      one: 'awamu',
    );
    return 'RATIBA YA MALIPO ($count $_temp0)';
  }

  @override
  String plusMoreCount(int count) {
    return '+$count zaidi';
  }

  @override
  String get quickTermGuideLabel => 'MWONGOZO WA HARAKA WA VIGEZO';

  @override
  String get termGuideLow => '💡 Riba ya Chini';

  @override
  String get termGuideFair => '🤝 Vigezo vya Haki';

  @override
  String get termGuideNegotiable => '📊 Inajadiliwa';

  @override
  String get offerMeansForYou => 'Toleo hili lina maana gani kwako';

  @override
  String get totalRepayableLabel => 'Jumla inayolipwa';

  @override
  String get effectiveInterestLabel => 'Riba halisi';

  @override
  String get loanAmountLabel => 'Kiasi cha mkopo';

  @override
  String get highEffectiveRateWarning =>
      'Toleo hili lina kiwango cha juu cha riba halisi. Fikiria kujadili au kusubiri toleo la chini.';

  @override
  String get allowInstitutionMatchingLabel => 'Ruhusu ulinganishaji wa taasisi';

  @override
  String get allowInstitutionMatchingSubtitle =>
      'Ruhusu mawakala waliothibitishwa wa benki au taasisi yako kugundua maombi yako ya mkopo kwa matoleo maalum.';

  @override
  String get filterInstitutionMatches => 'Ulinganishaji wa taasisi';

  @override
  String get filterInstitutionMatchesSubtitle =>
      'Maombi ya mkopo tu kutoka kwa wakopaji waliojiunga na ulinganishaji wa taasisi yako.';

  @override
  String get filterInstitutionMatchesIneligible =>
      'Weka taasisi yako kwenye Profile → Benki & Taaluma ili kuwezesha kichujio hiki.';

  @override
  String get filterSmartMatchingSection => 'Ulinganishaji mahiri';

  @override
  String get institutionTypeBank => 'Benki';

  @override
  String get institutionTypeSacco => 'SACCO';

  @override
  String get institutionTypeMfi => 'Taasisi ya Microfinance (MFI)';

  @override
  String get institutionTypeCreditCompany => 'Kampuni ya Mkopo';

  @override
  String get institutionTypeForex => 'Duka la kubadilisha fedha (Forex)';

  @override
  String get institutionTypeCompany => 'Kampuni';

  @override
  String get contactDetailsTitle => 'Maelezo ya Mawasiliano';

  @override
  String get dealAgreementCreated => 'Mkataba wa Dili Umeundwa';

  @override
  String get dealAgreementCreatedSubtitle =>
      'Sasa unaweza kuwasiliana na upande mwingine ili kuendelea na dili yako.';

  @override
  String get contactTheOtherParty => 'Wasiliana na Upande Mwingine';

  @override
  String get detailsOnlyVisibleToYou => 'Maelezo haya yanaonekana kwako pekee.';

  @override
  String get contactInfoLocked => 'Maelezo ya Mawasiliano Yamefungwa';

  @override
  String get contactInfoLockedSubtitle =>
      'Fungua maelezo ya mawasiliano ya upande mwingine kupiga simu, kutuma barua pepe, au WhatsApp.';

  @override
  String get oneTimeUnlockFee => 'Ada ya kufungua mara moja';

  @override
  String get revealsContactInfoNotice =>
      'Inaonyesha maelezo ya mawasiliano kwa dili hii pekee.';

  @override
  String get oppositePartyContact => 'Mawasiliano ya Upande Mwingine';

  @override
  String successfulDealsCount(int count) {
    return '$count Mechi';
  }

  @override
  String reviewsCount(int count) {
    return 'Tathmini $count';
  }

  @override
  String get emailAddressLabel => 'Anwani ya Barua Pepe';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get callAction => 'Piga Simu';

  @override
  String get emailAction => 'Barua Pepe';

  @override
  String get chatAction => 'Zungumza';

  @override
  String get safetyFirstTitle => 'Usalama Kwanza';

  @override
  String get safetyFirstDesc =>
      'Wasiliana kwa uwajibikaji. Nipanze haishikilii fedha wala haidhamini au kupatanisha muamala wowote.';

  @override
  String get goToMyDeals => 'Nenda Kwenye Dili Zangu';

  @override
  String get backToActivity => 'Rudi Kwenye Shughuli';

  @override
  String get previewDeal => 'Hakiki Dili';

  @override
  String get reachOutToLenderDirectly =>
      'Wasiliana na mtoa huduma moja kwa moja';

  @override
  String get reachOutToBorrowerDirectly => 'Wasiliana na mkopaji moja kwa moja';

  @override
  String get nipanzeDisclaimerCardText =>
      'Nipanze haishikilii fedha wala kupatanisha dili.\nThibitisha maelezo kabla ya kutuma chochote.';

  @override
  String get phoneCopiedToClipboard => 'Nambari ya simu imenakiliwa';

  @override
  String get emailCopiedToClipboard => 'Anwani ya barua pepe imenakiliwa';

  @override
  String get whatsappCopiedToClipboard => 'Nambari ya WhatsApp imenakiliwa';

  @override
  String get notProvided => 'Haijatolewa';

  @override
  String get viewOppositePartyContact =>
      'Tazama Mawasiliano ya Upande Mwingine';

  @override
  String get tapToViewContactDetails =>
      'Gusa ili kutazama maelezo ya mawasiliano ya upande mwingine.\nMasharti ya mwisho ni kati ya mwombaji na mtoa huduma pekee.';

  @override
  String get needsRequestTitle => 'Ombi la mahitaji';

  @override
  String get createNeedsRequestTitle => 'Tuma ombi la Mahitaji';

  @override
  String get needsTitleLabel => 'Kichwa cha hitaji';

  @override
  String get needsTitleHint => 'mf. Seti ya sola kwa duka langu';

  @override
  String get needsTitleReplacePrompt =>
      'Badilisha maandishi yaliyo kwenye mabano ya mraba kwa maelezo yako.';

  @override
  String get clearInput => 'Futa';

  @override
  String get needsCategoryLabel => 'Aina';

  @override
  String get needsSpecificationLabel => 'Maelezo';

  @override
  String get needsSpecificationHint =>
      'Eleza unachohitaji, idadi, ubora, na matarajio yoyote ya usafirishaji.';

  @override
  String get needsSpecificationRequired => 'Eleza unachohitaji';

  @override
  String get needsSpecificationMinLength => 'Tumia angalau herufi 12';

  @override
  String needsBudgetLabel(String currency) {
    return 'Bajeti ($currency)';
  }

  @override
  String get needsBudgetHint => 'mf. 500000';

  @override
  String get needsBudgetHelper => 'Weka 0 kama unataka watoa huduma watoe bei.';

  @override
  String get needsLocationRequired => 'Chagua eneo';

  @override
  String get needsCustomLocationLabel => 'Weka eneo maalum';

  @override
  String get needsCustomLocationHint =>
      'mf. Jinja, Fort Portal, au eneo la karibu';

  @override
  String get needsUrgencyLabel => 'Uharaka';

  @override
  String get needsPublishBtn => 'Chapisha ombi la Mahitaji';

  @override
  String get needsPreviewBtn => 'Hakiki ombi';

  @override
  String get needsPreviewTitle => 'Kagua ombi lako';

  @override
  String get needsPreviewEdit => 'Hariri';

  @override
  String get needsRequestSubmittedContent =>
      'Ombi lako la Mahitaji sasa liko sokoni. Watoa huduma wanaweza kulipitia na kujibu.';

  @override
  String needsBudgetPreview(String currency, String amount) {
    return 'Bajeti: $currency $amount';
  }

  @override
  String get needsCategoryBusinessEquipment => 'Vifaa vya biashara';

  @override
  String get needsCategoryInventory => 'Bidhaa za akiba';

  @override
  String get needsCategoryAgriculture => 'Kilimo';

  @override
  String get needsCategoryEducation => 'Elimu';

  @override
  String get needsCategoryHealth => 'Afya';

  @override
  String get needsCategoryHomeEnergy => 'Nyumbani na nishati';

  @override
  String get needsCategoryCommunity => 'Jamii';

  @override
  String get needsCategoryTechnology => 'Teknolojia';

  @override
  String get needsCategoryTransport => 'Usafiri';

  @override
  String get needsUrgencyUrgent => 'Haraka';

  @override
  String get needsUrgencyWithin30Days => 'Ndani ya siku 30';

  @override
  String get needsUrgencyThisMonth => 'Mwezi huu';

  @override
  String get needsUrgencyFlexible => 'Rahisi';

  @override
  String get needsCategoryTravelInternational => 'Usafiri na Kimataifa';

  @override
  String get needsCategoryMachineryEquipment => 'Mitambo na Vifaa';

  @override
  String get needsCategoryProfessionalServices => 'Huduma za Kitaalamu';

  @override
  String get needsCategoryTransportLogistics => 'Usafirishaji na Vifaa';

  @override
  String get needsCategorySpecializedProducts => 'Bidhaa Maalum na Ununuzi';

  @override
  String get needsMakeOffer => 'Toa Ofa';

  @override
  String get needsProviderOffers => 'Ofa za Watoa Huduma';

  @override
  String get needsAcceptOffer => 'Kubali Ofa';

  @override
  String get providerServicesTitle => 'Huduma za Mtoa Huduma';

  @override
  String get providerServicesSubtitle =>
      'Waambie watu unachoweza kuwasaidia nacho.';

  @override
  String get financialServicesCategory => 'Mikopo na Ufadhili';

  @override
  String get financialServicesDesc =>
      'Ufadhili binafsi, wa biashara, mali na nyumba.';

  @override
  String get bankLoanAgentCapability => 'Wakala wa Mkopo wa Benki';

  @override
  String get moneyLenderPrivateLenderCapability =>
      'Mtoa huduma wa ufadhili binafsi';

  @override
  String get financialAdvisoryCapability => 'Ushauri wa Kifedha';

  @override
  String get forexCurrencyExchangeCapability => 'Forex / Kubadilishana Sarafu';

  @override
  String get loanServicesCapability => 'Huduma za Mkopo';

  @override
  String get saccoMicrofinanceCapability => 'SACCO / Huduma za Microfinance';

  @override
  String get otherFinancialServicesCapability => 'Huduma Nyingine za Kifedha';

  @override
  String get organisationOptional => 'Shirika lako (hiari)';

  @override
  String get organisationSubtitle =>
      'Ongeza taasisi, biashara au shirika lako na jukumu lako ili waombaji wajue unawakilisha nani.';

  @override
  String get organisationHint => 'mfano. Equity Bank, Hans Finance, ABC Forex';

  @override
  String get organisationLabel => 'Taasisi / Benki / Shirika';

  @override
  String get roleOptional => 'Jukumu lako (hiari)';

  @override
  String get roleHint => 'mfano. Mtoa Mkopo Binafsi, Wakala wa Benki';

  @override
  String get showProfessionalTagProvider => 'Onyesha lebo ya kitaalamu';

  @override
  String get showProfessionalTagProviderSubtitle =>
      'Onyesha huduma zako, taasisi na lebo ya jukumu kwenye matoleo.';

  @override
  String get allowInstitutionMatchingProvider => 'Ruhusu ulinganishaji mahiri';

  @override
  String get allowInstitutionMatchingProviderSubtitle =>
      'Acha maombi yanayofaa yapate matoleo yako.';

  @override
  String get allowSmartMatchingProvider => 'Ruhusu ulinganishaji mahiri';

  @override
  String get allowSmartMatchingProviderSubtitle =>
      'Acha maombi yanayofaa yapate matoleo yako.';

  @override
  String servicesCount(int count) {
    return 'Huduma $count';
  }

  @override
  String get zeroServicesAdded => 'Hakuna huduma zilizoongezwa';

  @override
  String get addServices => 'Ongeza huduma';

  @override
  String get addService => 'Ongeza Huduma';

  @override
  String get providerVerified => 'Mtoa Huduma Imethibitishwa';

  @override
  String get selfDeclared => 'Imejitangaza';

  @override
  String get yourServices => 'Huduma Zako';

  @override
  String get yourServicesSubtitle => 'Simamia huduma unazotoa kwa wengine';

  @override
  String get noServicesYet => 'Bado Hakuna Huduma Zilizoongezwa';

  @override
  String get noServicesYetSubtitle =>
      'Ongeza unachoweza kutoa ili kupokea fursa zinazolingana na kutoa ofa kwenye Mahitaji.';

  @override
  String get chooseCategory => 'Chagua Kitengo';

  @override
  String get chooseCapabilities => 'Chagua Uwezo';

  @override
  String get marketingAndPromotion => 'Masoko na Matangazo';

  @override
  String get socialMediaMarketing => 'Masoko ya Mitandao ya Kijamii';

  @override
  String get tiktokPromotion => 'Matangazo ya TikTok';

  @override
  String get instagramPromotion => 'Matangazo ya Instagram';

  @override
  String get youtubePromotion => 'Matangazo ya YouTube';

  @override
  String get facebookPromotion => 'Matangazo ya Facebook';

  @override
  String get influencerMarketing => 'Masoko kupitia Washawishi';

  @override
  String get contentCreation => 'Uundaji wa Maudhui';

  @override
  String get productReviews => 'Maoni ya Bidhaa';

  @override
  String get eventPromotion => 'Matangazo ya Matukio';

  @override
  String get whatsAppCommunityPromotion => 'Matangazo ya WhatsApp / Jamii';

  @override
  String get affiliateMarketing => 'Masoko ya Ushirika';

  @override
  String get advertisingCampaigns => 'Kampeni za Matangazo';

  @override
  String get brandPromotion => 'Matangazo ya Chapa';

  @override
  String get otherMarketingServices => 'Huduma Nyingine za Masoko';

  @override
  String get iHaveAnAudience => 'Nina Wafuasi';

  @override
  String get whereIsYourAudience => 'Wafuasi wako wako wapi?';

  @override
  String get selectAudiencePlatforms => 'Chagua zote zinazofaa';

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
  String get audiencePlatformOther => 'Nyingine';

  @override
  String get tellBusinessesAboutYourAudience =>
      'Eleza biashara kuhusu wafuasi wako';

  @override
  String get audienceFollowersMembersCount => 'Idadi ya wafuasi / wanachama';

  @override
  String get audienceMainLocation => 'Eneo kuu la wafuasi';

  @override
  String get audienceMainInterest => 'Maslahi / kundi kuu la wafuasi';

  @override
  String get declaredAudience => 'Wafuasi waliotangazwa';

  @override
  String get addSelected => 'Ongeza Zilizochaguliwa';

  @override
  String get removeService => 'Ondoa Huduma';

  @override
  String get removeServiceConfirm =>
      'Una uhakika unataka kuondoa huduma hii kwenye wasifu wako?';

  @override
  String get providerOpportunitiesTitle => 'Watu wanatafuta unachotoa';

  @override
  String get workProfileTitle => 'Wasifu wa Kazi';

  @override
  String get workProfileSubtitle =>
      'Eleza kazi unazotaka tofauti na huduma unazotoa.';

  @override
  String get workProfilesDisabled => 'Wasifu wa kazi haujawashwa bado.';

  @override
  String get addWorkProfile => 'Ongeza wasifu wa kazi';

  @override
  String get noWorkProfilesYet =>
      'Bado hakuna wasifu wa kazi. Ongeza mmoja ikiwa unataka watu waelewe kazi unazoweza kufanya.';

  @override
  String get jobOpportunitiesUnavailable =>
      'Ulinganishaji wa kazi haupatikani bado. Wasifu wako umehifadhiwa kwa ulinganishaji wa baadaye na hautengenezi beji iliyothibitishwa.';

  @override
  String get jobRole => 'Jukumu la kazi';

  @override
  String get workTypes => 'Aina za kazi';

  @override
  String get qualifications => 'Sifa';

  @override
  String get experience => 'Uzoefu';

  @override
  String get availability => 'Upatikanaji';

  @override
  String get fullTime => 'Muda wote';

  @override
  String get partTime => 'Muda mfupi';

  @override
  String get contract => 'Mkataba';

  @override
  String get weekends => 'Mwishoni mwa wiki';

  @override
  String get preferredLocation => 'Eneo unalopendelea';

  @override
  String get flexible => 'Rahisi kubadilika';

  @override
  String get onsite => 'Mahali pa kazi';

  @override
  String get remote => 'Mbali';

  @override
  String get hybrid => 'Mchanganyiko';

  @override
  String get expectedPay => 'Malipo unayotarajia';

  @override
  String get payOpen => 'Malipo wazi';

  @override
  String get per => 'Kwa';

  @override
  String get payPeriod => 'Kipindi';

  @override
  String get perHour => 'saa';

  @override
  String get perDay => 'siku';

  @override
  String get perWeek => 'wiki';

  @override
  String get perProject => 'mradi';

  @override
  String get languages => 'Lugha';

  @override
  String get profileSummary => 'Muhtasari wa wasifu';

  @override
  String get saveWorkProfile => 'Hifadhi wasifu wa kazi';

  @override
  String get deactivateWorkProfile => 'Zima wasifu wa kazi';

  @override
  String get deactivateWorkProfileConfirm =>
      'Hii inaficha wasifu wa kazi lakini haiondoi uwezo wako wa huduma.';

  @override
  String get deactivate => 'Zima';

  @override
  String get inactive => 'Haitumiki';

  @override
  String get edit => 'Hariri';

  @override
  String get retry => 'Jaribu tena';

  @override
  String get requiredField => 'Inahitajika';

  @override
  String get viewOpportunities => 'Tazama fursa';

  @override
  String get addYourServices => 'Ongeza huduma zako';

  @override
  String get canYouHelp => 'Je, unaweza kusaidia watu na jambo fulani?';

  @override
  String get youDontProvideThisService => 'Hutoi huduma hii bado.';

  @override
  String addCapabilityAction(String capability) {
    return 'Ongeza $capability';
  }

  @override
  String opportunitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fursa $count',
      one: 'fursa 1',
    );
    return '$_temp0';
  }

  @override
  String get navHome => 'Nyumbani';

  @override
  String get navPost => 'Tuma';

  @override
  String get navActivity => 'Shughuli';

  @override
  String get postChoiceTitle => 'Ungependa kutuma nini?';

  @override
  String get postLoanAction => 'Mkopo';

  @override
  String get postLoanSubtitle => 'Unda ombi la mkopo';

  @override
  String get postForexAction => 'Forex';

  @override
  String get postForexSubtitle => 'Unda ombi la kubadilisha sarafu';

  @override
  String get postNeedAction => 'Hitaji';

  @override
  String get postNeedSubtitle => 'Unda hitaji';

  @override
  String get forYouTitle => 'Kwa Ajili Yako';

  @override
  String get basedOnInterests => 'Kulingana na mapendeleo';

  @override
  String get peopleLookingForServices => 'Watu wanatafuta huduma unazotoa';

  @override
  String get addYourServicesPrompt =>
      'Je, unaweza kusaidia watu na huduma fulani?';

  @override
  String get whatCanYouHelpWith => 'Unaweza kusaidia watu na nini?';

  @override
  String get whatCanYouHelpWithSubtitle =>
      'Tuambie unachotoa nasi tutakuunganisha na wanaokitafuta.';

  @override
  String get addYourServicesCta => 'Ongeza huduma zako';

  @override
  String get newCategoriesAvailable => 'Kategoria mpya zinapatikana';

  @override
  String newCategoriesAvailableSubtitle(Object categories) {
    return 'Tumeongeza $categories. Huenda una kitu cha kutoa hapo.';
  }

  @override
  String get exploreNewCategoriesCta => 'Gundua kategoria mpya';

  @override
  String matchingNeedsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Maombi mapya # yanalingana na huduma zako.',
      one: 'Ombi jipya # linalingana na huduma zako.',
    );
    return '$_temp0';
  }

  @override
  String get seeOpportunitiesCta => 'Angalia fursa';

  @override
  String get discoveryQuestionTitle => 'Swali fupi';

  @override
  String get discoveryBusinessTitle => 'Unapanga jambo la baadaye?';

  @override
  String get discoveryTravelTitle => 'Panga safari ukitumia Nipanze';

  @override
  String get discoveryEducationTitle => 'Gundua nafasi za kazi';

  @override
  String get discoveryFinancialTitle => 'Gundua chaguo za kifedha';

  @override
  String get discoveryBusinessQuestion =>
      'Je, utahitaji vifaa, usafirishaji, manunuzi au huduma za biashara hivi karibuni?';

  @override
  String get discoveryTravelQuestion =>
      'Je, unapanga kusafiri katika miezi michache ijayo?';

  @override
  String get discoveryEducationQuestion =>
      'Je, nafasi za mafunzo kazini au maendeleo ya kitaaluma zitakusaidia?';

  @override
  String get discoveryFinancialQuestion =>
      'Je, unapendezwa na mikopo, ufadhili au fursa za Forex?';

  @override
  String get discoveryEquipment => 'Vifaa';

  @override
  String get discoveryLogistics => 'Usafirishaji';

  @override
  String get discoveryServices => 'Huduma';

  @override
  String get discoveryProcurement => 'Ununuzi';

  @override
  String get discoveryYes => 'Ndiyo';

  @override
  String get discoveryLater => 'Labda baadaye';

  @override
  String get discoveryNotNow => 'Si sasa';

  @override
  String get discoveryNo => 'Hapana';

  @override
  String get discoveryLoans => 'Mikopo';

  @override
  String get discoveryForex => 'Forex';

  @override
  String get discoveryBoth => 'Vyote viwili';

  @override
  String get discoveryTravelCta => 'Tafuta msaada wa safari';

  @override
  String get discoveryEducationCta => 'Tafuta fursa za elimu';

  @override
  String get discoveryBusinessCta => 'Chunguza fursa';

  @override
  String get discoveryFinancialCta => 'Fungua soko';

  @override
  String get discoveryOptionsTooltip => 'Chaguo za ugunduzi';

  @override
  String get discoveryHideQuestion => 'Ficha swali hili';

  @override
  String get discoveryFewerQuestions => 'Onyesha maswali machache kama hili';

  @override
  String get discoverySkip => 'Ruka';

  @override
  String get discoveryPostRequest => 'Tuma ombi';

  @override
  String get discoveryExploreOpportunities => 'Chunguza fursa';

  @override
  String get savedPlansTitle => 'Mipango na mambo yanayokuvutia';

  @override
  String get savedPlansEmptyTitle => 'Bado hakuna mipango iliyohifadhiwa';

  @override
  String get savedPlansEmptySubtitle =>
      'Mipango na mambo yanayokuvutia yaliyohifadhiwa kwa faragha kutoka kwenye maswali ya ugunduzi yataonekana hapa.';

  @override
  String get savedInterestsHeading => 'Mambo yanayokuvutia yaliyohifadhiwa';

  @override
  String get savedPlansHeading => 'Mipango iliyohifadhiwa';

  @override
  String get savedInterestRemove => 'Ondoa kinachokuvutia';

  @override
  String get savedPlanActions => 'Vitendo vya mpango';

  @override
  String get savedPlanEdit => 'Hariri';

  @override
  String get savedPlanDelete => 'Futa';

  @override
  String get savedPlanReminderSet => 'Kikumbusho kimewekwa';

  @override
  String savedPlanUpdated(String date) {
    return 'Imesasishwa $date';
  }

  @override
  String get savedPlanTravel => 'Safari';

  @override
  String get savedPlanEducationCareer => 'Elimu na taaluma';

  @override
  String get savedPlanBusiness => 'Biashara';

  @override
  String get savedPlanFinancial => 'Fedha';

  @override
  String get savedPlanGeneral => 'Jumla';

  @override
  String get savedPlanNoDetails => 'Bado hakuna maelezo';

  @override
  String get savedPlanDeleteTitle => 'Ufute mpango?';

  @override
  String get savedPlanDeleteConfirmation =>
      'Mpango huu wa faragha utaondolewa kwenye akaunti yako.';

  @override
  String get savedPlanCancel => 'Ghairi';

  @override
  String get savedPlanEditTitle => 'Hariri mpango';

  @override
  String get savedPlanName => 'Jina la mpango';

  @override
  String get savedPlanDestination => 'Unakoenda';

  @override
  String get savedPlanPreferredLocation => 'Mahali unapopendelea';

  @override
  String get savedPlanTimeframe => 'Muda unaokadiriwa';

  @override
  String get savedPlanAddDate => 'Ongeza tarehe inayotarajiwa';

  @override
  String get savedPlanReminder => 'Kikumbusho';

  @override
  String get savedPlanNoReminder => 'Hakuna kikumbusho';

  @override
  String get savedPlanOneWeekBefore => 'Wiki moja kabla';

  @override
  String get savedPlanOneMonthBefore => 'Mwezi mmoja kabla';

  @override
  String get savedPlanSave => 'Hifadhi';

  @override
  String get savedPlanStartingLocation => 'Mahali pa kuanzia';

  @override
  String get savedPlanAssistanceNeeded => 'Msaada unaohitajika';

  @override
  String get savedPlanWhatWouldHelp => 'Ni nini kingekusaidia?';

  @override
  String postDurationActiveDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Inafanya kazi kwa siku $days.',
      one: 'Inafanya kazi kwa siku 1.',
    );
    return '$_temp0';
  }

  @override
  String postDurationFullNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ombi lako litakuwa hai kwa siku $days.',
      one: 'Ombi lako litakuwa hai kwa siku 1.',
    );
    return '$_temp0';
  }

  @override
  String get postDurationNotice =>
      'Ombi lako litaisha kiotomatiki baada ya kipindi hiki.';

  @override
  String get nationalityUgandan => 'Muganda';

  @override
  String get nationalityKenyan => 'Mkenya';

  @override
  String get nationalityTanzanian => 'Mtanzania';

  @override
  String get nationalityRwandan => 'Mnyarwanda';

  @override
  String get nationalityNigerian => 'Mnigeria';

  @override
  String get nationalitySouthAfrican => 'Raia wa Afrika Kusini';

  @override
  String get nationalityEgyptian => 'Mmisri';

  @override
  String get nationalityCongoleseDrc => 'Mkongo (DRC)';

  @override
  String get nationalityBurundian => 'Mburundi';

  @override
  String get nationalitySouthSudanese => 'Msudan Kusini';

  @override
  String get nationalitySomali => 'Msomali';

  @override
  String get iWantJobs => 'Ninataka kazi';

  @override
  String get iWantJobsSubtitle =>
      'Sanidi wasifu wa kutafuta kazi kwa kitengo hiki';

  @override
  String get searchCategories => 'Tafuta aina za huduma';

  @override
  String get searchCatalog => 'Tafuta kategoria, huduma na kazi';

  @override
  String get catalogNoMatch => 'Hakuna kinacholingana';

  @override
  String get requestService => 'Omba huduma';

  @override
  String get catalogRequestSubmitted => 'Ombi la huduma limetumwa';

  @override
  String get reportContent => 'Ripoti maudhui';

  @override
  String get contentReportSubmitted => 'Ripoti imetumwa';

  @override
  String get providerSafetyMedical =>
      'Nipanze haitoi ushauri wa matibabu wala dhamana ya huduma. Taratibu zinahitaji mtoa huduma mwenye leseni, ridhaa na kituo cha dharura.';

  @override
  String get providerSafetyInvestment =>
      'Nipanze haihifadhi fedha, haitoi ushauri wa uwekezaji wala dhamana ya faida.';

  @override
  String get providerSafetyTraditional =>
      'Usidai kutibu magonjwa au kuhakikishia matokeo. Uponyaji wa jadi hufuata sheria za eneo.';

  @override
  String get providerSafetyWellness =>
      'Huduma za masaji na spa ni za matibabu na ustawi pekee. Huduma za ngono haziruhusiwi.';

  @override
  String get providerSafetyAcademic =>
      'Pata mwongozo na maoni. Kuwasilisha kazi ya mtu mwingine kama yako kunaweza kukufukuzwa.';

  @override
  String get providerSafetyDomestic =>
      'Usiweke anwani kamili ya nyumbani kwenye wasifu au tangazo la umma.';

  @override
  String get noMatchingJobOpportunities =>
      'Hakuna nafasi za kazi zinazolingana bado. Nafasi zitaonekana hapa waajiri wanapochapisha maombi.';

  @override
  String get selectAtLeastOneRole =>
      'Tafadhali chagua angalau jukumu moja la kazi';

  @override
  String qualificationsDeclared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sifa $count zilizotangazwa',
      one: 'Sifa 1 iliyotangazwa',
    );
    return '$_temp0';
  }

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Majukumu $count',
      one: 'Jukumu 1',
    );
    return '$_temp0';
  }

  @override
  String get providerTypeChange => 'Badilisha';

  @override
  String get providerIdentityRequiredInfo =>
      'Weka maelezo ya jina na uthibitishe mamlaka ya uwakilishi ili kuendelea.';

  @override
  String get providerIdentitySwitchSuccess =>
      'Utambulisho wa mtoa huduma umebadilishwa.';

  @override
  String get providerIdentityCurrent => 'Ya sasa';

  @override
  String get providerIdentityDisplayHeading => 'Utaonyeshwaje?';

  @override
  String get providerIdentityDisplayName => 'Jina la kuonyesha';

  @override
  String get providerIdentityCompanyName => 'Jina la kampuni au biashara';

  @override
  String get providerIdentityCompanyOnly => 'Jina la kampuni';

  @override
  String get providerIdentityCompanyRepresentative =>
      'Kampuni yenye mwakilishi';

  @override
  String get providerIdentityRepresentativeName => 'Jina la mwakilishi';

  @override
  String get providerIdentityAuthority =>
      'Nina mamlaka ya kuiwakilisha biashara hii';

  @override
  String providerIdentityRepresentedBy(String name) {
    return 'Inawakilishwa na $name';
  }

  @override
  String get providerIdentityPublicPreview =>
      'Muhtasari wa wasifu wako wa umma';

  @override
  String get providerIdentityRepresentativeHelper =>
      'Ikiwa tu unaruhusiwa kuiwakilisha biashara hii.';

  @override
  String get providerCompanyNameRequired =>
      'Inahitajika. Weka jina la kampuni au biashara.';

  @override
  String get providerCompanyNameLocked =>
      'Jina hili limefungwa kwa kuwa linahusishwa na uthibitisho wa kampuni ulioidhinishwa.';

  @override
  String get providerCompanyNameFromPreviousStep =>
      'Jina la kampuni kutoka hatua iliyotangulia';

  @override
  String get providerCompanyNameEdit => 'Hariri';

  @override
  String providerIdentitySwitchTitle(String identity) {
    return 'Badilisha kuwa $identity?';
  }

  @override
  String get providerIdentitySwitchingCategoryBadge =>
      'KUBADILISHA KATIKA KATEGORIA HII';

  @override
  String providerIdentitySwitchCategoryBody(String category) {
    return 'Ni $category pekee inayobadilika. Kategoria zako nyingine zote zinabaki kama zilivyo.';
  }

  @override
  String get providerIdentityKeptSafeHeader => 'Vilivyolindwa';

  @override
  String get providerIdentityKeptServiceInfo =>
      'Taarifa zako za huduma. Hakuna kitakachofutwa.';

  @override
  String get providerIdentityKeptDealsReviews =>
      'Mikataba iliyokubaliwa, maoni na historia.';

  @override
  String get providerIdentityKeptJobRoles =>
      'Majukumu yako binafsi ya kazi yataendelea kutumika.';

  @override
  String get providerIdentityWhatChangesHeader => 'Kinachobadilika';

  @override
  String providerIdentityChangeServicesInactive(String identity) {
    return 'Huduma zako za $identity hapa hazitakuwa amilifu. Unaweza kuzirejesha baadaye.';
  }

  @override
  String providerIdentityChangeNewOffers(String identity) {
    return 'Ofa mpya zitatumia utambulisho wako wa $identity.';
  }

  @override
  String get providerIdentityChangeVerification =>
      'Uthibitisho unaweza kuombwa tena. Hauhamishwi kati ya vitambulisho.';

  @override
  String get providerIdentitySwitchBody =>
      'Hii hubadilisha aina ya utambulisho katika kategoria hii pekee. Kategoria nyingine hazibadiliki.';

  @override
  String get providerIdentityDataKept =>
      'Taarifa zako za huduma zitahifadhiwa. Hakuna kitakachofutwa.';

  @override
  String providerIdentityOldServicesInactive(String identity) {
    return 'Huduma zako za $identity hapa hazitakuwa amilifu na zinaweza kurejeshwa.';
  }

  @override
  String providerIdentityNewOffers(String identity) {
    return 'Ofa mpya zitatumia utambulisho wako wa $identity.';
  }

  @override
  String get providerIdentityVerificationReset =>
      'Mahitaji ya uthibitisho yanaweza kubadilika. Uthibitisho hauhamishwi.';

  @override
  String get providerIdentityHistoryKept =>
      'Mikataba iliyokubaliwa, maoni, historia na majukumu binafsi ya kazi vitabaki.';

  @override
  String providerIdentityPendingOffers(int count) {
    return 'Una ofa $count zinazosubiri. Zitabaki kama zilivyotumwa; unaweza kuziondoa mwenyewe.';
  }

  @override
  String get providerIdentityReviewTitle => 'Kagua mabadiliko yako';

  @override
  String get providerIdentityCategory => 'Kategoria';

  @override
  String get providerIdentityNewIdentity => 'Utambulisho mpya';

  @override
  String get providerIdentityPublicName => 'Jina la umma';

  @override
  String get providerIdentityReused => 'Kilichotumika tena kutoka usanidi wako';

  @override
  String get providerIdentityNeedsAttention => 'Yanayohitaji kuangaliwa';

  @override
  String get providerIdentityCompanyVerificationStatus =>
      'Uthibitisho wa kampuni ni tofauti na hauhamishwi.';

  @override
  String get providerIdentityNoActiveWarning =>
      'Hakuna huduma itakayokuwa amilifu katika kategoria hii baada ya kubadilisha.';

  @override
  String get providerIdentityConfirm => 'Thibitisha mabadiliko';

  @override
  String get providerTypeWhatWeOffer => 'Tunachotoa';

  @override
  String get providerTypeWhatRoles => 'Unafanya majukumu gani?';

  @override
  String get providerTypeStepOneOfThree => 'HATUA YA 1 KATI YA 3';

  @override
  String get providerTypePickRoles =>
      'Chagua majukumu yote yanayokufaa. Unaweza kuongeza mengine baadaye.';

  @override
  String get providerTypeNextKind => 'Endelea: chagua aina';

  @override
  String providerTypeSaveServicesCount(Object count) {
    return 'Hifadhi huduma $count';
  }

  @override
  String get providerTypeSelectService => 'Chagua angalau huduma moja';

  @override
  String get providerTypeHiddenCompanyOnly =>
      'Imefichwa: hutolewa na Kampuni pekee';

  @override
  String get providerTypeOfferingAs => 'Unatoa kama';

  @override
  String get providerTypeOffering => 'Unatoa huduma katika kategoria hii';

  @override
  String get providerTypeTitle => 'Nani anayetoa huduma?';

  @override
  String get providerTypeSubtitle =>
      'Hii inawaeleza watu kama watawasiliana nawe au na biashara yako. Unaweza kuweka tofauti kwa kila aina.';

  @override
  String get providerTypeReviewPrompt =>
      'Unakagua tu? Acha aina ya sasa imechaguliwa, kisha endelea kurudi bila kubadilisha chochote. Ili kubadilisha, chagua aina nyingine na uthibitishe.';

  @override
  String providerTypeKeepAndReturn(String identity) {
    return 'Hifadhi $identity na urudi';
  }

  @override
  String get providerTypeIndividual => 'Mtu binafsi';

  @override
  String get providerTypeIndividualDesc =>
      'Ninatoa ujuzi wangu binafsi moja kwa moja kwa wateja, kama mfanyakazi huru au mfanyakazi.';

  @override
  String get providerTypeFinancialIndividualDesc =>
      'Ninatoa ufadhili kwa jina langu chini ya utambulisho wangu wa Mtu Binafsi.';

  @override
  String get providerTypeCompany => 'Kampuni / Shirika';

  @override
  String get providerTypeCompanyDesc =>
      'Biashara, wakala, timu au taasisi iliyosajiliwa.';

  @override
  String get providerBusinessOrganization => 'Biashara / Shirika';

  @override
  String get providerBusinessOrganizationDesc =>
      'Kampuni, biashara, taasisi au shirika lisilo la faida.';

  @override
  String get providerSubtypeQuestion => 'Shirika lako liwasilishwe kama nini?';

  @override
  String get providerSubtypeCompany => 'Kampuni';

  @override
  String get providerSubtypeCompanyDesc =>
      'Kampuni zilizosajiliwa, biashara za mtu mmoja, wakandarasi na kampuni za kitaaluma.';

  @override
  String get providerSubtypeOrganization => 'Shirika';

  @override
  String get providerSubtypeOrganizationDesc =>
      'NGO, SACCO, vyama vya ushirika, vyama, shule na taasisi za umma.';

  @override
  String get providerSubtypeCompanyName => 'Jina la kampuni / biashara';

  @override
  String get providerSubtypeOrganizationName => 'Jina la shirika';

  @override
  String get providerTypeNotVerification =>
      'Kuchagua hili hakuthibitishi utambulisho wako. Uthibitishaji ni tofauti na huombwa tu pale huduma inapohitaji.';

  @override
  String get providerTypeChooseOne => 'Chagua chaguo moja ili kuendelea';

  @override
  String get providerTypeJobsPersonalNote =>
      'Wasifu wa kazi ni wa mtu binafsi na huhifadhiwa kwa jina lako.';

  @override
  String get providerTypeStepOneOfTwo => 'HATUA YA 1 KATI YA 2';

  @override
  String get providerTypeCompanyServicesHint =>
      'Chagua huduma zote zinazotolewa na kampuni yako.';

  @override
  String get providerTypeCompanyRolesHint => 'Majukumu ya hiari';

  @override
  String get providerTypeCompanyRolesSubtitle =>
      'Chagua majukumu unayofanya. Wasifu huu wa kazi ni wako binafsi na utahifadhiwa kwa jina lako. Unaweza kuongeza mashine na sifa baadaye.';

  @override
  String providerTypeCompanySelectionCount(int services, int roles) {
    String _temp0 = intl.Intl.pluralLogic(
      services,
      locale: localeName,
      other: 'huduma $services',
      one: 'huduma 1',
      zero: 'Hakuna huduma',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roles,
      locale: localeName,
      other: 'majukumu $roles',
      one: 'jukumu 1',
      zero: 'Hakuna majukumu',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get companyStepTwoOfTwo => 'HATUA YA 2 KATI YA 2';

  @override
  String get companyDetailsTitle => 'Tuambie kuhusu kampuni yako';

  @override
  String get companyDetailsSubtitle =>
      'Kila kitu hapa ni hiari. Maelezo haya ni ya faragha kwako na wasimamizi wa Nipanze.';

  @override
  String get companyName => 'Jina la kampuni au biashara';

  @override
  String get companyRegistrationNumber => 'Nambari ya usajili';

  @override
  String get companyRegistrationPrivate =>
      'Inaonekana kwako na kwa wasimamizi wa Nipanze pekee.';

  @override
  String get companyTeamSize => 'Idadi ya timu';

  @override
  String get companyYearsInBusiness => 'Miaka kwenye biashara';

  @override
  String get companyServiceAreas => 'Unafanya kazi wapi?';

  @override
  String get companyServiceAreasHint =>
      'Wilaya au mji pekee. Anwani yako halisi haitaonyeshwa. Tenganisha maeneo kwa koma.';

  @override
  String get companyProofTitle => 'Ushahidi wa beji ya uthibitisho';

  @override
  String get companyProofIntro =>
      'Hukaguliwa na Nipanze. Kupakia pekee hakukuthibitishi.';

  @override
  String get companyNoEvidenceRequirements =>
      'Kwa sasa hakuna ushahidi unaohitajika kwa huduma hizi.';

  @override
  String get companyProofNote =>
      'Unaweza kuhifadhi sasa na kuongeza ushahidi baadaye. JPG, PNG au PDF, hadi MB 5 kila moja.';

  @override
  String get companyEvidenceNotAdded => 'Haijapakiwa';

  @override
  String get companyEvidenceUploaded => 'Imepakiwa';

  @override
  String get companyEvidenceUnderReview => 'Inakaguliwa';

  @override
  String get companyEvidenceRejected => 'Imekataliwa';

  @override
  String get companyEvidenceExpired => 'Muda wake umeisha';

  @override
  String get companyEvidenceApproved => 'Imeidhinishwa';

  @override
  String get companyEvidenceAdd => 'Ongeza ushahidi';

  @override
  String get companyEvidenceReplace => 'Badilisha';

  @override
  String get companyDocumentRemove => 'Ondoa';

  @override
  String get providerEvidenceRemoveConfirm =>
      'Ondoa hati hii iliyopakiwa? Huwezi kutendua hatua hii.';

  @override
  String get companyDocumentsTitle => 'Pakia nyaraka za kampuni';

  @override
  String get companyDocumentsSubtitle =>
      'Pakia usajili wa biashara, leseni za biashara, vyeti na nyaraka nyingine muhimu za kampuni.';

  @override
  String get companyDocumentTypeLabel => 'Aina ya hati';

  @override
  String get companyDocumentTypeCertificate => 'Cheti';

  @override
  String get companyDocumentTypeOther => 'Nyingine';

  @override
  String get companyEvidenceReadError =>
      'Faili iliyochaguliwa haikusomeka. Jaribu faili nyingine.';

  @override
  String get companyEvidenceTooLarge => 'Chagua faili la hadi MB 5.';

  @override
  String get companyEvidenceUnsupported => 'Chagua faili la JPG, PNG au PDF.';

  @override
  String get companySave => 'Hifadhi wasifu wa kampuni';

  @override
  String companySelectionCount(int services, int roles) {
    String _temp0 = intl.Intl.pluralLogic(
      services,
      locale: localeName,
      other: 'huduma $services',
      one: 'huduma 1',
      zero: 'Hakuna huduma',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roles,
      locale: localeName,
      other: 'majukumu $roles',
      one: 'jukumu 1',
      zero: 'Hakuna majukumu',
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
  String get companyYearsUnderOne => 'Chini ya 1';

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
    return '$selected kati ya $total';
  }

  @override
  String get companyPersonalProfile => 'Wasifu binafsi';

  @override
  String get providerTypeJobNeedsDetails =>
      'Ongeza mashine na sifa ili ulinganishwe na kazi.';

  @override
  String get providerTypeNextCompanyDetails => 'Endelea: maelezo ya kampuni';

  @override
  String providerSummaryAll(int count) {
    return 'Zote $count';
  }

  @override
  String providerSummaryServices(int count) {
    return 'Huduma $count';
  }

  @override
  String providerSummaryJobs(int count) {
    return 'Kazi $count';
  }

  @override
  String get companyProfileSaved => 'Wasifu wa kampuni umehifadhiwa.';

  @override
  String get providerEvidenceTab => 'Ushahidi wa watoa huduma';

  @override
  String get providerEvidenceHeader =>
      'Ushahidi wa uwezo wa watoa huduma unaosubiri kukaguliwa';

  @override
  String get providerEvidenceEmpty =>
      'Hakuna ushahidi wa mtoa huduma unaosubiri kukaguliwa.';

  @override
  String get providerEvidenceCapabilities => 'uwezo';

  @override
  String get providerEvidenceOpenFile => 'Fungua faili la ushahidi';

  @override
  String get providerEvidenceCompanyDetails =>
      'Maelezo ya kampuni (wasimamizi pekee)';

  @override
  String get providerEvidenceApprove => 'Idhinisha uwezo huu';

  @override
  String get providerEvidenceReject => 'Kataa';

  @override
  String get providerEvidenceRejectReason => 'Kataa ushahidi';

  @override
  String get providerEvidenceReason => 'Sababu ya kukataa';

  @override
  String get providerEvidenceReviewSaved => 'Ukaguzi wa ushahidi umehifadhiwa.';

  @override
  String get providerCapabilityActive => 'Inatumika';

  @override
  String get providerCapabilityInactive => 'Haijatumika';

  @override
  String get providerCapabilityPendingReview => 'Inasubiri ukaguzi';

  @override
  String get providerCapabilityRejected => 'Imekataliwa';

  @override
  String get providerPolicyNoProof => 'Hakuna uthibitisho unaohitajika';

  @override
  String get providerPolicyProofLater =>
      'Ongeza uthibitisho ili uzingatiwe kwa beji ya Nipanze';

  @override
  String get providerPolicyProofRequired =>
      'Uthibitisho unahitajika kabla ya kuanza';

  @override
  String get providerPolicyNeedsProofTag => 'Uthibitisho unahitajika';

  @override
  String get providerRoleRequiredProofHint =>
      'Pakia uthibitisho huu kabla ya kuhifadhi jukumu.';

  @override
  String get providerRoleRequiredProofIncluded =>
      'Uthibitisho unaohitajika umeongezwa.';

  @override
  String get providerApprovedProofLocked =>
      'Uthibitisho ulioidhinishwa utahifadhiwa na hauwezi kuondolewa au kubadilishwa.';

  @override
  String get providerWorkPreferencesSharedHint =>
      'Ni sawa na kategoria zako nyingine. Badilisha unavyotaka.';

  @override
  String get providerPolicyUploadDocuments => 'Pakia hati';

  @override
  String get providerEvidenceNoRequirements =>
      'Hakuna uthibitisho uliowekwa kwa uwezo huu.';

  @override
  String get providerEvidenceSubmitted => 'Uthibitisho umetumwa kwa ukaguzi.';

  @override
  String get companyVerificationTitle => 'Uthibitishaji wa kampuni';

  @override
  String get companyVerificationIntro =>
      'Hiari. Pakia hati moja au zote mbili zikaguliwe na Nipanze.';

  @override
  String get companyVerificationRegistration => 'Cheti cha usajili wa biashara';

  @override
  String get companyVerificationLicence => 'Leseni au hati za idhini';

  @override
  String get companyVerificationNotSubmitted => 'Haijawasilishwa';

  @override
  String get companyVerificationPending => 'Inasubiri ukaguzi';

  @override
  String get companyVerificationVerified => 'Imethibitishwa';

  @override
  String get companyVerificationRejected => 'Imekataliwa';

  @override
  String get companyVerificationSeparateNote =>
      'Cheti cha usajili hakiruhusu huduma zinazodhibitiwa. Hizo hukaguliwa kando kwa kila huduma.';

  @override
  String get companyVerificationFileHint =>
      'JPG, PNG au PDF, hadi MB 5 kila moja. Unaweza kuhifadhi sasa na kuongeza uthibitisho baadaye.';

  @override
  String get companyVerificationUpload => 'Pakia hati';

  @override
  String get companyVerificationUploaded => 'Hati imewasilishwa';

  @override
  String get providerTypeEditCompanyDetails => 'Hariri maelezo ya kampuni';

  @override
  String get providerTypeOtherGroup => 'Nyingine';

  @override
  String get providerTypeNoRolesConfigured =>
      'Hakuna majukumu maalum ya kazi yaliyowekwa kwa aina hii bado.';

  @override
  String get providerNoJobRolesAdded => 'Hakuna majukumu ya kazi yaliyoongezwa';

  @override
  String get providerAvailableForJobs => 'Inapatikana kwa kazi';

  @override
  String providerOpenJobsMatch(int count) {
    return 'Kazi $count zilizo wazi zinaendana';
  }

  @override
  String get companyLeaveTitle => 'Uondoke kwenye usanidi wa kampuni?';

  @override
  String get companyLeaveSelectionsMessage =>
      'Huduma na majukumu uliyochagua bado hayajahifadhiwa.';

  @override
  String get companyLeaveDetailsMessage =>
      'Maelezo ya kampuni na chaguo zako bado hayajahifadhiwa.';

  @override
  String get companyLeaveKeepEditing => 'Endelea kuhariri';

  @override
  String get companyLeaveDiscard => 'Tupa mabadiliko';

  @override
  String get unsavedRequestTitle => 'Uondoke kwenye ombi hili?';

  @override
  String get unsavedRequestMessage =>
      'Una mabadiliko ambayo hayajahifadhiwa. Hifadhi rasimu kabla ya kuondoka, au uyatupe.';

  @override
  String get unsavedRequestStay => 'Baki';

  @override
  String get unsavedRequestDiscard => 'Tupa';

  @override
  String get unsavedRequestSaveDraft => 'Hifadhi rasimu';

  @override
  String get unsavedRequestSaveTitle => 'Hifadhi ombi hili kama rasimu?';

  @override
  String get unsavedRequestResumeMessage =>
      'Unaweza kuendelea nalo baadaye kwenye Rasimu zako.';

  @override
  String get showMore => 'Zaidi';

  @override
  String get showLess => 'Punguza';

  @override
  String get authCheckEmailTitle => 'Angalia barua pepe yako';

  @override
  String get authVerificationMessage =>
      'Tumetuma kiungo cha uthibitishaji kwenye barua pepe yako. Bofya kiungo hicho ili kuwezesha akaunti yako.';

  @override
  String get authContinueVerified => 'Nimethibitisha — endelea';

  @override
  String get authVerificationResent =>
      'Barua pepe ya uthibitishaji imetumwa tena.';

  @override
  String get authResendEmail => 'Tuma barua pepe tena';

  @override
  String get authResetPasswordTitle => 'Weka upya nenosiri';

  @override
  String get authEmailSentTitle => 'Barua pepe imetumwa';

  @override
  String get authResetEmailSentBody =>
      'Angalia kikasha chako kwa kiungo cha kuweka upya nenosiri.';

  @override
  String get authBackToSignIn => 'Rudi kwenye kuingia';

  @override
  String get authResetPasswordBody =>
      'Weka barua pepe yako nasi tutakutumia kiungo cha kuweka upya nenosiri.';

  @override
  String get authEnterEmail => 'Weka barua pepe yako';

  @override
  String get authEmailInvalid => 'Weka barua pepe sahihi';

  @override
  String get authPasswordRequired => 'Weka nenosiri lako';

  @override
  String get authSendResetLink => 'Tuma kiungo cha kuweka upya';

  @override
  String get authPhoneInvalid => 'Weka nambari sahihi ya simu';

  @override
  String get authSelectCountry => 'Chagua nchi';

  @override
  String get authSearchCountry => 'Tafuta nchi…';

  @override
  String get authPhoneRegistered =>
      'Nambari hii ya simu tayari imesajiliwa. Tafadhali ingia badala yake.';

  @override
  String get authEmailRegistered =>
      'Anwani hii ya barua pepe tayari imesajiliwa. Tumia nyingine au ingia.';

  @override
  String get authReferralInvalid => 'Msimbo wa rufaa si sahihi.';

  @override
  String get authRegistrationSuccessTitle => 'Umefanikiwa! 🎉';

  @override
  String get authRegistrationSuccessBody =>
      'Akaunti yako imeundwa kwa mafanikio.';

  @override
  String get authExploreLoansTitle => 'Gundua maombi ya mikopo';

  @override
  String get authExploreLoansSubtitle =>
      'Pata waombaji na watoa huduma katika nchi yako.';

  @override
  String get authSafeSecureTitle => 'Salama na salama';

  @override
  String get authSafeSecureSubtitle => 'Tunalinda data na miamala yako.';

  @override
  String get authGoMarketplace => 'Nenda sokoni';

  @override
  String get authVerifyNumberTitle => 'Thibitisha nambari yako';

  @override
  String get authEnterOtpBody => 'Weka msimbo wa tarakimu 6 uliotumwa kwa';

  @override
  String get authDemoOtpNotice =>
      'Hali ya onyesho: OTP ya kawaida ni 123456 (imejazwa tayari).';

  @override
  String get authOtpNotReceived => 'Hukupokea msimbo?';

  @override
  String get authResendCode => 'Tuma msimbo tena';

  @override
  String get authVerifyContinue => 'Thibitisha na uendelee';

  @override
  String get authEmailOptional => 'Barua pepe (si lazima)';

  @override
  String get authRealEmailRequired =>
      'Weka anwani halisi ya barua pepe inayoweza kupokea ujumbe wa uthibitishaji';

  @override
  String get authPasswordMinLength =>
      'Nenosiri lazima liwe na angalau herufi 8';

  @override
  String get authConfirmPasswordPrompt => 'Thibitisha nenosiri lako';

  @override
  String get authPasswordMismatch => 'Manenosiri hayalingani';

  @override
  String get authNewHere => 'Mgeni hapa?';

  @override
  String get authCreateAccountCTA => 'Fungua akaunti';

  @override
  String get authFundsDisclaimer =>
      'Nipanze ni soko la teknolojia. Hatushikilii, hatuunganishi, wala kuhamisha fedha zako.';

  @override
  String authResendCountdown(String time) {
    return 'Tuma tena baada ya $time';
  }

  @override
  String get authSignInFailed =>
      'Kuingia kumeshindikana. Angalia taarifa zako za kuingia kisha ujaribu tena.';

  @override
  String get authRegistrationFailed =>
      'Usajili umeshindikana. Tafadhali jaribu tena.';

  @override
  String get authGenericFailure => 'Hitilafu imetokea. Tafadhali jaribu tena.';

  @override
  String get accountPlansInterests => 'Dhibiti mambo yanayokuvutia';

  @override
  String get accountManagePlans => 'Dhibiti mambo yanayokuvutia na mipango';

  @override
  String get accountSupportIntro =>
      'Una maswali au unahitaji usaidizi? Wasiliana nasi kwa barua pepe:';

  @override
  String get accountSupportResponseTime =>
      'Kwa kawaida tunajibu ndani ya saa 24.';

  @override
  String get accountCommunityIntro =>
      'Jiunge na mazungumzo, uliza maswali na utoe maoni kwa watumiaji wengine:';

  @override
  String get accountTelegramCommunity => 'Jumuiya ya Telegram';

  @override
  String get accountDiscordServer => 'Seva ya Discord';

  @override
  String get accountTermsTitle => 'Masharti ya Huduma';

  @override
  String get accountTermsBody =>
      'Kwa kutumia Nipanze, unakubali kuwa Nipanze ni jukwaa la kuwaunganisha watumiaji bila kuhifadhi fedha. Hatuweki, kuhamisha, wala kulipa fedha. Miamala yote hufanywa moja kwa moja kati ya washiriki kwa hatari yao wenyewe.';

  @override
  String get accountPrivacyTitle => 'Sera ya Faragha';

  @override
  String get accountPrivacyBody =>
      'Tunaheshimu faragha yako na umiliki wa data yako. Tunasimba vitambulisho vya faragha na hatuuzi data yako binafsi bila idhini yako.';

  @override
  String get accountAppLockUnavailable =>
      'Kufunga programu hakupatikani kwenye kifaa hiki.';

  @override
  String accountPhoneRegionLocked(Object dialCode) {
    return 'Msimbo wa nchi uliosajiliwa ($dialCode) umefungwa.';
  }

  @override
  String accountEnterRegion(Object region) {
    return 'Weka $region';
  }

  @override
  String get accountKycUploadHint =>
      'Pakia hati ya utambulisho ili upate ufikiaji kamili.';

  @override
  String get accountThemeAppearance => 'Mwonekano';

  @override
  String get accountThemeAutomatic => 'Mandhari ya kiotomatiki';

  @override
  String get accountThemeLight => 'Mandhari mepesi';

  @override
  String get accountThemeDark => 'Mandhari meusi';

  @override
  String get close => 'Funga';

  @override
  String get homeEmptyAskTitle => 'Omba msaada';

  @override
  String get homeEmptyAskSubtitle =>
      'Chapisha ombi na ulinganishe ofa kutoka kwa watoa huduma.';

  @override
  String get homeEmptyOfferTitle => 'Toa huduma';

  @override
  String get homeEmptyOfferSubtitle =>
      'Eleza unachofanya ili ulinganishwe na watu wanaohitaji huduma zako.';

  @override
  String get homeFeedReadyTitle => 'Tunatayarisha mpasho lako';

  @override
  String get homeFeedReadySubtitle =>
      'Chagua mambo machache yanayokuvutia ili tuonyeshe matangazo yanayokufaa.';

  @override
  String get homeChooseInterests => 'Chagua mambo yanayokuvutia';

  @override
  String get homeSavedInterestsSubtitle =>
      'Mambo yanayokuvutia yamehifadhiwa kwa mapendekezo yajayo.';

  @override
  String get homeCreateNeed => 'Tengeneza hitaji';

  @override
  String get homeRetryServices => 'Jaribu tena huduma';

  @override
  String providerRoleRemovalTitle(String role) {
    return 'Uondoe $role?';
  }

  @override
  String get providerRoleRemovalHidden =>
      'Utaalamu na sifa zake zitafichwa kwa waajiri.';

  @override
  String providerRoleRemovalPending(int count) {
    return 'Ushahidi $count unaokaguliwa utaondolewa.';
  }

  @override
  String providerRoleRemovalApproved(int count) {
    return 'Beji $count za Nipanze zilizoidhinishwa hazitaonekana tena.';
  }

  @override
  String get providerRoleRemovalAnswersKept =>
      'Majibu yako yamehifadhiwa. Chagua jukumu tena ili kuyarejesha.';

  @override
  String get providerRoleKeep => 'Hifadhi jukumu';

  @override
  String get providerRoleRemove => 'Ondoa jukumu';

  @override
  String get providerRoleRemoved =>
      'Jukumu limeondolewa. Lichague tena ili kurejesha majibu yako.';

  @override
  String get makePlan => 'Tengeneza mpango';

  @override
  String get findInterests => 'Tafuta mambo yanayokuvutia';

  @override
  String selectedCount(int count) {
    return '$count zimechaguliwa';
  }

  @override
  String get savedPlanDestinationHint => 'Mfano: Dubai, Nairobi, Makka';

  @override
  String get savedPlanTimeframeHint =>
      'Mfano: Desemba, robo mwaka ijayo, hivi karibuni';

  @override
  String get pricingBrowse => 'Vinjari mikopo, Forex na mahitaji';

  @override
  String pricingRequestLimit(int count) {
    return 'Chapisha hadi maombi $count yanayotumika';
  }

  @override
  String get pricingRespondNeeds => 'Jibu mahitaji kwa masharti kamili';

  @override
  String get pricingNeedAlerts =>
      'Arifa za mahitaji mapya katika kategoria zako';

  @override
  String pricingResponseLimit(int count) {
    return 'Hadi majibu $count yanayotumika kwa wakati mmoja';
  }

  @override
  String get pricingUnlimitedResponses =>
      'Majibu yasiyo na kikomo yanayotumika';

  @override
  String get pricingFirstResponse =>
      'Jibu lako linaonyeshwa kwanza kwa mwombaji';

  @override
  String get pricingAdvancedFilters =>
      'Vichujio vya kina vya mikopo na mahitaji';

  @override
  String get pricingResponseInsights =>
      'Taarifa za majibu: yameonekana, yamechaguliwa, yameshinda';

  @override
  String get pricingPreferredTerms =>
      'Masharti ya mkopo na kiwango cha Forex unachopendelea';

  @override
  String get pricingTrustInsights => 'Taarifa za kina za uaminifu';

  @override
  String get pricingVerificationDisclaimer =>
      'Uthibitishaji haujajumuishwa kwenye mpango wowote. Beji zilizothibitishwa hutolewa baada ya ushahidi kuidhinishwa.';

  @override
  String get providerStatusReady => 'Tayari kuwashwa';

  @override
  String get providerStatusSubscriptionRequired => 'Usajili umeisha';

  @override
  String get providerStatusSuspended => 'Imesimamishwa';

  @override
  String get providerStatusNotActivated => 'Haijawashwa';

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
  String get providerActionViewStatus => 'Tazama Hali';

  @override
  String get providerActionResubmitEvidence => 'Tuma Ushahidi Tena';

  @override
  String get providerActionManageServices => 'Simamia Huduma';

  @override
  String get providerActionManageJobProfile => 'Simamia Wasifu wa Kazi';

  @override
  String get providerActionRenewSubscription => 'Huisha Usajili';

  @override
  String get providerActivationActivated => 'Huduma ya mtoa huduma imewashwa.';

  @override
  String get providerUpgradeExplorePlans => 'Tazama Mipango';

  @override
  String get providerNotNow => 'Si sasa';

  @override
  String get providerReturnToRequest => 'Rudi kwenye Ombi';

  @override
  String get providerReturnToRequestHint =>
      'Kamilisha uwashaji wa huduma yako ili kuendelea kutoa ofa.';

  @override
  String get offerGateRegisterTitle => 'Kuwa Mtoa Huduma katika Aina Hii';

  @override
  String get offerGateRegisterMessage =>
      'Bado hujasajili huduma katika aina hii. Sajili huduma yako ili kuanza kujibu maombi yanayolingana.';

  @override
  String get offerGateRegisterCta => 'Jisajili kama Mtoa Huduma';

  @override
  String get offerGateActivateTitle => 'Washa Huduma Zako';

  @override
  String get offerGateActivateMessage =>
      'Huduma yako imesajiliwa, lakini bado haijawashwa. Kamilisha uthibitishaji na usajili unaohitajika ili kuanza kutoa ofa.';

  @override
  String get offerGatePendingTitle => 'Uthibitishaji Unaendelea';

  @override
  String get offerGatePendingMessage =>
      'Nyaraka ulizowasilisha zinakaguliwa. Utaweza kutoa ofa mara tu uthibitishaji utakapoidhinishwa na huduma yako kuwashwa.';

  @override
  String get offerGateExpiredTitle => 'Washa Tena Huduma Zako';

  @override
  String get offerGateExpiredMessage =>
      'Usajili wako umeisha. Huisha mpango wako ili kuendelea kutoa ofa mpya.';

  @override
  String get providerPlanFree => 'Mpango wa Bure';

  @override
  String get providerPlanProvider => 'Mpango wa Mtoa Huduma';

  @override
  String get providerPlanPro => 'Mpango wa Pro';

  @override
  String get providerSafetyTipsDesc =>
      'Jinsi ya kushughulika kwa usalama na wateja';

  @override
  String get providerSafetyReportUser => 'Ripoti mtumiaji';

  @override
  String get providerSafetyReportUserDesc =>
      'Ulaghai, unyanyasaji au maombi yenye shaka';

  @override
  String get providerSafetyReportProblem => 'Ripoti tatizo';

  @override
  String get providerSafetyReportProblemDesc =>
      'Kitu fulani kwenye programu hakifanyi kazi';

  @override
  String get providerSafetyContactSupport => 'Wasiliana na msaada';

  @override
  String get providerSafetyContactSupportDesc =>
      'Pata msaada kutoka kwa timu ya Nipanze';

  @override
  String providerSkippedRolesWithoutProof(String roles) {
    return 'Imeruka $roles kwa sababu uthibitisho unaohitajika haukupakiwa.';
  }

  @override
  String get providerTypeIndividualServicesTitle => 'Huduma unazotoa';

  @override
  String get providerTypeIndividualServicesHint =>
      'Chagua huduma unazowapa wateja.';

  @override
  String get travelNextDetails => 'Endelea: ongeza maelezo';

  @override
  String get travelTourQuestion => 'Unatoa ziara za aina gani?';

  @override
  String get travelAlsoDriveGuests => 'Pia huwaendesha wageni';

  @override
  String get travelVehicleQuestion => 'Gari la aina gani?';

  @override
  String get travelAgentQuestion => 'Unashughulikia nini?';

  @override
  String get travelRelocationQuestion =>
      'Unawasaidia watu kupata kazi nje ya nchi?';

  @override
  String get travelYes => 'Ndiyo';

  @override
  String get travelNoOnlyMoving => 'Hapana, kuhama pekee';

  @override
  String get travelOperationsQuestion => 'Unasimamia nini?';

  @override
  String get travelProofStepTitle => 'Uthibitisho na upatikanaji';

  @override
  String get travelProofSubtitle =>
      'Unaweza kuhifadhi sasa na kupakia baadaye. Jukumu litaonekana baada ya uthibitisho kuidhinishwa.';

  @override
  String get travelYearsExperience => 'Miaka ya uzoefu';

  @override
  String get travelWillingToTravel => 'Uko tayari kusafiri au kuhama?';

  @override
  String get travelStepTwoOfThree => 'HATUA YA 2 KATI YA 3';

  @override
  String get travelStepThreeOfThree => 'HATUA YA 3 KATI YA 3';

  @override
  String get travelNextProofSave => 'Endelea: uthibitisho na uhifadhi';

  @override
  String get travelUnderOne => 'Chini ya 1';

  @override
  String get providerStatusActivated => 'Imewashwa';

  @override
  String providerConfirmActivationTitle(String category) {
    return 'Washa $category';
  }

  @override
  String get providerActionConfirmActivate => 'Thibitisha Kuwasha';

  @override
  String get providerDeletingToday => 'Inafutwa leo';

  @override
  String providerDeletingInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Inafutwa baada ya siku $days',
      one: 'Inafutwa baada ya siku 1',
    );
    return '$_temp0';
  }

  @override
  String get providerActionCancelRemoval => 'Ghairi Ufutaji';

  @override
  String get removeServiceCountdownConfirm =>
      'Hii itasitisha huduma kwa muda na kuanza hesabu ya siku 7 kabla ya kufuta maelezo yake kabisa. Unaweza kughairi ufutaji wakati wowote kabla ya muda kuisha.';

  @override
  String get pricingProviderSubtitle =>
      'Toa ofa kwa watu wanaohitaji huduma zako';

  @override
  String get pricingProviderFeatureOffers =>
      'Toa ofa katika kategoria ulizowasha';

  @override
  String pricingProviderFeatureRequests(int count) {
    return 'Hadi maombi $count yanayoendelea';
  }

  @override
  String pricingProviderFeatureResponses(int count) {
    return 'Hadi majibu $count yanayoendelea';
  }

  @override
  String pricingExactPerDay(String amount) {
    return '$amount kwa siku';
  }

  @override
  String pricingAboutPerDay(String amount) {
    return 'takriban $amount kwa siku';
  }

  @override
  String pricingSavePercent(int percent) {
    return 'Okoa $percent%';
  }

  @override
  String get pricingPopularBadge => 'Maarufu';

  @override
  String get pricingBestValueBadge => 'Thamani bora';

  @override
  String get pricingUnavailable => 'Haipatikani';

  @override
  String get pricingLoading => 'Inapakia…';

  @override
  String categoryActivationStepLabel(int step, int total) {
    return 'HATUA $step KATI YA $total';
  }

  @override
  String get categoryActivationTitle => 'Uthibitishaji wako umekamilika';

  @override
  String get categoryActivationSubtitle =>
      'Taarifa zako zimethibitishwa. Washa kategoria hii ili uanze kupokea fursa zinazokufaa na kutoa ofa.';

  @override
  String get categoryActivationFeeTitle => 'Ada ya kuwasha kategoria';

  @override
  String get categoryActivationOneTimePayment =>
      'Malipo ya mara moja ya kuwasha kategoria';

  @override
  String get categoryActivationCheckApproved => 'Uthibitishaji umeidhinishwa';

  @override
  String get categoryActivationCheckSubmitted =>
      'Uthibitishaji umetumwa na unasubiri ukaguzi';

  @override
  String categoryActivationCheckServices(String services) {
    return 'Huduma zilizochaguliwa: $services';
  }

  @override
  String get categoryActivationCheckConfirmation =>
      'Kategoria itawashwa baada ya uthibitisho wa malipo';

  @override
  String get categoryActivationPayButton => 'Lipa na uwashe kategoria';

  @override
  String get categoryActivationAlreadyActive =>
      'Kategoria hii tayari imelipiwa na kuwashwa kwenye akaunti yako.';

  @override
  String get categoryActivationDoneButton => 'Imekamilika';

  @override
  String get categoryActivationPriceUnavailable =>
      'Bei ya kuwasha kategoria haipatikani kwa soko lako bado.';

  @override
  String get categoryActivationRetry => 'Jaribu tena';

  @override
  String get categoryActivationProcessingStep =>
      'Inathibitisha hali ya malipo…';

  @override
  String categoryActivationSuccessMessage(Object category) {
    return 'Malipo yamerekodiwa kwa $category. Kategoria itawashwa mara tu yatakapothibitishwa.';
  }

  @override
  String get categoryActivationSeparateFromPlans =>
      'Malipo haya ya mara moja ni tofauti na usajili wa Provider Plan na Pro, na yanashughulikia kategoria hii kwenye akaunti yako yote.';

  @override
  String get categoryActivationNotNow => 'Si sasa';

  @override
  String get categoryActivationPendingTitle => 'Uthibitishaji unaendelea';

  @override
  String get categoryActivationPendingSubtitle =>
      'Taarifa zako zimehifadhiwa. Kuwasha kategoria na malipo vitafunguliwa mara tu uthibitishaji wako utakapoidhinishwa.';

  @override
  String get categoryActivationCheckPaymentStatus => 'Angalia hali ya malipo';

  @override
  String get providerFinalSubmittedTitle =>
      'Usajili wa Mtoa Huduma Umewasilishwa';

  @override
  String get providerFinalSubmittedMessage =>
      'Asante kwa kusajili huduma zako kwenye Nipanze. Taarifa zako za mtoa huduma na nyaraka za uthibitishaji zimepokelewa kwa mafanikio.';

  @override
  String get providerFinalPendingStatus => 'Inasubiri Uthibitishaji';

  @override
  String get providerFinalApprovedTitle =>
      'Uthibitishaji wa Mtoa Huduma Umeidhinishwa';

  @override
  String get providerFinalApprovedMessage =>
      'Nyaraka zako za mtoa huduma zimethibitishwa kwa mafanikio. Kamilisha malipo ya kuwezesha kategoria ili uanze kutoa huduma.';

  @override
  String get providerFinalActivatedTitle =>
      'Kategoria Imewezeshwa Kwa Mafanikio!';

  @override
  String get providerFinalActivatedMessage =>
      'Malipo yako yamepokelewa na kategoria yako ya mtoa huduma sasa iko hai. Unaweza kuanza kutoa huduma zako kwenye Nipanze.';

  @override
  String get providerFinalPaidActivatedStatus => 'IMELIPWA NA IMEWEZESHWA';

  @override
  String get providerFinalPaidLabel => 'Imelipwa';

  @override
  String get providerFinalActivatedLabel => 'Imewezeshwa';

  @override
  String get providerFinalReturnToServices =>
      'Rudi kwenye Huduma za Mtoa Huduma';

  @override
  String get providerFinalRefreshStatus => 'Sasisha hali';

  @override
  String get providerFinalPaymentPending => 'Malipo yanasubiri uthibitisho';

  @override
  String get providerFinalPaymentRequired => 'Malipo yanahitajika';

  @override
  String get providerFinalPaymentFailed =>
      'Malipo yameshindikana au yameghairiwa. Uthibitishaji wako bado umeidhinishwa — unaweza kujaribu kulipa tena wakati wowote.';

  @override
  String get providerFinalPendingTitle =>
      'Uthibitishaji wa Mtoa Huduma Unasubiri';

  @override
  String get providerFinalPendingMessage =>
      'Nyaraka zako za mtoa huduma zimewasilishwa na zinakaguliwa. Unaweza kulipa ada ya kuwezesha kategoria zikishaidhinishwa.';

  @override
  String get providerFinalNextStep1 => '1. Tunakagua nyaraka zako';

  @override
  String get providerFinalNextStep2 => '2. Unalipa ada ya kuwezesha';

  @override
  String get providerFinalNextStep3 => '3. Unaanza kutoa huduma';

  @override
  String get providerFinalBackToServices => 'Rudi kwenye Huduma za Mtoa Huduma';

  @override
  String get providerStep4UnderReviewTitle => 'Tunakagua nyaraka zako';

  @override
  String get providerStep4UnderReviewSubtitle =>
      'Hakuna cha kufanya sasa hivi.';

  @override
  String get providerStep4ApprovedTitle => 'Hatua moja imebaki';

  @override
  String get providerStep4ApprovedSubtitle =>
      'Lipa mara moja ili kuwezesha kategoria hii.';

  @override
  String get providerStep4RejectedTitle => 'Nyaraka zako zinahitaji mabadiliko';

  @override
  String providerStep4RejectedSubtitle(String reason) {
    return 'Sababu: $reason';
  }

  @override
  String get providerStep4ActivatedTitle => 'Kategoria imewezeshwa';

  @override
  String providerStep4ActivatedSubtitle(String category) {
    return 'Sasa unaweza kutoa huduma katika $category.';
  }

  @override
  String get providerStep4VerificationLabel => 'Uthibitishaji';

  @override
  String get providerStep4PaymentLabel => 'Malipo';

  @override
  String get providerStep4ActivationLabel => 'Uwezeshaji';

  @override
  String get providerStep4NotApproved => 'Haijaidhinishwa';

  @override
  String get providerStep4PriceAfterApproval =>
      'Bei itaonyeshwa baada ya kuidhinishwa';

  @override
  String get providerStep4AvailableAfterApproval =>
      'Inapatikana baada ya kuidhinishwa';

  @override
  String get providerStep4StartsAfterPayment => 'Inaanza baada ya malipo';

  @override
  String get providerStep4OneTimeSeparate =>
      'Malipo ya mara moja, tofauti na usajili wa Mpango wa Mtoa Huduma na Pro.';

  @override
  String providerStep4PaidAmount(String amount) {
    return 'Imelipwa · $amount';
  }

  @override
  String get providerStep4Paid => 'Imelipwa';

  @override
  String get providerStep4Activated => 'Imewezeshwa';

  @override
  String get providerStep4PayToActivate => 'Lipa ili Kuwezesha';

  @override
  String providerStep4PayAmount(String amount) {
    return 'Lipa $amount';
  }

  @override
  String get providerStep4UpdateDocuments => 'Sasisha Nyaraka';

  @override
  String get pesajetUgandaOnly =>
      'PesaJet Mobile Money kwa sasa inapatikana kwa malipo ya Uganda pekee.';

  @override
  String get pesajetStartFailed =>
      'PesaJet haikuanzisha malipo ya Mobile Money.';

  @override
  String get paymentExpiredRetry =>
      'Ombi la malipo limeisha muda wake. Tafadhali jaribu tena.';

  @override
  String get paymentNotCompletedRetry =>
      'Malipo hayakukamilika. Tafadhali jaribu tena.';

  @override
  String get paymentStatusUnverified =>
      'Hali ya malipo haikuweza kuthibitishwa.';

  @override
  String get paymentApproveOnPhoneProcessing =>
      'Idhinisha ombi la malipo kwenye simu yako. Tunakagua hali yake kwa usalama.';

  @override
  String get paymentPendingTitle => 'Malipo yanasubiri';

  @override
  String get paymentPendingBody =>
      'Idhinisha ombi la Mobile Money kwenye simu yako. Nipanze haitawezesha huduma yako hadi PesaJet ithibitishe malipo.';

  @override
  String get paymentCheckStatus => 'Kagua hali ya malipo';

  @override
  String get paymentContinueInBackground => 'Endelea chinichini';

  @override
  String get paymentCancel => 'Ghairi';

  @override
  String get paymentTryAgain => 'Jaribu tena';
}

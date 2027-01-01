// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Nipanze';

  @override
  String get welcomeTitle => 'Empruntez. Prêtez. Grandissez.';

  @override
  String get welcomeTagline => 'Découvrez les annonces locales';

  @override
  String get welcomeSubtitle =>
      'Votre plateforme de confiance avec des prestataires authentiques.';

  @override
  String get selectLanguage => 'Sélectionnez la langue';

  @override
  String get choosePreferredLanguage => 'Choisissez votre langue préférée';

  @override
  String get continueWithPhone => 'Continuer avec le téléphone';

  @override
  String get continueWithEmail => 'Continuer avec l\'e-mail';

  @override
  String get getStartedTitle => 'Commencez avec Nipanze';

  @override
  String get getStartedSubtitle => 'Choisissez comment vous souhaitez procéder';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get createAccountSubtitle =>
      'Nouveau sur Nipanze ? Inscrivez-vous par téléphone';

  @override
  String get logIn => 'Se connecter';

  @override
  String get logInSubtitle => 'Vous avez déjà un compte ? Connectez-vous';

  @override
  String get welcomeBack => 'Bon retour 👋';

  @override
  String get loginToAccount => 'Connectez-vous à votre compte';

  @override
  String get phone => 'Téléphone';

  @override
  String get email => 'E-mail';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get createPassword => 'Créer un mot de passe';

  @override
  String get rememberMe => 'Se souvenir de moi';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte ?';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get enterPhoneTitle => 'Entrez votre numéro de téléphone';

  @override
  String get enterPhoneSubtitle =>
      'Nous vous enverrons un code de vérification';

  @override
  String get sendCode => 'Envoyer le code de vérification';

  @override
  String get tellUsAboutYou => 'Parlez-nous de vous';

  @override
  String get completeProfileSubtitle =>
      'Créez votre profil et définissez un mot de passe';

  @override
  String get fullName => 'Nom complet';

  @override
  String get finish => 'Terminer';

  @override
  String get termsNotice =>
      'En continuant, vous acceptez nos conditions d\'utilisation et notre politique de confidentialité.';

  @override
  String get phoneSafeTitle => 'Votre numéro est en sécurité avec nous';

  @override
  String get phoneSafeSubtitle =>
      'Nous ne partagerons jamais votre numéro avec quiconque.';

  @override
  String get navMarkets => 'Marchés';

  @override
  String get navWatchlist => 'Favoris';

  @override
  String get navRequest => 'Demander';

  @override
  String get navPositions => 'Activité';

  @override
  String get navAccount => 'Compte';

  @override
  String get marketplaceTitle => 'Nipanze';

  @override
  String listingsLive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count annonces actives',
      one: '$count annonce active',
    );
    return '$_temp0';
  }

  @override
  String get filtered => 'Filtré';

  @override
  String get applyingFilters => 'Application des filtres…';

  @override
  String get noListingsFound => 'Aucune offre trouvée';

  @override
  String get noListingsSubtitle =>
      'Revenez bientôt — de nouvelles offres apparaissent en temps réel.';

  @override
  String get noMatches => 'Aucun résultat';

  @override
  String get noMatchesSubtitle =>
      'Aucune offre ne correspond à vos filtres Pro.\nEssayez de modifier ou d\'effacer les critères.';

  @override
  String get adjustFilters => 'Ajuster les filtres';

  @override
  String get removeFromWatchlist => 'Retirer des favoris';

  @override
  String get saveToWatchlist => 'Ajouter aux favoris';

  @override
  String get months => 'mois';

  @override
  String daysLeft(int count) {
    return '${count}j restants';
  }

  @override
  String hoursLeft(int count) {
    return '${count}h restants';
  }

  @override
  String minutesLeft(int count) {
    return '${count}m restants';
  }

  @override
  String get expired => 'Expiré';

  @override
  String get listingExpiryTitle => 'Expiration de l\'annonce';

  @override
  String get listingExpiryTooltip => 'Afficher le temps restant';

  @override
  String listingRemainingDaysHours(int days, int hours) {
    return '$days jours, $hours heures restantes';
  }

  @override
  String listingRemainingHoursMinutes(int hours, int minutes) {
    return '$hours heures, $minutes minutes restantes';
  }

  @override
  String listingRemainingMinutes(int minutes) {
    return '$minutes minutes restantes';
  }

  @override
  String listingRemainingSeconds(int seconds) {
    return '$seconds secondes restantes';
  }

  @override
  String get openToOffers => 'Ouvert aux offres';

  @override
  String get marketplaceForYou => 'Pour Vous';

  @override
  String get marketplaceAll => 'Tout';

  @override
  String get marketplaceLoan => 'Prêt';

  @override
  String get marketplaceLoans => 'Prêts';

  @override
  String get marketplaceForex => 'Forex';

  @override
  String get marketplaceNeeds => 'Besoins';

  @override
  String get marketplaceNeeded => 'Demandé';

  @override
  String get declareCapabilityToBidTitle =>
      'Service requis pour faire une offre';

  @override
  String get declareCapabilityToBidMessage =>
      'Pour répondre à cette demande, indiquez d’abord que vous proposez des services dans cette catégorie.';

  @override
  String get declareServiceNow => 'Ajouter un service et continuer';

  @override
  String get postServiceAction => 'Proposer un service';

  @override
  String get postServiceSubtitle =>
      'Présentez vos services et trouvez des clients qui en ont besoin';

  @override
  String get viewDetails => 'Voir détails';

  @override
  String get proAdvancedFilters => 'Filtres Pro avancés';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get weekAgo => 'Il y a 1 semaine';

  @override
  String daysAgo(int count) {
    return 'Il y a $count jours';
  }

  @override
  String weeksAgo(int count) {
    return 'Il y a $count semaines';
  }

  @override
  String get watchlistTitle => 'Favoris';

  @override
  String get watchlistSubtitle => 'Annonces que vous suivez';

  @override
  String watchlistSaved(int count) {
    return '$count enregistré(s)';
  }

  @override
  String get watchlistInfoSubscribed =>
      'Gratuit pour tous. Soyez notifié quand les offres changent, les taux s\'améliorent ou une annonce se ferme.';

  @override
  String get watchlistInfoFree =>
      'Gratuit pour tous. Soyez notifié quand les offres changent. Abonnez-vous pour faire des offres.';

  @override
  String get watchlistError => 'Erreur de chargement des favoris';

  @override
  String get watchlistEmpty => 'Aucune annonce enregistrée';

  @override
  String get watchlistEmptySubtitle =>
      'Parcourez le marché et appuyez sur \"Ajouter aux favoris\" sur une annonce.';

  @override
  String get browseMarketplace => 'Parcourir le marché';

  @override
  String get removedFromWatchlist => 'Retiré des favoris';

  @override
  String get undo => 'Annuler';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get myActivityTitle => 'Mon Activité';

  @override
  String get myActivitySubtitle => 'Gérez vos annonces et offres';

  @override
  String myActivityStats(int listings, int offers) {
    return '$listings Annonces · $offers Offres Actives';
  }

  @override
  String get tabMyRequests => 'Mes Demandes';

  @override
  String get tabMyOffers => 'Mes Offres';

  @override
  String get tabDeals => 'Transactions';

  @override
  String get noDealsYet => 'Aucune transaction pour l\'instant';

  @override
  String get noDealsSubtitle =>
      'Lorsqu\'une offre est acceptée par vous ou votre partenaire, vos transactions et contrats actifs apparaîtront ici.';

  @override
  String get noOffersYet => 'Aucune offre pour l\'instant';

  @override
  String get noOffersSubtitle =>
      'Les offres que vous placez sur les annonces apparaîtront ici.';

  @override
  String get browseMarketplaceBtn => 'Parcourir';

  @override
  String get activeOffers => 'Offres Actives';

  @override
  String get matchedAccepted => 'Mises en correspondance / Acceptées';

  @override
  String get history => 'Historique';

  @override
  String get withdrawOffer => 'Retirer l\'offre ?';

  @override
  String withdrawConfirm(int amount) {
    return 'Êtes-vous sûr de retirer votre offre de UGX $amount ?';
  }

  @override
  String get keepOffer => 'Garder l\'offre';

  @override
  String get withdraw => 'Retirer';

  @override
  String get myRequestsTitle => 'Mes Demandes';

  @override
  String sectionActive(int count) {
    return 'Actif · $count';
  }

  @override
  String sectionContracted(int count) {
    return 'Contracté · $count';
  }

  @override
  String sectionClosed(int count) {
    return 'Fermé · $count';
  }

  @override
  String get noRequests => 'Aucune demande pour l\'instant';

  @override
  String get noRequestsSubtitle =>
      'Publiez une demande et recevez des offres de prestataires qui peuvent vous aider.';

  @override
  String get createRequest => 'Créer une demande';

  @override
  String get cancelListing => 'Annuler l\'annonce ?';

  @override
  String cancelListingConfirm(String title) {
    return 'Cela supprimera \"$title\" du marché. Toutes les offres en attente seront rejetées.';
  }

  @override
  String get keepIt => 'Garder';

  @override
  String get cancelListingBtn => 'Annuler l\'annonce';

  @override
  String get contractNotGenerated => 'Contrat pas encore généré.';

  @override
  String get viewOffers => 'Voir les offres';

  @override
  String get viewContract => 'Voir le contrat';

  @override
  String get viewListing => 'Voir l\'annonce';

  @override
  String get offeredAmountLabel => 'Montant proposé';

  @override
  String get statusLabel => 'Statut';

  @override
  String get interestLabel => 'Intérêt';

  @override
  String get lateFeeLabel => 'Frais de retard';

  @override
  String lateFeePerMissedInstallment(String value) {
    return '$value par échéance manquée';
  }

  @override
  String get repaymentLabel => 'Remboursement';

  @override
  String get totalPayableLabel => 'Total à payer';

  @override
  String sentDateLabel(String date) {
    return 'Envoyée le $date';
  }

  @override
  String errorLoadingContract(String error) {
    return 'Erreur lors du chargement du contrat : $error';
  }

  @override
  String listingOfferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'offres',
      one: 'offre',
    );
    return '$count $_temp0';
  }

  @override
  String get accountTitle => 'Compte';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get contactUs => 'Contactez-nous';

  @override
  String get community => 'Communauté';

  @override
  String get legal => 'Légal';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get signOutConfirm => 'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get profileUpdated => 'Profil mis à jour.';

  @override
  String get profileSaved => 'Profil enregistré.';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get profileVerificationTitle => 'Profil et vérification';

  @override
  String get changeProfilePicture => 'Changer la photo de profil';

  @override
  String get phoneNumberLabel => 'Numéro de téléphone';

  @override
  String selectRegionLabel(String label) {
    return 'Sélectionner $label';
  }

  @override
  String get incomeTypeLabel => 'Type de revenu';

  @override
  String get selectIncomeType => 'Sélectionner le type de revenu';

  @override
  String get employerBusinessOptionalLabel =>
      'Employeur / nom de l\'entreprise (facultatif)';

  @override
  String monthlyIncomeWithCurrency(String currency) {
    return 'Revenu mensuel ($currency)';
  }

  @override
  String get bankProfessionalTagLabel => 'Banque & badge professionnel';

  @override
  String get preferredDepositBankLabel =>
      'Banque préférée ou de dépôt (facultatif)';

  @override
  String get preferredDepositBankHint =>
      'ex. Equity Bank, Bank of Kigali, Stanbic, KCB';

  @override
  String get accountRepresentsLabel => 'Le compte représente';

  @override
  String get individualPersonalAccountLabel => 'Personne / compte personnel';

  @override
  String get bankLabel => 'Banque';

  @override
  String get forexExchangeCompanyLabel => 'Société de change';

  @override
  String get saccoLabel => 'SACCO';

  @override
  String get companyLabel => 'Société';

  @override
  String get bankLoanAgentLabel => 'Je suis agent de crédit bancaire';

  @override
  String get bankLoanAgentSubtitle =>
      'Affiche un badge d\'agent bancaire aux utilisateurs Pro recherchant des prêts bancaires.';

  @override
  String get showProfessionalTagLabel => 'Afficher mon badge professionnel';

  @override
  String get showProfessionalTagSubtitle =>
      'Désactivez pour masquer les labels banque, société forex, SACCO ou agent sur les offres.';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get enterFullName => 'Entrez votre nom complet';

  @override
  String avatarUploadFailed(String error) {
    return 'Échec du téléversement de l\'avatar : $error';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'Impossible de sélectionner l\'image : $error';
  }

  @override
  String get choosePhoto => 'Choisir une photo';

  @override
  String get selectPhotoSource =>
      'Sélectionnez l\'emplacement de votre photo de profil';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get useCamera => 'Utiliser votre appareil photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get pickExistingPhoto => 'Choisir une photo existante';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get removePhotoSubtitle => 'Supprimer la photo de profil actuelle';

  @override
  String get identityVerification => 'Vérification d\'identité';

  @override
  String get security => 'Sécurité';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Tout marquer comme lu';

  @override
  String get noNotificationsYet => 'Aucune notification pour le moment';

  @override
  String get noNotificationsSubtitle =>
      'Vous serez averti ici lorsque des offres arrivent, que les taux changent ou que les contrats sont prêts.';

  @override
  String get todayLabel => 'AUJOURD\'HUI';

  @override
  String get yesterdayLabel => 'HIER';

  @override
  String get earlierLabel => 'PLUS TÔT';

  @override
  String get tapToView => 'Appuyer pour voir';

  @override
  String get justNow => 'à l\'instant';

  @override
  String get statListings => 'Actives';

  @override
  String get statListingsSubtitle => 'Prêts et besoins';

  @override
  String get statOffers => 'Offres';

  @override
  String get statOffersSubtitle => 'Offres soumises';

  @override
  String get statMatches => 'Correspondances';

  @override
  String get statMatchesSubtitle => 'Correspondances réussies';

  @override
  String get trustReputation => 'Confiance & Réputation';

  @override
  String get subscription => 'Abonnement';

  @override
  String get upgradeToPro => 'Passer à Pro';

  @override
  String get viewPlansUpgrade => 'Voir les plans & passer';

  @override
  String get adminDashboard => 'Tableau de bord Admin';

  @override
  String memberSince(String date) {
    return 'Membre depuis $date';
  }

  @override
  String get verified => 'Vérifié';

  @override
  String get districtNotSet => 'District non défini';

  @override
  String get nipanzeDisclaimer =>
      'Nipanze est une plateforme de mise en relation non-dépositaire. Nous ne détenons, déplaçons ni réglons pas les fonds. Toutes les transactions se font directement entre participants.';

  @override
  String get lenderRequired => 'L’abonnement Provider est requis';

  @override
  String get lenderRequiredSubtitle =>
      'La publication d’offres est incluse dans l’abonnement Provider (également inclus dans Pro). Passez à l’offre supérieure pour publier des offres.';

  @override
  String get lenderTier => 'Abonnement Provider';

  @override
  String get lenderTierDesc =>
      'Pour quiconque est prêt à faire des offres structurées et à générer des rendements sur Nipanze.';

  @override
  String get everythingInFree => 'Tout ce qui est dans Gratuit';

  @override
  String get lenderFeature1 =>
      'Faire des offres avec des conditions complètes (taux, frais, calendrier)';

  @override
  String get lenderFeature2 =>
      'Voir les détails des offres auxquelles vous participez';

  @override
  String get chooseLender => 'S’abonner à Provider';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get paymentSecurityDisclaimer =>
      'Nipanze ne détient et ne déplace pas de fonds. Les changements d\'abonnement sont confirmés via un flux de paiement sécurisé.';

  @override
  String get proRequired => 'Abonnement Pro requis';

  @override
  String get proRequiredSubtitle =>
      'Les fonctionnalités avancées comme la proposition de conditions personnalisées et les filtres avancés sont réservées aux abonnés Pro.';

  @override
  String get proTier => 'Abonnement Pro';

  @override
  String get proTierDesc =>
      'Visibilité prioritaire, meilleures correspondances et performances renforcées.';

  @override
  String get everythingInLender => 'Tout ce qui est inclus dans Provider';

  @override
  String get proFeature1 =>
      'Suggérer des taux, pénalités de retard et conditions de remboursement';

  @override
  String get proFeature2 => 'Filtres avancés (revenu, emploi, vérifié)';

  @override
  String get proFeature3 =>
      'Badge vérifié, score de fiabilité et visibilité prioritaire';

  @override
  String get choosePro => 'S’abonner à Pro';

  @override
  String get plansAndPricing => 'Plans et tarifs';

  @override
  String get chooseAccessTitle => 'Choisissez l\'accès dont vous avez besoin';

  @override
  String chooseAccessSubtitle(String flag, String country) {
    return 'Un seul compte peut publier des demandes et faire des offres. Les prix correspondent à votre région ($flag $country).';
  }

  @override
  String get perMonth => 'mois';

  @override
  String get freePlanSubtitle =>
      'Parcourir, suivre les annonces, publier des demandes de base et accepter des offres.';

  @override
  String get freeFeature1 => 'Parcourir le marché';

  @override
  String get freeFeature2 => 'Publier des demandes de prêt de base';

  @override
  String get freeFeature3 => 'Accepter les offres reçues';

  @override
  String get currentPlan => 'Plan actuel';

  @override
  String get useFree => 'Utiliser Gratuit';

  @override
  String choosePlan(String plan) {
    return 'Choisir $plan';
  }

  @override
  String planSelectedMessage(String plan) {
    return '$plan sélectionné. L\'activation du paiement sécurisé sera bientôt disponible.';
  }

  @override
  String get unlockDealTitle => 'Débloquer la transaction';

  @override
  String get unlockDealAndContact => 'Débloquer transaction & contact';

  @override
  String get dealAgreementLocked => 'Accord de transaction verrouillé';

  @override
  String get dealAgreementLockedSubtitle =>
      'Le demandeur et le prestataire ont tous deux confirmé la transaction. Vous pouvez maintenant débloquer les coordonnées pour vous connecter directement.';

  @override
  String includedInPlan(String plan) {
    return 'Inclus dans votre plan $plan';
  }

  @override
  String get unlimitedUnlocksSubtitle =>
      'Déblocages de contact illimités sans frais supplémentaires.';

  @override
  String welcomeGiftUnlocks(int count) {
    return '🎁 Cadeau de bienvenue — $count déblocage(s) gratuit(s) restant(s)';
  }

  @override
  String get welcomeGiftSubtitle =>
      'Cette transaction utilise l\'un de vos déblocages gratuits. Les déblocages supplémentaires coûtent UGX 5 000.';

  @override
  String get unlockFeeApplies => 'Frais de déblocage de UGX 5 000 appliqués';

  @override
  String get unlockFeeAppliesSubtitle =>
      'Votre déblocage de bienvenue a été utilisé. Passez à Provider ou Pro pour des déblocages gratuits illimités.';

  @override
  String get whatHappensNext => 'Que se passe-t-il ensuite';

  @override
  String get step1Title => 'Coordonnées révélées';

  @override
  String get step1Desc =>
      'Le nom légal, le téléphone et l\'e-mail des deux parties seront partagés.';

  @override
  String get step2Title => 'Connexion directe';

  @override
  String get step2Desc =>
      'Vous pouvez maintenant contacter votre partenaire en dehors de la plateforme Nipanze.';

  @override
  String get step3Title => 'Finaliser la transaction';

  @override
  String get step3Desc =>
      'Finalisez le contrat de prêt et échangez les fonds directement.';

  @override
  String get disclaimerNonCustodial =>
      'Nipanze ne détient ni ne déplace aucun fond. Vous et votre partenaire êtes seuls responsables de toutes les transactions financières et de la résolution des litiges.';

  @override
  String get payToUnlock => 'Payer UGX 5 000 pour débloquer';

  @override
  String get unlockWithFreeCredit => 'Débloquer avec crédit gratuit';

  @override
  String get unlockContactDetails => 'Débloquer les coordonnées';

  @override
  String get upgradeForUnlimited =>
      'Passer au niveau supérieur pour des déblocages illimités';

  @override
  String get contactDetailsRevealed => 'Coordonnées révélées';

  @override
  String get connectionSuccessful =>
      'Connexion réussie. Voici les coordonnées :';

  @override
  String get borrower => 'Emprunteur';

  @override
  String get lender => 'Prestataire';

  @override
  String get directContactNotice =>
      'Vous pouvez maintenant contacter votre partenaire directement pour effectuer la transaction en dehors de la plateforme Nipanze.';

  @override
  String get done => 'Terminé';

  @override
  String planTitle(String plan) {
    return 'Plan $plan';
  }

  @override
  String get nonCustodialAccess => 'Accès non-dépositaire';

  @override
  String get howTrustWorks => 'Comment fonctionne la confiance';

  @override
  String get trustExplanation =>
      'Les signaux de confiance reflètent uniquement l\'activité réalisée via Nipanze. Ils n\'évaluent ni n\'impliquent le comportement de remboursement hors plateforme.';

  @override
  String get trustScore => 'Score de confiance';

  @override
  String get trustScoreNew => 'Nouveau';

  @override
  String get completeDealsToBuild =>
      'Complétez des transactions pour augmenter votre score';

  @override
  String get noReviewsYet => 'Pas encore d\'avis';

  @override
  String successfulDeals(int count) {
    return '$count transactions réussies';
  }

  @override
  String get repeatParticipant => 'Participant régulier';

  @override
  String get notRepeatYet => 'Pas encore régulier';

  @override
  String get phoneVerified => 'Téléphone vérifié';

  @override
  String get phoneNotVerified => 'Téléphone non vérifié';

  @override
  String get publicTrustSignals =>
      'Les signaux publics de confiance reposent uniquement sur l\'activité effectuée via Nipanze.';

  @override
  String get advancedFilters => 'Filtres avancés';

  @override
  String get advancedFiltersBadge => 'Pro · Affiner le flux du marché';

  @override
  String get filterReset => 'Réinitialiser';

  @override
  String get filterClear => 'Effacer';

  @override
  String get filterApply => 'Appliquer les filtres';

  @override
  String get filterDone => 'Terminé';

  @override
  String get filterEmploymentType => 'Type d\'emploi';

  @override
  String get filterEmploymentSubtitle =>
      'Filtrer par l\'emploi déclaré de l\'emprunteur';

  @override
  String get filterIncomeRange => 'Tranche de revenu mensuel';

  @override
  String get filterIncomeSubtitle =>
      'Tranches approximatives — le revenu exact n\'est jamais affiché';

  @override
  String get filterQualitySignals => 'Signaux de qualité de l\'annonce';

  @override
  String get filterHasSuggestedTerms => 'Conditions suggérées';

  @override
  String get filterHasSuggestedTermsSubtitle =>
      'Uniquement les annonces Pro avec un taux d\'intérêts fixé, des pénalités de retard et un échéancier de remboursement';

  @override
  String get filterVerifiedBorrower => 'Emprunteur vérifié';

  @override
  String get filterVerifiedBorrowerSubtitle =>
      'Uniquement les demandes des titulaires de comptes approuvés KYC';

  @override
  String get filterPrivacyNote =>
      'Les noms d\'employeurs et le revenu exact ne sont jamais affichés. Les tranches de revenu et les catégories d\'emploi sont les seuls signaux disponibles, par conception.';

  @override
  String get empGovEmployee => 'Employé gouvernemental';

  @override
  String get empEmployedPrivate => 'Employé (privé)';

  @override
  String get empSelfEmployed => 'Indépendant';

  @override
  String get empSmallBusinessOwner => 'Propriétaire de petite entreprise';

  @override
  String get empBusinessOwner => 'Chef d\'entreprise';

  @override
  String get empStudent => 'Étudiant';

  @override
  String get empOther => 'Autre';

  @override
  String get incomeUnder2m => 'Moins de 2M UGX / mois';

  @override
  String get income2m5m => '2M – 5M UGX / mois';

  @override
  String get income5m10m => '5M – 10M UGX / mois';

  @override
  String get incomeOver10m => 'Plus de 10M UGX / mois';

  @override
  String get iHold => 'J\'ai';

  @override
  String get rate => 'Taux';

  @override
  String get iNeed => 'J\'ai besoin de';

  @override
  String get marketRate => 'Taux du marché';

  @override
  String get stepIncomeRepayment => 'Revenu et remboursement';

  @override
  String get stepReviewPublish => 'Vérifier et publier';

  @override
  String get requestALoan => 'Demander un prêt';

  @override
  String stepCounter(int current, int total, String subtitle) {
    return 'Étape $current sur $total · $subtitle';
  }

  @override
  String get subtitleLoanDetails => 'détails du prêt';

  @override
  String get subtitleRepaymentContext => 'contexte de remboursement';

  @override
  String get subtitleReview => 'vérification';

  @override
  String get panelTheBasics => 'Les bases';

  @override
  String get panelTheNumbers => 'Les chiffres';

  @override
  String get panelLocationDetails => 'Lieu et détails';

  @override
  String get panelRepaymentSource => 'Source de remboursement';

  @override
  String get panelAbilityToRepay => 'Capacité de remboursement';

  @override
  String get panelPreferredTerms => 'Conditions préférées';

  @override
  String get requestTitleLabel => 'Titre de la demande';

  @override
  String get requestTitleHint =>
      'ex. Camionnette de livraison pour trajet Kampala';

  @override
  String get purposeLabel => 'Motif';

  @override
  String get selectPurposeHint => 'Sélectionner le motif';

  @override
  String get describePurposeLabel => 'Décrivez votre motif';

  @override
  String amountLabelWithCurrency(String currency) {
    return 'Montant ($currency)';
  }

  @override
  String get amountHintLoan => '7 000 000';

  @override
  String get durationLabel => 'Durée';

  @override
  String get durationHintMonths => '6 mois';

  @override
  String get descriptionOptionalLabel => 'Description (optionnel)';

  @override
  String get descriptionOptionalHint =>
      'Ajoutez tout contexte utile pour les prestataires';

  @override
  String get incomeSourceLabel => 'Source de revenu';

  @override
  String get incomeSourceHint =>
      'ex. Salaire, commerce, agriculture, activité secondaire';

  @override
  String get preferredRepaymentPlanLabel => 'Plan de remboursement préféré';

  @override
  String get selectRepaymentPlanHint => 'Sélectionner le plan de remboursement';

  @override
  String repaymentAmountPerPeriodLabel(String currency) {
    return 'Montant de remboursement par période ($currency)';
  }

  @override
  String get repaymentAmountHint => 'ex. 250 000';

  @override
  String get repaymentTimelineLabel => 'Calendrier et horaire de remboursement';

  @override
  String get repaymentTimelineHint =>
      'ex. Payé le 5 de chaque mois avant 17h00 pendant 8 mois';

  @override
  String get dueDayLabel => 'Jour / fréquence d\'échéance';

  @override
  String get dueDayHint =>
      'Sélectionner le jour d\'échéance (ex. 5 de chaque mois)';

  @override
  String get dueCutoffTimeLabel =>
      'Heure limite d\'échéance (pour frais de retard)';

  @override
  String get dueCutoffTimeHint => 'Sélectionner l\'heure limite (ex. 17h00)';

  @override
  String get timelineHelperText =>
      'Jour et heure exacts utilisés pour le calcul des frais de retard';

  @override
  String get suggestedInterestRateLabel => 'Taux d\'intérêt suggéré (%)';

  @override
  String get suggestedLateFeeLabel => 'Frais de retard suggérés (%)';

  @override
  String get suggestedRepaymentScheduleLabel => 'Échéancier suggéré';

  @override
  String suggestedInstallmentAmountLabel(String currency) {
    return 'Montant de versement suggéré ($currency)';
  }

  @override
  String get validationTitleRequired => 'Entrez un titre';

  @override
  String get validationTitleMinLength => 'Utilisez au moins 4 caractères';

  @override
  String get validationPurposeRequired => 'Sélectionnez un motif';

  @override
  String get validationPurposeContinue =>
      'Sélectionnez un motif pour continuer.';

  @override
  String get validationAmountRequired => 'Entrez un montant';

  @override
  String get validationValidNumber => 'Entrez un nombre valide';

  @override
  String validationMinAmount(String currency, String min) {
    return 'Minimum $currency $min';
  }

  @override
  String validationMaxAmount(String currency, String max) {
    return 'Maximum $currency $max';
  }

  @override
  String get validationDurationRequired => 'Entrez la durée';

  @override
  String get validationDurationRange => '1 à 60 mois';

  @override
  String get validationIncomeSourceRequired =>
      'Entrez votre source de remboursement';

  @override
  String get validationIncomeSourceDetail => 'Ajoutez un peu plus de détails';

  @override
  String get validationRepaymentPlanRequired =>
      'Sélectionnez un plan de remboursement';

  @override
  String get validationRepaymentPlanContinue =>
      'Sélectionnez un plan de remboursement pour continuer.';

  @override
  String get validationRepaymentAmountRequired =>
      'Entrez le montant du remboursement';

  @override
  String get validationRepaymentAmountValid => 'Entrez un montant valide';

  @override
  String get validationRepaymentTimelineRequired =>
      'Entrez le calendrier de remboursement';

  @override
  String get validationRepaymentTimelineDetail =>
      'Ajoutez un calendrier plus clair';

  @override
  String get validationPercentRange => 'Utilisez 0 à 100';

  @override
  String get btnContinue => 'Continuer';

  @override
  String get btnPublishToMarketplace => 'Publier sur le marché';

  @override
  String get btnBack => 'Retour';

  @override
  String get reviewYourRequest => 'Vérifiez votre demande';

  @override
  String get reviewConfirmDetails =>
      'Confirmez les détails avant de publier sur le marché.';

  @override
  String get reviewTitle => 'Titre';

  @override
  String get reviewAmount => 'Montant';

  @override
  String get reviewDuration => 'Durée';

  @override
  String get reviewPurpose => 'Motif';

  @override
  String get reviewIncomeSource => 'Source de revenu';

  @override
  String get reviewPreferredRepaymentPlan => 'Plan de remboursement préféré';

  @override
  String get reviewRepaymentAmount => 'Montant de remboursement';

  @override
  String get reviewRepaymentTimeline => 'Calendrier de remboursement';

  @override
  String get reviewDescription => 'Description';

  @override
  String get reviewLockedTerms => 'Conditions préférées verrouillées';

  @override
  String get reviewPerPeriod => 'par période';

  @override
  String get reviewContactPrivacyNotice =>
      'Vos coordonnées restent masquées jusqu\'à ce qu\'une offre soit acceptée et le déverrouillage terminé.';

  @override
  String get requestSubmittedTitle => 'Demande soumise';

  @override
  String get requestSubmittedContent =>
      'Votre demande de prêt est maintenant en ligne sur le marché. Les prestataires peuvent l\'examiner et faire des offres.';

  @override
  String get couldNotPublishRequest =>
      'Impossible de publier cette demande. Réessayez.';

  @override
  String get kycGateListing =>
      'Complétez la vérification KYC avant de publier une demande.';

  @override
  String get notAllowedListing =>
      'Votre compte n\'est pas autorisé à publier une demande.';

  @override
  String infoBannerText(String currency, String min, String max) {
    return '$currency $min-$max · Jusqu\'à 60 mois · conditions verrouillées à la publication';
  }

  @override
  String get termsLockedNotice =>
      'Verrouillé lors de la publication de la demande.';

  @override
  String get upgradeToProForTerms =>
      'Passez à Pro pour suggérer le taux d\'intérêt, les frais de retard et le calendrier.';

  @override
  String get purposeAgri => 'Équipement agricole';

  @override
  String get purposeBusiness => 'Extension d\'entreprise';

  @override
  String get purposeEdu => 'Éducation / Frais scolaires';

  @override
  String get purposeMedical => 'Urgence médicale';

  @override
  String get purposeFarming => 'Serre / Agriculture';

  @override
  String get purposeHome => 'Rénovation domiciliaire';

  @override
  String get purposeStock => 'Inventaire / Stock';

  @override
  String get purposeLand => 'Achat de terrain';

  @override
  String get purposeLivestock => 'Élevage';

  @override
  String get purposeEnergy => 'Solaire / Énergie';

  @override
  String get purposeVehicle => 'Transport / Véhicule';

  @override
  String get purposeWater => 'Eau et assainissement';

  @override
  String get purposeWedding => 'Mariage / Événement';

  @override
  String get purposeOther => 'Autre';

  @override
  String get planMonthly => 'Mensuel';

  @override
  String get planWeekly => 'Hebdomadaire';

  @override
  String get planOneTime => 'Paiement unique';

  @override
  String get createForexRequestTitle => 'Créer une demande de change';

  @override
  String get forexCurrencyHeld => 'Devise possédée';

  @override
  String get forexCurrencyNeeded => 'Devise recherchée';

  @override
  String get forexAmountToExchange => 'Montant à échanger';

  @override
  String get forexAmountHint => 'ex. 100';

  @override
  String get forexPreferredRate => 'Taux de change préféré';

  @override
  String get forexRateHint => 'ex. 3700';

  @override
  String get forexSettlementPreference => 'Préférence de règlement';

  @override
  String get selectSettlementHint => 'Sélectionner le règlement';

  @override
  String get forexPublishBtn => 'Publier la demande de change';

  @override
  String get kycGateForex =>
      'Complétez la vérification KYC avant de publier une demande de change.';

  @override
  String get couldNotPublishForex =>
      'Impossible de publier cette demande de change.';

  @override
  String get forexSettlementInPerson => 'En personne';

  @override
  String get forexSettlementMobileMoney => 'Mobile Money';

  @override
  String get forexSettlementBankTransfer => 'Virement bancaire';

  @override
  String get forexSettlementOther => 'Autre';

  @override
  String get forexRequestTitle => 'Détails du forex';

  @override
  String get myForexRequestsTitle => 'Mes demandes de change';

  @override
  String get noForexRequestsYet => 'Aucune demande de change pour le moment.';

  @override
  String get listingDetailTitle => 'Détail de l\'annonce';

  @override
  String get needDetailTitle => 'Détails du besoin';

  @override
  String get termLabel => 'Durée';

  @override
  String get loanTypeLabel => 'Type de prêt';

  @override
  String get aboutRequest => 'POURQUOI L\'EMPRUNTEUR EN A BESOIN';

  @override
  String get loanInstallmentLabel => 'Échéance';

  @override
  String get loanInterestLabel => 'Intérêt';

  @override
  String get loanMonthlyFrequency => 'chaque mois';

  @override
  String get loanWeeklyFrequency => 'chaque semaine';

  @override
  String get loanOneTimeFrequency => 'une fois';

  @override
  String get notSpecified => 'Non précisé';

  @override
  String get verifiedRequester => 'Demandeur vérifié';

  @override
  String get timelineLabel => 'Échéance';

  @override
  String get trustLabel => 'Confiance';

  @override
  String get categoryDetailsLabel => 'DÉTAILS DE LA CATÉGORIE';

  @override
  String get aboutNeedLabel => 'À PROPOS DU BESOIN';

  @override
  String get forexHoldLabel => 'Je détiens';

  @override
  String get forexNeedLabel => 'Je recherche';

  @override
  String get nearbyLabel => 'À proximité';

  @override
  String get flexibleLabel => 'Flexible';

  @override
  String offersCount(int count) {
    return '$count offres';
  }

  @override
  String get offersLabel => 'OFFRES';

  @override
  String get loanRequestTitle => 'Demande de prêt';

  @override
  String get makeAnOffer => 'Faire une offre';

  @override
  String get makeAnOfferToUnlock =>
      'Faire une offre pour accéder aux détails complets';

  @override
  String get onlyYourOfferVisible =>
      'Seule votre offre est visible ici. Le carnet complet des offres est visible par l\'emprunteur.';

  @override
  String get securedCollateralLabel => 'Garanti';

  @override
  String get noCollateralLabel => 'Sans garantie';

  @override
  String get hasCollateralLabel => 'Avec garantie';

  @override
  String get collateralLabel => 'Garantie';

  @override
  String get collateralPromptText =>
      'Choisissez si cette demande est garantie par un bien.';

  @override
  String get collateralDetailsLabel => 'Détails de la garantie';

  @override
  String get collateralDetailsHint =>
      'ex. titre de propriété, voiture, électronique, équipement';

  @override
  String get collateralAssetRequired => 'Décrivez le bien de garantie';

  @override
  String get collateralAssetDetailShort => 'Ajoutez un peu plus de détails';

  @override
  String collateralValueLabel(String currency) {
    return 'Valeur estimée ($currency)';
  }

  @override
  String get estimatedValueLabel => 'Valeur estimée';

  @override
  String get locationLabel => 'Lieu';

  @override
  String get offerSubmittedReviewNotice =>
      'Offre envoyée. Vous pouvez la consulter ci-dessus.';

  @override
  String offerCountdownLabel(String time) {
    return '$time restantes';
  }

  @override
  String get expiredLabel => 'Expiré';

  @override
  String get offerSentSuccessfully => 'Offre envoyée avec succès.';

  @override
  String get interestRateLabel => 'Taux d\'intérêt (%)';

  @override
  String get latePaymentFeeLabel => 'Frais de retard (%)';

  @override
  String get repaymentScheduleLabel => 'Calendrier de remboursement';

  @override
  String get monthly => 'Mensuel';

  @override
  String get weekly => 'Hebdomadaire';

  @override
  String get daily => 'Quotidien';

  @override
  String get oneTimePayment => 'Paiement unique';

  @override
  String installmentAmountLabel(String currency) {
    return 'Montant de l\'échéance ($currency)';
  }

  @override
  String get additionalExpectationsLabel => 'Attentes supplémentaires';

  @override
  String get optionalBorrowerNotesHint =>
      'Notes facultatives pour l\'emprunteur';

  @override
  String get sendOffer => 'Envoyer l\'offre';

  @override
  String get couldNotSendOffer => 'Impossible d\'envoyer l\'offre.';

  @override
  String get rateOfferedLabel => 'Taux proposé';

  @override
  String get amountAvailableLabel => 'Montant disponible';

  @override
  String get forexAmountToServe => 'Montant à servir';

  @override
  String get forexServesLabel => 'Servir';

  @override
  String get amountToExchangeOut => 'Montant à échanger';

  @override
  String get settlementTermsLabel => 'Conditions de règlement';

  @override
  String get activeListingLabel => 'Annonce active';

  @override
  String get fundedLabel => 'Financé';

  @override
  String userVerificationStatus(String status) {
    return 'Statut de vérification utilisateur : $status';
  }

  @override
  String interestPercent(String value) {
    return '$value% d\'intérêt';
  }

  @override
  String get proposedRepaymentPlanLabel => 'Plan de remboursement proposé';

  @override
  String get yourOfferLabel => 'Votre offre';

  @override
  String lenderNumberLabel(int number) {
    return 'Prestataire n° $number';
  }

  @override
  String lenderTextLabel(String id) {
    return 'Prestataire n° $id';
  }

  @override
  String get fullOfferLabel => 'Offre complète';

  @override
  String partialOfferLabel(int coverage) {
    return 'Partielle · $coverage%';
  }

  @override
  String vsAskLabel(String value) {
    return '$value vs demandé';
  }

  @override
  String get lenderNotesLabel => 'Notes du prestataire';

  @override
  String get acceptOfferLabel => 'Accepter l\'offre';

  @override
  String get fullCoverageOfferLabel => 'Offre de couverture complète';

  @override
  String partialCoverageLabel(int coverage) {
    return 'Couverture partielle · $coverage%';
  }

  @override
  String totalPayablePaymentsLabel(int periods) {
    return 'Total à payer ($periods paiements)';
  }

  @override
  String borrowingCostLabel(String amount) {
    return 'Coût d\'emprunt : $amount';
  }

  @override
  String get mobileMoneyCheckoutTitle => 'Finalisez votre paiement';

  @override
  String get orderSummary => 'Résumé de la commande';

  @override
  String get paymentMethod => 'Mode de paiement';

  @override
  String get mobileMoney => 'Mobile Money';

  @override
  String get creditOrDebitCard => 'Carte bancaire';

  @override
  String get phoneOrAccount => 'N° de téléphone / compte';

  @override
  String get enterMobileNumber => 'Entrez le numéro Mobile Money';

  @override
  String payAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String get processingPayment => 'Traitement du paiement…';

  @override
  String get paymentSuccessful => 'Paiement réussi !';

  @override
  String subscriptionActivated(Object plan) {
    return 'Votre abonnement $plan est maintenant actif.';
  }

  @override
  String get paymentFailed => 'Le paiement a échoué. Veuillez réessayer.';

  @override
  String get paymentStep1 => 'Détails';

  @override
  String get paymentStep2 => 'Traitement';

  @override
  String get paymentStep3 => 'Terminé';

  @override
  String get paymentProcessingStep1 => 'Initialisation du paiement…';

  @override
  String get paymentProcessingStep2 => 'Vérification du paiement…';

  @override
  String get paymentProcessingStep3 => 'Activation de l\'abonnement…';

  @override
  String transactionRef(String ref) {
    return 'Réf. : $ref';
  }

  @override
  String enterMobileNumberForProvider(String provider) {
    return 'Numéro de téléphone $provider';
  }

  @override
  String mobileMoneyPromptHint(String provider) {
    return 'Vous recevrez une invite $provider sur votre téléphone pour valider le paiement.';
  }

  @override
  String get prefilledFromAccount => 'Pré-rempli depuis votre compte';

  @override
  String get editPhoneNumber => 'Modifier';

  @override
  String get lockPhoneNumber => 'Verrouiller';

  @override
  String get liveCalcTitle => 'Détail du remboursement';

  @override
  String get liveCalcLoanAmount => 'Montant du prêt';

  @override
  String get liveCalcPlan => 'Plan de remboursement';

  @override
  String get liveCalcDuration => 'Durée';

  @override
  String get liveCalcInstallment => 'Versement par période';

  @override
  String get liveCalcTotalPayments => 'Nombre total de paiements';

  @override
  String get liveCalcTotalPayback => 'Total à rembourser';

  @override
  String get liveCalcBorrowingCost => 'Coût total des intérêts';

  @override
  String get totalAmountPayableLabel => 'Montant total à payer';

  @override
  String get totalInterestLabel => 'Total des intérêts';

  @override
  String get liveCalcNoData =>
      'Remplissez les champs ci-dessus pour voir votre plan de remboursement.';

  @override
  String get freeTermsBanner =>
      'Laissez vide — les prestataires proposeront leurs propres conditions. Passez à Pro pour suggérer des taux.';

  @override
  String get offerReadOnlyNotice =>
      'Consultez les conditions proposées par le prestataire ci-dessous. Acceptez ou attendez une meilleure offre.';

  @override
  String get sponsoredLabel => 'Sponsorisé';

  @override
  String get borrowerTermsMissing => '—';

  @override
  String get repaymentCalcFormula =>
      'versement × nombre de paiements = total à rembourser';

  @override
  String liveCalcWeeklyNote(int months, int count) {
    return 'Plan hebdomadaire : $months mois × 4 = $count paiements';
  }

  @override
  String liveCalcMonthlyNote(int count) {
    return '$count paiements mensuels';
  }

  @override
  String get liveCalcOneTimeNote => '1 paiement unique';

  @override
  String get kycGateTitle => 'Vérifiez d\'abord votre identité';

  @override
  String get kycGateBody =>
      'Pour publier des demandes de prêt ou de devises et vous connecter avec des prestataires, vous devez effectuer une vérification d\'identité. Cela ne prend que quelques minutes.';

  @override
  String get kycGatePendingTitle => 'Vérification en cours d\'examen';

  @override
  String get kycGatePendingBody =>
      'Vos documents d\'identité sont en cours d\'examen. Vous serez notifié dès la validation de votre compte.';

  @override
  String get kycGateRejectedTitle => 'Vérification rejetée';

  @override
  String get kycGateRejectedBody =>
      'Votre dossier KYC n\'a pas été approuvé. Veuillez soumettre à nouveau des documents valides.';

  @override
  String get kycGateExpiredTitle => 'Vérification expirée';

  @override
  String get kycGateExpiredBody =>
      'Votre vérification KYC a expiré. Veuillez soumettre à nouveau pour continuer à publier des demandes.';

  @override
  String get kycStep1 =>
      'Soumettez votre carte nationale d\'identité ou passeport';

  @override
  String get kycStep2 => 'Attendez la validation (généralement sous 24 heures)';

  @override
  String get kycStep3 => 'Publiez vos demandes une fois approuvé';

  @override
  String get kycGateCta => 'Commencer la vérification';

  @override
  String get kycGateResubmitCta => 'Re-soumettre la vérification';

  @override
  String get kycPageTitle => 'Vérification d\'identité';

  @override
  String get kycStatusApproved => 'KYC approuvé';

  @override
  String get kycStatusApprovedDesc =>
      'Identité vérifiée. Vous pouvez maintenant créer des annonces.';

  @override
  String get kycStatusPending => 'En cours d\'examen';

  @override
  String get kycStatusPendingDesc =>
      'Documents soumis. Examen administrateur en cours.';

  @override
  String get kycStatusRejected => 'Rejeté';

  @override
  String get kycStatusRejectedDesc =>
      'Soumission rejetée. Veuillez re-téléverser et resoumettre.';

  @override
  String get kycStatusExpired => 'Expiré';

  @override
  String get kycStatusExpiredDesc =>
      'Votre KYC a expiré. Veuillez vous re-vérifier.';

  @override
  String get providerVerificationRequiredTitle =>
      'Vérification du prestataire requise';

  @override
  String get providerVerificationRequiredDesc =>
      'Effectuez la vérification du prestataire avant de proposer des services dans cette catégorie.';

  @override
  String get identityVerificationRequiredTitle => 'Protégeons Nipanze';

  @override
  String get identityVerificationRequiredDesc =>
      'Vérifiez votre identité avant de publier ou de proposer des services sur Nipanze.';

  @override
  String get startProviderVerificationBtn =>
      'Commencer la vérification du prestataire';

  @override
  String get verifyIdentityBtn => 'Vérifier mon identité';

  @override
  String get maybeLaterBtn => 'Plus tard';

  @override
  String get kycStatusNotSubmitted => 'Non soumis';

  @override
  String get kycStatusNotStarted => 'Non commencé';

  @override
  String get kycStatusNotSubmittedDesc =>
      'Soumettez vos documents pour débloquer la création d\'annonces.';

  @override
  String get kycRejectionReason => 'Motif de rejet';

  @override
  String get kycIdentityVerified => 'Identité vérifiée';

  @override
  String kycExpires(String date) {
    return 'Expire le $date';
  }

  @override
  String get marketplaceAccessSummary => 'Accès à la marketplace';

  @override
  String marketplaceAccessCount(int count) {
    return '$count sur 5';
  }

  @override
  String get accessLoanRequests => 'Demandes de prêt';

  @override
  String get accessForexRequests => 'Demandes Forex';

  @override
  String get accessNeedRequests => 'Demandes de besoin';

  @override
  String get accessMakeOffers => 'Faire des offres';

  @override
  String get accessOfferService => 'Proposer un service';

  @override
  String get accessUnlocked => 'Débloqué';

  @override
  String get accessLocked => 'Verrouillé';

  @override
  String get profilePhotoUploading => 'Téléversement de la photo de profil';

  @override
  String get avatarImageTooLarge => 'Choisissez une image de 5 Mo maximum.';

  @override
  String get avatarImageUnsupported => 'Choisissez une image JPG, PNG ou WebP.';

  @override
  String get additionalVerificationTitle => 'Vérification supplémentaire';

  @override
  String get additionalVerificationSubtitle =>
      'Ces catégories nécessitent une vérification supplémentaire avant de proposer vos services.';

  @override
  String get additionalVerificationEmpty =>
      'Aucune catégorie ne nécessite actuellement de vérification supplémentaire.';

  @override
  String get manageProviderCapabilities => 'Gérer les capacités du prestataire';

  @override
  String get kycPendingNotice =>
      'Documents soumis — examen administrateur en cours. Cela prend généralement 1 à 2 jours ouvrables.';

  @override
  String get kycRequiredDocs => 'Documents requis';

  @override
  String get kycRequiredDocsSubtitle =>
      'Téléversez des photos claires et bien éclairées. Tous les documents sont stockés en toute sécurité.';

  @override
  String get kycDocNationalIdFront => 'Carte nationale d\'identité — recto';

  @override
  String get kycDocNationalIdFrontSubtitle =>
      'Photo claire du recto de votre carte nationale d\'identité ougandaise';

  @override
  String get kycDocNationalIdBack => 'Carte nationale d\'identité — verso';

  @override
  String get kycDocNationalIdBackSubtitle =>
      'Photo claire du verso de votre carte nationale d\'identité';

  @override
  String get kycDocSelfie => 'Selfie avec pièce d\'identité';

  @override
  String get kycDocSelfieSubtitle =>
      'Tenez votre carte nationale d\'identité à côté de votre visage';

  @override
  String get kycDocUploadedTapReplace => 'Téléversé — appuyez pour remplacer';

  @override
  String get kycDocUploadedUnderReview => 'Téléversé — en cours d\'examen';

  @override
  String get kycPrivacyNote =>
      'Votre identité n\'est jamais montrée aux autres participants du marché. Les documents sont examinés uniquement par l\'administration Nipanze.';

  @override
  String get kycSubmitForReview => 'Soumettre pour examen';

  @override
  String get kycUploadAllDocs =>
      'Téléversez la photo de profil et tous les documents requis pour activer la soumission.';

  @override
  String get kycChooseSource => 'Choisir la source';

  @override
  String get kycSourceCamera => 'Appareil photo';

  @override
  String get kycSourceLibrary => 'Bibliothèque de photos';

  @override
  String get kycDismiss => 'Fermer';

  @override
  String get referAndEarn => 'Parrainer et gagner';

  @override
  String get yourReferralCode => 'Votre code de parrainage';

  @override
  String get enterCode => 'Entrer le code';

  @override
  String get shareLink => 'Partager le lien';

  @override
  String get copyCode => 'Copier le code';

  @override
  String get enterReferralCode => 'Entrer le code de parrainage';

  @override
  String get referralCodeSubtitle =>
      'Si un ami vous a parrainé sur Nipanze, entrez son code ici ci-dessous.';

  @override
  String get referralCodeHint => 'exemple: JOHN1234';

  @override
  String get referralCodeLabel => 'Code de parrainage';

  @override
  String get referralCodeOptionalLabel => 'Code de parrainage (facultatif)';

  @override
  String get applyCode => 'Appliquer le code';

  @override
  String get totalReferrals => 'Nombre total de parrainages';

  @override
  String get registered => 'Inscrits';

  @override
  String get qualified => 'Qualifiés';

  @override
  String get pendingRewards => 'Récompenses en attente';

  @override
  String get availableRewards => 'Récompenses disponibles';

  @override
  String get totalEarned => 'Total gagné';

  @override
  String get totalPaid => 'Total payé';

  @override
  String get referralHistory => 'Historique de parrainage';

  @override
  String get noReferralsYet => 'Aucun parrainage pour l\'instant';

  @override
  String get noReferralsSubtitle =>
      'Les parrainages partagés apparaîtront ici après l\'inscription.';

  @override
  String get referralCodeCopied => 'Code de parrainage copié';

  @override
  String get referralCodeApplied => 'Code de parrainage appliqué avec succès !';

  @override
  String get privacyAndVisibility => 'Confidentialité et visibilité';

  @override
  String get blockedUsers => 'Utilisateurs bloqués';

  @override
  String get blockUser => 'Bloquer l\'utilisateur';

  @override
  String get blockUserConfirmTitle => 'Bloquer cet utilisateur ?';

  @override
  String get blockUserConfirmBody =>
      'Ils ne pourront plus voir ni interagir avec vos futures demandes de prêt ou de devises.';

  @override
  String get block => 'Bloquer';

  @override
  String get unblock => 'Débloquer';

  @override
  String get unblockUserConfirmTitle => 'Débloquer cet utilisateur ?';

  @override
  String get unblockUserConfirmBody =>
      'Les règles normales de visibilité du marché s\'appliqueront à nouveau.';

  @override
  String get userBlocked => 'Utilisateur bloqué.';

  @override
  String get userUnblocked => 'Utilisateur débloqué.';

  @override
  String get noBlockedUsers => 'Aucun utilisateur bloqué';

  @override
  String get noBlockedUsersSubtitle =>
      'Les personnes que vous bloquez apparaîtront ici.';

  @override
  String blockedOnDate(String date) {
    return 'Bloqué le $date';
  }

  @override
  String get invitePeopleAndTrackRewards =>
      'Inviter des personnes et suivre les récompenses';

  @override
  String get codeGenerating => 'Votre code est en cours de génération…';

  @override
  String get inviteEarnDescription =>
      'Invitez des personnes sur Nipanze et gagnez des récompenses lorsqu\'elles accomplissent les actions requises.';

  @override
  String get stepShare => 'Partager';

  @override
  String get stepSignUp => 'S\'inscrire';

  @override
  String get stepVerify => 'Vérifier';

  @override
  String get stepQualify => 'Qualifier';

  @override
  String get stepEarn => 'Gagner';

  @override
  String get registeredReferrals => 'Parrainages inscrits';

  @override
  String get verifiedReferrals => 'Parrainages vérifiés';

  @override
  String get qualifiedReferrals => 'Parrainages qualifiés';

  @override
  String get notYetAvailable => 'Pas encore disponible';

  @override
  String get readyToClaim => 'Prêt à réclamer';

  @override
  String get lifetimeRewards => 'Récompenses à vie';

  @override
  String get alreadyPaid => 'Déjà payé';

  @override
  String get qualifiedTooltip =>
      'Un parrainage qualifié est une personne que vous avez invitée et qui a effectué les actions requises pour une récompense.';

  @override
  String get subscriptionCurrency => 'Devise d\'abonnement';

  @override
  String subscriptionCurrencyDesc(
      String currency, String country, String dialCode) {
    return 'Votre devise d\'abonnement est définie sur $currency ($country) en fonction du code de votre numéro de téléphone ($dialCode).';
  }

  @override
  String get subscriptionCurrencyLocked =>
      'La devise d\'abonnement est verrouillée selon la région de votre numéro de téléphone pour la compatibilité des paiements.';

  @override
  String get understood => 'Compris';

  @override
  String get principalLossWarningTitle => 'Avertissement de perte de capital';

  @override
  String get belowTargetReturnTitle =>
      'Avertissement de rendement inférieur à l\'objectif';

  @override
  String get sendAnyway => 'Envoyer l\'offre quand même';

  @override
  String get safetyToolkit => 'Boîte à outils de sécurité';

  @override
  String get safetyTips => 'Conseils de sécurité';

  @override
  String get reportListingOrUser => 'Signaler une annonce ou un utilisateur';

  @override
  String get supportAndHelp => 'Support et aide';

  @override
  String get appLock => 'Verrouillage de l\'application';

  @override
  String get appLockDescription =>
      'Exiger une vérification biométrique ou un code de l\'appareil après un démarrage à froid ou après 30 secondes en arrière-plan.';

  @override
  String get unlockNipanze => 'Déverrouiller Nipanze';

  @override
  String get referralChecking => 'Vérification du code de parrainage...';

  @override
  String get referralAccepted => 'Code de parrainage accepté.';

  @override
  String get profilePicture => 'Photo de profil';

  @override
  String get profilePictureKycNote =>
      'Requis pour la vérification d\'identité. Téléversez une photo claire de vous-même.';

  @override
  String get affordabilityWarningTitle =>
      'Le remboursement est peut-être trop bas';

  @override
  String affordabilityWarningBody(
      String currency, String total, String shortfall) {
    return 'Votre remboursement total de $currency $total est inférieur de $currency $shortfall au montant demandé. Les prestataires de financement ont besoin d\'un rendement — pensez à augmenter le montant de vos versements.';
  }

  @override
  String get affordabilityDialogTitle => 'Publier quand même ?';

  @override
  String get affordabilityDialogBody =>
      'Vos conditions de remboursement semblent inférieures à ce que la plupart des prestataires de financement accepteront. Vous pouvez publier, mais vous risquez de ne pas recevoir d\'offres. Pensez à augmenter votre versement.';

  @override
  String paymentScheduleTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versements',
      one: 'versement',
    );
    return 'CALENDRIER DE PAIEMENT ($count $_temp0)';
  }

  @override
  String plusMoreCount(int count) {
    return '+$count de plus';
  }

  @override
  String get quickTermGuideLabel => 'GUIDE RAPIDE DES CONDITIONS';

  @override
  String get termGuideLow => '💡 Intérêt Bas';

  @override
  String get termGuideFair => '🤝 Conditions Équitables';

  @override
  String get termGuideNegotiable => '📊 Négociable';

  @override
  String get offerMeansForYou => 'Ce que cette offre signifie pour vous';

  @override
  String get totalRepayableLabel => 'Total à rembourser';

  @override
  String get effectiveInterestLabel => 'Intérêt effectif';

  @override
  String get loanAmountLabel => 'Montant du prêt';

  @override
  String get highEffectiveRateWarning =>
      'Cette offre a un taux effectif relativement élevé. Pensez à négocier ou à attendre une offre plus basse.';

  @override
  String get allowInstitutionMatchingLabel =>
      'Autoriser le rapprochement institutionnel';

  @override
  String get allowInstitutionMatchingSubtitle =>
      'Permettez aux agents vérifiés de votre banque ou institution de découvrir vos demandes de prêt pour des offres personnalisées.';

  @override
  String get filterInstitutionMatches => 'Correspondances d\'institutions';

  @override
  String get filterInstitutionMatchesSubtitle =>
      'Uniquement les demandes de prêt de personnes ayant accepté le rapprochement avec votre institution.';

  @override
  String get filterInstitutionMatchesIneligible =>
      'Définissez votre institution dans Profil → Banque & Professionnel pour activer ce filtre.';

  @override
  String get filterSmartMatchingSection => 'Rapprochement intelligent';

  @override
  String get institutionTypeBank => 'Banque';

  @override
  String get institutionTypeSacco => 'SACCO';

  @override
  String get institutionTypeMfi => 'Microfinance (IMF)';

  @override
  String get institutionTypeCreditCompany => 'Société de crédit';

  @override
  String get institutionTypeForex => 'Bureau de change (Forex)';

  @override
  String get institutionTypeCompany => 'Entreprise';

  @override
  String get contactDetailsTitle => 'Coordonnées';

  @override
  String get dealAgreementCreated => 'Accord de transaction créé';

  @override
  String get dealAgreementCreatedSubtitle =>
      'Vous pouvez maintenant contacter l\'autre partie pour avancer dans votre transaction.';

  @override
  String get contactTheOtherParty => 'Contacter l\'autre partie';

  @override
  String get detailsOnlyVisibleToYou =>
      'Ces détails ne sont visibles que par vous.';

  @override
  String get contactInfoLocked => 'Coordonnées verrouillées';

  @override
  String get contactInfoLockedSubtitle =>
      'Déverrouillez les coordonnées de la contrepartie pour l\'appeler, lui envoyer un email ou lui écrire sur WhatsApp.';

  @override
  String get oneTimeUnlockFee => 'Frais de déverrouillage unique';

  @override
  String get revealsContactInfoNotice =>
      'Révèle les coordonnées pour cette transaction uniquement.';

  @override
  String get oppositePartyContact => 'Contact de la contrepartie';

  @override
  String successfulDealsCount(int count) {
    return '$count correspondances';
  }

  @override
  String reviewsCount(int count) {
    return '$count avis';
  }

  @override
  String get emailAddressLabel => 'Adresse email';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get callAction => 'Appeler';

  @override
  String get emailAction => 'Email';

  @override
  String get chatAction => 'Discuter';

  @override
  String get safetyFirstTitle => 'La sécurité avant tout';

  @override
  String get safetyFirstDesc =>
      'Communiquez de manière responsable. Nipanze est non-dépositaire et ne médie ni ne garantit aucune transaction.';

  @override
  String get goToMyDeals => 'Aller à mes transactions';

  @override
  String get backToActivity => 'Retour à l\'activité';

  @override
  String get previewDeal => 'Aperçu de la transaction';

  @override
  String get reachOutToLenderDirectly => 'Contactez le prestataire directement';

  @override
  String get reachOutToBorrowerDirectly =>
      'Contactez l\'emprunteur directement';

  @override
  String get nipanzeDisclaimerCardText =>
      'Nipanze ne détient pas de fonds et n\'intervient pas dans la transaction.\nConfirmez les détails avant d\'envoyer quoi que ce soit.';

  @override
  String get phoneCopiedToClipboard =>
      'Numéro de téléphone copié dans le presse-papiers';

  @override
  String get emailCopiedToClipboard =>
      'Adresse email copiée dans le presse-papiers';

  @override
  String get whatsappCopiedToClipboard =>
      'Numéro WhatsApp copié dans le presse-papiers';

  @override
  String get notProvided => 'Non fourni';

  @override
  String get viewOppositePartyContact =>
      'Voir les coordonnées de la contrepartie';

  @override
  String get tapToViewContactDetails =>
      'Appuyez pour voir les coordonnées de l\'autre partie.\nLes conditions finales relèvent uniquement du demandeur et du prestataire.';

  @override
  String get needsRequestTitle => 'Demande de besoin';

  @override
  String get createNeedsRequestTitle => 'Publier une demande de besoin';

  @override
  String get needsTitleLabel => 'Titre du besoin';

  @override
  String get needsTitleHint => 'ex. Kit solaire pour ma boutique';

  @override
  String get needsTitleReplacePrompt =>
      'Remplacez le texte entre crochets par vos informations.';

  @override
  String get clearInput => 'Effacer';

  @override
  String get needsCategoryLabel => 'Catégorie';

  @override
  String get needsSpecificationLabel => 'Spécification';

  @override
  String get needsSpecificationHint =>
      'Décrivez ce dont vous avez besoin, la quantité, la qualité et les attentes de livraison.';

  @override
  String get needsSpecificationRequired => 'Décrivez ce dont vous avez besoin';

  @override
  String get needsSpecificationMinLength => 'Utilisez au moins 12 caractères';

  @override
  String needsBudgetLabel(String currency) {
    return 'Budget ($currency)';
  }

  @override
  String get needsBudgetHint => 'ex. 500000';

  @override
  String get needsBudgetHelper =>
      'Saisissez 0 si vous voulez recevoir des devis.';

  @override
  String get needsLocationRequired => 'Sélectionnez un lieu';

  @override
  String get needsCustomLocationLabel => 'Saisir un lieu personnalisé';

  @override
  String get needsCustomLocationHint => 'ex. Jinja, Fort Portal ou zone locale';

  @override
  String get needsUrgencyLabel => 'Urgence';

  @override
  String get needsPublishBtn => 'Publier la demande de besoin';

  @override
  String get needsPreviewBtn => 'Aperçu de la demande';

  @override
  String get needsPreviewTitle => 'Vérifiez votre demande';

  @override
  String get needsPreviewEdit => 'Modifier';

  @override
  String get needsRequestSubmittedContent =>
      'Votre demande de besoin est maintenant visible sur la place de marché. Les fournisseurs peuvent l\'examiner et répondre.';

  @override
  String needsBudgetPreview(String currency, String amount) {
    return 'Budget : $currency $amount';
  }

  @override
  String get needsCategoryBusinessEquipment => 'Équipement professionnel';

  @override
  String get needsCategoryInventory => 'Stock';

  @override
  String get needsCategoryAgriculture => 'Agriculture';

  @override
  String get needsCategoryEducation => 'Éducation';

  @override
  String get needsCategoryHealth => 'Santé';

  @override
  String get needsCategoryHomeEnergy => 'Maison et énergie';

  @override
  String get needsCategoryCommunity => 'Communauté';

  @override
  String get needsCategoryTechnology => 'Technologie';

  @override
  String get needsCategoryTransport => 'Transport';

  @override
  String get needsUrgencyUrgent => 'Urgent';

  @override
  String get needsUrgencyWithin30Days => 'Sous 30 jours';

  @override
  String get needsUrgencyThisMonth => 'Ce mois-ci';

  @override
  String get needsUrgencyFlexible => 'Flexible';

  @override
  String get needsCategoryTravelInternational => 'Voyages & International';

  @override
  String get needsCategoryMachineryEquipment => 'Machines & Équipements';

  @override
  String get needsCategoryProfessionalServices => 'Services Professionnels';

  @override
  String get needsCategoryTransportLogistics => 'Transport & Logistique';

  @override
  String get needsCategorySpecializedProducts =>
      'Produits Spécialisés & Approvisionnement';

  @override
  String get needsMakeOffer => 'Faire une offre';

  @override
  String get needsProviderOffers => 'Offres des prestataires';

  @override
  String get needsAcceptOffer => 'Accepter l\'offre';

  @override
  String get providerServicesTitle => 'Services de prestataire';

  @override
  String get providerServicesSubtitle =>
      'Dites aux gens en quoi vous pouvez les aider.';

  @override
  String get financialServicesCategory => 'Prêts et financement';

  @override
  String get financialServicesDesc =>
      'Financement personnel, professionnel, d’actifs et immobilier.';

  @override
  String get bankLoanAgentCapability => 'Agent de Prêt Bancaire';

  @override
  String get moneyLenderPrivateLenderCapability =>
      'Prestataire de financement privé';

  @override
  String get financialAdvisoryCapability => 'Conseil Financier';

  @override
  String get forexCurrencyExchangeCapability => 'Forex / Échange de Devises';

  @override
  String get loanServicesCapability => 'Services de Prêt';

  @override
  String get saccoMicrofinanceCapability => 'SACCO / Services de Microfinance';

  @override
  String get otherFinancialServicesCapability => 'Autres Services Financiers';

  @override
  String get organisationOptional => 'Votre organisation (optionnel)';

  @override
  String get organisationSubtitle =>
      'Ajoutez votre institution, entreprise ou organisation et votre rôle afin que les demandeurs sachent qui vous représentez.';

  @override
  String get organisationHint => 'ex. Equity Bank, Hans Finance, ABC Forex';

  @override
  String get organisationLabel => 'Institution / Banque / Organisation';

  @override
  String get roleOptional => 'Votre rôle (optionnel)';

  @override
  String get roleHint => 'ex. Prestataire de prêt indépendant, Agent bancaire';

  @override
  String get showProfessionalTagProvider => 'Afficher le tag professionnel';

  @override
  String get showProfessionalTagProviderSubtitle =>
      'Affichez vos services, institution et libellé de rôle sur les offres.';

  @override
  String get allowInstitutionMatchingProvider =>
      'Autoriser la correspondance intelligente';

  @override
  String get allowInstitutionMatchingProviderSubtitle =>
      'Laissez les demandes pertinentes trouver vos offres.';

  @override
  String get allowSmartMatchingProvider =>
      'Autoriser la correspondance intelligente';

  @override
  String get allowSmartMatchingProviderSubtitle =>
      'Laissez les demandes pertinentes trouver vos offres.';

  @override
  String servicesCount(int count) {
    return '$count services';
  }

  @override
  String get zeroServicesAdded => '0 service ajouté';

  @override
  String get addServices => 'Ajouter des services';

  @override
  String get addService => 'Ajouter un service';

  @override
  String get providerVerified => 'Prestataire vérifié';

  @override
  String get selfDeclared => 'Auto-déclaré';

  @override
  String get yourServices => 'Vos services';

  @override
  String get yourServicesSubtitle =>
      'Gérez les services que vous proposez aux autres';

  @override
  String get noServicesYet => 'Aucun service ajouté pour le moment';

  @override
  String get noServicesYetSubtitle =>
      'Ajoutez ce que vous proposez pour recevoir des opportunités correspondantes et faire des offres sur les Besoins.';

  @override
  String get chooseCategory => 'Choisir une catégorie';

  @override
  String get chooseCapabilities => 'Choisir les compétences';

  @override
  String get marketingAndPromotion => 'Marketing et promotion';

  @override
  String get socialMediaMarketing => 'Marketing sur les réseaux sociaux';

  @override
  String get tiktokPromotion => 'Promotion sur TikTok';

  @override
  String get instagramPromotion => 'Promotion sur Instagram';

  @override
  String get youtubePromotion => 'Promotion sur YouTube';

  @override
  String get facebookPromotion => 'Promotion sur Facebook';

  @override
  String get influencerMarketing => 'Marketing d’influence';

  @override
  String get contentCreation => 'Création de contenu';

  @override
  String get productReviews => 'Avis sur les produits';

  @override
  String get eventPromotion => 'Promotion d’événements';

  @override
  String get whatsAppCommunityPromotion => 'Promotion WhatsApp / communautaire';

  @override
  String get affiliateMarketing => 'Marketing d’affiliation';

  @override
  String get advertisingCampaigns => 'Campagnes publicitaires';

  @override
  String get brandPromotion => 'Promotion de marque';

  @override
  String get otherMarketingServices => 'Autres services marketing';

  @override
  String get iHaveAnAudience => 'J’ai une audience';

  @override
  String get whereIsYourAudience => 'Où se trouve votre audience ?';

  @override
  String get selectAudiencePlatforms =>
      'Sélectionnez toutes les options applicables';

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
  String get audiencePlatformOther => 'Autre';

  @override
  String get tellBusinessesAboutYourAudience =>
      'Parlez de votre audience aux entreprises';

  @override
  String get audienceFollowersMembersCount => 'Nombre d’abonnés / membres';

  @override
  String get audienceMainLocation => 'Principale localisation de l’audience';

  @override
  String get audienceMainInterest => 'Centre d’intérêt / catégorie principale';

  @override
  String get declaredAudience => 'Audience déclarée';

  @override
  String get addSelected => 'Ajouter la sélection';

  @override
  String get removeService => 'Supprimer le service';

  @override
  String get removeServiceConfirm =>
      'Voulez-vous vraiment retirer ce service de votre profil ?';

  @override
  String get providerOpportunitiesTitle =>
      'Des personnes recherchent ce que vous proposez';

  @override
  String get workProfileTitle => 'Profil de travail';

  @override
  String get workProfileSubtitle =>
      'Décrivez les emplois recherchés séparément des services proposés.';

  @override
  String get workProfilesDisabled =>
      'Les profils de travail ne sont pas encore activés.';

  @override
  String get addWorkProfile => 'Ajouter un profil';

  @override
  String get noWorkProfilesYet =>
      'Aucun profil de travail pour le moment. Ajoutez-en un si vous voulez expliquer les travaux que vous êtes qualifié à faire.';

  @override
  String get jobOpportunitiesUnavailable =>
      'La mise en relation pour les emplois n’est pas encore disponible. Votre profil est enregistré pour plus tard et ne crée pas de badge vérifié.';

  @override
  String get jobRole => 'Rôle recherché';

  @override
  String get workTypes => 'Types de travail';

  @override
  String get qualifications => 'Qualifications';

  @override
  String get experience => 'Expérience';

  @override
  String get availability => 'Disponibilité';

  @override
  String get fullTime => 'Temps plein';

  @override
  String get partTime => 'Temps partiel';

  @override
  String get contract => 'Contrat';

  @override
  String get weekends => 'Week-ends';

  @override
  String get preferredLocation => 'Lieu préféré';

  @override
  String get flexible => 'Flexible';

  @override
  String get onsite => 'Sur site';

  @override
  String get remote => 'À distance';

  @override
  String get hybrid => 'Hybride';

  @override
  String get expectedPay => 'Rémunération attendue';

  @override
  String get payOpen => 'Rémunération ouverte';

  @override
  String get per => 'Par';

  @override
  String get payPeriod => 'Période';

  @override
  String get perHour => 'heure';

  @override
  String get perDay => 'jour';

  @override
  String get perWeek => 'semaine';

  @override
  String get perProject => 'projet';

  @override
  String get languages => 'Langues';

  @override
  String get profileSummary => 'Résumé du profil';

  @override
  String get saveWorkProfile => 'Enregistrer le profil';

  @override
  String get deactivateWorkProfile => 'Désactiver le profil';

  @override
  String get deactivateWorkProfileConfirm =>
      'Cela masque le profil de travail mais ne supprime pas vos services.';

  @override
  String get deactivate => 'Désactiver';

  @override
  String get inactive => 'Inactif';

  @override
  String get edit => 'Modifier';

  @override
  String get retry => 'Réessayer';

  @override
  String get requiredField => 'Obligatoire';

  @override
  String get viewOpportunities => 'Voir les opportunités';

  @override
  String get addYourServices => 'Ajoutez vos services';

  @override
  String get canYouHelp => 'Pouvez-vous aider les gens avec quelque chose ?';

  @override
  String get youDontProvideThisService =>
      'Vous ne fournissez pas encore ce service.';

  @override
  String addCapabilityAction(String capability) {
    return 'Ajouter $capability';
  }

  @override
  String opportunitiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opportunités',
      one: '1 opportunité',
    );
    return '$_temp0';
  }

  @override
  String get navHome => 'Accueil';

  @override
  String get navPost => 'Publier';

  @override
  String get navActivity => 'Activité';

  @override
  String get postChoiceTitle => 'Que souhaitez-vous publier ?';

  @override
  String get postLoanAction => 'Prêt';

  @override
  String get postLoanSubtitle => 'Créer une demande de prêt';

  @override
  String get postForexAction => 'Forex';

  @override
  String get postForexSubtitle => 'Créer une demande de change de devises';

  @override
  String get postNeedAction => 'Besoin';

  @override
  String get postNeedSubtitle => 'Créer un besoin';

  @override
  String get forYouTitle => 'Pour vous';

  @override
  String get basedOnInterests => 'Selon vos centres d’intérêt';

  @override
  String get peopleLookingForServices =>
      'Des personnes recherchent ce que vous proposez';

  @override
  String get addYourServicesPrompt =>
      'Pouvez-vous aider les gens avec un service ?';

  @override
  String get whatCanYouHelpWith => 'En quoi pouvez-vous aider les autres ?';

  @override
  String get whatCanYouHelpWithSubtitle =>
      'Dites-nous ce que vous proposez et nous vous mettrons en relation avec les personnes qui le recherchent.';

  @override
  String get addYourServicesCta => 'Ajouter vos services';

  @override
  String get newCategoriesAvailable =>
      'De nouvelles catégories sont disponibles';

  @override
  String newCategoriesAvailableSubtitle(Object categories) {
    return 'Nous avons ajouté $categories. Vous pourriez y proposer quelque chose.';
  }

  @override
  String get exploreNewCategoriesCta => 'Explorer les nouvelles catégories';

  @override
  String matchingNeedsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# nouvelles demandes correspondent à vos services.',
      one: '# nouvelle demande correspond à vos services.',
    );
    return '$_temp0';
  }

  @override
  String get seeOpportunitiesCta => 'Voir les opportunités';

  @override
  String get discoveryQuestionTitle => 'Une petite question';

  @override
  String get discoveryBusinessTitle => 'Vous préparez quelque chose ?';

  @override
  String get discoveryTravelTitle => 'Préparez un voyage avec Nipanze';

  @override
  String get discoveryEducationTitle => 'Explorez les possibilités de carrière';

  @override
  String get discoveryFinancialTitle => 'Explorez les options financières';

  @override
  String get discoveryBusinessQuestion =>
      'Avez-vous bientôt besoin d\'équipement, de logistique, d\'approvisionnement ou de services aux entreprises ?';

  @override
  String get discoveryTravelQuestion =>
      'Prévoyez-vous de voyager dans les prochains mois ?';

  @override
  String get discoveryEducationQuestion =>
      'Des stages ou des possibilités de développement professionnel vous seraient-ils utiles ?';

  @override
  String get discoveryFinancialQuestion =>
      'Les prêts, le financement ou les offres Forex vous intéressent-ils ?';

  @override
  String get discoveryEquipment => 'Équipement';

  @override
  String get discoveryLogistics => 'Logistique';

  @override
  String get discoveryServices => 'Services';

  @override
  String get discoveryProcurement => 'Approvisionnement';

  @override
  String get discoveryYes => 'Oui';

  @override
  String get discoveryLater => 'Peut-être plus tard';

  @override
  String get discoveryNotNow => 'Pas maintenant';

  @override
  String get discoveryNo => 'Non';

  @override
  String get discoveryLoans => 'Prêts';

  @override
  String get discoveryForex => 'Forex';

  @override
  String get discoveryBoth => 'Les deux';

  @override
  String get discoveryTravelCta => 'Découvrir l\'aide au voyage';

  @override
  String get discoveryEducationCta => 'Découvrir les possibilités de formation';

  @override
  String get discoveryBusinessCta => 'Explorer les possibilités';

  @override
  String get discoveryFinancialCta => 'Ouvrir la marketplace';

  @override
  String get discoveryOptionsTooltip => 'Options de découverte';

  @override
  String get discoveryHideQuestion => 'Masquer cette question';

  @override
  String get discoveryFewerQuestions =>
      'Afficher moins de questions similaires';

  @override
  String get discoverySkip => 'Passer';

  @override
  String get discoveryPostRequest => 'Publier une demande';

  @override
  String get discoveryExploreOpportunities => 'Explorer les possibilités';

  @override
  String get savedPlansTitle => 'Projets et centres d’intérêt';

  @override
  String get savedPlansEmptyTitle => 'Aucun projet enregistré';

  @override
  String get savedPlansEmptySubtitle =>
      'Les projets et centres d’intérêt privés enregistrés à partir des questions de découverte apparaîtront ici.';

  @override
  String get savedInterestsHeading => 'Centres d’intérêt enregistrés';

  @override
  String get savedPlansHeading => 'Projets enregistrés';

  @override
  String get savedInterestRemove => 'Supprimer cet intérêt';

  @override
  String get savedPlanActions => 'Actions du projet';

  @override
  String get savedPlanEdit => 'Modifier';

  @override
  String get savedPlanDelete => 'Supprimer';

  @override
  String get savedPlanReminderSet => 'Rappel activé';

  @override
  String savedPlanUpdated(String date) {
    return 'Mis à jour le $date';
  }

  @override
  String get savedPlanTravel => 'Voyage';

  @override
  String get savedPlanEducationCareer => 'Études et carrière';

  @override
  String get savedPlanBusiness => 'Entreprise';

  @override
  String get savedPlanFinancial => 'Finances';

  @override
  String get savedPlanGeneral => 'Général';

  @override
  String get savedPlanNoDetails => 'Aucun détail ajouté';

  @override
  String get savedPlanDeleteTitle => 'Supprimer le projet ?';

  @override
  String get savedPlanDeleteConfirmation =>
      'Ce projet privé sera supprimé de votre compte.';

  @override
  String get savedPlanCancel => 'Annuler';

  @override
  String get savedPlanEditTitle => 'Modifier le projet';

  @override
  String get savedPlanName => 'Nom du projet';

  @override
  String get savedPlanDestination => 'Destination';

  @override
  String get savedPlanPreferredLocation => 'Lieu souhaité';

  @override
  String get savedPlanTimeframe => 'Période approximative';

  @override
  String get savedPlanAddDate => 'Ajouter une date prévue';

  @override
  String get savedPlanReminder => 'Rappel';

  @override
  String get savedPlanNoReminder => 'Aucun rappel';

  @override
  String get savedPlanOneWeekBefore => 'Une semaine avant';

  @override
  String get savedPlanOneMonthBefore => 'Un mois avant';

  @override
  String get savedPlanSave => 'Enregistrer';

  @override
  String get savedPlanStartingLocation => 'Lieu de départ';

  @override
  String get savedPlanAssistanceNeeded => 'Aide nécessaire';

  @override
  String get savedPlanWhatWouldHelp => 'Qu’est-ce qui vous serait utile ?';

  @override
  String postDurationActiveDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Actif pendant $days jours.',
      one: 'Actif pendant 1 jour.',
    );
    return '$_temp0';
  }

  @override
  String postDurationFullNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Votre demande sera active pendant $days jours.',
      one: 'Votre demande sera active pendant 1 jour.',
    );
    return '$_temp0';
  }

  @override
  String get postDurationNotice =>
      'Votre demande expirera automatiquement après cette période.';

  @override
  String get nationalityUgandan => 'Ougandais';

  @override
  String get nationalityKenyan => 'Kényan';

  @override
  String get nationalityTanzanian => 'Tanzanien';

  @override
  String get nationalityRwandan => 'Rwandais';

  @override
  String get nationalityNigerian => 'Nigérian';

  @override
  String get nationalitySouthAfrican => 'Sud-Africain';

  @override
  String get nationalityEgyptian => 'Égyptien';

  @override
  String get nationalityCongoleseDrc => 'Congolais (RDC)';

  @override
  String get nationalityBurundian => 'Burundais';

  @override
  String get nationalitySouthSudanese => 'Sud-Soudanais';

  @override
  String get nationalitySomali => 'Somalien';

  @override
  String get iWantJobs => 'Je cherche du travail';

  @override
  String get iWantJobsSubtitle =>
      'Configurer un profil de recherche d\'emploi pour cette catégorie';

  @override
  String get searchCategories => 'Rechercher des catégories';

  @override
  String get searchCatalog => 'Rechercher des catégories, services et rôles';

  @override
  String get catalogNoMatch => 'Aucun résultat';

  @override
  String get requestService => 'Demander un service';

  @override
  String get catalogRequestSubmitted => 'Demande de service envoyée';

  @override
  String get reportContent => 'Signaler le contenu';

  @override
  String get contentReportSubmitted => 'Signalement envoyé';

  @override
  String get providerSafetyMedical =>
      'Nipanze ne fournit pas de conseils médicaux et ne garantit pas les soins. Les actes exigent un professionnel agréé, le consentement et un établissement d\'urgence.';

  @override
  String get providerSafetyInvestment =>
      'Nipanze ne détient pas de fonds, ne donne pas de conseils d\'investissement et ne garantit aucun rendement.';

  @override
  String get providerSafetyTraditional =>
      'Ne promettez pas de guérir une maladie ni de garantir un résultat. Les soins traditionnels suivent les règles locales.';

  @override
  String get providerSafetyWellness =>
      'Les annonces de massage et de spa concernent uniquement le bien-être thérapeutique. Les services sexuels sont interdits.';

  @override
  String get providerSafetyAcademic =>
      'Obtenez des conseils et des retours. Présenter le travail d\'autrui comme le vôtre peut entraîner l\'expulsion.';

  @override
  String get providerSafetyDomestic =>
      'N\'indiquez jamais une adresse exacte dans un profil ou une annonce publique.';

  @override
  String get noMatchingJobOpportunities =>
      'Aucune opportunité d\'emploi correspondante pour le moment. Les opportunités apparaîtront ici dès que des demandes seront publiées.';

  @override
  String get selectAtLeastOneRole =>
      'Veuillez sélectionner au moins un rôle professionnel';

  @override
  String qualificationsDeclared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count qualifications déclarées',
      one: '1 qualification déclarée',
    );
    return '$_temp0';
  }

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rôles',
      one: '1 rôle',
    );
    return '$_temp0';
  }

  @override
  String get providerTypeChange => 'Modifier';

  @override
  String get providerIdentityRequiredInfo =>
      'Saisissez le nom affiché et confirmez l’autorisation de représentation pour continuer.';

  @override
  String get providerIdentitySwitchSuccess =>
      'Votre identité de prestataire a été modifiée.';

  @override
  String get providerIdentityCurrent => 'Actuel';

  @override
  String get providerIdentityDisplayHeading =>
      'Comment souhaitez-vous apparaître ?';

  @override
  String get providerIdentityDisplayName => 'Nom affiché';

  @override
  String get providerIdentityCompanyName => 'Nom de l’entreprise';

  @override
  String get providerIdentityCompanyOnly => 'Nom de l’entreprise';

  @override
  String get providerIdentityCompanyRepresentative =>
      'Entreprise avec représentant';

  @override
  String get providerIdentityRepresentativeName => 'Nom du représentant';

  @override
  String get providerIdentityAuthority =>
      'Je suis autorisé à représenter cette entreprise';

  @override
  String providerIdentityRepresentedBy(String name) {
    return 'Représenté par $name';
  }

  @override
  String get providerIdentityPublicPreview => 'Aperçu de votre profil public';

  @override
  String get providerIdentityRepresentativeHelper =>
      'Uniquement si vous êtes autorisé à agir pour cette entreprise.';

  @override
  String get providerCompanyNameRequired =>
      'Obligatoire. Saisissez le nom de votre entreprise.';

  @override
  String get providerCompanyNameLocked =>
      'Ce nom est verrouillé car il est lié aux justificatifs approuvés de votre entreprise.';

  @override
  String get providerCompanyNameFromPreviousStep =>
      'Nom de l’entreprise de l’étape précédente';

  @override
  String get providerCompanyNameEdit => 'Modifier';

  @override
  String providerIdentitySwitchTitle(String identity) {
    return 'Passer à $identity ?';
  }

  @override
  String get providerIdentitySwitchingCategoryBadge =>
      'CHANGEMENT DANS CETTE CATÉGORIE';

  @override
  String providerIdentitySwitchCategoryBody(String category) {
    return 'Seule la catégorie $category change. Vos autres catégories restent exactement telles quelles.';
  }

  @override
  String get providerIdentityKeptSafeHeader => 'Conservé en toute sécurité';

  @override
  String get providerIdentityKeptServiceInfo =>
      'Vos informations de service. Rien n’est supprimé.';

  @override
  String get providerIdentityKeptDealsReviews =>
      'Accords acceptés, avis et historique.';

  @override
  String get providerIdentityKeptJobRoles =>
      'Vos rôles professionnels personnels restent actifs.';

  @override
  String get providerIdentityWhatChangesHeader => 'Ce qui change';

  @override
  String providerIdentityChangeServicesInactive(String identity) {
    return 'Vos services $identity ici deviennent inactifs. Vous pourrez les restaurer plus tard.';
  }

  @override
  String providerIdentityChangeNewOffers(String identity) {
    return 'Les nouvelles offres utiliseront votre identité $identity.';
  }

  @override
  String get providerIdentityChangeVerification =>
      'La vérification peut être demandée à nouveau. Elle ne se transfère pas entre identités.';

  @override
  String get providerIdentitySwitchBody =>
      'Cela ne change que cette catégorie. Vos autres catégories restent inchangées.';

  @override
  String get providerIdentityDataKept =>
      'Vos informations de service sont conservées. Rien n’est supprimé.';

  @override
  String providerIdentityOldServicesInactive(String identity) {
    return 'Vos services $identity dans cette catégorie deviennent inactifs et pourront être réactivés.';
  }

  @override
  String providerIdentityNewOffers(String identity) {
    return 'Les nouvelles offres utiliseront votre identité $identity.';
  }

  @override
  String get providerIdentityVerificationReset =>
      'Les exigences de vérification peuvent changer. La vérification n’est pas transférée.';

  @override
  String get providerIdentityHistoryKept =>
      'Les contrats acceptés, avis, historique et rôles professionnels personnels restent inchangés.';

  @override
  String providerIdentityPendingOffers(int count) {
    return 'Vous avez $count offres en attente. Elles restent envoyées ; vous pouvez les retirer vous-même.';
  }

  @override
  String get providerIdentityReviewTitle => 'Vérifier votre changement';

  @override
  String get providerIdentityCategory => 'Catégorie';

  @override
  String get providerIdentityNewIdentity => 'Nouvelle identité';

  @override
  String get providerIdentityPublicName => 'Nom public';

  @override
  String get providerIdentityReused =>
      'Réutilisé depuis votre configuration actuelle';

  @override
  String get providerIdentityNeedsAttention => 'À vérifier';

  @override
  String get providerIdentityCompanyVerificationStatus =>
      'La vérification de l’entreprise est distincte et n’est pas transférée.';

  @override
  String get providerIdentityNoActiveWarning =>
      'Aucun service ne sera actif dans cette catégorie après le changement.';

  @override
  String get providerIdentityConfirm => 'Confirmer le changement';

  @override
  String get providerTypeWhatWeOffer => 'Nos services';

  @override
  String get providerTypeWhatRoles => 'Quels rôles exercez-vous ?';

  @override
  String get providerTypeStepOneOfThree => 'ÉTAPE 1 SUR 3';

  @override
  String get providerTypePickRoles =>
      'Choisissez tous les rôles qui vous correspondent. Vous pourrez en ajouter plus tard.';

  @override
  String get providerTypeNextKind => 'Suivant : choisir votre spécialité';

  @override
  String providerTypeSaveServicesCount(Object count) {
    return 'Enregistrer les services $count';
  }

  @override
  String get providerTypeSelectService => 'Sélectionnez au moins un service';

  @override
  String get providerTypeHiddenCompanyOnly =>
      'Masqué : proposé uniquement comme entreprise';

  @override
  String get providerTypeOfferingAs => 'Vous proposez en tant que';

  @override
  String get providerTypeOffering => 'Offre dans cette catégorie';

  @override
  String get providerTypeTitle => 'Qui propose le service ?';

  @override
  String get providerTypeSubtitle =>
      'Cela indique aux personnes si elles traiteront avec vous ou votre entreprise. Vous pouvez choisir différemment pour chaque catégorie.';

  @override
  String get providerTypeReviewPrompt =>
      'Vous vérifiez simplement ? Gardez le type actuel sélectionné et continuez pour revenir sans rien modifier. Pour changer, choisissez l’autre type et confirmez.';

  @override
  String providerTypeKeepAndReturn(String identity) {
    return 'Garder $identity et revenir';
  }

  @override
  String get providerTypeIndividual => 'Particulier';

  @override
  String get providerTypeIndividualDesc =>
      'Je propose directement mes compétences personnelles aux clients, en tant qu’indépendant ou salarié.';

  @override
  String get providerTypeFinancialIndividualDesc =>
      'Je propose des financements en mon nom, sous mon identité individuelle.';

  @override
  String get providerTypeCompany => 'Entreprise / Organisation';

  @override
  String get providerTypeCompanyDesc =>
      'Une entreprise, une agence, une équipe ou une institution enregistrée.';

  @override
  String get providerBusinessOrganization => 'Entreprise / Organisation';

  @override
  String get providerBusinessOrganizationDesc =>
      'Une entreprise, une institution ou une entité à but non lucratif.';

  @override
  String get providerSubtypeQuestion => 'Comment présenter votre entité ?';

  @override
  String get providerSubtypeCompany => 'Entreprise';

  @override
  String get providerSubtypeCompanyDesc =>
      'Entreprises enregistrées, entreprises individuelles, entrepreneurs et cabinets professionnels.';

  @override
  String get providerSubtypeOrganization => 'Organisation';

  @override
  String get providerSubtypeOrganizationDesc =>
      'ONG, coopératives, associations, écoles et institutions publiques.';

  @override
  String get providerSubtypeCompanyName => 'Nom de l’entreprise';

  @override
  String get providerSubtypeOrganizationName => 'Nom de l’organisation';

  @override
  String get providerTypeNotVerification =>
      'Ce choix ne vous vérifie pas. La vérification est distincte et n’est demandée que si un service l’exige.';

  @override
  String get providerTypeChooseOne => 'Choisissez une option pour continuer';

  @override
  String get providerTypeJobsPersonalNote =>
      'Les profils professionnels sont personnels et enregistrés sous votre nom.';

  @override
  String get providerTypeStepOneOfTwo => 'ÉTAPE 1 SUR 2';

  @override
  String get providerTypeCompanyServicesHint =>
      'Cochez tous les services proposés par votre entreprise.';

  @override
  String get providerTypeCompanyRolesHint => 'Rôles facultatifs';

  @override
  String get providerTypeCompanyRolesSubtitle =>
      'Cochez les rôles que vous exercez. Ces profils professionnels sont personnels et enregistrés à votre nom. Vous pourrez ajouter machines et qualifications plus tard.';

  @override
  String providerTypeCompanySelectionCount(int services, int roles) {
    String _temp0 = intl.Intl.pluralLogic(
      services,
      locale: localeName,
      other: '$services services',
      one: '1 service',
      zero: 'Aucun service',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roles,
      locale: localeName,
      other: '$roles rôles',
      one: '1 rôle',
      zero: 'Aucun rôle',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get companyStepTwoOfTwo => 'ÉTAPE 2 SUR 2';

  @override
  String get companyDetailsTitle => 'Parlez-nous de votre entreprise';

  @override
  String get companyDetailsSubtitle =>
      'Tout est facultatif. Ces informations restent privées et ne sont visibles que par vous et les administrateurs Nipanze.';

  @override
  String get companyName => 'Nom de l’entreprise ou de l’activité';

  @override
  String get companyRegistrationNumber => 'Numéro d’enregistrement';

  @override
  String get companyRegistrationPrivate =>
      'Visible uniquement par vous et les administrateurs Nipanze.';

  @override
  String get companyTeamSize => 'Taille de l’équipe';

  @override
  String get companyYearsInBusiness => 'Années d’activité';

  @override
  String get companyServiceAreas => 'Où travaillez-vous ?';

  @override
  String get companyServiceAreasHint =>
      'District ou ville uniquement. Votre adresse exacte ne sera jamais affichée. Séparez les zones par des virgules.';

  @override
  String get companyProofTitle => 'Justificatifs pour le badge vérifié';

  @override
  String get companyProofIntro =>
      'Examinés par Nipanze. Le dépôt de fichiers ne vous vérifie pas automatiquement.';

  @override
  String get companyNoEvidenceRequirements =>
      'Aucun justificatif n’est requis pour ces services actuellement.';

  @override
  String get companyProofNote =>
      'Vous pouvez enregistrer maintenant et ajouter des justificatifs plus tard. JPG, PNG ou PDF, 5 Mo maximum chacun.';

  @override
  String get companyEvidenceNotAdded => 'Non téléversé';

  @override
  String get companyEvidenceUploaded => 'Envoyé';

  @override
  String get companyEvidenceUnderReview => 'En cours d’examen';

  @override
  String get companyEvidenceRejected => 'Refusé';

  @override
  String get companyEvidenceExpired => 'Expiré';

  @override
  String get companyEvidenceApproved => 'Approuvé';

  @override
  String get companyEvidenceAdd => 'Ajouter un justificatif';

  @override
  String get companyEvidenceReplace => 'Remplacer';

  @override
  String get companyDocumentRemove => 'Supprimer';

  @override
  String get providerEvidenceRemoveConfirm =>
      'Supprimer ce document téléversé ? Cette action est irréversible.';

  @override
  String get companyDocumentsTitle =>
      'Téléverser les documents de l’entreprise';

  @override
  String get companyDocumentsSubtitle =>
      'Téléversez l’enregistrement commercial, les licences, les certificats et tout autre document pertinent de l’entreprise.';

  @override
  String get companyDocumentTypeLabel => 'Type de document';

  @override
  String get companyDocumentTypeCertificate => 'Certificat';

  @override
  String get companyDocumentTypeOther => 'Autre';

  @override
  String get companyEvidenceReadError =>
      'Impossible de lire le fichier sélectionné. Essayez-en un autre.';

  @override
  String get companyEvidenceTooLarge =>
      'Choisissez un fichier de 5 Mo maximum.';

  @override
  String get companyEvidenceUnsupported =>
      'Choisissez un fichier JPG, PNG ou PDF.';

  @override
  String get companySave => 'Enregistrer le profil de l’entreprise';

  @override
  String companySelectionCount(int services, int roles) {
    String _temp0 = intl.Intl.pluralLogic(
      services,
      locale: localeName,
      other: '$services services',
      one: '1 service',
      zero: 'Aucun service',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roles,
      locale: localeName,
      other: '$roles rôles',
      one: '1 rôle',
      zero: 'Aucun rôle',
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
  String get companyYearsUnderOne => 'Moins de 1';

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
    return '$selected sur $total';
  }

  @override
  String get companyPersonalProfile => 'Profil personnel';

  @override
  String get providerTypeJobNeedsDetails =>
      'Ajoutez vos machines et qualifications pour recevoir des correspondances.';

  @override
  String get providerTypeNextCompanyDetails =>
      'Suivant : détails de l’entreprise';

  @override
  String providerSummaryAll(int count) {
    return 'Tout $count';
  }

  @override
  String providerSummaryServices(int count) {
    return 'Services $count';
  }

  @override
  String providerSummaryJobs(int count) {
    return 'Emplois $count';
  }

  @override
  String get companyProfileSaved => 'Profil de l’entreprise enregistré.';

  @override
  String get providerEvidenceTab => 'Justificatifs des prestataires';

  @override
  String get providerEvidenceHeader =>
      'Justificatifs de prestataires en attente d’examen';

  @override
  String get providerEvidenceEmpty =>
      'Aucun justificatif de prestataire n’attend un examen.';

  @override
  String get providerEvidenceCapabilities => 'capacités';

  @override
  String get providerEvidenceOpenFile => 'Ouvrir le justificatif partagé';

  @override
  String get providerEvidenceCompanyDetails =>
      'Détails de l’entreprise (administrateurs uniquement)';

  @override
  String get providerEvidenceApprove => 'Approuver cette capacité';

  @override
  String get providerEvidenceReject => 'Refuser';

  @override
  String get providerEvidenceRejectReason => 'Refuser le justificatif';

  @override
  String get providerEvidenceReason => 'Motif du refus';

  @override
  String get providerEvidenceReviewSaved =>
      'Examen du justificatif enregistré.';

  @override
  String get providerCapabilityActive => 'Actif';

  @override
  String get providerCapabilityInactive => 'Inactif';

  @override
  String get providerCapabilityPendingReview => 'En attente d’examen';

  @override
  String get providerCapabilityRejected => 'Refusé';

  @override
  String get providerPolicyNoProof => 'Aucun justificatif requis';

  @override
  String get providerPolicyProofLater =>
      'Ajoutez un justificatif pour être considéré pour un badge Nipanze';

  @override
  String get providerPolicyProofRequired =>
      'Justificatif requis avant activation';

  @override
  String get providerPolicyNeedsProofTag => 'Justificatif requis';

  @override
  String get providerRoleRequiredProofHint =>
      'Téléversez ce justificatif avant d’enregistrer le rôle.';

  @override
  String get providerRoleRequiredProofIncluded => 'Justificatif requis ajouté.';

  @override
  String get providerApprovedProofLocked =>
      'Le justificatif approuvé est conservé et ne peut être supprimé ni remplacé.';

  @override
  String get providerWorkPreferencesSharedHint =>
      'Comme dans vos autres catégories. Modifiez selon vos besoins.';

  @override
  String get providerPolicyUploadDocuments => 'Envoyer des documents';

  @override
  String get providerEvidenceNoRequirements =>
      'Aucun justificatif n’est configuré pour cette capacité.';

  @override
  String get providerEvidenceSubmitted => 'Justificatif envoyé pour examen.';

  @override
  String get companyVerificationTitle => 'Vérification de l’entreprise';

  @override
  String get companyVerificationIntro =>
      'Facultatif. Envoyez un ou deux documents pour examen manuel par Nipanze.';

  @override
  String get companyVerificationRegistration => 'Certificat d’immatriculation';

  @override
  String get companyVerificationLicence => 'Licences ou autorisations';

  @override
  String get companyVerificationNotSubmitted => 'Non envoyé';

  @override
  String get companyVerificationPending => 'En attente d’examen';

  @override
  String get companyVerificationVerified => 'Vérifié';

  @override
  String get companyVerificationRejected => 'Refusé';

  @override
  String get companyVerificationSeparateNote =>
      'Un certificat d’immatriculation n’autorise pas les services réglementés. Chaque service est vérifié séparément.';

  @override
  String get companyVerificationFileHint =>
      'JPG, PNG ou PDF, 5 Mo maximum chacun. Vous pouvez enregistrer et ajouter les justificatifs plus tard.';

  @override
  String get companyVerificationUpload => 'Envoyer un document';

  @override
  String get companyVerificationUploaded => 'Document envoyé';

  @override
  String get providerTypeEditCompanyDetails =>
      'Modifier les détails de l’entreprise';

  @override
  String get providerTypeOtherGroup => 'Autres';

  @override
  String get providerTypeNoRolesConfigured =>
      'Aucun rôle professionnel spécifique n’est encore configuré pour cette catégorie.';

  @override
  String get providerNoJobRolesAdded => 'Aucun rôle professionnel ajouté';

  @override
  String get providerAvailableForJobs => 'Disponible pour des emplois';

  @override
  String providerOpenJobsMatch(int count) {
    return '$count offres d’emploi correspondent';
  }

  @override
  String get companyLeaveTitle => 'Quitter la configuration de l’entreprise ?';

  @override
  String get companyLeaveSelectionsMessage =>
      'Les services et rôles sélectionnés ne sont pas enregistrés.';

  @override
  String get companyLeaveDetailsMessage =>
      'Les détails de l’entreprise et vos sélections ne sont pas enregistrés.';

  @override
  String get companyLeaveKeepEditing => 'Continuer la modification';

  @override
  String get companyLeaveDiscard => 'Abandonner les modifications';

  @override
  String get unsavedRequestTitle => 'Quitter cette demande ?';

  @override
  String get unsavedRequestMessage =>
      'Vous avez des modifications non enregistrées. Enregistrez un brouillon avant de partir ou abandonnez-les.';

  @override
  String get unsavedRequestStay => 'Rester';

  @override
  String get unsavedRequestDiscard => 'Abandonner';

  @override
  String get unsavedRequestSaveDraft => 'Enregistrer le brouillon';

  @override
  String get unsavedRequestSaveTitle =>
      'Enregistrer cette demande comme brouillon ?';

  @override
  String get unsavedRequestResumeMessage =>
      'Vous pourrez la reprendre plus tard dans Vos brouillons.';

  @override
  String get showMore => 'Plus';

  @override
  String get showLess => 'Moins';

  @override
  String get authCheckEmailTitle => 'Vérifiez votre e-mail';

  @override
  String get authVerificationMessage =>
      'Nous avons envoyé un lien de vérification à votre adresse e-mail. Cliquez sur le lien pour activer votre compte.';

  @override
  String get authContinueVerified => 'J’ai vérifié — continuer';

  @override
  String get authVerificationResent => 'E-mail de vérification renvoyé.';

  @override
  String get authResendEmail => 'Renvoyer l’e-mail';

  @override
  String get authResetPasswordTitle => 'Réinitialiser le mot de passe';

  @override
  String get authEmailSentTitle => 'E-mail envoyé';

  @override
  String get authResetEmailSentBody =>
      'Consultez votre boîte de réception pour trouver le lien de réinitialisation du mot de passe.';

  @override
  String get authBackToSignIn => 'Retour à la connexion';

  @override
  String get authResetPasswordBody =>
      'Saisissez votre e-mail et nous vous enverrons un lien de réinitialisation.';

  @override
  String get authEnterEmail => 'Saisissez votre e-mail';

  @override
  String get authEmailInvalid => 'Saisissez une adresse e-mail valide';

  @override
  String get authPasswordRequired => 'Saisissez votre mot de passe';

  @override
  String get authSendResetLink => 'Envoyer le lien de réinitialisation';

  @override
  String get authPhoneInvalid => 'Saisissez un numéro de téléphone valide';

  @override
  String get authSelectCountry => 'Sélectionner un pays';

  @override
  String get authSearchCountry => 'Rechercher un pays…';

  @override
  String get authPhoneRegistered =>
      'Ce numéro de téléphone est déjà enregistré. Veuillez plutôt vous connecter.';

  @override
  String get authEmailRegistered =>
      'Cette adresse e-mail est déjà enregistrée. Veuillez en utiliser une autre ou vous connecter.';

  @override
  String get authReferralInvalid => 'Le code de parrainage n’est pas valide.';

  @override
  String get authRegistrationSuccessTitle => 'Bienvenue ! 🎉';

  @override
  String get authRegistrationSuccessBody =>
      'Votre compte a été créé avec succès.';

  @override
  String get authExploreLoansTitle => 'Découvrir les demandes de prêt';

  @override
  String get authExploreLoansSubtitle =>
      'Trouvez des demandeurs et des prestataires dans votre pays.';

  @override
  String get authSafeSecureTitle => 'Sûr et sécurisé';

  @override
  String get authSafeSecureSubtitle =>
      'Nous protégeons vos données et vos transactions.';

  @override
  String get authGoMarketplace => 'Aller à la marketplace';

  @override
  String get authVerifyNumberTitle => 'Vérifiez votre numéro';

  @override
  String get authEnterOtpBody => 'Saisissez le code à 6 chiffres envoyé au';

  @override
  String get authDemoOtpNotice =>
      'Mode démo : le code OTP par défaut est 123456 (prérempli).';

  @override
  String get authOtpNotReceived => 'Vous n’avez pas reçu le code ?';

  @override
  String get authResendCode => 'Renvoyer le code';

  @override
  String get authVerifyContinue => 'Vérifier et continuer';

  @override
  String get authEmailOptional => 'E-mail (facultatif)';

  @override
  String get authRealEmailRequired =>
      'Saisissez une adresse e-mail valide pouvant recevoir un e-mail de confirmation';

  @override
  String get authPasswordMinLength =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get authConfirmPasswordPrompt => 'Confirmez votre mot de passe';

  @override
  String get authPasswordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get authNewHere => 'Nouveau ici ?';

  @override
  String get authCreateAccountCTA => 'Créer un compte';

  @override
  String get authFundsDisclaimer =>
      'Nipanze est une marketplace technologique. Nous ne détenons, ne mutualisons ni ne transférons vos fonds.';

  @override
  String authResendCountdown(String time) {
    return 'Renvoyer dans $time';
  }

  @override
  String get authSignInFailed =>
      'Échec de la connexion. Vérifiez vos identifiants et réessayez.';

  @override
  String get authRegistrationFailed =>
      'Échec de l’inscription. Veuillez réessayer.';

  @override
  String get authGenericFailure =>
      'Une erreur s’est produite. Veuillez réessayer.';

  @override
  String get accountPlansInterests => 'Gérer les centres d’intérêt';

  @override
  String get accountManagePlans => 'Gérer les centres d’intérêt et les plans';

  @override
  String get accountSupportIntro =>
      'Vous avez des questions ou besoin d’aide ? Écrivez-nous par e-mail :';

  @override
  String get accountSupportResponseTime =>
      'Nous répondons généralement sous 24 heures.';

  @override
  String get accountCommunityIntro =>
      'Participez aux échanges, posez des questions et partagez vos commentaires avec les autres utilisateurs :';

  @override
  String get accountTelegramCommunity => 'Communauté Telegram';

  @override
  String get accountDiscordServer => 'Serveur Discord';

  @override
  String get accountTermsTitle => 'Conditions d’utilisation';

  @override
  String get accountTermsBody =>
      'En utilisant Nipanze, vous acceptez que Nipanze soit une plateforme de mise en relation sans conservation de fonds. Nous ne détenons, ne transférons ni ne réglons les fonds. Les transactions ont lieu directement entre les participants et à leurs risques.';

  @override
  String get accountPrivacyTitle => 'Politique de confidentialité';

  @override
  String get accountPrivacyBody =>
      'Nous respectons votre vie privée et la propriété de vos données. Nous chiffrons les identifiants privés et ne vendons jamais vos données personnelles sans votre consentement.';

  @override
  String get accountAppLockUnavailable =>
      'Le verrouillage de l’application n’est pas disponible sur cet appareil.';

  @override
  String accountPhoneRegionLocked(Object dialCode) {
    return 'L’indicatif du pays enregistré ($dialCode) est verrouillé.';
  }

  @override
  String accountEnterRegion(Object region) {
    return 'Saisissez $region';
  }

  @override
  String get accountKycUploadHint =>
      'Téléversez une pièce d’identité pour bénéficier de tous les accès.';

  @override
  String get accountThemeAppearance => 'Apparence';

  @override
  String get accountThemeAutomatic => 'Thème automatique';

  @override
  String get accountThemeLight => 'Thème clair';

  @override
  String get accountThemeDark => 'Thème sombre';

  @override
  String get close => 'Fermer';

  @override
  String get homeEmptyAskTitle => 'Demander de l’aide';

  @override
  String get homeEmptyAskSubtitle =>
      'Publiez une demande et comparez les offres des prestataires.';

  @override
  String get homeEmptyOfferTitle => 'Proposer un service';

  @override
  String get homeEmptyOfferSubtitle =>
      'Indiquez votre activité pour être mis en relation avec des personnes.';

  @override
  String get homeFeedReadyTitle => 'Votre fil d’actualité se prépare';

  @override
  String get homeFeedReadySubtitle =>
      'Choisissez quelques centres d’intérêt pour voir les annonces qui vous correspondent.';

  @override
  String get homeChooseInterests => 'Choisir des centres d’intérêt';

  @override
  String get homeSavedInterestsSubtitle =>
      'Vos centres d’intérêt sont enregistrés pour de futures recommandations.';

  @override
  String get homeCreateNeed => 'Créer un besoin';

  @override
  String get homeRetryServices => 'Réessayer les services';

  @override
  String providerRoleRemovalTitle(String role) {
    return 'Supprimer $role ?';
  }

  @override
  String get providerRoleRemovalHidden =>
      'Ses spécialités et qualifications seront masquées aux employeurs.';

  @override
  String providerRoleRemovalPending(int count) {
    return 'Les $count justificatifs en cours d’examen seront retirés.';
  }

  @override
  String providerRoleRemovalApproved(int count) {
    return 'Les $count badges Nipanze approuvés ne seront plus affichés.';
  }

  @override
  String get providerRoleRemovalAnswersKept =>
      'Vos réponses sont conservées. Sélectionnez à nouveau le rôle pour les retrouver.';

  @override
  String get providerRoleKeep => 'Conserver le rôle';

  @override
  String get providerRoleRemove => 'Supprimer le rôle';

  @override
  String get providerRoleRemoved =>
      'Rôle supprimé. Sélectionnez-le à nouveau pour retrouver vos réponses.';

  @override
  String get makePlan => 'Créer un plan';

  @override
  String get findInterests => 'Rechercher des centres d’intérêt';

  @override
  String selectedCount(int count) {
    return '$count sélectionnés';
  }

  @override
  String get savedPlanDestinationHint => 'Ex. : Dubaï, Nairobi, La Mecque';

  @override
  String get savedPlanTimeframeHint =>
      'Ex. : décembre, prochain trimestre, bientôt';

  @override
  String get pricingBrowse => 'Parcourir les prêts, le Forex et les besoins';

  @override
  String pricingRequestLimit(int count) {
    return 'Publier jusqu’à $count demandes actives';
  }

  @override
  String get pricingRespondNeeds =>
      'Répondre aux besoins avec des conditions complètes';

  @override
  String get pricingNeedAlerts =>
      'Alertes pour les nouveaux besoins dans vos catégories';

  @override
  String pricingResponseLimit(int count) {
    return 'Jusqu’à $count réponses actives à la fois';
  }

  @override
  String get pricingUnlimitedResponses => 'Réponses actives illimitées';

  @override
  String get pricingFirstResponse =>
      'Votre réponse est affichée en premier au demandeur';

  @override
  String get pricingAdvancedFilters =>
      'Filtres avancés pour les prêts et les besoins';

  @override
  String get pricingResponseInsights =>
      'Statistiques des réponses : vues, présélectionnées, gagnées';

  @override
  String get pricingPreferredTerms =>
      'Conditions de prêt et taux Forex préférés';

  @override
  String get pricingTrustInsights => 'Informations avancées sur la confiance';

  @override
  String get pricingVerificationDisclaimer =>
      'La vérification n’est incluse dans aucun forfait. Les badges vérifiés nécessitent des preuves approuvées.';

  @override
  String get providerStatusReady => 'Prêt à activer';

  @override
  String get providerStatusSubscriptionRequired => 'Abonnement expiré';

  @override
  String get providerStatusSuspended => 'Suspendu';

  @override
  String get providerStatusNotActivated => 'Non activé';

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
  String get providerActionViewStatus => 'Voir le statut';

  @override
  String get providerActionResubmitEvidence => 'Soumettre à nouveau';

  @override
  String get providerActionManageServices => 'Gérer les services';

  @override
  String get providerActionManageJobProfile => 'Gérer le profil professionnel';

  @override
  String get providerActionRenewSubscription => 'Renouveler l\'abonnement';

  @override
  String get providerActivationActivated => 'Service prestataire activé.';

  @override
  String get providerUpgradeExplorePlans => 'Voir les forfaits';

  @override
  String get providerNotNow => 'Pas maintenant';

  @override
  String get providerReturnToRequest => 'Retour à la demande';

  @override
  String get providerReturnToRequestHint =>
      'Terminez l\'activation de votre service pour faire une offre.';

  @override
  String get offerGateRegisterTitle =>
      'Devenir prestataire dans cette catégorie';

  @override
  String get offerGateRegisterMessage =>
      'Vous n\'avez pas encore enregistré de service dans cette catégorie. Enregistrez votre service pour répondre aux demandes.';

  @override
  String get offerGateRegisterCta => 'S\'inscrire comme prestataire';

  @override
  String get offerGateActivateTitle => 'Activez vos services';

  @override
  String get offerGateActivateMessage =>
      'Votre service est enregistré, mais n\'est pas encore activé. Complétez la vérification et l\'abonnement requis pour faire des offres.';

  @override
  String get offerGatePendingTitle => 'Vérification en cours';

  @override
  String get offerGatePendingMessage =>
      'Vos documents sont en cours d\'examen. Vous pourrez faire des offres une fois la vérification approuvée et votre service activé.';

  @override
  String get offerGateExpiredTitle => 'Réactivez vos services prestataire';

  @override
  String get offerGateExpiredMessage =>
      'Votre abonnement a expiré. Renouvelez votre forfait pour continuer à faire de nouvelles offres.';

  @override
  String get providerPlanFree => 'Forfait gratuit';

  @override
  String get providerPlanProvider => 'Forfait Prestataire';

  @override
  String get providerPlanPro => 'Forfait Pro';

  @override
  String get providerSafetyTipsDesc =>
      'Comment traiter en toute sécurité avec les clients';

  @override
  String get providerSafetyReportUser => 'Signaler un utilisateur';

  @override
  String get providerSafetyReportUserDesc =>
      'Fraude, abus ou demandes suspectes';

  @override
  String get providerSafetyReportProblem => 'Signaler un problème';

  @override
  String get providerSafetyReportProblemDesc =>
      'Quelque chose ne fonctionne pas dans l\'application';

  @override
  String get providerSafetyContactSupport => 'Contacter le support';

  @override
  String get providerSafetyContactSupportDesc =>
      'Obtenez de l\'aide de l\'équipe Nipanze';

  @override
  String providerSkippedRolesWithoutProof(String roles) {
    return '$roles ignoré(s) car la preuve requise n\'a pas été téléversée.';
  }

  @override
  String get providerTypeIndividualServicesTitle =>
      'Services que vous fournissez';

  @override
  String get providerTypeIndividualServicesHint =>
      'Sélectionnez les services que vous proposez aux clients.';

  @override
  String get travelNextDetails => 'Suivant : ajouter des détails';

  @override
  String get travelTourQuestion => 'Quels circuits proposez-vous ?';

  @override
  String get travelAlsoDriveGuests => 'Je conduis aussi les visiteurs';

  @override
  String get travelVehicleQuestion => 'Quel véhicule ?';

  @override
  String get travelAgentQuestion => 'Que prenez-vous en charge ?';

  @override
  String get travelRelocationQuestion =>
      'Aidez-vous des personnes à trouver un emploi à l’étranger ?';

  @override
  String get travelYes => 'Oui';

  @override
  String get travelNoOnlyMoving => 'Non, déménagement uniquement';

  @override
  String get travelOperationsQuestion => 'Que gérez-vous ?';

  @override
  String get travelProofStepTitle => 'Justificatifs et disponibilités';

  @override
  String get travelProofSubtitle =>
      'Vous pouvez enregistrer maintenant et envoyer les justificatifs plus tard. Le rôle sera publié après leur approbation.';

  @override
  String get travelYearsExperience => 'Années d’expérience';

  @override
  String get travelWillingToTravel => 'Prêt à voyager ou à déménager';

  @override
  String get travelStepTwoOfThree => 'ÉTAPE 2 SUR 3';

  @override
  String get travelStepThreeOfThree => 'ÉTAPE 3 SUR 3';

  @override
  String get travelNextProofSave => 'Suivant : justificatifs et enregistrer';

  @override
  String get travelUnderOne => 'Moins de 1';

  @override
  String get providerStatusActivated => 'Activée';

  @override
  String providerConfirmActivationTitle(String category) {
    return 'Activer $category';
  }

  @override
  String get providerActionConfirmActivate => 'Confirmer l’activation';

  @override
  String get providerDeletingToday => 'Suppression aujourd’hui';

  @override
  String providerDeletingInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Suppression dans $days jours',
      one: 'Suppression dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get providerActionCancelRemoval => 'Annuler la suppression';

  @override
  String get removeServiceCountdownConfirm =>
      'Cela mettra le service en pause et lancera un compte à rebours de 7 jours avant la suppression définitive de ses informations. Vous pouvez annuler la suppression à tout moment avant la fin du délai.';

  @override
  String get pricingProviderSubtitle =>
      'Faites des offres aux personnes qui ont besoin de vos services';

  @override
  String get pricingProviderFeatureOffers =>
      'Faites des offres dans vos catégories activées';

  @override
  String pricingProviderFeatureRequests(int count) {
    return 'Jusqu’à $count demandes actives';
  }

  @override
  String pricingProviderFeatureResponses(int count) {
    return 'Jusqu’à $count réponses actives';
  }

  @override
  String pricingExactPerDay(String amount) {
    return '$amount par jour';
  }

  @override
  String pricingAboutPerDay(String amount) {
    return 'environ $amount par jour';
  }

  @override
  String pricingSavePercent(int percent) {
    return 'Économisez $percent %';
  }

  @override
  String get pricingPopularBadge => 'Populaire';

  @override
  String get pricingBestValueBadge => 'Meilleur rapport';

  @override
  String get pricingUnavailable => 'Indisponible';

  @override
  String get pricingLoading => 'Chargement…';

  @override
  String categoryActivationStepLabel(int step, int total) {
    return 'ÉTAPE $step SUR $total';
  }

  @override
  String get categoryActivationTitle => 'Votre vérification est terminée';

  @override
  String get categoryActivationSubtitle =>
      'Vos informations ont été vérifiées. Activez cette catégorie pour recevoir des opportunités correspondantes et faire des offres.';

  @override
  String get categoryActivationFeeTitle => 'Frais d\'activation de catégorie';

  @override
  String get categoryActivationOneTimePayment =>
      'Paiement unique d\'activation de catégorie';

  @override
  String get categoryActivationCheckApproved => 'Vérification approuvée';

  @override
  String get categoryActivationCheckSubmitted =>
      'Vérification soumise et en attente d\'examen';

  @override
  String categoryActivationCheckServices(String services) {
    return 'Services sélectionnés : $services';
  }

  @override
  String get categoryActivationCheckConfirmation =>
      'L\'activation sera disponible après confirmation du paiement';

  @override
  String get categoryActivationPayButton => 'Payer et activer la catégorie';

  @override
  String get categoryActivationAlreadyActive =>
      'Cette catégorie est déjà payée et activée pour votre compte.';

  @override
  String get categoryActivationDoneButton => 'Terminé';

  @override
  String get categoryActivationPriceUnavailable =>
      'Le tarif d\'activation n\'est pas encore disponible pour votre marché.';

  @override
  String get categoryActivationRetry => 'Réessayer';

  @override
  String get categoryActivationProcessingStep =>
      'Vérification du statut du paiement…';

  @override
  String categoryActivationSuccessMessage(Object category) {
    return 'Paiement enregistré pour $category. L\'activation sera terminée après confirmation.';
  }

  @override
  String get categoryActivationSeparateFromPlans =>
      'Ce paiement unique est distinct des abonnements Provider Plan et Pro et couvre cette catégorie pour l\'ensemble de votre compte.';

  @override
  String get categoryActivationNotNow => 'Pas maintenant';

  @override
  String get categoryActivationPendingTitle => 'Vérification en cours';

  @override
  String get categoryActivationPendingSubtitle =>
      'Vos informations ont été enregistrées. L\'activation de la catégorie et le paiement seront débloqués une fois votre vérification approuvée.';

  @override
  String get categoryActivationCheckPaymentStatus =>
      'Vérifier le statut du paiement';

  @override
  String get providerFinalSubmittedTitle =>
      'Inscription du prestataire soumise';

  @override
  String get providerFinalSubmittedMessage =>
      'Merci d\'avoir inscrit vos services sur Nipanze. Vos informations de prestataire et vos documents de vérification ont bien été reçus.';

  @override
  String get providerFinalPendingStatus => 'En attente de vérification';

  @override
  String get providerFinalApprovedTitle =>
      'Vérification du prestataire approuvée';

  @override
  String get providerFinalApprovedMessage =>
      'Vos documents de prestataire ont été vérifiés avec succès. Effectuez le paiement d\'activation de la catégorie pour commencer à proposer vos services.';

  @override
  String get providerFinalActivatedTitle => 'Catégorie activée avec succès !';

  @override
  String get providerFinalActivatedMessage =>
      'Votre paiement a été reçu et votre catégorie de prestataire est désormais active. Vous pouvez commencer à proposer vos services sur Nipanze.';

  @override
  String get providerFinalPaidActivatedStatus => 'PAYÉ ET ACTIVÉ';

  @override
  String get providerFinalPaidLabel => 'Payé';

  @override
  String get providerFinalActivatedLabel => 'Activé';

  @override
  String get providerFinalReturnToServices =>
      'Retour aux Services prestataires';

  @override
  String get providerFinalRefreshStatus => 'Actualiser le statut';

  @override
  String get providerFinalPaymentPending =>
      'Paiement en attente de confirmation';

  @override
  String get providerFinalPaymentRequired => 'Paiement requis';

  @override
  String get providerFinalPaymentFailed =>
      'Le paiement a échoué ou a été annulé. Votre vérification reste approuvée — vous pouvez réessayer à tout moment.';

  @override
  String get providerFinalPendingTitle => 'Vérification prestataire en attente';

  @override
  String get providerFinalPendingMessage =>
      'Vos documents de prestataire ont été soumis et sont en cours d\'examen. Vous pourrez payer les frais d\'activation de catégorie une fois approuvés.';

  @override
  String get providerFinalNextStep1 => '1. Nous examinons vos documents';

  @override
  String get providerFinalNextStep2 => '2. Vous payez les frais d\'activation';

  @override
  String get providerFinalNextStep3 =>
      '3. Vous commencez à proposer vos services';

  @override
  String get providerFinalBackToServices => 'Retour aux Services prestataires';

  @override
  String get providerStep4UnderReviewTitle => 'Nous examinons vos documents';

  @override
  String get providerStep4UnderReviewSubtitle => 'Rien à faire pour le moment.';

  @override
  String get providerStep4ApprovedTitle => 'Une dernière étape';

  @override
  String get providerStep4ApprovedSubtitle =>
      'Payez une fois pour activer cette catégorie.';

  @override
  String get providerStep4RejectedTitle =>
      'Vos documents nécessitent des modifications';

  @override
  String providerStep4RejectedSubtitle(String reason) {
    return 'Raison : $reason';
  }

  @override
  String get providerStep4ActivatedTitle => 'Catégorie activée';

  @override
  String providerStep4ActivatedSubtitle(String category) {
    return 'Vous pouvez désormais proposer des services dans $category.';
  }

  @override
  String get providerStep4VerificationLabel => 'Vérification';

  @override
  String get providerStep4PaymentLabel => 'Paiement';

  @override
  String get providerStep4ActivationLabel => 'Activation';

  @override
  String get providerStep4NotApproved => 'Non approuvé';

  @override
  String get providerStep4PriceAfterApproval =>
      'Prix affiché après approbation';

  @override
  String get providerStep4AvailableAfterApproval =>
      'Disponible après approbation';

  @override
  String get providerStep4StartsAfterPayment => 'Commence après le paiement';

  @override
  String get providerStep4OneTimeSeparate =>
      'Paiement unique, distinct des abonnements Plan Prestataire et Pro.';

  @override
  String providerStep4PaidAmount(String amount) {
    return 'Payé · $amount';
  }

  @override
  String get providerStep4Paid => 'Payé';

  @override
  String get providerStep4Activated => 'Activé';

  @override
  String get providerStep4PayToActivate => 'Payer pour activer';

  @override
  String providerStep4PayAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String get providerStep4UpdateDocuments => 'Mettre à jour les documents';

  @override
  String get pesajetUgandaOnly =>
      'PesaJet Mobile Money est actuellement disponible uniquement pour les paiements en Ouganda.';

  @override
  String get pesajetStartFailed =>
      'PesaJet n\'a pas pu démarrer le paiement Mobile Money.';

  @override
  String get paymentExpiredRetry =>
      'La demande de paiement a expiré. Veuillez réessayer.';

  @override
  String get paymentNotCompletedRetry =>
      'Le paiement n\'a pas été effectué. Veuillez réessayer.';

  @override
  String get paymentStatusUnverified =>
      'Le statut du paiement n\'a pas pu être vérifié.';

  @override
  String get paymentApproveOnPhoneProcessing =>
      'Approuvez la demande de paiement sur votre téléphone. Nous vérifions son statut en toute sécurité.';

  @override
  String get paymentPendingTitle => 'Paiement en attente';

  @override
  String get paymentPendingBody =>
      'Approuvez l\'invite Mobile Money sur votre téléphone. Nipanze n\'activera pas votre service tant que PesaJet n\'aura pas confirmé le paiement.';

  @override
  String get paymentCheckStatus => 'Vérifier le statut du paiement';

  @override
  String get paymentContinueInBackground => 'Continuer en arrière-plan';

  @override
  String get paymentCancel => 'Annuler';

  @override
  String get paymentTryAgain => 'Réessayer';
}

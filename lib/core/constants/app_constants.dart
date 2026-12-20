class TableNames {
  TableNames._();

  static const String profiles = 'profiles';
  static const String countries = 'countries';
  static const String currencies = 'currencies';
  static const String subscriptions = 'subscriptions';
  static const String kycVerifications = 'kyc_verifications';
  static const String loanRequests = 'loan_requests';
  static const String borrowerInformation = 'borrower_information';
  static const String loanOffers = 'loan_offers';
  static const String forexRequests = 'forex_requests';
  static const String forexOffers = 'forex_offers';
  static const String forexAgreements = 'forex_agreements';
  static const String forexContactReveals = 'forex_contact_reveals';
  static const String needsRequests = 'needs_requests';
  static const String needCategories = 'need_categories';
  static const String needCapabilities = 'need_capabilities';
  static const String needOffers = 'need_offers';
  static const String needContactReveals = 'need_contact_reveals';
  static const String providerCapabilities = 'provider_capabilities';
  static const String providerRoleQualificationClaims =
      'provider_role_qualification_claims';
  static const String providerCategoryProfiles = 'provider_category_profiles';
  static const String providerCategoryActivations =
      'provider_category_activations';
  static const String providerIdentityPresentations =
      'provider_identity_presentations';
  static const String providerCompanyProfiles = 'provider_company_profiles';
  static const String providerServiceRegistrationDrafts =
      'provider_service_registration_drafts';
  static const String providerCompanyVerificationSubmissions =
      'provider_company_verification_submissions';
  static const String providerCapabilityEvidence =
      'provider_capability_evidence';
  static const String capabilityRoles = 'capability_roles';
  static const String roleKinds = 'role_kinds';
  static const String roleQualifications = 'role_qualifications';
  static const String travelRoleProofRequirements =
      'travel_role_proof_requirements';
  static const String jobProfiles = 'job_profiles';
  static const String jobProfileRoles = 'job_profile_roles';
  static const String jobProfileRoleWorkTypes = 'job_profile_role_work_types';
  static const String jobProfileQualificationAnswers =
      'job_profile_qualification_answers';
  static const String userInterests = 'user_interests';
  static const String userInterestEvents = 'user_interest_events';
  static const String discoveryQuestionTemplates =
      'discovery_question_templates';
  static const String userDiscoveryPlans = 'user_discovery_plans';
  static const String userDiscoveryInteractions = 'user_discovery_interactions';
  static const String agreements = 'agreements';
  static const String watchlist = 'watchlist';
  static const String contactReveals = 'contact_reveals';
  static const String notifications = 'notifications';
  static const String userBlocks = 'user_blocks';
  static const String auditLogs = 'audit_logs';
  static const String systemSettings = 'system_settings';
  static const String refreshTokens = 'refresh_tokens';
  static const String referrals = 'referrals';
  static const String subscriptionPrices = 'subscription_prices';
  static const String verificationRequirements = 'verification_requirements';
}

class ViewNames {
  ViewNames._();

  static const String loanListings = 'v_loan_listings';
  static const String loanListingDetails = 'v_loan_listing_details';
  static const String loanListingDescriptions = 'v_loan_listing_descriptions';
  static const String forexListings = 'v_forex_listings';
  static const String needsListings = 'v_needs_listings';
  static const String providerBadges = 'v_provider_badges';
  static const String myCapabilityStatus = 'v_my_capability_status';
  static const String myCapabilityPolicyStatus =
      'v_my_capability_policy_status';
  static const String myJobProfiles = 'v_my_job_profiles';
  static const String userMarketplaceActivity = 'v_user_marketplace_activity';
  static const String lenderOffers = 'v_lender_offers';
  static const String forexOffers = 'v_forex_offers';
  static const String marketplaceActivity = 'v_marketplace_activity';
  static const String trustProfilePublic = 'v_trust_profile_public';
  static const String trustProfilePro = 'v_trust_profile_pro';
  // Pro Advanced Filters (schema v4.2)
  static const String marketplaceProFilters = 'v_marketplace_pro_filters';
}

class RpcNames {
  RpcNames._();

  static const String acceptOffer = 'accept_offer';
  static const String acceptForexOffer = 'accept_forex_offer';
  static const String acceptNeedOffer = 'accept_need_offer';
  static const String getPublicListingOffers = 'get_public_listing_offers';
  static const String getPublicForexOffers = 'get_public_forex_offers';
  static const String getPublicNeedOffers = 'get_public_need_offers';
  static const String unlockContact = 'unlock_contact';
  static const String unlockForexContact = 'unlock_forex_contact';
  static const String unlockNeedContact = 'unlock_need_contact';
  static const String revealContact = 'reveal_contact';
  static const String submitForexReview = 'submit_forex_review';
  static const String getForYouNeeds = 'get_for_you_needs';
  static const String getProviderOpportunities = 'get_provider_opportunities';
  static const String recordInterestEvent = 'record_interest_event';
  static const String canPerformMarketplaceActivity =
      'can_perform_marketplace_activity';
  static const String saveProviderCapabilities = 'save_provider_capabilities';
  static const String removeProviderCapability = 'remove_provider_capability';
  static const String setProviderCategoryType = 'set_provider_category_type';
  static const String saveCompanyCategory = 'save_company_category';
  static const String submitProviderCompanyVerification =
      'submit_provider_company_verification';
  static const String saveProviderCompanyDocument =
      'save_provider_company_document';
  static const String saveProviderCompanyLogo = 'save_provider_company_logo';
  static const String deleteProviderCompanyDocument =
      'delete_provider_company_document';
  static const String removeProviderRoleQualificationEvidence =
      'remove_provider_role_qualification_evidence';
  static const String getMyProviderCategoryTypes =
      'get_my_provider_category_types';
  static const String getMyProviderIdentity = 'get_my_provider_identity';
  static const String saveProviderIdentityPresentation =
      'save_provider_identity_presentation';
  static const String switchProviderIdentity = 'switch_provider_identity';
  static const String submitProviderCapabilityEvidence =
      'submit_provider_capability_evidence';
  static const String submitProviderRoleQualificationEvidence =
      'submit_provider_role_qualification_evidence';
  static const String getProviderActivationStatus =
      'get_provider_activation_status';
  static const String checkProviderNeedOfferEligibility =
      'check_provider_need_offer_eligibility';
  static const String getProviderActivationPolicy =
      'get_provider_activation_policy';
  static const String getProviderCategoryActivations =
      'get_provider_category_activations';
  static const String activateProviderCapability =
      'activate_provider_capability';
  static const String scheduleProviderCapabilityRemoval =
      'schedule_provider_capability_removal';
  static const String cancelProviderCapabilityRemoval =
      'cancel_provider_capability_removal';
  // Pro Advanced Filters (schema v4.2)
  static const String getMarketplaceProFiltered =
      'get_marketplace_pro_filtered';
}

class StorageKeys {
  StorageKeys._();

  static const String themeMode = 'theme_mode';
  static const String onboardingSeen = 'onboarding_seen';
}

class StorageBuckets {
  StorageBuckets._();

  static const String kycDocuments = 'verification-documents';
  static const String contracts = 'contracts';
  static const String providerEvidence = 'provider-evidence';
}

class AppStrings {
  AppStrings._();

  static const String appName = 'Nipanze';
  static const String tagline = 'Non-custodial loan marketplace for Uganda';
  static const String currency = 'UGX';

  // Error messages (user-facing only — internal codes never shown)
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError =
      'You’re offline · Check your internet connection.';
  static const String sessionExpired =
      'Your session has expired. Please sign in again.';
  static const String kycRequired =
      'Complete KYC verification before posting a listing.';
  static const String subscriptionRequired =
      'An active subscription is required for this action.';

  static String? get nonCustodialDisclaimer => null;
}

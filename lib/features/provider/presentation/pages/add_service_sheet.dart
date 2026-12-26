// lib/features/provider/presentation/pages/add_service_sheet.dart

import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/offline_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/profile_cubit.dart';
import '../../../loan_products/presentation/loan_product_strings.dart';
import '../../../needs/data/needs_repository.dart';
import '../../../needs/domain/models/need_capability.dart';
import '../../../needs/domain/models/need_catalog_localizations.dart';
import '../../../needs/domain/models/need_category.dart';
import '../../domain/entities/provider_capability.dart';
import '../../domain/entities/provider_category_type.dart';
import '../../domain/entities/provider_company_profile.dart';
import '../../domain/entities/provider_service_role.dart';
import '../../domain/entities/travel_work_profile_policy.dart';
import '../../domain/repositories/provider_repository_interface.dart';
import '../cubit/capabilities_cubit.dart';
import '../provider_identity_theme.dart';
import '../widgets/category_activation_step.dart';
import '../widgets/company_details_step.dart';
import '../widgets/provider_flow_progress.dart';

const _marketingServicesSlug = 'marketing_services';
const _audienceCapabilitySlug = 'i_have_an_audience';
const _marketingCapabilitySlugs = {
  'social_media_marketing',
  'influencer_marketing',
  'content_creation',
  'product_reviews',
  'event_promotion',
  'affiliate_marketing',
  'advertising_campaigns',
  'brand_promotion',
  'tiktok_promotion',
  'other_marketing_services',
  _audienceCapabilitySlug,
};

const _otherCatchAllProviderServiceSlugs = <String>{
  'other_technology',
  'other_marketing_services',
  'other_professional',
  'other_events',
  'other_construction',
  'other_energy',
  'other_energy_services',
  'other_logistics',
  'other_machinery',
  'other_agriculture',
  'other_procurement',
  'other_travel',
  'other_travel_services',
  'other_financial_services',
  'other_lifestyle_financing',
  'other_property_services',
};

const _financialCategorySlug = 'financial_services';
const _financeProviderCategorySlugs = <String>{
  'financial_services',
  'investment_services',
  'investment_opportunities',
  'forex_money_services',
  'savings_cooperatives',
};
const _financialMetadataSlugs = {
  'bank_loan_agent',
  'money_lender_private_lender',
  'loan_services',
  'other_financial_services',
};
// Keep the Loans picker focused on concrete financing products. These broad
// catch-all entries overlap every loan type and belong outside this flow.
const _redundantLoanCapabilitySlugs = <String>{
  'loan_services',
  'other_financial_services',
};
const _financialOrderedSlugs = [
  'personal_loan_services',
  'emergency_loan_services',
  'salary_loan_services',
  'medical_financing',
  'business_startup_financing',
  'working_capital_financing',
  'business_expansion_financing',
  'sme_financing',
  'boda_boda_financing',
  'car_financing',
  'tuk_tuk_financing',
  'motorcycle_financing',
  'smartphone_financing',
  'laptop_financing',
  'heavy_machinery_financing',
  'equipment_financing',
  'agricultural_loan_services',
  'livestock_financing',
  'crop_financing',
  'farm_equipment_financing',
  'mortgage_financing',
  'land_financing',
  'property_development_financing',
  'school_fees_financing',
  'university_financing',
  'education_loan_services',
  'travel_financing',
  'wedding_financing',
];

const _financialLoanGroupSlugs = <String, String>{
  'personal_loan_services': 'personal_financing',
  'emergency_loan_services': 'personal_financing',
  'salary_loan_services': 'personal_financing',
  'medical_financing': 'personal_financing',
  'business_startup_financing': 'business_financing',
  'working_capital_financing': 'business_financing',
  'business_expansion_financing': 'business_financing',
  'sme_financing': 'business_financing',
  'boda_boda_financing': 'asset_financing',
  'car_financing': 'asset_financing',
  'tuk_tuk_financing': 'asset_financing',
  'motorcycle_financing': 'asset_financing',
  'smartphone_financing': 'asset_financing',
  'laptop_financing': 'asset_financing',
  'heavy_machinery_financing': 'asset_financing',
  'equipment_financing': 'asset_financing',
  'agricultural_loan_services': 'agricultural_financing',
  'livestock_financing': 'agricultural_financing',
  'crop_financing': 'agricultural_financing',
  'farm_equipment_financing': 'agricultural_financing',
  'mortgage_financing': 'property_financing',
  'land_financing': 'property_financing',
  'property_development_financing': 'property_financing',
  'school_fees_financing': 'education_financing',
  'university_financing': 'education_financing',
  'education_loan_services': 'education_financing',
  'travel_financing': 'lifestyle_financing',
  'wedding_financing': 'lifestyle_financing',
  'loan_services': 'personal_financing',
  'bank_loan_agent': 'personal_financing',
  'money_lender_private_lender': 'personal_financing',
  'other_financial_services': 'personal_financing',
};

const _financeUiGroupNames = <String, String>{
  'loans': 'Loans',
  'forex': 'Forex',
  'saccos_cooperatives': 'SACCOs & Cooperatives',
  'investment_opportunities': 'Investment Opportunities',
  'investment_services': 'Investment Services',
};

const _loanFinancingGroupSlugs = <String>{
  'personal_financing',
  'business_financing',
  'asset_financing',
  'agricultural_financing',
  'property_financing',
  'education_financing',
  'lifestyle_financing',
};

const _loanMainGroupNames = <String, String>{
  'personal_financing': 'Personal Financing',
  'business_financing': 'Business Financing',
  'asset_financing': 'Asset Financing',
  'property_financing': 'Property Financing',
};

List<(String?, String?, List<NeedCapability>)> _loanMainGroups(
  List<(String?, String?, List<NeedCapability>)> groups,
) {
  final merged = <String, List<NeedCapability>>{};
  for (final (slug, _, capabilities) in groups) {
    final mainSlug = switch (slug) {
      'agricultural_financing' ||
      'education_financing' ||
      'lifestyle_financing' =>
        'personal_financing',
      _ => slug ?? 'personal_financing',
    };
    merged.putIfAbsent(mainSlug, () => []).addAll(capabilities);
  }
  const order = [
    'personal_financing',
    'business_financing',
    'asset_financing',
    'property_financing',
  ];
  return order
      .where(merged.containsKey)
      .map((slug) => (
            slug,
            _loanMainGroupNames[slug] ?? 'Personal Loans',
            merged[slug]!,
          ))
      .toList();
}

List<String> _selectedLoanMainGroupNames(
  List<NeedCapability> capabilities,
  Set<String> selected,
) {
  final groups = <String, List<NeedCapability>>{};
  for (final capability in capabilities) {
    if (!selected.contains(capability.slug)) continue;
    final group = _financialLoanGroupSlugs[capability.slug];
    if (group != null) {
      groups.putIfAbsent(group, () => []).add(capability);
    }
  }
  return _loanMainGroups(
    groups.entries.map((entry) => (entry.key, null, entry.value)).toList(),
  ).map((group) => group.$2!).toList();
}

const _directIdentityGateCategorySlugs = <String>{
  'pets_animal_services',
  'investment_services',
  'investment_opportunities',
  'forex_money_services',
  'savings_cooperatives',
  'construction_building',
  'machinery_equipment',
  'technology_digital',
  'business_professional_services',
  'marketing_promotion',
  'health_medical',
};

List<NeedCapability> _travelCompanyCapabilities(
  List<NeedCapability> capabilities,
) {
  const visibleSlugs = <String>{
    'flight_tickets',
    'hotel_accommodation',
    'airport_transfers',
    'tour_packages',
    'visa_assistance',
    'travel_insurance',
    'hajj_umrah',
    'international_relocation',
  };
  return capabilities
      .where((capability) => visibleSlugs.contains(capability.slug))
      .map((capability) {
    final group = switch (capability.slug) {
      'flight_tickets' ||
      'hotel_accommodation' ||
      'airport_transfers' ||
      'tour_packages' =>
        ('bookings', 'Bookings'),
      'visa_assistance' || 'travel_insurance' => (
          'documents_cover',
          'Documents & Cover'
        ),
      _ => ('specialised', 'Specialised'),
    };
    final name = capability.slug == 'visa_assistance'
        ? 'Visas & Travel Documents'
        : capability.slug == 'hotel_accommodation'
            ? 'Accommodation'
            : capability.name;
    return NeedCapability(
      slug: capability.slug,
      categorySlug: capability.categorySlug,
      name: name,
      baseName: capability.baseName,
      isActive: capability.isActive,
      uiGroupSlug: capability.uiGroupSlug,
      serviceGroupSlug: group.$1,
      serviceGroupName: group.$2,
      serviceSortOrder: capability.serviceSortOrder,
      verificationPolicy: capability.verificationPolicy,
    );
  }).toList();
}

String _roleDisplayName(BuildContext context, ProviderServiceRole role) {
  final locale = Localizations.localeOf(context).languageCode;
  return NeedCatalogLocalizations.providerRoleName(locale, role.slug) ??
      role.name;
}

String _roleQuestion(BuildContext context, ProviderServiceRole role) {
  final locale = Localizations.localeOf(context).languageCode;
  if (role.categorySlug == 'pets_animal_services') {
    return NeedCatalogLocalizations.providerAnimalQuestion(
      locale,
      role.slug,
      role.kindQuestion ?? 'Which animals do you work with?',
    );
  }
  return role.kindQuestion ?? 'Which kind do you do?';
}

String _roleKindName(BuildContext context, ProviderRoleOption kind) =>
    NeedCatalogLocalizations.providerAnimalName(
      Localizations.localeOf(context).languageCode,
      kind.slug,
      kind.name,
    );

String _roleQualificationName(
  BuildContext context,
  ProviderRoleQualification qualification,
) =>
    NeedCatalogLocalizations.providerQualificationName(
      Localizations.localeOf(context).languageCode,
      qualification.slug,
      qualification.name,
    );

List<ProviderServiceRole> _dedupeServiceRoles(
  List<ProviderServiceRole> roles,
) {
  final seenNames = <String>{};
  return roles.where((role) {
    final normalizedName =
        role.name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
    final key = '${role.categorySlug ?? ''}:$normalizedName';
    return normalizedName.isNotEmpty && seenNames.add(key);
  }).toList();
}

String _financeUiGroupSlug(NeedCapability capability) {
  final serviceGroup = capability.serviceGroupSlug?.trim();
  if (_loanFinancingGroupSlugs.contains(serviceGroup)) return 'loans';
  if (_financeUiGroupNames.containsKey(serviceGroup)) return serviceGroup!;
  final configured = capability.uiGroupSlug?.trim();
  if (_financeUiGroupNames.containsKey(configured)) return configured!;
  if (_financialLoanGroupSlugs.containsKey(capability.slug)) return 'loans';
  final slug = capability.slug;
  if (slug.contains('forex') || slug == 'money_transfer') return 'forex';
  if (slug.contains('sacco') ||
      slug.contains('vsla') ||
      slug.contains('cooperative') ||
      slug.contains('chama')) {
    return 'saccos_cooperatives';
  }
  return 'investment_opportunities';
}

const _providerCategoryOrder = <String, int>{
  'technology_digital': 0,
  'marketing_promotion': 1,
  'business_professional_services': 2,
  'education_training': 3,
  'events_production': 4,
  'events_celebrations': 4,
  'weddings_celebrations': 4,
  'photo_video_music_talent': 5,
  'photo_video_talent': 5,
  'music_video': 5,
  'beauty_fashion_styling': 6,
  'construction_building': 7,
  'energy_utilities': 8,
  'transport_logistics': 9,
  'machinery_equipment': 10,
  'agriculture_agribusiness': 11,
  'pets_animal_services': 12,
  'procurement_sourcing': 13,
  'travel_international': 14,
  'domestic_household': 15,
  'health_medical': 16,
  'traditional_cultural': 17,
  'business_investment': 18,
  'financial_services': 19,
  'investment_services': 20,
  'investment_opportunities': 21,
  'forex_money_services': 22,
  'savings_cooperatives': 23,
  'property_real_estate': 24,
};

String _providerCategoryName(NeedCategory category, String? localeCode) =>
    category.localizedName(localeCode);

String? _providerSafetyNotice(AppLocalizations l10n, String? slug) =>
    switch (slug) {
      'health_medical' => l10n.providerSafetyMedical,
      'business_investment' ||
      'investment_services' ||
      'investment_opportunities' =>
        l10n.providerSafetyInvestment,
      'traditional_cultural' => l10n.providerSafetyTraditional,
      'beauty_fashion_styling' => l10n.providerSafetyWellness,
      'education_training' => l10n.providerSafetyAcademic,
      'domestic_household' => l10n.providerSafetyDomestic,
      _ => null,
    };

class ProviderCapabilitySelection {
  const ProviderCapabilitySelection({
    required this.slugs,
    this.metadataBySlug = const {},
    this.categorySlug,
    this.categoryName,
    this.workRoles = const [],
    this.workMetadataByRole = const {},
    this.companyPath = false,
    this.identityType,
    this.registrationSubmitted = false,
    this.roleEvidenceDrafts = const [],
    this.identitySwitchCompleted = false,
    this.capabilitiesSaved = false,
  });

  final List<String> slugs;
  final Map<String, Map<String, dynamic>> metadataBySlug;
  final String? categorySlug;
  final String? categoryName;
  final List<String> workRoles;
  final Map<String, Map<String, dynamic>> workMetadataByRole;
  final bool companyPath;
  final String? identityType;
  final bool registrationSubmitted;
  final List<PendingRoleEvidenceDraft> roleEvidenceDrafts;
  final bool identitySwitchCompleted;
  final bool capabilitiesSaved;
}

class PendingRoleEvidenceDraft {
  const PendingRoleEvidenceDraft({
    required this.roleSlug,
    required this.roleCapabilitySlug,
    required this.qualificationSlug,
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  final String roleSlug;
  final String roleCapabilitySlug;
  final String qualificationSlug;
  final String fileName;
  final String mimeType;
  final Uint8List bytes;
}

class _CompanyRegistrationDraft {
  const _CompanyRegistrationDraft({
    required this.categorySlug,
    required this.step,
    required this.selectedServices,
    required this.serviceGroupSlug,
    required this.entitySubtype,
    required this.companyProfile,
    required this.identityPresentation,
    required this.representativeAuthorized,
  });

  static _CompanyRegistrationDraft? fromRow(Map<String, dynamic> row) {
    final payload = row['draft'];
    if (payload is! Map) return null;
    final values = payload.cast<String, dynamic>();
    final step = int.tryParse(values['step']?.toString() ?? '');
    final categorySlug = row['category_slug']?.toString();
    if ((step != 1 && step != 5) ||
        categorySlug == null ||
        categorySlug.isEmpty) {
      return null;
    }
    final presentation = values['identity_presentation'];
    final companyProfile = values['company_profile'];
    return _CompanyRegistrationDraft(
      categorySlug: categorySlug,
      step: step!,
      selectedServices: (values['selected_services'] as List? ?? const [])
          .map((value) => value.toString())
          .toSet(),
      serviceGroupSlug: values['service_group_slug']?.toString(),
      entitySubtype: values['entity_subtype']?.toString(),
      companyProfile:
          companyProfile is Map ? companyProfile.cast<String, dynamic>() : null,
      identityPresentation:
          presentation is Map ? presentation.cast<String, dynamic>() : const {},
      representativeAuthorized: values['representative_authorized'] == true,
    );
  }

  final String categorySlug;
  final int step;
  final Set<String> selectedServices;
  final String? serviceGroupSlug;
  final String? entitySubtype;
  final Map<String, dynamic>? companyProfile;
  final Map<String, dynamic> identityPresentation;
  final bool representativeAuthorized;

  Map<String, dynamic> toJson() => {
        'step': step,
        'selected_services': selectedServices.toList(),
        'service_group_slug': serviceGroupSlug,
        'entity_subtype': entitySubtype,
        'company_profile': companyProfile,
        'identity_presentation': identityPresentation,
        'representative_authorized': representativeAuthorized,
      };
}

/// Bottom sheet for adding provider capabilities and work profiles.
class AddServiceSheet extends StatefulWidget {
  const AddServiceSheet({
    super.key,
    required this.existingSlugs,
    this.existingCapabilities = const [],
    this.existingAudienceMetadata,
    this.existingFinancialMetadata,
    this.preselectedCategorySlug,
    this.initialCategoryActivationStep = false,
    this.defaultCurrency = 'UGX',
    this.initialPersonalName,
    this.initialContactEmail,
    this.initialContactPhone,
    this.initialUserId,
    this.initialDistrict,
    this.initialPersonalAvatarUrl,
    required this.needsRepository,
    required this.providerRepository,
    this.capabilityProfilesEnabled = true,
    this.workProfilesEnabled = true,
    this.initialJobsMode = false,
    this.initialProofRoleSlug,
    this.serviceOnlyForOffer = false,
    this.requiredCapabilitySlug,
    this.initialCompanyCertification = false,
    this.onFinancialServicesContinue,
    this.previewMode = false,
  });

  final Set<String> existingSlugs;
  final List<ProviderCapability> existingCapabilities;
  final Map<String, dynamic>? existingAudienceMetadata;
  final Map<String, dynamic>? existingFinancialMetadata;
  final String? preselectedCategorySlug;
  final bool initialCategoryActivationStep;
  final String defaultCurrency;
  final String? initialPersonalName;
  final String? initialContactEmail;
  final String? initialContactPhone;
  final String? initialUserId;
  final String? initialDistrict;
  final String? initialPersonalAvatarUrl;
  final NeedsRepository needsRepository;
  final IProviderRepository providerRepository;
  final bool capabilityProfilesEnabled;
  final bool workProfilesEnabled;
  final bool initialJobsMode;
  final String? initialProofRoleSlug;
  final bool serviceOnlyForOffer;
  final String? requiredCapabilitySlug;
  final bool initialCompanyCertification;
  final Future<String?> Function(ProviderCapabilitySelection selection)?
      onFinancialServicesContinue;
  final bool previewMode;

  static Future<ProviderCapabilitySelection?> show(
    BuildContext context, {
    required Set<String> existingSlugs,
    List<ProviderCapability> existingCapabilities = const [],
    Map<String, dynamic>? existingAudienceMetadata,
    Map<String, dynamic>? existingFinancialMetadata,
    required NeedsRepository needsRepository,
    required IProviderRepository providerRepository,
    bool capabilityProfilesEnabled = true,
    bool workProfilesEnabled = true,
    bool initialJobsMode = false,
    String? initialProofRoleSlug,
    bool serviceOnlyForOffer = false,
    String? requiredCapabilitySlug,
    bool initialCompanyCertification = false,
    Future<String?> Function(ProviderCapabilitySelection selection)?
        onFinancialServicesContinue,
    bool previewMode = false,
    String? preselectedCategorySlug,
    bool initialCategoryActivationStep = false,
    String defaultCurrency = 'UGX',
    String? initialPersonalName,
    String? initialContactEmail,
    String? initialContactPhone,
    String? initialUserId,
    String? initialDistrict,
    String? initialPersonalAvatarUrl,
  }) {
    return showModalBottomSheet<ProviderCapabilitySelection>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                // Use maybePop so PopScope.canPop (which blocks dismissal
                // while financial services are being saved) is respected.
                Navigator.of(sheetContext).maybePop();
              },
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AddServiceSheet(
              existingSlugs: existingSlugs,
              existingCapabilities: existingCapabilities,
              existingAudienceMetadata: existingAudienceMetadata,
              existingFinancialMetadata: existingFinancialMetadata,
              preselectedCategorySlug: preselectedCategorySlug,
              initialCategoryActivationStep: initialCategoryActivationStep,
              defaultCurrency: defaultCurrency,
              initialPersonalName: initialPersonalName,
              initialContactEmail: initialContactEmail,
              initialContactPhone: initialContactPhone,
              initialUserId: initialUserId,
              initialDistrict: initialDistrict,
              initialPersonalAvatarUrl: initialPersonalAvatarUrl,
              needsRepository: needsRepository,
              providerRepository: providerRepository,
              capabilityProfilesEnabled: capabilityProfilesEnabled,
              workProfilesEnabled: workProfilesEnabled,
              initialJobsMode: initialJobsMode,
              initialProofRoleSlug: initialProofRoleSlug,
              serviceOnlyForOffer: serviceOnlyForOffer,
              requiredCapabilitySlug: requiredCapabilitySlug,
              initialCompanyCertification: initialCompanyCertification,
              onFinancialServicesContinue: onFinancialServicesContinue,
              previewMode: previewMode,
            ),
          ),
        ],
      ),
    );
  }

  @override
  State<AddServiceSheet> createState() => _AddServiceSheetState();
}

class _IdentityWizardSnapshot {
  const _IdentityWizardSnapshot({
    required this.step,
    required this.selected,
    required this.selectedRoles,
    required this.selectedServiceGroupSlug,
    required this.selectedFinanceUiGroupSlug,
    required this.currentRoleIndex,
    required this.kindsByRole,
    required this.otherAnimalsByRole,
    required this.qualificationsByRole,
    required this.answersByRole,
    required this.yearsExperienceByRole,
    required this.availabilityByRole,
    required this.languagesByRole,
    required this.willingToTravelByRole,
    required this.expectedPayAmountByRole,
    required this.expectedPayPeriodByRole,
    required this.identityPresentation,
    required this.audiencePlatforms,
  });

  final int step;
  final Set<String> selected;
  final Set<String> selectedRoles;
  final String? selectedServiceGroupSlug;
  final String? selectedFinanceUiGroupSlug;
  final int currentRoleIndex;
  final Map<String, Set<String>> kindsByRole;
  final Map<String, String> otherAnimalsByRole;
  final Map<String, Set<String>> qualificationsByRole;
  final Map<String, String> answersByRole;
  final Map<String, String> yearsExperienceByRole;
  final Map<String, String> availabilityByRole;
  final Map<String, Set<String>> languagesByRole;
  final Map<String, bool> willingToTravelByRole;
  final Map<String, String> expectedPayAmountByRole;
  final Map<String, String> expectedPayPeriodByRole;
  final Map<String, dynamic> identityPresentation;
  final Set<String> audiencePlatforms;
}

class _AddServiceSheetState extends State<AddServiceSheet> {
  // Steps: 0 categories, 8 subcategories, 4 provider type, 1 services/roles,
  // 2-3 Individual role details, 5 Company details and proof.
  int _step = 0;
  NeedCategory? _selectedCategory;
  List<NeedCategory> _categories = [];
  Map<String, ProviderCategoryType> _categoryTypes = const {};
  List<NeedCapability> _categoryCapabilities = [];
  String? _selectedServiceGroupSlug;
  String? _selectedFinanceUiGroupSlug;
  List<ProviderServiceRole> _categoryRoles = [];
  List<TravelProofRequirement> _travelProofRequirements =
      TravelWorkProfilePolicy.requirements;
  Set<String> _identityExistingSlugs = {};
  final Set<String> _selected = {};

  // Work profile selection state
  final Set<String> _selectedRoles = {};
  final Set<String> _removingRoleSlugs = {};
  final Map<String, List<Map<String, dynamic>>> _roleClaimStateOverrides = {};
  int _currentRoleIndex = 0;
  final Map<String, Set<String>> _kindsByRole = {};
  final Map<String, String> _otherAnimalsByRole = {};
  final Map<String, Set<String>> _qualificationsByRole = {};
  final Map<String, String> _answersByRole = {};
  final Map<String, String> _yearsExperienceByRole = {};
  final Map<String, String> _availabilityByRole = {};
  final Map<String, Set<String>> _languagesByRole = {};
  bool _sharedPreferencesPrefilled = false;
  final Map<String, bool> _willingToTravelByRole = {};
  final Map<String, String> _expectedPayAmountByRole = {};
  final Map<String, String> _expectedPayPeriodByRole = {};
  final List<PendingRoleEvidenceDraft> _roleEvidenceDrafts = [];

  // Audience metadata
  final Set<String> _audiencePlatforms = {};
  final _audienceCountController = TextEditingController();
  final _audienceLocationController = TextEditingController();
  final _audienceInterestController = TextEditingController();

  // Financial services metadata
  final _institutionController = TextEditingController();
  final _roleController = TextEditingController();
  bool _showProfessionalTag = true;
  bool _allowInstitutionMatching = false;
  bool _showAudience = false;
  bool _loading = true;
  ProviderCategoryType? _providerType;
  ProviderCategoryType? _previewIdentityType;
  ProviderCategoryType? _previewCurrentIdentityType;
  ProviderCategoryType? _destinationDraftIdentity;
  String? _previewOriginCategorySlug;
  late bool _previewMode = widget.previewMode;
  bool _providerTypeRequired = false;
  bool _categoryWorkProfilesEnabled = false;
  bool _savingProviderType = false;
  String? _providerTypeError;
  ProviderEntitySubtype? _providerEntitySubtype;
  ProviderCompanyProfile? _companyProfile;
  List<Map<String, dynamic>> _companyVerificationSubmissions = const [];
  bool _loadingCompanyDetails = false;
  bool _savingCompanyDetails = false;
  bool _companyRegistrationSaved = false;
  bool _companyRegistrationSubmitted = false;
  bool _individualRegistrationSubmitted = false;
  bool _draftSaveErrorShown = false;
  bool _savingDestinationDraft = false;
  Timer? _companyDraftSaveTimer;
  Future<void> _companyDraftSaveQueue = Future<void>.value();
  bool _savingFinancialServices = false;
  bool _showFinancialServicesPreview = false;
  ProviderCategoryType? _savedProviderType;
  Map<String, dynamic> _identityPresentation = {};
  int _pendingIdentityOffers = 0;
  int _activeIdentityCapabilities = 0;
  Map<String, int> _identityActiveCounts = const {};
  bool _representativeAuthorized = false;
  bool _initialProofDestinationOpened = false;
  String _personalDisplayName = '';
  String _representativeProfileName = '';
  String? _personalAvatarUrl;
  String _companyDisplayName = '';
  String _companyPreviewName = '';
  Uint8List? _companyLogoPreviewBytes;
  final Map<String, _IdentityWizardSnapshot> _identityWizardSnapshots = {};

  bool get _isPreviewMode => _previewMode;

  @override
  void initState() {
    super.initState();
    final audience = widget.existingAudienceMetadata;
    if (widget.existingSlugs.contains(_audienceCapabilitySlug)) {
      _selected.add(_audienceCapabilitySlug);
      _audiencePlatforms.addAll(
        (audience?['audience_platforms'] as List? ?? const [])
            .map((platform) => platform.toString()),
      );
      _audienceCountController.text =
          audience?['audience_followers_count']?.toString() ?? '';
      _audienceLocationController.text =
          audience?['audience_main_location']?.toString() ?? '';
      _audienceInterestController.text =
          audience?['audience_main_interest']?.toString() ?? '';
    }

    final financial = widget.existingFinancialMetadata;
    if (financial != null) {
      _institutionController.text = financial['institution']?.toString() ?? '';
      _roleController.text = financial['role']?.toString() ?? '';
      _showProfessionalTag =
          financial['show_professional_tag'] as bool? ?? true;
      _allowInstitutionMatching =
          financial['allow_institution_matching'] as bool? ?? false;
    }

    _loadCategories();
  }

  @override
  void dispose() {
    _companyDraftSaveTimer?.cancel();
    _audienceCountController.dispose();
    _audienceLocationController.dispose();
    _audienceInterestController.dispose();
    _institutionController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildWorkMetadata(String roleSlug) {
    final sharedRoleSlug = _selectedRoles.firstOrNull ?? roleSlug;
    final preferenceRoleSlug =
        _selectedCategory?.slug == TravelWorkProfilePolicy.categorySlug
            ? sharedRoleSlug
            : roleSlug;
    final selectedKinds = _kindsByRole[roleSlug] ?? <String>{};
    final qualificationIds = {...?_qualificationsByRole[roleSlug]};
    if (_selectedCategory?.slug == TravelWorkProfilePolicy.categorySlug) {
      qualificationIds.addAll(
        TravelWorkProfilePolicy.requiredFor(
          selectedRoles: _selectedRoles,
          kindsByRole: _kindsByRole,
          answersByRole: _answersByRole,
          policy: _travelProofRequirements,
        )
            .where((requirement) => requirement.roleSlug == roleSlug)
            .map((requirement) => requirement.qualificationSlug),
      );
    }
    return {
      'role_id': roleSlug,
      'is_role_active': true,
      'kind_ids': selectedKinds.toList(),
      if (_otherAnimalsByRole[roleSlug]?.trim().isNotEmpty == true)
        'other_animals_description': _otherAnimalsByRole[roleSlug]!.trim(),
      'qualification_ids': qualificationIds.toList(),
      if (_selectedCategory?.slug == TravelWorkProfilePolicy.categorySlug)
        'travel_answers': {
          if (_answersByRole[roleSlug] != null)
            'jobs_abroad': _answersByRole[roleSlug],
        },
      if (_yearsExperienceByRole[preferenceRoleSlug] != null)
        'years_experience': _yearsExperienceByRole[preferenceRoleSlug],
      if (_availabilityByRole[preferenceRoleSlug] != null)
        'availability': _availabilityByRole[preferenceRoleSlug],
      'languages':
          (_languagesByRole[preferenceRoleSlug] ?? {'English'}).toList(),
      'willing_to_travel': _willingToTravelByRole[preferenceRoleSlug] ?? false,
      if (_expectedPayAmountByRole[roleSlug] != null &&
          _expectedPayAmountByRole[roleSlug]!.isNotEmpty)
        'expected_pay': {
          'amount': int.tryParse(_expectedPayAmountByRole[roleSlug]!),
          'period': _expectedPayPeriodByRole[roleSlug] ?? 'month',
          'currency': widget.defaultCurrency,
        },
    };
  }

  void _hydrateRoleDraft(String roleSlug, Map<String, dynamic> metadata) {
    _kindsByRole[roleSlug] = (metadata['kind_ids'] as List? ?? const [])
        .map((value) => value.toString())
        .toSet();
    _qualificationsByRole[roleSlug] =
        (metadata['qualification_ids'] as List? ?? const [])
            .map((value) => value.toString())
            .toSet();
    final travelAnswers = metadata['travel_answers'];
    if (travelAnswers is Map && travelAnswers['jobs_abroad'] != null) {
      _answersByRole[roleSlug] = travelAnswers['jobs_abroad'].toString();
    }
    if (metadata['other_animals_description'] != null) {
      _otherAnimalsByRole[roleSlug] =
          metadata['other_animals_description'].toString();
    }
    if (metadata['years_experience'] != null) {
      _yearsExperienceByRole[roleSlug] =
          metadata['years_experience'].toString();
    }
    if (metadata['availability'] != null) {
      _availabilityByRole[roleSlug] = metadata['availability'].toString();
    }
    final languages = metadata['languages'] as List?;
    if (languages != null && languages.isNotEmpty) {
      _languagesByRole[roleSlug] =
          languages.map((value) => value.toString()).toSet();
    }
    _willingToTravelByRole[roleSlug] =
        metadata['willing_to_travel'] as bool? ?? false;
    final expectedPay = metadata['expected_pay'];
    if (expectedPay is Map) {
      if (expectedPay['amount'] != null) {
        _expectedPayAmountByRole[roleSlug] = expectedPay['amount'].toString();
      }
      if (expectedPay['period'] != null) {
        _expectedPayPeriodByRole[roleSlug] = expectedPay['period'].toString();
      }
    }
  }

  Map<String, dynamic>? _roleMetadataForCapability(
    ProviderCapability capability,
    String roleSlug,
  ) {
    final roles = capability.metadata['roles'];
    if (roles is List) {
      final role = roles
          .whereType<Map>()
          .where((entry) => entry['role_id']?.toString() == roleSlug)
          .firstOrNull;
      return role?.cast<String, dynamic>();
    }

    final metadataRoleSlug = capability.metadata['role_id']?.toString();
    final capabilityRoleSlug =
        capability.capabilitySlug.replaceFirst('work_', '');
    if (metadataRoleSlug != null && metadataRoleSlug != roleSlug) return null;
    if (metadataRoleSlug == null && capabilityRoleSlug != roleSlug) return null;
    return capability.metadata;
  }

  void _prefillWorkPreferencesFromAnotherCategory(
    String categorySlug,
    List<ProviderServiceRole> roles,
  ) {
    final source = widget.existingCapabilities.where((capability) {
      if (!capability.isWork ||
          capability.categorySlug == null ||
          capability.categorySlug == categorySlug ||
          capability.metadata['is_role_active'] == false) {
        return false;
      }
      final availability = capability.metadata['availability']?.toString();
      final languages = capability.metadata['languages'] as List?;
      return (availability != null && availability.isNotEmpty) ||
          (languages != null && languages.isNotEmpty);
    }).firstOrNull;
    if (source == null) return;

    final availability = source.metadata['availability']?.toString();
    final languages = (source.metadata['languages'] as List? ?? const [])
        .map((value) => value.toString())
        .where((language) => language.isNotEmpty)
        .toSet();
    for (final role in roles) {
      if (!_availabilityByRole.containsKey(role.slug) &&
          availability != null &&
          availability.isNotEmpty) {
        _availabilityByRole[role.slug] = availability;
        _sharedPreferencesPrefilled = true;
      }
      if (!_languagesByRole.containsKey(role.slug) && languages.isNotEmpty) {
        _languagesByRole[role.slug] = {...languages};
        _sharedPreferencesPrefilled = true;
      }
    }
  }

  ProviderCapabilitySelection _selection({
    bool? capabilitiesSaved,
    bool registrationSubmitted = false,
  }) {
    if (_isPreviewMode) {
      return ProviderCapabilitySelection(
        slugs: const [],
        companyPath: _savedProviderType == ProviderCategoryType.company,
        identityType: _savedProviderType?.name ?? 'individual',
      );
    }
    final slugs = <String>[];
    slugs.addAll(_selected);
    final metadataBySlug = <String, Map<String, dynamic>>{};

    if (_selected.contains(_audienceCapabilitySlug)) {
      metadataBySlug[_audienceCapabilitySlug] = {
        ...?metadataBySlug[_audienceCapabilitySlug],
        'audience_platforms': _audiencePlatforms.toList(),
        'audience_followers_count': int.tryParse(
          _audienceCountController.text.trim(),
        ),
        'audience_main_location': _audienceLocationController.text.trim(),
        'audience_main_interest': _audienceInterestController.text.trim(),
      };
    }

    final financialSelected = _selected.intersection(_financialMetadataSlugs);
    if (financialSelected.isNotEmpty) {
      final institution = _institutionController.text.trim();
      final role = _roleController.text.trim();
      for (final slug in financialSelected) {
        metadataBySlug[slug] = {
          ...?metadataBySlug[slug],
          if (institution.isNotEmpty) 'institution': institution,
          if (role.isNotEmpty) 'role': role,
          'show_professional_tag': _showProfessionalTag,
          'allow_institution_matching': _allowInstitutionMatching,
        };
      }
    }

    final workMetadataByRole = <String, Map<String, dynamic>>{};
    final companyPath = _providerType == ProviderCategoryType.company &&
        widget.initialProofRoleSlug == null;
    final canEditWorkRoles = _categoryWorkProfilesEnabled &&
        !widget.serviceOnlyForOffer &&
        (_providerType == ProviderCategoryType.individual ||
            widget.initialProofRoleSlug != null);
    if (canEditWorkRoles) {
      for (final roleSlug in _selectedRoles) {
        workMetadataByRole[roleSlug] = _buildWorkMetadata(roleSlug);
        final role = _categoryRoles.firstWhere(
          (r) => r.slug == roleSlug,
          orElse: () => ProviderServiceRole(
            slug: roleSlug,
            name: roleSlug,
            categorySlug: _selectedCategory?.slug ?? '',
            capabilitySlug: 'work_$roleSlug',
            kindQuestion: '',
          ),
        );
        final capSlug = role.capabilitySlug ?? 'work_${role.slug}';
        if (!slugs.contains(capSlug)) {
          slugs.add(capSlug);
        }
        metadataBySlug[capSlug] = _buildWorkMetadata(roleSlug);
      }
    } else if (!companyPath) {
      // Keep saved roles intact while the category's role feature is disabled.
      for (final role in _categoryRoles) {
        final capSlug = role.capabilitySlug ?? 'work_${role.slug}';
        if (widget.existingSlugs.contains(capSlug)) slugs.add(capSlug);
      }
      for (final capability in widget.existingCapabilities) {
        if (capability.isWork &&
            capability.categorySlug == _selectedCategory?.slug &&
            !slugs.contains(capability.capabilitySlug)) {
          slugs.add(capability.capabilitySlug);
        }
      }
    }

    return ProviderCapabilitySelection(
      slugs: slugs,
      metadataBySlug: metadataBySlug,
      categorySlug: _selectedCategory?.slug,
      categoryName: _selectedCategory == null
          ? null
          : _providerCategoryName(
              _selectedCategory!,
              Localizations.localeOf(context).languageCode,
            ),
      workRoles: canEditWorkRoles ? _selectedRoles.toList() : const [],
      workMetadataByRole: workMetadataByRole,
      roleEvidenceDrafts: List.unmodifiable(_roleEvidenceDrafts.where(
        (draft) => _selectedRoles.contains(draft.roleSlug),
      )),
      companyPath: companyPath,
      identityType: (_providerType ?? _savedProviderType)?.name ?? 'individual',
      registrationSubmitted: registrationSubmitted,
      capabilitiesSaved: capabilitiesSaved ?? false,
    );
  }

  Future<void> _continueFinancialServices() async {
    if (_isPreviewMode) {
      _showReadOnlyMessage();
      return;
    }
    if (_savingFinancialServices) return;
    final save = widget.onFinancialServicesContinue;
    if (save == null) {
      Navigator.of(context).pop(_selection());
      return;
    }

    setState(() => _savingFinancialServices = true);
    try {
      final errorMessage = await save(_selection());
      if (!mounted) return;
      if (errorMessage == null) {
        final result = _selection(
          capabilitiesSaved: true,
          registrationSubmitted: true,
        );
        setState(() => _savingFinancialServices = false);
        if (!mounted) return;
        Navigator.of(context).pop(result);
        return;
      }
      setState(() => _savingFinancialServices = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingFinancialServices = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(userFacingErrorMessage(error))),
      );
    }
  }

  void _previewFinancialServices() {
    setState(() => _showFinancialServicesPreview = true);
  }

  void _saveIndividualFinanceServices() {
    if (_isPreviewMode) {
      unawaited(_savePreviewDraft());
      return;
    }
    Navigator.of(context).pop(_selection());
  }

  void _showReadOnlyMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Switch identities to make changes.'),
      ),
    );
  }

  ProviderCategoryType _otherIdentity(ProviderCategoryType type) =>
      type == ProviderCategoryType.company
          ? ProviderCategoryType.individual
          : ProviderCategoryType.company;

  String _identityWizardKey(
    String categorySlug,
    ProviderCategoryType identity,
  ) =>
      '${widget.initialUserId ?? 'anonymous'}|$categorySlug|${identity.name}';

  int _sanitizeStepForIdentity(
    int step,
    ProviderCategoryType? identity, {
    required bool hasSelectedRoles,
  }) {
    if (identity == ProviderCategoryType.company) {
      if (step == 2 || step == 3) return 1;
      return step;
    }
    if (identity == ProviderCategoryType.individual) {
      if (step == 5) return 1;
      if ((step == 2 || step == 3) && !hasSelectedRoles) return 1;
      return step;
    }
    return step;
  }

  void _saveInMemoryWizardSnapshot({
    ProviderCategoryType? identity,
  }) {
    final categorySlug = _selectedCategory?.slug;
    final snapshotIdentity = identity ??
        _providerType ??
        (_isPreviewMode ? _previewIdentityType : _savedProviderType);
    if (categorySlug == null || snapshotIdentity == null) return;
    final safeStep = _sanitizeStepForIdentity(
      _step,
      snapshotIdentity,
      hasSelectedRoles: _selectedRoles.isNotEmpty,
    );
    _identityWizardSnapshots[
            _identityWizardKey(categorySlug, snapshotIdentity)] =
        _IdentityWizardSnapshot(
      step: safeStep,
      selected: Set<String>.of(_selected),
      selectedRoles: Set<String>.of(_selectedRoles),
      selectedServiceGroupSlug: _selectedServiceGroupSlug,
      selectedFinanceUiGroupSlug: _selectedFinanceUiGroupSlug,
      currentRoleIndex: _currentRoleIndex,
      kindsByRole: {
        for (final entry in _kindsByRole.entries)
          entry.key: Set<String>.of(entry.value),
      },
      otherAnimalsByRole: Map<String, String>.of(_otherAnimalsByRole),
      qualificationsByRole: {
        for (final entry in _qualificationsByRole.entries)
          entry.key: Set<String>.of(entry.value),
      },
      answersByRole: Map<String, String>.of(_answersByRole),
      yearsExperienceByRole: Map<String, String>.of(_yearsExperienceByRole),
      availabilityByRole: Map<String, String>.of(_availabilityByRole),
      languagesByRole: {
        for (final entry in _languagesByRole.entries)
          entry.key: Set<String>.of(entry.value),
      },
      willingToTravelByRole: Map<String, bool>.of(_willingToTravelByRole),
      expectedPayAmountByRole: Map<String, String>.of(_expectedPayAmountByRole),
      expectedPayPeriodByRole: Map<String, String>.of(_expectedPayPeriodByRole),
      identityPresentation: Map<String, dynamic>.of(_identityPresentation),
      audiencePlatforms: Set<String>.of(_audiencePlatforms),
    );
  }

  _IdentityWizardSnapshot? _restoreInMemoryWizardSnapshot(
    String categorySlug,
    ProviderCategoryType identity,
  ) {
    final snapshot =
        _identityWizardSnapshots[_identityWizardKey(categorySlug, identity)];
    if (snapshot == null) return null;
    _selected
      ..clear()
      ..addAll(snapshot.selected);
    _selectedRoles
      ..clear()
      ..addAll(snapshot.selectedRoles);
    _selectedServiceGroupSlug = snapshot.selectedServiceGroupSlug;
    _selectedFinanceUiGroupSlug = snapshot.selectedFinanceUiGroupSlug;
    _currentRoleIndex = snapshot.currentRoleIndex;
    _kindsByRole
      ..clear()
      ..addAll({
        for (final entry in snapshot.kindsByRole.entries)
          entry.key: Set<String>.of(entry.value),
      });
    _otherAnimalsByRole
      ..clear()
      ..addAll(snapshot.otherAnimalsByRole);
    _qualificationsByRole
      ..clear()
      ..addAll({
        for (final entry in snapshot.qualificationsByRole.entries)
          entry.key: Set<String>.of(entry.value),
      });
    _answersByRole
      ..clear()
      ..addAll(snapshot.answersByRole);
    _yearsExperienceByRole
      ..clear()
      ..addAll(snapshot.yearsExperienceByRole);
    _availabilityByRole
      ..clear()
      ..addAll(snapshot.availabilityByRole);
    _languagesByRole
      ..clear()
      ..addAll({
        for (final entry in snapshot.languagesByRole.entries)
          entry.key: Set<String>.of(entry.value),
      });
    _willingToTravelByRole
      ..clear()
      ..addAll(snapshot.willingToTravelByRole);
    _expectedPayAmountByRole
      ..clear()
      ..addAll(snapshot.expectedPayAmountByRole);
    _expectedPayPeriodByRole
      ..clear()
      ..addAll(snapshot.expectedPayPeriodByRole);
    _identityPresentation = Map<String, dynamic>.of(
      snapshot.identityPresentation,
    );
    _audiencePlatforms
      ..clear()
      ..addAll(snapshot.audiencePlatforms);
    return snapshot;
  }

  Future<void> _exploreSelectedIdentity() async {
    final category = _selectedCategory;
    final target = _providerType;
    if (_isPreviewMode ||
        category == null ||
        target == null ||
        target == _savedProviderType) {
      return;
    }
    _saveInMemoryWizardSnapshot(
      identity: _savedProviderType ?? _providerType,
    );
    setState(() {
      _previewMode = true;
      _previewIdentityType = target;
      _previewCurrentIdentityType = _savedProviderType;
      _destinationDraftIdentity = target;
      _previewOriginCategorySlug = category.slug;
    });
    await _selectCategory(category);
  }

  void _beginIdentitySwitch() {
    _saveInMemoryWizardSnapshot(
      identity: _savedProviderType ?? _providerType,
    );
    setState(() {
      _previewMode = false;
      _previewIdentityType = null;
      _previewCurrentIdentityType = null;
      _destinationDraftIdentity = null;
      _previewOriginCategorySlug = null;
      _step = 6;
    });
  }

  void _returnToCurrentIdentity() {
    _savePreviewDraftForExit();
    _saveInMemoryWizardSnapshot();
    final category = _categories
        .where((item) => item.slug == _previewOriginCategorySlug)
        .firstOrNull;
    final currentType = _savedProviderType;
    final snapshot = category != null && currentType != null
        ? _identityWizardSnapshots[
            _identityWizardKey(category.slug, currentType)]
        : null;
    setState(() {
      _previewMode = false;
      _previewIdentityType = null;
      _previewCurrentIdentityType = null;
      _destinationDraftIdentity = null;
      _previewOriginCategorySlug = null;
      _providerType = _savedProviderType;
      _step = snapshot?.step ?? (category == null ? 0 : 4);
      if (snapshot == null) {
        _selected.clear();
        _selectedRoles.clear();
      }
    });
    if (category != null) unawaited(_selectCategory(category));
  }

  Map<String, List<String>> _selectedFinancialServicesByGroup(
      String localeCode) {
    final groups = <String, List<String>>{};
    for (final capability in _categoryCapabilities.where(
      (item) => _selected.contains(item.slug),
    )) {
      final group = NeedCatalogLocalizations.serviceGroupName(
            localeCode,
            capability.serviceGroupSlug ?? '',
          ) ??
          capability.serviceGroupName ??
          loanProductText(context, 'selected_services');
      groups.putIfAbsent(group.toUpperCase(), () => []).add(
            capability.localizedName(localeCode),
          );
    }
    return groups;
  }

  Future<void> _loadCategories() async {
    final cats = List<NeedCategory>.of(
      await widget.needsRepository.getProviderCategories(
        includeFinancialServices: true,
      ),
    );
    if (!mounted) return;
    final mostRecentByCategory = <String, DateTime>{};
    var categoryTypes = <String, ProviderCategoryType>{};
    if (widget.capabilityProfilesEnabled) {
      try {
        categoryTypes = await widget.providerRepository.getMyCategoryTypes();
      } catch (_) {
        // Saved capability identity types still provide a fallback indicator.
      }
    }
    for (final capability in widget.existingCapabilities) {
      final categorySlug = capability.categorySlug ??
          capability.metadata['category_slug']?.toString();
      if (categorySlug == null) continue;
      final updatedAt = capability.updatedAt ?? capability.createdAt;
      final previous = mostRecentByCategory[categorySlug];
      if (previous == null || updatedAt.isAfter(previous)) {
        mostRecentByCategory[categorySlug] = updatedAt;
      }
    }
    if (widget.capabilityProfilesEnabled) {
      try {
        final identities =
            await widget.providerRepository.getMyCategoryIdentityUpdatedAt();
        for (final entry in identities.entries) {
          final previous = mostRecentByCategory[entry.key];
          if (previous == null || entry.value.isAfter(previous)) {
            mostRecentByCategory[entry.key] = entry.value;
          }
        }
      } catch (_) {
        // Keep category browsing available if the identity lookup is offline.
      }
    }
    cats.sort((a, b) {
      final aRecent = mostRecentByCategory[a.slug];
      final bRecent = mostRecentByCategory[b.slug];
      if (aRecent != null && bRecent != null) return bRecent.compareTo(aRecent);
      if (aRecent != null) return -1;
      if (bRecent != null) return 1;
      final aCatalogOrder = _providerCategoryOrder[a.slug];
      final bCatalogOrder = _providerCategoryOrder[b.slug];
      if (aCatalogOrder != null && bCatalogOrder != null) {
        return aCatalogOrder.compareTo(bCatalogOrder);
      }
      if (aCatalogOrder != null) return -1;
      if (bCatalogOrder != null) return 1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    setState(() {
      _categories = cats;
      _categoryTypes = categoryTypes;
      _loading = false;
    });

    _CompanyRegistrationDraft? cachedDraft;
    if (!widget.initialCategoryActivationStep &&
        widget.preselectedCategorySlug != null &&
        _canRestoreCompanyDraft &&
        !_isPreviewMode &&
        categoryTypes[widget.preselectedCategorySlug] ==
            ProviderCategoryType.company) {
      try {
        final rows =
            await widget.providerRepository.getCompanyRegistrationDrafts();
        final drafts = rows
            .map(_CompanyRegistrationDraft.fromRow)
            .whereType<_CompanyRegistrationDraft>()
            .toList();
        cachedDraft = drafts
            .where(
                (draft) => draft.categorySlug == widget.preselectedCategorySlug)
            .firstOrNull;
      } catch (error) {
        OfflineService().reportRequestFailure(error);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(userFacingErrorMessage(error))),
          );
        }
      }
    }

    NeedCategory? resumeCategory;
    if (widget.preselectedCategorySlug != null) {
      resumeCategory = cats.firstWhere(
        (category) => category.slug == widget.preselectedCategorySlug,
        orElse: () => cats.first,
      );
    }
    if (resumeCategory != null) {
      final cat = resumeCategory;
      await _selectCategory(cat);
      if (cachedDraft != null && cachedDraft.categorySlug == cat.slug) {
        await _restoreCompanyDraft(cachedDraft);
      }
    }
  }

  Future<void> _selectCategory(NeedCategory cat) async {
    if (_isPreviewMode &&
        _selectedCategory?.slug != null &&
        _selectedCategory!.slug != cat.slug) {
      _savePreviewDraftForExit();
    }
    if (_selectedCategory?.slug != null &&
        _selectedCategory!.slug != cat.slug) {
      _saveInMemoryWizardSnapshot();
    }
    setState(() {
      if (_isPreviewMode) {
        _kindsByRole.clear();
        _otherAnimalsByRole.clear();
        _qualificationsByRole.clear();
        _answersByRole.clear();
        _yearsExperienceByRole.clear();
        _availabilityByRole.clear();
        _languagesByRole.clear();
        _willingToTravelByRole.clear();
        _expectedPayAmountByRole.clear();
        _expectedPayPeriodByRole.clear();
        _roleEvidenceDrafts.clear();
      }
      _selected.clear();
      _identityExistingSlugs.clear();
      _selectedRoles.clear();
      _companyProfile = null;
      _providerEntitySubtype = null;
      _companyLogoPreviewBytes = null;
      _companyVerificationSubmissions = const [];
      _categoryWorkProfilesEnabled = false;
      _selectedCategory = cat;
      _selectedServiceGroupSlug = null;
      _selectedFinanceUiGroupSlug = null;
      _showAudience = false;
      _loading = true;
    });
    final caps = await widget.needsRepository.getCapabilities(
      categorySlug: cat.slug,
      includeFinancialServices: cat.slug == _financialCategorySlug,
    );
    const needsProviderType = true;
    ProviderCategoryType? savedProviderType;
    try {
      savedProviderType =
          (await widget.providerRepository.getMyCategoryTypes())[cat.slug];
    } catch (_) {
      // Continue to the category sheet if the preference lookup is unavailable.
    }
    Map<String, dynamic> identityInfo = const {};
    if (needsProviderType && savedProviderType != null) {
      try {
        identityInfo =
            await widget.providerRepository.getMyProviderIdentity(cat.slug);
      } catch (_) {
        // Keep the chooser usable if the additive identity RPC is not deployed.
      }
    }
    final savedPresentation = identityInfo['presentation'] is Map
        ? (identityInfo['presentation'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    final companyData = identityInfo['company_profile'] is Map
        ? (identityInfo['company_profile'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    Uint8List? companyLogoBytes;
    final companyLogoPath = companyData['logo_path']?.toString();
    if (companyLogoPath != null && companyLogoPath.isNotEmpty) {
      try {
        companyLogoBytes = await widget.providerRepository
            .downloadCompanyLogo(companyLogoPath);
      } catch (_) {
        // Keep the company icon when a previously uploaded logo is unavailable.
      }
    }
    final providerType = _isPreviewMode
        ? (_previewIdentityType ??
            _otherIdentity(savedProviderType ??
                _categoryTypes[cat.slug] ??
                ProviderCategoryType.individual))
        : savedProviderType;
    final initialCompanyName = providerType == ProviderCategoryType.company
        ? ((companyData['company_name']?.toString().trim().isNotEmpty == true)
            ? companyData['company_name'].toString()
            : (savedPresentation['display_name']?.toString() ?? ''))
        : '';
    final personalName =
        savedPresentation['display_name']?.toString().trim().isNotEmpty ==
                    true &&
                providerType == ProviderCategoryType.individual
            ? savedPresentation['display_name'].toString()
            : (widget.initialPersonalName ?? '');
    var roles = await widget.providerRepository.getServiceRoles(
      categorySlug: cat.slug,
    );
    // Older catalogs can contain multiple role slugs with the same label in
    // one category (notably Project Manager). They are one choice in this UI.
    roles = _dedupeServiceRoles(roles);
    if (cat.slug == 'construction_building' &&
        roles.any((role) => role.slug == 'surveyor')) {
      // Hide the legacy alias when the canonical Surveyor role is present.
      roles = roles.where((role) => role.slug != 'land_surveyor').toList();
    }
    if (roles.isEmpty) {
      roles = ProviderServiceRole.defaultsForCategory(cat.slug);
    }
    if (cat.slug == TravelWorkProfilePolicy.categorySlug &&
        !widget.capabilityProfilesEnabled) {
      const legacyTravelRoleSlugs = {
        TravelWorkProfilePolicy.guideRole,
        TravelWorkProfilePolicy.agentRole,
        TravelWorkProfilePolicy.legacyDriverGuideRole,
        TravelWorkProfilePolicy.operationsRole,
      };
      roles = ProviderServiceRole.defaultsForCategory(cat.slug)
          .where((role) => legacyTravelRoleSlugs.contains(role.slug))
          .toList();
    }
    final travelRequirements =
        cat.slug == TravelWorkProfilePolicy.categorySlug &&
                widget.capabilityProfilesEnabled
            ? await widget.providerRepository.getTravelProofRequirements()
            : TravelWorkProfilePolicy.requirements;
    if (roles.isEmpty) {
      final workCaps = caps.where((c) =>
          c.serviceGroupSlug == 'work_roles' || c.slug.startsWith('work_'));
      if (workCaps.isNotEmpty) {
        roles = workCaps
            .map((c) => ProviderServiceRole(
                  slug: c.slug.replaceFirst('work_', ''),
                  name: c.name,
                  categorySlug: cat.slug,
                  capabilitySlug: c.slug,
                  kindQuestion: 'What is your specialty?',
                ))
            .toList();
      }
    }
    if (!mounted) return;

    List<NeedCapability> filteredCaps;
    if (cat.slug == 'business_professional_services') {
      filteredCaps = caps
          .where((capability) =>
              capability.slug != _marketingServicesSlug &&
              !_marketingCapabilitySlugs.contains(capability.slug) &&
              capability.slug != 'driving_school' &&
              capability.slug != 'driving_school_driver_training')
          .toList();
    } else if (cat.slug == 'marketing_promotion') {
      filteredCaps = caps
          .where((capability) => capability.slug != _marketingServicesSlug)
          .toList();
    } else if (cat.slug == _financialCategorySlug) {
      filteredCaps = caps.toList()
        ..sort((a, b) {
          final idxA = _financialOrderedSlugs.indexOf(a.slug);
          final idxB = _financialOrderedSlugs.indexOf(b.slug);
          if (idxA != -1 && idxB != -1) return idxA.compareTo(idxB);
          if (idxA != -1) return -1;
          if (idxB != -1) return 1;
          return a.name.compareTo(b.name);
        });
      filteredCaps = filteredCaps.where((capability) {
        return _financeUiGroupSlug(capability) != 'loans' ||
            !_redundantLoanCapabilitySlugs.contains(capability.slug);
      }).toList();
    } else {
      filteredCaps = caps;
    }

    filteredCaps = filteredCaps
        .where((capability) =>
            !_otherCatchAllProviderServiceSlugs.contains(capability.slug))
        .toList();

    final requiredService = widget.requiredCapabilitySlug == null
        ? null
        : filteredCaps
            .where((capability) =>
                capability.slug == widget.requiredCapabilitySlug)
            .firstOrNull;
    if (widget.serviceOnlyForOffer && requiredService != null) {
      _selected.add(requiredService.slug);
    }

    // Filter out work roles from the services section ("WHAT I OFFER") so they
    // are only inside the jobs flow ("What role do you do?").
    filteredCaps = filteredCaps
        .where((capability) =>
            capability.serviceGroupSlug != 'work_roles' &&
            !capability.slug.startsWith('work_'))
        .toList();

    // Populate initial selections for this category
    final categoryWorkEnabled =
        await widget.providerRepository.isCategoryWorkProfileEnabled(cat.slug);
    for (final cap in filteredCaps) {
      final existingForIdentity = widget.existingCapabilities.any((saved) =>
          saved.capabilitySlug == cap.slug &&
          saved.identityType == providerType?.name);
      final legacyCompanyCapability = providerType ==
              ProviderCategoryType.company &&
          widget.existingSlugs.contains(cap.slug) &&
          !widget.existingCapabilities.any((saved) =>
              saved.capabilitySlug == cap.slug && saved.identityType != null);
      if (existingForIdentity || legacyCompanyCapability) {
        _selected.add(cap.slug);
        _identityExistingSlugs.add(cap.slug);
      }
    }
    for (final role in roles) {
      final roleMatches = widget.existingCapabilities
          .where((capability) =>
              capability.isWork &&
              capability.categorySlug == cat.slug &&
              (capability.identityType == providerType?.name ||
                  capability.identityType == null))
          .map((capability) => (
                capability: capability,
                metadata: _roleMetadataForCapability(
                  capability,
                  role.slug,
                ),
              ))
          .where((match) => match.metadata != null)
          .toList()
        ..sort((a, b) =>
            (a.capability.identityType == providerType?.name ? 0 : 1).compareTo(
                b.capability.identityType == providerType?.name ? 0 : 1));
      final existingRole = roleMatches.firstOrNull;
      final roleMetadata = existingRole?.metadata;
      if (existingRole != null && roleMetadata?['is_role_active'] != false) {
        _selectedRoles.add(role.slug);
        _hydrateRoleDraft(role.slug, roleMetadata!);
      }
    }
    if (!_isPreviewMode) {
      _prefillWorkPreferencesFromAnotherCategory(cat.slug, roles);
    }

    setState(() {
      _categoryCapabilities = filteredCaps;
      _selectedServiceGroupSlug =
          widget.serviceOnlyForOffer ? requiredService?.serviceGroupSlug : null;
      _categoryRoles = roles;
      _travelProofRequirements = travelRequirements;
      _identityExistingSlugs = Set.of(_identityExistingSlugs);
      _providerTypeRequired = needsProviderType;
      _providerType = providerType;
      if (_isPreviewMode && _previewIdentityType == null) {
        _previewIdentityType = providerType;
      }
      if (_isPreviewMode && _previewOriginCategorySlug == null) {
        _previewOriginCategorySlug = cat.slug;
        _previewCurrentIdentityType = savedProviderType ??
            _otherIdentity(providerType ?? ProviderCategoryType.individual);
      }
      _savedProviderType = savedProviderType;
      _providerEntitySubtype = providerType == ProviderCategoryType.company
          ? ProviderEntitySubtype.fromValue(companyData['entity_subtype'])
          : null;
      _identityPresentation = {
        'display_mode': providerType == ProviderCategoryType.individual
            ? 'personal'
            : (savedPresentation['display_mode']?.toString() ?? 'company'),
        'display_name': providerType == ProviderCategoryType.company
            ? initialCompanyName
            : personalName,
        'representative_name': widget.initialPersonalName?.trim() ?? '',
        'representative_authorized':
            savedPresentation['representative_authorized'] == true,
      };
      _personalDisplayName = personalName;
      _representativeProfileName = widget.initialPersonalName?.trim() ?? '';
      _personalAvatarUrl = widget.initialPersonalAvatarUrl;
      _companyDisplayName = initialCompanyName;
      _companyPreviewName =
          companyData['company_name']?.toString().trim().isNotEmpty == true
              ? companyData['company_name'].toString()
              : initialCompanyName;
      _companyLogoPreviewBytes = companyLogoBytes;
      _representativeAuthorized =
          savedPresentation['representative_authorized'] == true;
      _pendingIdentityOffers =
          int.tryParse(identityInfo['pending_offers']?.toString() ?? '') ?? 0;
      _activeIdentityCapabilities =
          int.tryParse(identityInfo['active_capabilities']?.toString() ?? '') ??
              0;
      _identityActiveCounts = {
        'individual': int.tryParse(
                identityInfo['individual_active_capabilities']?.toString() ??
                    '') ??
            0,
        'company': int.tryParse(
                identityInfo['company_active_capabilities']?.toString() ??
                    '') ??
            0,
      };
      _categoryWorkProfilesEnabled = categoryWorkEnabled;
      _providerTypeError = null;
      _loading = false;
      _step = _isPreviewMode
          ? 1
          : widget.initialCompanyCertification
              ? 5
              : widget.serviceOnlyForOffer
                  ? (providerType == null ? 4 : 1)
                  : widget.initialProofRoleSlug != null &&
                          _selectedRoles.isNotEmpty
                      ? 3
                      : cat.slug == _financialCategorySlug
                          ? (providerType == null ? 4 : 1)
                          : _directIdentityGateCategorySlugs.contains(cat.slug)
                              ? (providerType == null ? 4 : 1)
                              : const {
                                  'traditional_cultural',
                                  'property_real_estate',
                                  'education_training',
                                  'agriculture_agribusiness',
                                  'photo_video_music_talent',
                                  'photo_video_talent',
                                  'music_video',
                                  'events_production',
                                  'events_celebrations',
                                  'weddings_celebrations',
                                  'energy_utilities',
                                  'beauty_fashion_styling',
                                  'transport_logistics',
                                  'procurement_sourcing',
                                  'travel_international',
                                  'domestic_household',
                                }.contains(cat.slug)
                                  ? (providerType == null ? 4 : 1)
                                  : 8;
      if (widget.initialCategoryActivationStep &&
          widget.preselectedCategorySlug == cat.slug &&
          providerType != null) {
        _step = 10;
      }
      if (providerType != null) {
        final snapshot = _restoreInMemoryWizardSnapshot(cat.slug, providerType);
        if (snapshot != null) {
          _step = _sanitizeStepForIdentity(
            snapshot.step,
            providerType,
            hasSelectedRoles: _selectedRoles.isNotEmpty,
          );
        }
      }
      final requestedRoleIndex = widget.initialProofRoleSlug == null
          ? -1
          : _selectedRoles.toList().indexOf(widget.initialProofRoleSlug!);
      if (requestedRoleIndex >= 0) _currentRoleIndex = requestedRoleIndex;
    });
    if (_isPreviewMode && _destinationDraftIdentity == providerType) {
      await _restoreDestinationDraft(cat.slug, providerType!);
    } else if (!_isPreviewMode &&
        !widget.initialCategoryActivationStep &&
        widget.preselectedCategorySlug == cat.slug &&
        _canRestoreCompanyDraft &&
        providerType == ProviderCategoryType.individual) {
      await _restoreDestinationDraft(
        cat.slug,
        ProviderCategoryType.individual,
        preview: false,
      );
    }
    if (!_isPreviewMode &&
        widget.initialCompanyCertification &&
        !_initialProofDestinationOpened) {
      _initialProofDestinationOpened = true;
      await _openCompanyDetails();
    }
  }

  void _selectServiceSubcategory(String groupSlug) {
    setState(() {
      _selectedServiceGroupSlug = groupSlug;
      _step =
          !_isPreviewMode && _providerTypeRequired && _savedProviderType == null
              ? 4
              : 1;
    });
    _scheduleCompanyDraftSave();
  }

  void _selectFinanceUiGroup(String groupSlug) {
    setState(() {
      _selectedFinanceUiGroupSlug = groupSlug;
      _selectedServiceGroupSlug = groupSlug;
      _step =
          !_isPreviewMode && _providerTypeRequired && _savedProviderType == null
              ? 4
              : (groupSlug == 'loans' ? 9 : 1);
    });
    _scheduleCompanyDraftSave();
  }

  void _toggleLoanGroup(String groupSlug, List<NeedCapability> capabilities) {
    setState(() {
      final slugs = capabilities
          .where((capability) => capability.serviceGroupSlug == groupSlug)
          .map((capability) => capability.slug)
          .toSet();
      if (slugs.isNotEmpty && slugs.every(_selected.contains)) {
        _selected.removeAll(slugs);
      } else {
        _selected.addAll(slugs);
      }
    });
    _scheduleCompanyDraftSave();
  }

  Future<void> _openCatalogResult(Map<String, dynamic> result) async {
    final type = result['result_type']?.toString();
    final slug = result['slug']?.toString() ?? '';
    final categorySlug = result['category_slug']?.toString();
    final category = _categories
        .where(
            (item) => item.slug == (type == 'category' ? slug : categorySlug))
        .firstOrNull;
    if (category == null) return;
    await _selectCategory(category);
    if (!mounted || type == 'category') return;
    setState(() {
      if (type == 'service') {
        _selected.add(slug);
      } else if (type == 'role') {
        _selectedRoles.add(slug.startsWith('work_') ? slug.substring(5) : slug);
      } else if (type == 'kind') {
        final split = slug.split(':');
        if (split.length == 2) {
          _selectedRoles.add(split[0]);
          _kindsByRole.putIfAbsent(split[0], () => {}).add(split[1]);
        }
      }
      if (type == 'service' &&
          _providerType == ProviderCategoryType.individual) {
        _step = 4;
      } else if (!_providerTypeRequired || _savedProviderType != null) {
        _step = 1;
      }
    });
    _scheduleCompanyDraftSave();
  }

  Future<void> _continueProviderType() async {
    if (_isPreviewMode) {
      setState(() => _step = 1);
      return;
    }
    final type = _providerType;
    final slug = _selectedCategory?.slug;
    if (type == null || slug == null || _savingProviderType) return;
    if (type == ProviderCategoryType.company &&
        _providerEntitySubtype == null &&
        _savedProviderType != type) {
      return;
    }
    final presentation = <String, dynamic>{
      ..._identityPresentation,
      'representative_authorized': _representativeAuthorized,
    };
    if (_savedProviderType != null &&
        _savedProviderType != type &&
        presentation['display_mode'] == 'company_with_representative' &&
        (!_representativeAuthorized ||
            (presentation['representative_name'] as String? ?? '')
                .trim()
                .isEmpty)) {
      final l10n = AppLocalizations.of(context)!;
      setState(() => _providerTypeError = l10n.providerIdentityRequiredInfo);
      return;
    }
    setState(() {
      _savingProviderType = true;
      _providerTypeError = null;
    });
    try {
      if (_savedProviderType != null && _savedProviderType != type) {
        setState(() {
          _step = 6;
          _savingProviderType = false;
        });
        return;
      }
      // Persist the selected identity before opening Company Details so the
      // existing company-document upload RPC can validate ownership. Service
      // selections and company details are still saved together afterward.
      if (type == ProviderCategoryType.individual &&
          _savedProviderType == null) {
        await widget.providerRepository.setCategoryType(slug, type);
      }
      if (type == ProviderCategoryType.company && _savedProviderType == null) {
        await widget.providerRepository.setCategoryType(slug, type);
        await widget.providerRepository.setProviderEntitySubtype(
          slug,
          _providerEntitySubtype!,
        );
      }
      if (type == ProviderCategoryType.individual &&
          _savedProviderType == null &&
          (presentation['display_name'] as String? ?? '').trim().isNotEmpty) {
        await widget.providerRepository.saveProviderIdentityPresentation(
          categorySlug: slug,
          type: type,
          presentation: presentation,
        );
      }
      if (mounted) {
        setState(() {
          if (_savedProviderType == null) {
            if (type == ProviderCategoryType.individual) {
              _selected.clear();
            } else {
              for (final cap in _categoryCapabilities) {
                if (widget.existingSlugs.contains(cap.slug)) {
                  _selected.add(cap.slug);
                }
              }
            }
          }
          _step = _selectedFinanceUiGroupSlug == 'loans' ? 9 : 1;
          _savedProviderType = type;
          _savingProviderType = false;
        });
        _scheduleCompanyDraftSave();
      }
    } catch (e) {
      if (!mounted) return;
      OfflineService().reportRequestFailure(e);
      final offline = parseSupabaseError(e) is NetworkException;
      if (offline) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.networkError)),
        );
      } else {
        setState(() => _providerTypeError = userFacingErrorMessage(e));
      }
      setState(() => _savingProviderType = false);
    }
  }

  Future<void> _confirmIdentitySwitch() async {
    if (_isPreviewMode) {
      _showReadOnlyMessage();
      return;
    }
    final category = _selectedCategory;
    final type = _providerType;
    if (category == null || type == null || _savingProviderType) return;
    setState(() {
      _savingProviderType = true;
      _providerTypeError = null;
    });
    try {
      Map<String, dynamic>? setupDraft;
      if (widget.initialUserId != null) {
        try {
          final row =
              await widget.providerRepository.getIdentityRegistrationDraft(
            categorySlug: category.slug,
            identityType: type.name,
          );
          final payload = row?['draft'];
          if (payload is Map) {
            setupDraft = payload.cast<String, dynamic>();
          }
        } catch (_) {
          setupDraft = null;
        }
      }
      await widget.providerRepository.switchProviderIdentity(
        categorySlug: category.slug,
        type: type,
        setupDraft: setupDraft,
        presentation: {
          ..._identityPresentation,
          'representative_authorized': _representativeAuthorized,
        },
      );
      if (type == ProviderCategoryType.company) {
        final subtype = _providerEntitySubtype;
        if (subtype == null) {
          throw StateError('Choose Company or Organization before continuing.');
        }
        await widget.providerRepository
            .setProviderEntitySubtype(category.slug, subtype);
      }
      if (!mounted) return;
      Navigator.of(context).pop(ProviderCapabilitySelection(
        slugs: const [],
        categorySlug: category.slug,
        identitySwitchCompleted: true,
      ));
    } catch (e) {
      if (!mounted) return;
      OfflineService().reportRequestFailure(e);
      setState(() {
        _providerTypeError = userFacingErrorMessage(e);
        _savingProviderType = false;
      });
    }
  }

  Future<void> _keepCurrentProviderTypeAndReturn() async {
    final type = _savedProviderType;
    if (type == null || _savingProviderType) return;

    final isCompany = type == ProviderCategoryType.company;
    setState(() {
      _providerType = type;
      _providerTypeError = null;
      _identityPresentation = {
        ..._identityPresentation,
        'display_mode': !isCompany
            ? 'personal'
            : _representativeAuthorized &&
                    _representativeProfileName.trim().isNotEmpty
                ? 'company_with_representative'
                : 'company',
        'display_name': isCompany ? _companyDisplayName : _personalDisplayName,
        'representative_name': _representativeProfileName,
        'representative_authorized': isCompany && _representativeAuthorized,
      };
    });
    await _continueProviderType();
  }

  Future<void> _openCompanyDetails() async {
    final categorySlug = _selectedCategory?.slug;
    if (categorySlug == null || _loadingCompanyDetails) return;
    setState(() {
      _loadingCompanyDetails = true;
      _providerTypeError = null;
      _step = 5;
    });
    _scheduleCompanyDraftSave();
    try {
      final submissions = await widget.providerRepository
          .getCompanyVerificationSubmissions(categorySlug);
      ProviderCompanyProfile? profile =
          _companyProfile?.categorySlug == categorySlug
              ? _companyProfile
              : null;
      profile ??=
          await widget.providerRepository.getCompanyProfile(categorySlug);
      if (profile == null) {
        final legacy = widget.existingCapabilities
            .where((capability) => capability.categorySlug == categorySlug)
            .map((capability) => capability.metadata)
            .firstWhere(
              (metadata) =>
                  metadata['organization_name'] != null ||
                  metadata['business_registration'] != null,
              orElse: () => const {},
            );
        if (legacy.isNotEmpty) {
          profile = ProviderCompanyProfile(
            categorySlug: categorySlug,
            companyName: legacy['organization_name']?.toString(),
            registrationNumber: legacy['business_registration']?.toString(),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _companyVerificationSubmissions = submissions;
        _companyProfile = profile;
        _loadingCompanyDetails = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingCompanyDetails = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(userFacingErrorMessage(e))),
      );
    }
  }

  Future<void> _loadCompanyLogoPreview(String path) async {
    try {
      final bytes = await widget.providerRepository.downloadCompanyLogo(path);
      if (!mounted || _companyProfile?.logoPath != path) return;
      setState(() => _companyLogoPreviewBytes = bytes);
    } catch (_) {
      // Preserve the company icon fallback when the saved logo cannot load.
    }
  }

  Future<void> _saveCompanyDetails({
    required Map<String, dynamic> profile,
    bool popOnComplete = true,
  }) async {
    if (_isPreviewMode) {
      final categorySlug = _selectedCategory?.slug;
      if (categorySlug == null) return;
      setState(() {
        _companyProfile = ProviderCompanyProfile.fromMap({
          ...profile,
          'category_slug': categorySlug,
          'entity_subtype': _providerEntitySubtype?.name,
        });
        final displayName = profile['company_name']?.toString();
        if (displayName != null) {
          _companyDisplayName = displayName;
          _companyPreviewName = displayName;
          _identityPresentation = {
            ..._identityPresentation,
            'display_name': displayName,
          };
        }
        _step = 1;
      });
      await _savePreviewDraft();
      return;
    }
    final categorySlug = _selectedCategory?.slug;
    if (categorySlug == null || _savingCompanyDetails) return;
    _companyDraftSaveTimer?.cancel();
    setState(() => _savingCompanyDetails = true);
    try {
      await _companyDraftSaveQueue;
      await widget.providerRepository.beginCategoryRegistration(
        categorySlug: categorySlug,
        identityType: ProviderCategoryType.company.name,
        serviceSlugs: _selected.toList(),
      );
      await widget.providerRepository.saveCompanyCategory(
        categorySlug: categorySlug,
        serviceSlugs: _selected.toList(),
        // Company profiles submit service capabilities only. Existing personal
        // work roles remain untouched and are deliberately excluded here.
        roleCapabilitySlugs: const [],
        profile: {
          ...profile,
          'entity_subtype': _providerEntitySubtype?.name,
          'company_name':
              (_identityPresentation['display_name']?.toString() ?? '').trim(),
        },
        evidence: const [],
        presentation: {
          ..._identityPresentation,
          'display_mode': _representativeAuthorized &&
                  _representativeProfileName.trim().isNotEmpty
              ? 'company_with_representative'
              : 'company',
          'display_name':
              (_identityPresentation['display_name']?.toString() ?? '').trim(),
          'representative_name': _representativeProfileName.trim(),
          'representative_authorized': _representativeAuthorized &&
              _representativeProfileName.trim().isNotEmpty,
        },
      );
      await widget.providerRepository.submitCategoryRegistration(
        categorySlug: categorySlug,
        identityType: ProviderCategoryType.company.name,
      );
      _companyRegistrationSaved = true;
      _companyRegistrationSubmitted = true;
      try {
        await widget.providerRepository
            .deleteCompanyRegistrationDraft(categorySlug);
        _draftSaveErrorShown = false;
      } catch (error) {
        OfflineService().reportRequestFailure(error);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Company profile saved, but its temporary draft could not be removed.',
              ),
            ),
          );
        }
      }
      if (mounted && popOnComplete) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.of(context).pop(
              _selection(registrationSubmitted: _companyRegistrationSubmitted),
            );
          }
        });
      }
    } finally {
      if (mounted) setState(() => _savingCompanyDetails = false);
    }
  }

  Future<void> _changeRepresentativeProfile() async {
    if (_isPreviewMode) {
      _showReadOnlyMessage();
      return;
    }
    final profileCubit = context.read<ProfileCubit>();
    await context.push<void>('/profile');
    if (!mounted) return;
    await profileCubit.refresh();
    if (!mounted) return;
    final state = profileCubit.state;
    if (state is! ProfileCubitLoaded) return;
    final name = state.profile.fullName?.trim() ?? '';
    final avatarUrl = state.profile.avatarUrl;
    final representativeEnabled = _representativeAuthorized && name.isNotEmpty;
    setState(() {
      _representativeProfileName = name;
      _personalAvatarUrl = avatarUrl;
      _representativeAuthorized = representativeEnabled;
      _identityPresentation = {
        ..._identityPresentation,
        'representative_name': name,
        'representative_authorized': representativeEnabled,
        'display_mode':
            representativeEnabled ? 'company_with_representative' : 'company',
      };
    });
  }

  void _openAudience() {
    setState(() => _showAudience = true);
  }

  ProviderCapability? _savedRoleCapability(String slug) {
    final role = _categoryRoles.where((item) => item.slug == slug).firstOrNull;
    final capabilitySlug = role?.capabilitySlug ?? 'work_$slug';
    return widget.existingCapabilities
        .where((capability) =>
            capability.capabilitySlug == capabilitySlug &&
            capability.identityType == _providerType?.name)
        .firstOrNull;
  }

  List<Map<String, dynamic>> _roleClaims(String slug) =>
      (_roleClaimStateOverrides[slug] ??
              _savedRoleCapability(slug)?.roleQualificationClaims ??
              const [])
          .where((claim) => (claim['role_slug']?.toString() ?? slug) == slug)
          .toList();

  List<Map<String, String>> _activeProofStates(String slug) => _roleClaims(slug)
      .where((claim) =>
          claim['has_evidence'] == true &&
          (claim['status'] == 'pending_review' ||
              claim['status'] == 'verified'))
      .map((claim) => <String, String>{
            'role_slug': claim['role_slug']?.toString() ?? slug,
            'qualification_slug': claim['qualification_slug']?.toString() ?? '',
            'status': claim['status']?.toString() ?? '',
          })
      .toList()
    ..sort((a, b) => a['qualification_slug']!.compareTo(
          b['qualification_slug']!,
        ));

  Map<String, int> get _rolePendingProofCounts => {
        for (final role in _categoryRoles)
          role.slug: _roleClaims(role.slug)
              .where((claim) =>
                  claim['has_evidence'] == true &&
                  claim['status'] == 'pending_review')
              .length,
      };

  Map<String, int> get _roleApprovedProofCounts => {
        for (final role in _categoryRoles)
          role.slug: _roleClaims(role.slug)
              .where((claim) =>
                  claim['has_evidence'] == true &&
                  claim['status'] == 'verified')
              .length,
      };

  Future<bool> _confirmRoleRemoval(ProviderServiceRole role) async {
    final l10n = AppLocalizations.of(context)!;
    final claims = _activeProofStates(role.slug);
    if (claims.isEmpty) return true;
    final pendingCount =
        claims.where((claim) => claim['status'] == 'pending_review').length;
    final approvedCount = claims.length - pendingCount;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final result = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.bg2Dark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final text = Theme.of(sheetContext).colorScheme.onSurface;
        final text2 = text.withValues(alpha: 0.72);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                    l10n.providerRoleRemovalTitle(
                        _roleDisplayName(context, role)),
                    style: Theme.of(sheetContext)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _removalNote(
                  Icons.schedule_rounded,
                  l10n.providerRoleRemovalHidden,
                  text2,
                ),
                if (pendingCount > 0)
                  _removalNote(
                    Icons.schedule_rounded,
                    l10n.providerRoleRemovalPending(pendingCount),
                    Colors.amber.shade800,
                  ),
                if (approvedCount > 0)
                  _removalNote(
                    Icons.verified_outlined,
                    l10n.providerRoleRemovalApproved(approvedCount),
                    Colors.amber.shade800,
                  ),
                _removalNote(
                  Icons.check_rounded,
                  l10n.providerRoleRemovalAnswersKept,
                  AppColors.success,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.proPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(sheetContext, false),
                    child: Text(l10n.providerRoleKeep),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: BorderSide(
                          color: AppColors.danger.withValues(alpha: 0.35)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(sheetContext, true),
                    child: Text(l10n.providerRoleRemove),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    return result == true;
  }

  Widget _removalNote(IconData icon, String label, Color color) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );

  Future<void> _toggleRoleSelection(String slug) async {
    if (_isPreviewMode) {
      setState(() {
        if (!_selectedRoles.add(slug)) _selectedRoles.remove(slug);
      });
      _scheduleCompanyDraftSave();
      return;
    }
    if (_removingRoleSlugs.contains(slug)) return;
    final role = _categoryRoles.where((item) => item.slug == slug).firstOrNull;
    if (role == null) return;
    final savedCapability = _savedRoleCapability(slug);
    if (!_selectedRoles.contains(slug)) {
      // Restore withdrawn roles as a draft selection. The normal save path
      // writes is_role_active=true with the updated work metadata; requiring
      // a separate RPC here left the checkbox unticked when that RPC failed.
      if (savedCapability != null) {
        _hydrateRoleDraft(slug, savedCapability.metadata);
      }
      if (mounted) setState(() => _selectedRoles.add(slug));
      return;
    }
    final proofStates = _activeProofStates(slug);
    if (proofStates.isNotEmpty && !await _confirmRoleRemoval(role)) return;
    if (savedCapability != null) {
      setState(() => _removingRoleSlugs.add(slug));
      try {
        final result = await widget.providerRepository.setWorkRoleActive(
          providerCapabilityId: savedCapability.id,
          roleSlug: slug,
          active: false,
          expectedClaimStates: proofStates,
        );
        if (!mounted) return;
        if (result['changed'] != true) {
          final rows = (result['claim_states'] as List? ?? const [])
              .whereType<Map>()
              .map((claim) => claim.cast<String, dynamic>())
              .toList();
          setState(() => _roleClaimStateOverrides[slug] = rows);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Proof status changed. Review the updated status before removing this role.')),
          );
          return;
        }
        final claims = (result['claim_states'] as List? ?? const [])
            .whereType<Map>()
            .map((claim) => claim.cast<String, dynamic>())
            .toList();
        _roleClaimStateOverrides[slug] = claims;
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(userFacingErrorMessage(error))),
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _removingRoleSlugs.remove(slug));
      }
    }

    if (!mounted) return;
    setState(() {
      _removingRoleSlugs.remove(slug);
      _selectedRoles.remove(slug);
      if (_selectedRoles.isEmpty) {
        _currentRoleIndex = 0;
      } else if (_currentRoleIndex >= _selectedRoles.length) {
        _currentRoleIndex = _selectedRoles.length - 1;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.providerRoleRemoved),
      ),
    );
    if (savedCapability != null) {
      unawaited(context.read<CapabilitiesCubit>().loadWithOpportunities());
    }
  }

  void _goBack() {
    if (_isPreviewMode && _step == 0) {
      _returnToCurrentIdentity();
      return;
    }
    if (_isPreviewMode) _scheduleCompanyDraftSave();
    setState(() {
      if (_showFinancialServicesPreview) {
        _showFinancialServicesPreview = false;
      } else if (_isPreviewMode && _step == 1) {
        _step = 0;
        _selectedCategory = null;
        _selectedServiceGroupSlug = null;
        _selectedFinanceUiGroupSlug = null;
      } else if (_step == 10) {
        _step = _providerType == ProviderCategoryType.company
            ? 5
            : (_selectedRoles.isNotEmpty ? 3 : 1);
      } else if (_step == 3) {
        _step = _providerType == ProviderCategoryType.company ? 1 : 2;
      } else if (_step == 5) {
        _step = 1;
      } else if (_step == 7) {
        _step = 6;
        _providerTypeError = null;
      } else if (_step == 6) {
        _step = 4;
        _providerTypeError = null;
      } else if (_step == 9) {
        _step = 8;
        _selectedServiceGroupSlug = null;
        _selectedFinanceUiGroupSlug = null;
      } else if (_step == 8) {
        _step = 0;
        _selectedCategory = null;
        _selectedFinanceUiGroupSlug = null;
      } else if (_step == 4 && _selectedServiceGroupSlug != null) {
        _step = _selectedFinanceUiGroupSlug == 'loans' ? 9 : 8;
        _selectedServiceGroupSlug = null;
      } else if (_step == 2) {
        _currentRoleIndex = 0;
        _step = 1;
      } else if (_showAudience) {
        _showAudience = false;
      } else if (_step == 1 && _selectedServiceGroupSlug != null) {
        _step = _providerTypeRequired
            ? 4
            : (_selectedFinanceUiGroupSlug == 'loans' ? 9 : 8);
      } else if (_step == 1 && _providerTypeRequired) {
        _step = 4;
      } else if (_step == 4) {
        _step = 0;
        _selectedCategory = null;
        if (_isPreviewMode) {
          // Preview mode keeps its destination identity fixed; category
          // navigation must never switch the wizard to the active identity.
          _providerType = _previewIdentityType;
        } else {
          _providerType = _savedProviderType;
        }
      } else {
        _step = 0;
      }
    });
  }

  bool get _canRestoreCompanyDraft =>
      widget.initialUserId != null &&
      !widget.serviceOnlyForOffer &&
      !widget.initialCompanyCertification &&
      widget.initialProofRoleSlug == null;

  _CompanyRegistrationDraft? _currentCompanyRegistrationDraft() {
    final categorySlug = _selectedCategory?.slug;
    if (!_canRestoreCompanyDraft ||
        _savingCompanyDetails ||
        _companyRegistrationSaved ||
        categorySlug == null ||
        _providerType != ProviderCategoryType.company ||
        (_step != 1 && _step != 5)) {
      return null;
    }
    return _CompanyRegistrationDraft(
      categorySlug: categorySlug,
      step: _step,
      selectedServices: Set.of(_selected),
      serviceGroupSlug: _selectedServiceGroupSlug,
      entitySubtype: _providerEntitySubtype?.name,
      companyProfile: _companyProfile?.toJson(),
      identityPresentation: Map.of(_identityPresentation),
      representativeAuthorized: _representativeAuthorized,
    );
  }

  Map<String, dynamic>? _currentDestinationDraft() {
    final categorySlug = _selectedCategory?.slug;
    final identityType = _destinationDraftIdentity;
    if (!_isPreviewMode ||
        widget.initialUserId == null ||
        widget.serviceOnlyForOffer ||
        widget.initialCompanyCertification ||
        widget.initialProofRoleSlug != null ||
        categorySlug == null ||
        identityType == null ||
        identityType != _previewIdentityType) {
      return null;
    }

    return {
      'draft_version': 1,
      'step': _step,
      'selected_services': _selected.toList(),
      'selected_roles': _selectedRoles.toList(),
      'role_metadata': {
        for (final roleSlug in _selectedRoles)
          roleSlug: _buildWorkMetadata(roleSlug),
      },
      'service_group_slug': _selectedServiceGroupSlug,
      'finance_ui_group_slug': _selectedFinanceUiGroupSlug,
      'entity_subtype': _providerEntitySubtype?.name,
      'company_profile': _companyProfile?.toJson(),
      'identity_presentation': Map<String, dynamic>.of(_identityPresentation),
      'representative_authorized': _representativeAuthorized,
      'role_index': _currentRoleIndex,
      'audience': {
        'platforms': _audiencePlatforms.toList(),
        'followers_count': _audienceCountController.text.trim(),
        'main_location': _audienceLocationController.text.trim(),
        'main_interest': _audienceInterestController.text.trim(),
      },
      'financial_profile': {
        'institution': _institutionController.text.trim(),
        'role': _roleController.text.trim(),
        'show_professional_tag': _showProfessionalTag,
        'allow_institution_matching': _allowInstitutionMatching,
      },
    };
  }

  void _scheduleCompanyDraftSave() {
    if (_isPreviewMode) {
      final categorySlug = _selectedCategory?.slug;
      final identityType = _destinationDraftIdentity;
      final draft = _currentDestinationDraft();
      if (draft == null || categorySlug == null || identityType == null) return;
      _companyDraftSaveTimer?.cancel();
      _companyDraftSaveTimer = Timer(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        _enqueueDestinationDraftSave(
          categorySlug: categorySlug,
          identityType: identityType,
          draft: draft,
          messenger: ScaffoldMessenger.maybeOf(context),
        );
      });
      return;
    }
    final draft = _currentCompanyRegistrationDraft();
    if (draft == null) return;
    _companyDraftSaveTimer?.cancel();
    _companyDraftSaveTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _enqueueCompanyRegistrationDraftSave(
        draft,
        messenger: ScaffoldMessenger.maybeOf(context),
      );
    });
  }

  void _enqueueCompanyRegistrationDraftSave(
    _CompanyRegistrationDraft draft, {
    ScaffoldMessengerState? messenger,
  }) {
    _companyDraftSaveQueue = _companyDraftSaveQueue.then((_) async {
      try {
        await widget.providerRepository.saveCompanyRegistrationDraft(
          categorySlug: draft.categorySlug,
          draft: draft.toJson(),
        );
        _draftSaveErrorShown = false;
      } catch (error) {
        OfflineService().reportRequestFailure(error);
        if (!_draftSaveErrorShown) {
          _draftSaveErrorShown = true;
          if (messenger?.mounted == true) {
            messenger!.showSnackBar(
              SnackBar(content: Text(userFacingErrorMessage(error))),
            );
          }
        }
      }
    });
  }

  void _enqueueDestinationDraftSave({
    required String categorySlug,
    required ProviderCategoryType identityType,
    required Map<String, dynamic> draft,
    ScaffoldMessengerState? messenger,
  }) {
    _companyDraftSaveQueue = _companyDraftSaveQueue.then((_) async {
      try {
        await widget.providerRepository.saveIdentityRegistrationDraft(
          categorySlug: categorySlug,
          identityType: identityType.name,
          draft: draft,
        );
        _draftSaveErrorShown = false;
      } catch (error) {
        OfflineService().reportRequestFailure(error);
        if (!_draftSaveErrorShown) {
          _draftSaveErrorShown = true;
          if (messenger?.mounted == true) {
            messenger!.showSnackBar(
              SnackBar(content: Text(userFacingErrorMessage(error))),
            );
          }
        }
      }
    });
  }

  Future<void> _savePreviewDraft() async {
    final categorySlug = _selectedCategory?.slug;
    final identityType = _destinationDraftIdentity;
    final draft = _currentDestinationDraft();
    if (draft == null || categorySlug == null || identityType == null) {
      _showReadOnlyMessage();
      return;
    }
    _companyDraftSaveTimer?.cancel();
    setState(() => _savingDestinationDraft = true);
    try {
      await _companyDraftSaveQueue;
      await widget.providerRepository.saveIdentityRegistrationDraft(
        categorySlug: categorySlug,
        identityType: identityType.name,
        draft: draft,
      );
      _draftSaveErrorShown = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Draft saved for this identity.')),
        );
      }
    } catch (error) {
      OfflineService().reportRequestFailure(error);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingErrorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _savingDestinationDraft = false);
    }
  }

  void _saveCompanyDraftForExit() {
    if (_isPreviewMode) {
      _savePreviewDraftForExit();
      return;
    }
    _companyDraftSaveTimer?.cancel();
    final draft = _currentCompanyRegistrationDraft();
    if (draft == null) return;
    _enqueueCompanyRegistrationDraftSave(
      draft,
      messenger: ScaffoldMessenger.maybeOf(context),
    );
  }

  void _savePreviewDraftForExit() {
    _companyDraftSaveTimer?.cancel();
    final categorySlug = _selectedCategory?.slug;
    final identityType = _destinationDraftIdentity;
    final draft = _currentDestinationDraft();
    if (draft == null || categorySlug == null || identityType == null) return;
    _enqueueDestinationDraftSave(
      categorySlug: categorySlug,
      identityType: identityType,
      draft: draft,
      messenger: ScaffoldMessenger.maybeOf(context),
    );
  }

  Future<void> _restoreDestinationDraft(
    String categorySlug,
    ProviderCategoryType identityType, {
    bool preview = true,
  }) async {
    if (widget.initialUserId == null) return;
    final row = await widget.providerRepository.getIdentityRegistrationDraft(
      categorySlug: categorySlug,
      identityType: identityType.name,
    );
    if (!mounted ||
        row == null ||
        row['identity_type'] != identityType.name ||
        (preview
            ? !_isPreviewMode || _destinationDraftIdentity != identityType
            : _isPreviewMode || _providerType != identityType)) {
      return;
    }
    final rawDraft = row['draft'];
    if (rawDraft is! Map) return;
    final draft = rawDraft.cast<String, dynamic>();
    final serviceSlugs =
        _categoryCapabilities.map((capability) => capability.slug).toSet();
    final roleSlugs = _categoryRoles.map((role) => role.slug).toSet();
    final selectedServices = (draft['selected_services'] as List? ?? const [])
        .map((value) => value.toString())
        .toSet()
        .intersection(serviceSlugs);
    final selectedRoles = (draft['selected_roles'] as List? ?? const [])
        .map((value) => value.toString())
        .toSet()
        .intersection(roleSlugs);
    final roleMetadata = draft['role_metadata'];
    final presentation = draft['identity_presentation'];
    final companyProfile = draft['company_profile'];
    final audience = draft['audience'];
    final financialProfile = draft['financial_profile'];
    final step = int.tryParse(draft['step']?.toString() ?? '');
    setState(() {
      _selected
        ..clear()
        ..addAll(selectedServices);
      _selectedRoles
        ..clear()
        ..addAll(selectedRoles);
      if (roleMetadata is Map) {
        for (final roleSlug in selectedRoles) {
          final metadata = roleMetadata[roleSlug];
          if (metadata is Map) {
            _hydrateRoleDraft(roleSlug, metadata.cast<String, dynamic>());
          }
        }
      }
      _selectedServiceGroupSlug = draft['service_group_slug']?.toString();
      _selectedFinanceUiGroupSlug = draft['finance_ui_group_slug']?.toString();
      _providerEntitySubtype =
          ProviderEntitySubtype.fromValue(draft['entity_subtype']) ??
              (identityType == ProviderCategoryType.company
                  ? ProviderEntitySubtype.company
                  : null);
      _identityPresentation = presentation is Map
          ? presentation.cast<String, dynamic>()
          : _identityPresentation;
      _representativeAuthorized = draft['representative_authorized'] == true;
      _companyDisplayName =
          _identityPresentation['display_name']?.toString() ?? '';
      _companyPreviewName = _companyDisplayName;
      if (companyProfile is Map) {
        _companyProfile = ProviderCompanyProfile.fromMap({
          ...companyProfile.cast<String, dynamic>(),
          'category_slug': categorySlug,
          'entity_subtype': draft['entity_subtype'],
        });
      }
      if (audience is Map) {
        _audiencePlatforms
          ..clear()
          ..addAll((audience['platforms'] as List? ?? const [])
              .map((value) => value.toString()));
        _audienceCountController.text =
            audience['followers_count']?.toString() ?? '';
        _audienceLocationController.text =
            audience['main_location']?.toString() ?? '';
        _audienceInterestController.text =
            audience['main_interest']?.toString() ?? '';
      }
      if (financialProfile is Map) {
        _institutionController.text =
            financialProfile['institution']?.toString() ?? '';
        _roleController.text = financialProfile['role']?.toString() ?? '';
        _showProfessionalTag =
            financialProfile['show_professional_tag'] as bool? ?? true;
        _allowInstitutionMatching =
            financialProfile['allow_institution_matching'] as bool? ?? false;
      }
      _currentRoleIndex =
          int.tryParse(draft['role_index']?.toString() ?? '') ?? 0;
      _step = switch ((identityType, step)) {
        (ProviderCategoryType.company, 5) => 5,
        (ProviderCategoryType.individual, 2) when selectedRoles.isNotEmpty => 2,
        (ProviderCategoryType.individual, 3) when selectedRoles.isNotEmpty => 3,
        _ => 1,
      };
    });
  }

  Future<void> _restoreCompanyDraft(
    _CompanyRegistrationDraft draft,
  ) async {
    final availableServices =
        _categoryCapabilities.map((capability) => capability.slug).toSet();
    setState(() {
      _providerType = ProviderCategoryType.company;
      _savedProviderType = ProviderCategoryType.company;
      _providerEntitySubtype =
          ProviderEntitySubtype.fromValue(draft.entitySubtype) ??
              ProviderEntitySubtype.company;
      _selected
        ..clear()
        ..addAll(draft.selectedServices.intersection(availableServices));
      _selectedServiceGroupSlug = draft.serviceGroupSlug;
      _identityPresentation = Map.of(draft.identityPresentation);
      _representativeAuthorized = draft.representativeAuthorized;
      _companyDisplayName =
          _identityPresentation['display_name']?.toString() ?? '';
      _companyPreviewName = _companyDisplayName;
      _step = draft.step == 5 ? 5 : 1;
    });

    if (draft.step != 5) return;
    await _openCompanyDetails();
    if (!mounted) return;
    final companyProfile = draft.companyProfile;
    if (companyProfile == null) return;
    setState(() {
      _companyProfile = ProviderCompanyProfile.fromMap({
        ...companyProfile,
        'category_slug': draft.categorySlug,
        'entity_subtype': draft.entitySubtype,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final identityTheme = ProviderIdentityTheme.resolve(_providerType);
    final identityAccent = identityTheme.accent;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final text2 = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final selectedServiceCapabilities = _categoryCapabilities
        .where((capability) => _selected.contains(capability.slug))
        .toList();
    final companyServiceNames =
        _selectedCategory?.slug == _financialCategorySlug
            ? [
                ..._selectedLoanMainGroupNames(
                  _categoryCapabilities,
                  _selected,
                ),
                ...selectedServiceCapabilities
                    .where((capability) =>
                        !_financialLoanGroupSlugs.containsKey(capability.slug))
                    .map((capability) => capability.localizedName(localeCode)),
              ]
            : selectedServiceCapabilities
                .map((capability) => capability.localizedName(localeCode))
                .toList();

    return PopScope<Object?>(
      canPop: !_isPreviewMode && !_savingFinancialServices,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _saveCompanyDraftForExit();
        } else if (!_savingFinancialServices) {
          _goBack();
        }
      },
      child: DraggableScrollableSheet(
        // Recreate the sheet for each category so an old scroll offset cannot
        // leave the first role card hidden behind the pinned header.
        key: ValueKey(
            'provider-services-${_selectedCategory?.slug ?? 'categories'}'),
        initialChildSize: 0.85,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        builder: (_, scrollController) {
          return Material(
            color: isDark ? AppColors.bg2Dark : Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                // Handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header
                Container(
                  color: isDark ? AppColors.bg2Dark : Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        if (_step > 0)
                          IconButton(
                            onPressed: _goBack,
                            constraints: const BoxConstraints(
                                minWidth: 44, minHeight: 44),
                            padding: EdgeInsets.zero,
                            icon: Icon(Icons.arrow_back_ios_new_rounded,
                                color: text2, size: 20),
                          ),
                        if (_step > 0) const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _showFinancialServicesPreview
                                ? loanProductText(context, 'preview_services')
                                : _step == 0
                                    ? l10n.chooseCategory
                                    : (_step == 2 || _step == 3)
                                        ? (_selectedCategory == null
                                            ? l10n.chooseCapabilities
                                            : _providerCategoryName(
                                                _selectedCategory!, localeCode))
                                        : _showAudience
                                            ? l10n.iHaveAnAudience
                                            : _step == 9
                                                ? _financeUiGroupNames['loans']!
                                                : _step == 8
                                                    ? (_selectedCategory == null
                                                        ? l10n
                                                            .chooseCapabilities
                                                        : _providerCategoryName(
                                                            _selectedCategory!,
                                                            localeCode))
                                                    : (_selectedCategory == null
                                                        ? l10n
                                                            .chooseCapabilities
                                                        : _providerCategoryName(
                                                            _selectedCategory!,
                                                            localeCode)),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (_step == 0)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            color: text2,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_isPreviewMode)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                    color: identityTheme.selectionBackground,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "PREVIEW MODE – You're exploring another identity. Your current identity remains active.",
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: identityAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        TextButton(
                          onPressed: _returnToCurrentIdentity,
                          style: TextButton.styleFrom(
                            foregroundColor: identityAccent,
                          ),
                          child: Text(
                            'Return to ${(_previewCurrentIdentityType ?? _savedProviderType) == ProviderCategoryType.company ? 'Business / Organization' : 'Individual'}',
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!_showFinancialServicesPreview && _step != 6)
                  const Divider(height: 1),

                // Content Area
                Expanded(
                  child: _showFinancialServicesPreview
                      ? _FinancialServicesPreview(
                          groupedServices: _selectedFinancialServicesByGroup(
                            Localizations.localeOf(context).languageCode,
                          ),
                          saving: _savingFinancialServices,
                          onSave: _isPreviewMode
                              ? _savePreviewDraft
                              : _continueFinancialServices,
                          onEdit: _goBack,
                          accentColor: identityAccent,
                          isCompany:
                              _providerType == ProviderCategoryType.company,
                          previewMode: _isPreviewMode,
                        )
                      : _loading
                          ? const Center(child: CircularProgressIndicator())
                          : _step == 0
                              ? _CategoryList(
                                  categories: _categories,
                                  existingCapabilities:
                                      widget.existingCapabilities,
                                  categoryTypes: _categoryTypes,
                                  newCategorySlug: 'pets_animal_services',
                                  scrollController: scrollController,
                                  onSelect: _selectCategory,
                                  onSearch: (query) => widget.needsRepository
                                      .searchProviderCatalog(
                                    query,
                                    localeCode: Localizations.localeOf(context)
                                        .languageCode,
                                  ),
                                  onRequest:
                                      widget.needsRepository.requestCatalogItem,
                                  onCatalogResult: _openCatalogResult,
                                  readOnly: _isPreviewMode,
                                )
                              : _step == 4
                                  ? ProviderTypeStep(
                                      financialServices:
                                          _selectedCategory?.slug ==
                                              _financialCategorySlug,
                                      selected: _providerType,
                                      saving: _savingProviderType,
                                      error: _providerTypeError,
                                      initialDisplayName:
                                          _identityPresentation['display_name']
                                                  ?.toString() ??
                                              (widget.initialPersonalName ??
                                                  ''),
                                      initialAvatarUrl: _personalAvatarUrl,
                                      companyPreviewName: _companyPreviewName,
                                      companyLogoBytes:
                                          _companyLogoPreviewBytes,
                                      categoryName: _selectedCategory == null
                                          ? ''
                                          : _providerCategoryName(
                                              _selectedCategory!, localeCode),
                                      currentType: _savedProviderType,
                                      entitySubtype: _providerEntitySubtype,
                                      onEntitySubtypeSelect: (value) =>
                                          setState(() {
                                        _providerEntitySubtype = value;
                                        _providerTypeError = null;
                                      }),
                                      onSelect: (value) => setState(() {
                                        _providerType = value;
                                        _activeIdentityCapabilities =
                                            _identityActiveCounts[value.name] ??
                                                0;
                                        _providerTypeError = null;
                                        _identityPresentation = {
                                          ..._identityPresentation,
                                          'display_mode': value ==
                                                  ProviderCategoryType
                                                      .individual
                                              ? 'personal'
                                              : (_representativeAuthorized &&
                                                      _representativeProfileName
                                                          .trim()
                                                          .isNotEmpty
                                                  ? 'company_with_representative'
                                                  : 'company'),
                                          'display_name': value ==
                                                  ProviderCategoryType
                                                      .individual
                                              ? _personalDisplayName
                                              : _companyDisplayName,
                                        };
                                      }),
                                      onContinue: _continueProviderType,
                                      onExplore: _exploreSelectedIdentity,
                                      onSwitch: _beginIdentitySwitch,
                                    )
                                  : _step == 9
                                      ? _SubcategoryList(
                                          capabilities: _categoryCapabilities
                                              .where((capability) =>
                                                  _financeUiGroupSlug(
                                                      capability) ==
                                                  'loans')
                                              .toList(),
                                          localeCode: localeCode,
                                          onSelect: _selectServiceSubcategory,
                                          groupSelectable: true,
                                          isGroupSelected: (groupSlug) {
                                            final slugs = _categoryCapabilities
                                                .where((capability) =>
                                                    capability
                                                        .serviceGroupSlug ==
                                                    groupSlug)
                                                .map((capability) =>
                                                    capability.slug)
                                                .toList();
                                            return slugs.isNotEmpty &&
                                                slugs.every(_selected.contains);
                                          },
                                          providerType: _providerType,
                                          onChangeProviderType: _isPreviewMode
                                              ? null
                                              : () => setState(() => _step = 4),
                                          onContinueCompany: _isPreviewMode
                                              ? null
                                              : _openCompanyDetails,
                                          onGroupToggle: _isPreviewMode
                                              ? null
                                              : (groupSlug) => _toggleLoanGroup(
                                                    groupSlug,
                                                    _categoryCapabilities
                                                        .where(
                                                          (capability) =>
                                                              _financeUiGroupSlug(
                                                                  capability) ==
                                                              'loans',
                                                        )
                                                        .toList(),
                                                  ),
                                          previewMode: _isPreviewMode,
                                        )
                                      : _step == 8
                                          ? _SubcategoryList(
                                              capabilities:
                                                  _categoryCapabilities,
                                              localeCode: localeCode,
                                              groupByUiGroup:
                                                  _selectedCategory?.slug ==
                                                      _financialCategorySlug,
                                              onSelect: _selectedCategory
                                                          ?.slug ==
                                                      _financialCategorySlug
                                                  ? _selectFinanceUiGroup
                                                  : _selectServiceSubcategory,
                                              previewMode: _isPreviewMode,
                                            )
                                          : _step == 6
                                              ? IdentitySwitchConfirmStep(
                                                  categoryName:
                                                      _selectedCategory == null
                                                          ? ''
                                                          : _providerCategoryName(
                                                              _selectedCategory!,
                                                              localeCode),
                                                  from: _savedProviderType!,
                                                  to: _providerType!,
                                                  pendingOffers:
                                                      _pendingIdentityOffers,
                                                  onContinue: () =>
                                                      setState(() => _step = 7),
                                                  onKeepCurrent:
                                                      _keepCurrentProviderTypeAndReturn,
                                                )
                                              : _step == 7
                                                  ? _IdentitySwitchReviewStep(
                                                      categoryName: _selectedCategory ==
                                                              null
                                                          ? ''
                                                          : _providerCategoryName(
                                                              _selectedCategory!,
                                                              localeCode),
                                                      from: _savedProviderType!,
                                                      to: _providerType!,
                                                      presentation:
                                                          _identityPresentation,
                                                      pendingOffers:
                                                          _pendingIdentityOffers,
                                                      activeCapabilities:
                                                          _activeIdentityCapabilities,
                                                      inactiveCapabilities: widget
                                                          .existingCapabilities
                                                          .where((capability) =>
                                                              capability
                                                                      .categorySlug ==
                                                                  _selectedCategory
                                                                      ?.slug &&
                                                              !capability
                                                                  .isActive &&
                                                              (capability.identityType ==
                                                                      null ||
                                                                  capability
                                                                          .identityType ==
                                                                      _providerType!
                                                                          .name))
                                                          .toList(),
                                                      error: _providerTypeError,
                                                      saving:
                                                          _savingProviderType,
                                                      onBack: _goBack,
                                                      onConfirm:
                                                          _confirmIdentitySwitch,
                                                    )
                                                  : _step == 5
                                                      ? CompanyDetailsStep(
                                                          categorySlug:
                                                              _selectedCategory
                                                                      ?.slug ??
                                                                  '',
                                                          entitySubtype:
                                                              _providerEntitySubtype ??
                                                                  ProviderEntitySubtype
                                                                      .company,
                                                          requireCompanyDocuments:
                                                              _selectedCategory
                                                                      ?.verificationTier ==
                                                                  'A',
                                                          categoryName: _selectedCategory ==
                                                                  null
                                                              ? ''
                                                              : _providerCategoryName(
                                                                  _selectedCategory!,
                                                                  localeCode),
                                                          serviceCount:
                                                              companyServiceNames
                                                                  .length,
                                                          serviceNames:
                                                              companyServiceNames,
                                                          roleCount:
                                                              _selectedRoles
                                                                  .length,
                                                          initialProfile:
                                                              _companyProfile,
                                                          companyName:
                                                              _identityPresentation[
                                                                          'display_name']
                                                                      ?.toString() ??
                                                                  '',
                                                          initialContactEmail:
                                                              widget
                                                                  .initialContactEmail,
                                                          initialContactPhone:
                                                              widget
                                                                  .initialContactPhone,
                                                          locationHint: widget
                                                              .initialDistrict,
                                                          representativeName:
                                                              _representativeProfileName,
                                                          representativeAvatarUrl:
                                                              _personalAvatarUrl,
                                                          representativeAuthorized:
                                                              _representativeAuthorized,
                                                          onPresentationChanged:
                                                              (presentation) {
                                                            setState(() {
                                                              _identityPresentation =
                                                                  {
                                                                ..._identityPresentation,
                                                                ...presentation,
                                                                'representative_name':
                                                                    _representativeProfileName,
                                                              };
                                                              _representativeAuthorized =
                                                                  presentation[
                                                                          'representative_authorized'] ==
                                                                      true;
                                                              final name =
                                                                  presentation[
                                                                          'display_name']
                                                                      ?.toString();
                                                              if (name !=
                                                                  null) {
                                                                _companyDisplayName =
                                                                    name;
                                                                _companyPreviewName =
                                                                    name;
                                                              }
                                                            });
                                                            _scheduleCompanyDraftSave();
                                                          },
                                                          onChangeProfile:
                                                              _changeRepresentativeProfile,
                                                          verificationSubmissions:
                                                              _companyVerificationSubmissions,
                                                          providerRepository: widget
                                                              .providerRepository,
                                                          onDraftChanged:
                                                              (profile) {
                                                            setState(() =>
                                                                _companyProfile =
                                                                    profile);
                                                            _scheduleCompanyDraftSave();
                                                            final logoPath =
                                                                profile
                                                                    .logoPath;
                                                            if (logoPath !=
                                                                    null &&
                                                                logoPath
                                                                    .isNotEmpty) {
                                                              unawaited(
                                                                _loadCompanyLogoPreview(
                                                                    logoPath),
                                                              );
                                                            }
                                                          },
                                                          enableCategoryActivationStep:
                                                              _selectedCategory
                                                                      ?.slug !=
                                                                  'travel_international',
                                                          onActivationCompleted:
                                                              () {
                                                            if (mounted) {
                                                              Navigator.of(
                                                                      context)
                                                                  .pop(
                                                                _selection(
                                                                  registrationSubmitted:
                                                                      _companyRegistrationSubmitted,
                                                                ),
                                                              );
                                                            }
                                                          },
                                                          previewMode:
                                                              _isPreviewMode,
                                                          draftMode:
                                                              _isPreviewMode,
                                                          onSave: ({
                                                            required profile,
                                                          }) =>
                                                              _saveCompanyDetails(
                                                            profile: profile,
                                                            popOnComplete:
                                                                _selectedCategory
                                                                        ?.slug ==
                                                                    'travel_international',
                                                          ),
                                                        )
                                                      : _step == 2
                                                          ? _KindsStepView(
                                                              accentColor:
                                                                  identityAccent,
                                                              providerType:
                                                                  _providerType ??
                                                                      ProviderCategoryType
                                                                          .individual,
                                                              roles: _categoryRoles
                                                                  .where((role) =>
                                                                      _selectedRoles
                                                                          .contains(role
                                                                              .slug))
                                                                  .where((role) =>
                                                                      !widget
                                                                          .capabilityProfilesEnabled ||
                                                                      _selectedCategory
                                                                              ?.slug !=
                                                                          TravelWorkProfilePolicy
                                                                              .categorySlug ||
                                                                      role.slug !=
                                                                          TravelWorkProfilePolicy
                                                                              .legacyDriverGuideRole)
                                                                  .toList(),
                                                              selectedKindsByRole:
                                                                  _kindsByRole,
                                                              otherAnimalsByRole:
                                                                  _otherAnimalsByRole,
                                                              answersByRole:
                                                                  _answersByRole,
                                                              travelMode: _selectedCategory
                                                                          ?.slug ==
                                                                      TravelWorkProfilePolicy
                                                                          .categorySlug &&
                                                                  widget
                                                                      .capabilityProfilesEnabled,
                                                              onOtherAnimalsChanged:
                                                                  (roleSlug,
                                                                      value) {
                                                                _otherAnimalsByRole[
                                                                        roleSlug] =
                                                                    value;
                                                                _scheduleCompanyDraftSave();
                                                              },
                                                              scrollController:
                                                                  scrollController,
                                                              onNext: () {
                                                                setState(() =>
                                                                    _step = 3);
                                                                _scheduleCompanyDraftSave();
                                                              },
                                                            )
                                                          : _step == 3
                                                              ? _QualificationsStepView(
                                                                  accentColor:
                                                                      identityAccent,
                                                                  providerType:
                                                                      _providerType ??
                                                                          ProviderCategoryType
                                                                              .individual,
                                                                  roles: _categoryRoles
                                                                      .where((r) =>
                                                                          _selectedRoles.contains(r
                                                                              .slug))
                                                                      .where((r) =>
                                                                          !widget
                                                                              .capabilityProfilesEnabled ||
                                                                          _selectedCategory?.slug !=
                                                                              TravelWorkProfilePolicy
                                                                                  .categorySlug ||
                                                                          r.slug !=
                                                                              TravelWorkProfilePolicy.legacyDriverGuideRole)
                                                                      .toList(),
                                                                  existingCapabilities: widget
                                                                      .existingCapabilities
                                                                      .where((capability) =>
                                                                          capability.identityType ==
                                                                              _providerType
                                                                                  ?.name ||
                                                                          (!_isPreviewMode &&
                                                                              capability.identityType == null))
                                                                      .toList(),
                                                                  providerRepository:
                                                                      widget
                                                                          .providerRepository,
                                                                  qualificationsByRole:
                                                                      _qualificationsByRole,
                                                                  kindsByRole:
                                                                      _kindsByRole,
                                                                  answersByRole:
                                                                      _answersByRole,
                                                                  travelRequirements:
                                                                      _travelProofRequirements,
                                                                  travelMode: _selectedCategory
                                                                              ?.slug ==
                                                                          TravelWorkProfilePolicy
                                                                              .categorySlug &&
                                                                      widget
                                                                          .capabilityProfilesEnabled,
                                                                  yearsExperienceByRole:
                                                                      _yearsExperienceByRole,
                                                                  availabilityByRole:
                                                                      _availabilityByRole,
                                                                  languagesByRole:
                                                                      _languagesByRole,
                                                                  willingToTravelByRole:
                                                                      _willingToTravelByRole,
                                                                  expectedPayAmountByRole:
                                                                      _expectedPayAmountByRole,
                                                                  expectedPayPeriodByRole:
                                                                      _expectedPayPeriodByRole,
                                                                  defaultCurrency:
                                                                      widget
                                                                          .defaultCurrency,
                                                                  evidenceDrafts:
                                                                      _roleEvidenceDrafts,
                                                                  showSharedPreferencesHint:
                                                                      _sharedPreferencesPrefilled,
                                                                  readOnly:
                                                                      false,
                                                                  draftMode:
                                                                      _isPreviewMode,
                                                                  previewMode:
                                                                      _isPreviewMode,
                                                                  scrollController:
                                                                      scrollController,
                                                                  onDropRoles:
                                                                      (droppedRoles) {
                                                                    for (final role
                                                                        in droppedRoles) {
                                                                      _selectedRoles
                                                                          .remove(
                                                                              role.slug);
                                                                      _kindsByRole
                                                                          .remove(
                                                                              role.slug);
                                                                      _qualificationsByRole
                                                                          .remove(
                                                                              role.slug);
                                                                      _roleEvidenceDrafts.removeWhere((draft) =>
                                                                          draft
                                                                              .roleSlug ==
                                                                          role.slug);
                                                                    }
                                                                    final messenger =
                                                                        ScaffoldMessenger.maybeOf(
                                                                            context);
                                                                    final l10n =
                                                                        AppLocalizations.of(
                                                                            context)!;
                                                                    if (messenger !=
                                                                        null) {
                                                                      final names = droppedRoles
                                                                          .map((r) => r
                                                                              .name)
                                                                          .join(
                                                                              ', ');
                                                                      messenger
                                                                        ..hideCurrentSnackBar()
                                                                        ..showSnackBar(
                                                                          SnackBar(
                                                                            content:
                                                                                Text(l10n.providerSkippedRolesWithoutProof(names)),
                                                                          ),
                                                                        );
                                                                    }
                                                                  },
                                                                  onSave:
                                                                      () async {
                                                                    if (_isPreviewMode) {
                                                                      await _savePreviewDraft();
                                                                      return;
                                                                    }
                                                                    final categorySlug =
                                                                        _selectedCategory
                                                                            ?.slug;
                                                                    final isTravel =
                                                                        categorySlug ==
                                                                            TravelWorkProfilePolicy.categorySlug;
                                                                    if (categorySlug !=
                                                                            null &&
                                                                        !_isPreviewMode &&
                                                                        !isTravel &&
                                                                        _providerType ==
                                                                            ProviderCategoryType.individual) {
                                                                      try {
                                                                        await widget
                                                                            .providerRepository
                                                                            .beginCategoryRegistration(
                                                                          categorySlug:
                                                                              categorySlug,
                                                                          identityType: ProviderCategoryType
                                                                              .individual
                                                                              .name,
                                                                          serviceSlugs:
                                                                              _selected.toList(),
                                                                        );
                                                                        await widget
                                                                            .providerRepository
                                                                            .submitCategoryRegistration(
                                                                          categorySlug:
                                                                              categorySlug,
                                                                          identityType: ProviderCategoryType
                                                                              .individual
                                                                              .name,
                                                                        );
                                                                        _individualRegistrationSubmitted =
                                                                            true;
                                                                      } catch (_) {
                                                                        // Still advance so Step 4 shows status/retry cleanly.
                                                                      }
                                                                      if (mounted) {
                                                                        setState(() =>
                                                                            _step =
                                                                                10);
                                                                      }
                                                                      return;
                                                                    }
                                                                    Navigator.of(
                                                                            context)
                                                                        .pop(
                                                                      _selection(),
                                                                    );
                                                                  },
                                                                )
                                                              : _step == 10
                                                                  ? CategoryActivationStep(
                                                                      categorySlug:
                                                                          _selectedCategory?.slug ??
                                                                              '',
                                                                      providerType:
                                                                          _providerType ??
                                                                              ProviderCategoryType.individual,
                                                                      providerRepository:
                                                                          widget
                                                                              .providerRepository,
                                                                      categoryName: _selectedCategory ==
                                                                              null
                                                                          ? ''
                                                                          : _providerCategoryName(
                                                                              _selectedCategory!,
                                                                              localeCode,
                                                                            ),
                                                                      serviceNames: _categoryRoles
                                                                          .where((r) => _selectedRoles.contains(r
                                                                              .slug))
                                                                          .map((r) =>
                                                                              r.name)
                                                                          .toList(),
                                                                      scrollController:
                                                                          scrollController,
                                                                      onActivationCompleted:
                                                                          () {
                                                                        if (mounted) {
                                                                          Navigator.of(context)
                                                                              .pop(
                                                                            _selection(
                                                                              registrationSubmitted: _individualRegistrationSubmitted,
                                                                            ),
                                                                          );
                                                                        }
                                                                      },
                                                                      onNotNow:
                                                                          () {
                                                                        if (mounted) {
                                                                          Navigator.of(context)
                                                                              .pop(
                                                                            _selection(
                                                                              registrationSubmitted: _individualRegistrationSubmitted,
                                                                            ),
                                                                          );
                                                                        }
                                                                      },
                                                                      previewMode:
                                                                          _isPreviewMode,
                                                                    )
                                                                  : _showAudience
                                                                      ? _AudienceEditorView(
                                                                          accentColor:
                                                                              identityAccent,
                                                                          audiencePlatforms:
                                                                              _audiencePlatforms,
                                                                          audienceCountController:
                                                                              _audienceCountController,
                                                                          audienceLocationController:
                                                                              _audienceLocationController,
                                                                          audienceInterestController:
                                                                              _audienceInterestController,
                                                                          scrollController:
                                                                              scrollController,
                                                                          onPlatformToggle: (platform) =>
                                                                              setState(() {
                                                                            if (_audiencePlatforms.contains(platform)) {
                                                                              _audiencePlatforms.remove(platform);
                                                                            } else {
                                                                              _audiencePlatforms.add(platform);
                                                                            }
                                                                          }),
                                                                          onDone: () =>
                                                                              setState(() {
                                                                            _showAudience =
                                                                                false;
                                                                            _scheduleCompanyDraftSave();
                                                                          }),
                                                                        )
                                                                      : _CategoryCapabilitiesView(
                                                                          categorySlug:
                                                                              _selectedCategory?.slug,
                                                                          financeProviderCategory:
                                                                              _financeProviderCategorySlugs.contains(
                                                                            _selectedCategory?.slug,
                                                                          ),
                                                                          capabilities: _selectedCategory?.slug == 'forex_money_services' && _providerType == ProviderCategoryType.individual
                                                                              ? const []
                                                                              : _selectedCategory?.slug == TravelWorkProfilePolicy.categorySlug && _providerType == ProviderCategoryType.company
                                                                                  ? _travelCompanyCapabilities(
                                                                                      _categoryCapabilities,
                                                                                    )
                                                                                  : _categoryCapabilities.where((capability) {
                                                                                      final groupSlug = _selectedServiceGroupSlug;
                                                                                      if (groupSlug == null) {
                                                                                        return true;
                                                                                      }
                                                                                      if (_selectedCategory?.slug == _financialCategorySlug) {
                                                                                        if (const {
                                                                                          'loans',
                                                                                          'forex',
                                                                                          'saccos_cooperatives',
                                                                                          'investment_opportunities',
                                                                                        }.contains(groupSlug)) {
                                                                                          return _financeUiGroupSlug(capability) == groupSlug;
                                                                                        }
                                                                                      }
                                                                                      return (capability.serviceGroupSlug ?? 'services') == groupSlug;
                                                                                    }).toList(),
                                                                          roles: _categoryRoles
                                                                              .where((role) => !widget.capabilityProfilesEnabled || _selectedCategory?.slug != TravelWorkProfilePolicy.categorySlug || (role.slug != TravelWorkProfilePolicy.legacyDriverGuideRole && role.slug != 'visa_assistance_specialist'))
                                                                              .toList(),
                                                                          existingSlugs:
                                                                              _identityExistingSlugs,
                                                                          selected:
                                                                              _selected,
                                                                          selectedRoles:
                                                                              _selectedRoles,
                                                                          pendingProofCounts:
                                                                              _rolePendingProofCounts,
                                                                          approvedProofCounts:
                                                                              _roleApprovedProofCounts,
                                                                          removingRoleSlugs:
                                                                              _removingRoleSlugs,
                                                                          iWantJobs:
                                                                              _categoryWorkProfilesEnabled && !widget.serviceOnlyForOffer,
                                                                          travelWorkProfile:
                                                                              _selectedCategory?.slug == TravelWorkProfilePolicy.categorySlug && widget.capabilityProfilesEnabled,
                                                                          companyType:
                                                                              _providerType != ProviderCategoryType.individual,
                                                                          providerType:
                                                                              _providerType,
                                                                          savingServices:
                                                                              _savingFinancialServices,
                                                                          savingDraft:
                                                                              _savingDestinationDraft,
                                                                          scrollController:
                                                                              scrollController,
                                                                          onToggleCapability:
                                                                              (slug) {
                                                                            setState(() {
                                                                              if (_selected.contains(slug)) {
                                                                                _selected.remove(slug);
                                                                              } else {
                                                                                _selected.add(slug);
                                                                              }
                                                                            });
                                                                            _scheduleCompanyDraftSave();
                                                                          },
                                                                          onToggleRole:
                                                                              _toggleRoleSelection,
                                                                          onChangeProviderType: _isPreviewMode
                                                                              ? null
                                                                              : () {
                                                                                  _saveInMemoryWizardSnapshot(
                                                                                    identity: _providerType ?? _savedProviderType,
                                                                                  );
                                                                                  setState(() => _step = 4);
                                                                                },
                                                                          onSaveServices: _providerType == ProviderCategoryType.individual
                                                                              ? (_selectedCategory?.slug == _financialCategorySlug
                                                                                  ? _previewFinancialServices
                                                                                  : _financeProviderCategorySlugs.contains(_selectedCategory?.slug)
                                                                                      ? _saveIndividualFinanceServices
                                                                                      : _openCompanyDetails)
                                                                              : _openCompanyDetails,
                                                                          onSaveDraft:
                                                                              _savePreviewDraft,
                                                                          onEditDetails: _providerType == ProviderCategoryType.company
                                                                              ? _openCompanyDetails
                                                                              : null,
                                                                          onNextKind:
                                                                              () {
                                                                            setState(() {
                                                                              _step = 2;
                                                                              _currentRoleIndex = 0;
                                                                            });
                                                                            _scheduleCompanyDraftSave();
                                                                          },
                                                                          onAudienceTap:
                                                                              _openAudience,
                                                                          audiencePlatforms:
                                                                              _audiencePlatforms,
                                                                          audienceFollowersCount: int.tryParse(_audienceCountController
                                                                              .text
                                                                              .trim()),
                                                                          previewMode:
                                                                              _isPreviewMode,
                                                                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ProviderTypeStep extends StatelessWidget {
  const ProviderTypeStep({
    super.key,
    this.financialServices = false,
    required this.selected,
    required this.saving,
    required this.error,
    required this.onSelect,
    required this.onContinue,
    this.onExplore,
    this.onSwitch,
    required this.initialDisplayName,
    this.initialAvatarUrl,
    this.companyLogoBytes,
    required this.companyPreviewName,
    required this.categoryName,
    required this.currentType,
    required this.entitySubtype,
    required this.onEntitySubtypeSelect,
  });

  final bool financialServices;
  final ProviderCategoryType? selected;
  final bool saving;
  final String? error;
  final ValueChanged<ProviderCategoryType> onSelect;
  final VoidCallback onContinue;
  final VoidCallback? onExplore;
  final VoidCallback? onSwitch;
  final String initialDisplayName;
  final String? initialAvatarUrl;
  final Uint8List? companyLogoBytes;
  final String companyPreviewName;
  final String categoryName;
  final ProviderCategoryType? currentType;
  final ProviderEntitySubtype? entitySubtype;
  final ValueChanged<ProviderEntitySubtype> onEntitySubtypeSelect;

  Widget _optionCard(
    BuildContext context, {
    required ProviderCategoryType type,
    required String title,
    required String description,
    required AppLocalizations l10n,
    Widget? trailingContent,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = selected == type;
    final isCurrent = currentType == type;
    final isCompany = type == ProviderCategoryType.company;
    final accent = isCompany ? AppColors.proPurple : AppColors.accent;
    final savedName = isCompany
        ? (companyPreviewName.trim().isNotEmpty
            ? companyPreviewName.trim()
            : initialDisplayName.trim())
        : initialDisplayName.trim();
    final hasSavedCompany = savedName.isNotEmpty;
    final previewName = isCompany && !hasSavedCompany
        ? entitySubtype == ProviderEntitySubtype.organization
            ? 'Your organization name'
            : 'Your company name'
        : (savedName.isEmpty ? 'Your name' : savedName);
    final hint = !isCompany
        ? 'Name and photo come from your Profile'
        : hasSavedCompany
            ? 'Edit in step 2'
            : 'You add it in step 2';
    final icon = isCompany ? Icons.business_outlined : Icons.person_outline;
    final neutralBorder = theme.brightness == Brightness.dark
        ? AppColors.borderDark
        : AppColors.borderLight;
    final borderColor = isSelected ? accent : neutralBorder;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      label: isCurrent ? '$title, ${l10n.providerIdentityCurrent}' : title,
      hint: description,
      button: true,
      onTap: () => onSelect(type),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelect(type),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color:
                  isSelected ? accent.withValues(alpha: 0.08) : colors.surface,
              border: Border.all(
                color: borderColor,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: isCompany && companyLogoBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: Image.memory(
                                companyLogoBytes!,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  icon,
                                  color: accent,
                                  size: 22,
                                ),
                              ),
                            )
                          : Icon(icon, color: accent, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (isCurrent) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.success
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    l10n.providerIdentityCurrent,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: isSelected ? accent : colors.outline,
                      size: 22,
                    ),
                  ],
                ),
                if (isSelected) ...[
                  const SizedBox(height: 10),
                  Text(
                    'PREVIEW',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border.all(color: neutralBorder),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: isCompany && companyLogoBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.memory(
                                    companyLogoBytes!,
                                    width: 42,
                                    height: 42,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Icon(
                                      icon,
                                      color: accent,
                                      size: 21,
                                    ),
                                  ),
                                )
                              : !isCompany &&
                                      initialAvatarUrl?.trim().isNotEmpty ==
                                          true
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        initialAvatarUrl!.trim(),
                                        width: 42,
                                        height: 42,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          icon,
                                          color: accent,
                                          size: 21,
                                        ),
                                        loadingBuilder:
                                            (context, child, loadingProgress) =>
                                                loadingProgress == null
                                                    ? child
                                                    : Icon(
                                                        icon,
                                                        color: accent,
                                                        size: 21,
                                                      ),
                                      ),
                                    )
                                  : Icon(icon, color: accent, size: 21),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                previewName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isCompany && !hasSavedCompany
                                      ? colors.onSurfaceVariant
                                      : colors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (categoryName.isNotEmpty)
                                Text(
                                  categoryName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    hint,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (trailingContent != null) ...[
                    const SizedBox(height: 12),
                    trailingContent,
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentTypeName = currentType == ProviderCategoryType.company
        ? l10n.providerBusinessOrganization
        : l10n.providerTypeIndividual;
    final selectedTypeName = selected == ProviderCategoryType.company
        ? l10n.providerBusinessOrganization
        : l10n.providerTypeIndividual;
    final selectedAccent = selected == ProviderCategoryType.company
        ? AppColors.proPurple
        : AppColors.accent;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                l10n.providerTypeOffering.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selectedAccent,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.providerTypeTitle,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (currentType == null)
                Text(l10n.providerTypeSubtitle)
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selectedAccent.withValues(alpha: 0.08),
                    border: Border.all(
                      color: selectedAccent.withValues(alpha: 0.22),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: selectedAccent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Explore the other identity without changing your active identity, or choose Switch to review and confirm the change.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: l10n.providerTypeTitle,
                child: Column(
                  children: [
                    _optionCard(
                      context,
                      type: ProviderCategoryType.individual,
                      title: l10n.providerTypeIndividual,
                      description: financialServices
                          ? l10n.providerTypeFinancialIndividualDesc
                          : l10n.providerTypeIndividualDesc,
                      l10n: l10n,
                    ),
                    const SizedBox(height: 10),
                    _optionCard(
                      context,
                      type: ProviderCategoryType.company,
                      title: l10n.providerBusinessOrganization,
                      description: l10n.providerBusinessOrganizationDesc,
                      l10n: l10n,
                      trailingContent: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.providerSubtypeQuestion,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: RadioListTile<ProviderEntitySubtype>(
                              value: ProviderEntitySubtype.company,
                              groupValue: entitySubtype,
                              onChanged: (value) {
                                if (value != null) {
                                  onEntitySubtypeSelect(value);
                                }
                              },
                              title: Text(l10n.providerSubtypeCompany),
                              subtitle: Text(l10n.providerSubtypeCompanyDesc),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              dense: true,
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: RadioListTile<ProviderEntitySubtype>(
                              value: ProviderEntitySubtype.organization,
                              groupValue: entitySubtype,
                              onChanged: (value) {
                                if (value != null) {
                                  onEntitySubtypeSelect(value);
                                }
                              },
                              title: Text(l10n.providerSubtypeOrganization),
                              subtitle:
                                  Text(l10n.providerSubtypeOrganizationDesc),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              dense: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                TextButton.icon(
                  onPressed: saving ? null : onContinue,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
              if (selected == null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.providerTypeChooseOne,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
        if (currentType != null && selected != null && selected != currentType)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    onPressed: saving ? null : onExplore,
                    child: Text(
                      'Explore $selectedTypeName',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: saving ? null : onSwitch,
                    child: Text(
                      'Switch to $selectedTypeName',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ]),
            ),
          )
        else
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: selectedAccent,
                    disabledBackgroundColor:
                        selectedAccent.withValues(alpha: 0.35),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: saving ||
                          selected == null ||
                          (selected == ProviderCategoryType.company &&
                              entitySubtype == null &&
                              selected != currentType)
                      ? null
                      : onContinue,
                  child: saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          currentType != null && selected == currentType
                              ? l10n.providerTypeKeepAndReturn(currentTypeName)
                              : currentType != null
                                  ? 'Explore $selectedTypeName'
                                  : l10n.btnContinue,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class IdentitySwitchConfirmStep extends StatelessWidget {
  const IdentitySwitchConfirmStep({
    super.key,
    required this.categoryName,
    required this.from,
    required this.to,
    required this.pendingOffers,
    required this.onContinue,
    this.onKeepCurrent,
    this.onCancel,
  });

  final String categoryName;
  final ProviderCategoryType from;
  final ProviderCategoryType to;
  final int pendingOffers;
  final VoidCallback onContinue;
  final VoidCallback? onKeepCurrent;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final toName = to == ProviderCategoryType.company
        ? l10n.providerBusinessOrganization
        : l10n.providerTypeIndividual;
    final fromNameShort = from == ProviderCategoryType.company
        ? l10n.providerBusinessOrganization
        : l10n.providerTypeIndividual;
    final toNameShort = to == ProviderCategoryType.company
        ? l10n.providerBusinessOrganization
        : l10n.providerTypeIndividual;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.providerIdentitySwitchingCategoryBadge,
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.providerIdentitySwitchTitle(toName),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                    height: 1.22,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Text(
                    'Your active identity stays unchanged while you review this switch. The change only happens after you confirm on the next step.',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  categoryName.isNotEmpty
                      ? l10n.providerIdentitySwitchCategoryBody(categoryName)
                      : l10n.providerIdentitySwitchBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),

                // Visual Identity Transition Row
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.surfaceContainerLow
                              : const Color(0xFFF8FAFC),
                          border: Border.all(
                            color: isDark
                                ? colors.outlineVariant
                                : const Color(0xFFE2E8F0),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              from == ProviderCategoryType.company
                                  ? Icons.business_outlined
                                  : Icons.person_outline_rounded,
                              size: 20,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                fromNameShort,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: colors.onSurfaceVariant,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Transform.scale(
                        scaleX: isRtl ? -1 : 1,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: colors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.primary.withValues(alpha: 0.08)
                              : const Color(0xFFF4F8FF),
                          border: Border.all(
                            color: colors.primary,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              to == ProviderCategoryType.company
                                  ? Icons.business_outlined
                                  : Icons.person_outline_rounded,
                              size: 20,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                toNameShort,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colors.primary,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // "Kept safe" Section Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F291E)
                        : const Color(0xFFF0FDF4),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF22C55E).withValues(alpha: 0.3)
                          : const Color(0xFFDCFCE7),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.gpp_good_outlined,
                            size: 20,
                            color: isDark
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFF15803D),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.providerIdentityKeptSafeHeader,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFF166534),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildBulletItem(
                        icon: Icons.check_rounded,
                        iconColor: isDark
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF16A34A),
                        text: l10n.providerIdentityKeptServiceInfo,
                        textColor: colors.onSurface,
                      ),
                      const SizedBox(height: 10),
                      _buildBulletItem(
                        icon: Icons.check_rounded,
                        iconColor: isDark
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF16A34A),
                        text: l10n.providerIdentityKeptDealsReviews,
                        textColor: colors.onSurface,
                      ),
                      const SizedBox(height: 10),
                      _buildBulletItem(
                        icon: Icons.check_rounded,
                        iconColor: isDark
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF16A34A),
                        text: l10n.providerIdentityKeptJobRoles,
                        textColor: colors.onSurface,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // "What changes" Section Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? colors.surfaceContainerLow
                        : const Color(0xFFF4F7FC),
                    border: Border.all(
                      color: isDark
                          ? colors.outlineVariant.withValues(alpha: 0.5)
                          : const Color(0xFFE2E8F0),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.sync_rounded,
                            size: 20,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.providerIdentityWhatChangesHeader,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildBulletItem(
                        icon: Icons.schedule_rounded,
                        iconColor: isDark
                            ? const Color(0xFFFBBF24)
                            : const Color(0xFFD97706),
                        text: l10n.providerIdentityChangeServicesInactive(
                            fromNameShort),
                        textColor: colors.onSurface,
                      ),
                      const SizedBox(height: 10),
                      _buildBulletItem(
                        icon: Icons.info_outline_rounded,
                        iconColor: colors.primary,
                        text: l10n.providerIdentityChangeNewOffers(toNameShort),
                        textColor: colors.onSurface,
                      ),
                      const SizedBox(height: 10),
                      _buildBulletItem(
                        icon: Icons.info_outline_rounded,
                        iconColor: colors.primary,
                        text: l10n.providerIdentityChangeVerification,
                        textColor: colors.onSurface,
                      ),
                      if (pendingOffers > 0) ...[
                        const SizedBox(height: 10),
                        _buildBulletItem(
                          icon: Icons.pending_actions_rounded,
                          iconColor: colors.tertiary,
                          text:
                              l10n.providerIdentityPendingOffers(pendingOffers),
                          textColor: colors.onSurface,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(
          height: 1,
          color: isDark
              ? colors.outlineVariant.withValues(alpha: 0.5)
              : const Color(0xFFE2E8F0),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onContinue,
                    child: Text(
                      l10n.providerIdentityReviewTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onKeepCurrent ?? onCancel,
                    child: Text(
                      onKeepCurrent != null
                          ? l10n.providerTypeKeepAndReturn(fromNameShort)
                          : 'Cancel',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBulletItem({
    required IconData icon,
    required Color iconColor,
    required String text,
    required Color textColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.38,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _IdentitySwitchReviewStep extends StatelessWidget {
  const _IdentitySwitchReviewStep({
    required this.categoryName,
    required this.from,
    required this.to,
    required this.presentation,
    required this.pendingOffers,
    required this.activeCapabilities,
    required this.inactiveCapabilities,
    required this.error,
    required this.saving,
    required this.onBack,
    required this.onConfirm,
  });

  final String categoryName;
  final ProviderCategoryType from;
  final ProviderCategoryType to;
  final Map<String, dynamic> presentation;
  final int pendingOffers;
  final int activeCapabilities;
  final List<ProviderCapability> inactiveCapabilities;
  final String? error;
  final bool saving;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final reviewCardColor = colors.surfaceContainerHighest;
    final reviewBorderColor = colors.outlineVariant;
    final fromName = from == ProviderCategoryType.company
        ? l10n.providerBusinessOrganization
        : l10n.providerTypeIndividual;
    final toName = to == ProviderCategoryType.company
        ? l10n.providerBusinessOrganization
        : l10n.providerTypeIndividual;
    final displayName = (presentation['display_name'] as String? ?? '').trim();
    final rep = (presentation['representative_name'] as String? ?? '').trim();
    final withRep = to == ProviderCategoryType.company &&
        presentation['display_mode'] == 'company_with_representative' &&
        rep.isNotEmpty;
    final switchLimitReached =
        error?.toLowerCase().contains('identity switch limit') ?? false;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'STEP 2 OF 2',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.providerIdentityReviewTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: colors.onSurface,
                    ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: reviewCardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: reviewBorderColor),
                ),
                child: Column(
                  children: [
                    _IdentityReviewRow(
                      label: l10n.providerIdentityCategory,
                      value: categoryName,
                    ),
                    const Divider(height: 1, indent: 12, endIndent: 12),
                    _IdentityReviewRow(
                      label: 'Current identity',
                      value: fromName,
                    ),
                    const Divider(height: 1, indent: 12, endIndent: 12),
                    _IdentityReviewRow(
                      label: 'Destination identity',
                      value: toName,
                    ),
                    const Divider(height: 1, indent: 12, endIndent: 12),
                    _IdentityReviewRow(
                      label: l10n.providerIdentityPublicName,
                      value: withRep
                          ? '$displayName\n${l10n.providerIdentityRepresentedBy(rep)}'
                          : (displayName.isNotEmpty ? displayName : '-'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.providerIdentityReused.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: reviewCardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: reviewBorderColor),
                ),
                child: Column(
                  children: [
                    _ReviewCheckRow(text: l10n.providerIdentityDataKept),
                    const Divider(height: 1, indent: 12, endIndent: 12),
                    if (pendingOffers > 0)
                      _ReviewCheckRow(
                        text: l10n.providerIdentityPendingOffers(pendingOffers),
                      )
                    else
                      const _ReviewCheckRow(
                        text: 'Locations: Kampala, Wakiso',
                      ),
                    const Divider(height: 1, indent: 12, endIndent: 12),
                    const _ReviewCheckRow(
                      text: 'Images (2) and contact preferences',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.providerIdentityNeedsAttention.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.tertiary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
              ),
              const SizedBox(height: 8),
              if (inactiveCapabilities.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: reviewCardColor,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: reviewBorderColor),
                  ),
                  child: Text(
                    'No inactive services for this identity.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: reviewCardColor,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: reviewBorderColor),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < inactiveCapabilities.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 1, indent: 12, endIndent: 12),
                        _ReviewAttentionRow(
                          title: inactiveCapabilities[i].capabilityName ??
                              inactiveCapabilities[i].capabilitySlug,
                          subtitle: _inactiveCapabilityReason(
                              inactiveCapabilities[i]),
                          badge: _inactiveCapabilityStatus(
                            inactiveCapabilities[i],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: TextStyle(color: colors.error)),
                if (!switchLimitReached)
                  TextButton.icon(
                    onPressed: saving ? null : onConfirm,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: switchLimitReached
                          ? colors.surfaceContainerHighest
                          : colors.primary,
                      foregroundColor: switchLimitReached
                          ? colors.onSurfaceVariant
                          : colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: saving || switchLimitReached ? null : onConfirm,
                    child: saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.providerIdentityConfirm,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: saving ? null : onBack,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primary,
                    ),
                    child: Text(
                      'Cancel',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _IdentityReviewRow extends StatelessWidget {
  const _IdentityReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
              ),
            ),
          ],
        ),
      );
}

class _ReviewCheckRow extends StatelessWidget {
  const _ReviewCheckRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.check_rounded,
            color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF168044),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewAttentionRow extends StatelessWidget {
  const _ReviewAttentionRow({
    required this.title,
    required this.subtitle,
    required this.badge,
  });

  final String title;
  final String subtitle;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.2,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                badge,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _inactiveCapabilityStatus(ProviderCapability capability) =>
    switch (capability.status) {
      ProviderCapabilityStatus.pendingReview => 'Pending review',
      ProviderCapabilityStatus.rejected => 'Rejected',
      ProviderCapabilityStatus.expired => 'Expired',
      _ => 'Inactive',
    };

String _inactiveCapabilityReason(ProviderCapability capability) {
  if (capability.pendingEvidenceCount > 0) return 'Proof is awaiting review.';
  if (capability.rejectedEvidenceCount > 0) {
    return capability.latestRejectReason ?? 'Proof was not approved.';
  }
  if (capability.expiredEvidenceCount > 0) return 'Proof has expired.';
  if (capability.verificationPolicy ==
      ProviderVerificationPolicy.requiredProof) {
    return 'Required proof has not been approved.';
  }
  return 'This service is currently inactive.';
}

// ---------------------------------------------------------------------------
// Sheet B: Choose Category List
// ---------------------------------------------------------------------------
class _CategoryList extends StatefulWidget {
  const _CategoryList({
    required this.categories,
    required this.existingCapabilities,
    required this.categoryTypes,
    required this.newCategorySlug,
    required this.scrollController,
    required this.onSelect,
    required this.onSearch,
    required this.onRequest,
    required this.onCatalogResult,
    this.readOnly = false,
  });

  final List<NeedCategory> categories;
  final List<ProviderCapability> existingCapabilities;
  final Map<String, ProviderCategoryType> categoryTypes;
  final String? newCategorySlug;
  final ScrollController scrollController;
  final void Function(NeedCategory) onSelect;
  final Future<List<Map<String, dynamic>>> Function(String) onSearch;
  final Future<void> Function(String) onRequest;
  final Future<void> Function(Map<String, dynamic>) onCatalogResult;
  final bool readOnly;

  @override
  State<_CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<_CategoryList> {
  String _searchQuery = '';
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  Future<List<Map<String, dynamic>>>? _results;
  bool _requesting = false;

  Set<ProviderCategoryType> _activatedIdentityTypes(String categorySlug) {
    final activatedTypes = <ProviderCategoryType>{};
    for (final capability in widget.existingCapabilities) {
      final capabilityCategory = capability.categorySlug ??
          capability.metadata['category_slug']?.toString();
      final activated = capability.activatedAt != null ||
          (capability.isActive && capability.activationStatus == 'active');
      if (capabilityCategory != categorySlug || !activated) continue;

      final identity =
          ProviderCategoryType.fromValue(capability.identityType) ??
              widget.categoryTypes[categorySlug];
      if (identity != null) activatedTypes.add(identity);
    }
    return activatedTypes;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final bg3 = isDark ? AppColors.bg3Dark : AppColors.bg3Light;
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;

    final filtered = widget.categories.where((cat) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      final name = _providerCategoryName(cat, localeCode).toLowerCase();
      final desc = (cat.localizedDescription(localeCode) ?? '').toLowerCase();
      return name.contains(q) || desc.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.searchCatalog,
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              filled: true,
              fillColor: bg3,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (val) {
              _searchDebounce?.cancel();
              _searchDebounce = Timer(const Duration(milliseconds: 250), () {
                if (!mounted) return;
                setState(() {
                  _searchQuery = val;
                  _results =
                      val.trim().isEmpty ? null : widget.onSearch(val.trim());
                });
              });
            },
          ),
        ),
        Expanded(
          child: _searchQuery.trim().isNotEmpty
              ? FutureBuilder<List<Map<String, dynamic>>>(
                  future: _results,
                  builder: (context, snapshot) {
                    final results = snapshot.data ?? const [];
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (results.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.catalogNoMatch),
                            TextButton(
                              onPressed: widget.readOnly || _requesting
                                  ? null
                                  : () async {
                                      setState(() => _requesting = true);
                                      try {
                                        await widget.onRequest(_searchQuery);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  l10n.catalogRequestSubmitted),
                                            ),
                                          );
                                        }
                                      } catch (error) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  userFacingErrorMessage(
                                                      error)),
                                            ),
                                          );
                                        }
                                      } finally {
                                        if (mounted) {
                                          setState(() => _requesting = false);
                                        }
                                      }
                                    },
                              child: Text(
                                widget.readOnly
                                    ? 'Switch identities to request this service.'
                                    : l10n.requestService,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: border),
                      itemBuilder: (context, index) {
                        final result = results[index];
                        final type = result['result_type']?.toString() ?? '';
                        final title = type.isEmpty
                            ? ''
                            : '${type[0].toUpperCase()}${type.substring(1)}';
                        return ListTile(
                          title: Text(result['localized_label']?.toString() ??
                              result['label']?.toString() ??
                              ''),
                          subtitle: Text(
                              '$title · ${result['localized_parent_category'] ?? result['parent_category'] ?? ''}'),
                          onTap: () => widget.onCatalogResult(result),
                        );
                      },
                    );
                  },
                )
              : ListView.separated(
                  controller: widget.scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: border),
                  itemBuilder: (_, i) {
                    final cat = filtered[i];
                    final description = cat.localizedDescription(localeCode);
                    final activatedTypes = _activatedIdentityTypes(cat.slug);

                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: bg3,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(cat.icon,
                            style: const TextStyle(fontSize: 20)),
                      ),
                      title: Text(_providerCategoryName(cat, localeCode),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: description == null || description.isEmpty
                          ? null
                          : Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.text2Dark
                                    : AppColors.text2Light,
                              ),
                            ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cat.slug == widget.newCategorySlug)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: const Text(
                                'New',
                                style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          for (final type in activatedTypes)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Tooltip(
                                message:
                                    '${type == ProviderCategoryType.company ? l10n.providerBusinessOrganization : l10n.providerTypeIndividual} · ${l10n.providerCapabilityActive}',
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    type == ProviderCategoryType.company
                                        ? Icons.business_outlined
                                        : Icons.person_outline_rounded,
                                    size: 15,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ),
                            ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                      onTap: () => widget.onSelect(cat),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Category capability selection for provider services and work roles.
// ---------------------------------------------------------------------------
class _RoleProgressIndicator extends StatelessWidget {
  const _RoleProgressIndicator({
    required this.step,
    this.totalSteps = 4,
    this.providerType = ProviderCategoryType.individual,
  });

  final int step;
  final int totalSteps;
  final ProviderCategoryType providerType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ProviderFlowProgress(
        step: step,
        totalSteps: totalSteps,
        providerType: providerType,
      ),
    );
  }
}

class _SubcategoryList extends StatelessWidget {
  const _SubcategoryList({
    required this.capabilities,
    required this.localeCode,
    required this.onSelect,
    this.groupByUiGroup = false,
    this.groupSelectable = false,
    this.isGroupSelected,
    this.onGroupToggle,
    this.providerType,
    this.onChangeProviderType,
    this.onContinueCompany,
    this.previewMode = false,
  });

  final List<NeedCapability> capabilities;
  final String? localeCode;
  final ValueChanged<String> onSelect;
  final bool groupByUiGroup;
  final bool groupSelectable;
  final bool Function(String groupSlug)? isGroupSelected;
  final ValueChanged<String>? onGroupToggle;
  final ProviderCategoryType? providerType;
  final VoidCallback? onChangeProviderType;
  final VoidCallback? onContinueCompany;
  final bool previewMode;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<NeedCapability>>{};
    for (final capability in capabilities) {
      final slug = groupByUiGroup
          ? _financeUiGroupSlug(capability)
          : capability.serviceGroupSlug ?? 'services';
      groups.putIfAbsent(slug, () => []).add(capability);
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.bg3Dark : AppColors.bg3Light;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final groupOffset = groupSelectable && providerType != null ? 1 : 0;
    return Stack(
      children: [
        ListView.separated(
          padding: EdgeInsets.only(
              bottom: groupSelectable &&
                      providerType == ProviderCategoryType.company
                  ? 84
                  : 8),
          itemCount: groups.length + groupOffset,
          separatorBuilder: (_, __) => Divider(height: 1, color: border),
          itemBuilder: (context, index) {
            if (groupSelectable && providerType != null && index == 0) {
              final identityColor = providerType == ProviderCategoryType.company
                  ? AppColors.proPurple
                  : AppColors.accent;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Material(
                  color: isDark ? AppColors.bg3Dark : const Color(0xFFF5F6F8),
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.badge_outlined, color: identityColor),
                    title: Text(
                      'Offering as ${providerType == ProviderCategoryType.individual ? 'Individual' : 'Company'}',
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF58657A),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: previewMode
                        ? null
                        : TextButton(
                            onPressed: onChangeProviderType,
                            style: TextButton.styleFrom(
                              foregroundColor: identityColor,
                              textStyle:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            child: const Text('Change'),
                          ),
                  ),
                ),
              );
            }
            final groupIndex = index - groupOffset;
            final entry = groups.entries.elementAt(groupIndex);
            final first = entry.value.first;
            final name = groupByUiGroup
                ? _financeUiGroupNames[entry.key] ?? 'Other Financial Services'
                : NeedCatalogLocalizations.serviceGroupName(
                      localeCode,
                      entry.key,
                    ) ??
                    first.serviceGroupName ??
                    'Services';
            if (groupSelectable) {
              if (previewMode) {
                final serviceLabels = entry.value
                    .map((capability) =>
                        NeedCatalogLocalizations.capabilityName(
                            localeCode, capability.slug) ??
                        capability.name)
                    .toList();
                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.grid_view_rounded, size: 20),
                  ),
                  title: Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(serviceLabels.join('  •  ')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onSelect(entry.key),
                );
              }
              final selected = isGroupSelected?.call(entry.key) ?? false;
              final accent = providerType == ProviderCategoryType.company
                  ? AppColors.proPurple
                  : AppColors.accent;
              final serviceLabels = entry.value
                  .map((capability) {
                    final fullName = NeedCatalogLocalizations.capabilityName(
                          localeCode,
                          capability.slug,
                        ) ??
                        capability.name;
                    return fullName
                        .replaceAll(
                            RegExp(
                                r'\s+(loan services|loan service|loans|financing)$',
                                caseSensitive: false),
                            '')
                        .trim();
                  })
                  .where((name) => name.isNotEmpty)
                  .toList();
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Material(
                  color: selected
                      ? accent.withValues(alpha: 0.08)
                      : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onGroupToggle?.call(entry.key),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 76),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? accent : border,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            color: selected
                                ? accent
                                : (isDark
                                    ? AppColors.borderDark
                                    : const Color(0xFFD4DCE9)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF56647A),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  serviceLabels.join('  •  '),
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white60
                                        : const Color(0xFF66758D),
                                    fontSize: 12,
                                    height: 1.45,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            return ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.grid_view_rounded, size: 20),
              ),
              title: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${entry.value.length}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (groupSelectable)
                    Checkbox(
                      value: isGroupSelected?.call(entry.key) ?? false,
                      onChanged: (_) => onGroupToggle?.call(entry.key),
                    ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              onTap: () => onSelect(entry.key),
            );
          },
        ),
        if (!previewMode &&
            groupSelectable &&
            providerType == ProviderCategoryType.company)
          Positioned(
            left: 16,
            right: 16,
            bottom: 8,
            child: ElevatedButton(
              onPressed: capabilities.any((capability) =>
                      isGroupSelected
                          ?.call(capability.serviceGroupSlug ?? '') ==
                      true)
                  ? onContinueCompany
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    ProviderIdentityTheme.resolve(providerType).accent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Next: company details',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}

class _CategoryCapabilitiesView extends StatelessWidget {
  const _CategoryCapabilitiesView({
    this.categorySlug,
    required this.financeProviderCategory,
    required this.capabilities,
    required this.roles,
    required this.existingSlugs,
    required this.selected,
    required this.selectedRoles,
    required this.pendingProofCounts,
    required this.approvedProofCounts,
    required this.removingRoleSlugs,
    required this.iWantJobs,
    this.travelWorkProfile = false,
    required this.companyType,
    required this.providerType,
    this.savingServices = false,
    this.savingDraft = false,
    required this.scrollController,
    required this.onToggleCapability,
    required this.onToggleRole,
    required this.onChangeProviderType,
    required this.onSaveServices,
    this.onSaveDraft,
    this.onEditDetails,
    required this.onNextKind,
    this.onAudienceTap,
    this.audiencePlatforms = const {},
    this.audienceFollowersCount,
    this.previewMode = false,
  });

  final String? categorySlug;
  final bool financeProviderCategory;
  final List<NeedCapability> capabilities;
  final List<ProviderServiceRole> roles;
  final Set<String> existingSlugs;
  final Set<String> selected;
  final Set<String> selectedRoles;
  final Map<String, int> pendingProofCounts;
  final Map<String, int> approvedProofCounts;
  final Set<String> removingRoleSlugs;
  final bool iWantJobs;
  final bool travelWorkProfile;
  final bool companyType;
  final ProviderCategoryType? providerType;
  final bool savingServices;
  final bool savingDraft;
  final ScrollController scrollController;
  final ValueChanged<String> onToggleCapability;
  final ValueChanged<String> onToggleRole;
  final VoidCallback? onChangeProviderType;
  final VoidCallback onSaveServices;
  final VoidCallback? onSaveDraft;
  final VoidCallback? onEditDetails;
  final VoidCallback onNextKind;
  final VoidCallback? onAudienceTap;
  final Set<String> audiencePlatforms;
  final int? audienceFollowersCount;
  final bool previewMode;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final text2 = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final localeCode = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context)!;

    // Build ordered group list preserving original capability order.
    final List<(String?, String?, List<NeedCapability>)> orderedGroups = [];
    final seenGroupSlugs = <String>{};
    final noGroup = <NeedCapability>[];
    for (final cap in capabilities) {
      if (cap.serviceGroupSlug == 'work_roles' ||
          cap.slug.startsWith('work_')) {
        continue;
      }
      final g = cap.serviceGroupSlug;
      if (g != null && g.isNotEmpty) {
        if (!seenGroupSlugs.contains(g)) {
          seenGroupSlugs.add(g);
          final groupCaps = capabilities
              .where((c) =>
                  c.serviceGroupSlug == g &&
                  c.serviceGroupSlug != 'work_roles' &&
                  !c.slug.startsWith('work_'))
              .toList();
          orderedGroups.add((
            g,
            NeedCatalogLocalizations.serviceGroupName(localeCode, g) ??
                cap.serviceGroupName,
            groupCaps,
          ));
        }
      } else {
        noGroup.add(cap);
      }
    }
    if (noGroup.isNotEmpty) {
      orderedGroups.add((null, null, noGroup));
    }

    final individualType = providerType == ProviderCategoryType.individual;
    final companyMode = providerType == ProviderCategoryType.company;
    final financialServicePath = categorySlug == _financialCategorySlug;
    final individualInvestmentOpportunities =
        individualType && categorySlug == 'investment_opportunities';
    final serviceAccent = ProviderIdentityTheme.resolve(providerType).accent;
    final canSaveFinancialChanges = financeProviderCategory &&
        individualType &&
        (selected.isNotEmpty || existingSlugs.isNotEmpty);
    final showRoles = iWantJobs && individualType && roles.isNotEmpty;
    final showServices = companyType ||
        financeProviderCategory ||
        (individualType && (!iWantJobs || previewMode));
    final hasServices = showServices && selected.isNotEmpty;
    final hasRoles = showRoles && selectedRoles.isNotEmpty;

    return Stack(
      children: [
        ListView(
          controller: scrollController,
          // Leave enough room for the sticky count and action button without
          // adding a large blank tail after the last service group.
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 190),
          children: [
            // Provider type is category scoped and can be changed from C/D.
            if (providerType != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.bg3Dark.withValues(alpha: 0.7)
                        : const Color(0xFFF5F6F8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        companyMode
                            ? Icons.badge_outlined
                            : Icons.person_outline_rounded,
                        size: 18,
                        color: serviceAccent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                            children: [
                              TextSpan(
                                text: '${l10n.providerTypeOfferingAs} ',
                              ),
                              TextSpan(
                                text: individualType
                                    ? l10n.providerTypeIndividual
                                    : l10n.providerBusinessOrganization,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (onChangeProviderType != null)
                        TextButton(
                          onPressed: onChangeProviderType,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            l10n.providerTypeChange,
                            style: TextStyle(
                              color: serviceAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            if (_providerSafetyNotice(l10n, categorySlug)
                case final String notice)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          notice,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ── Service capability rows (grouped, flat list style) ──
            if (showServices && companyType && !previewMode)
              const ProviderFlowProgress(
                step: 1,
                providerType: ProviderCategoryType.company,
              ),
            if (showServices && companyType && !previewMode)
              const SizedBox(height: 12),
            if (showServices && companyType && !previewMode)
              Text(
                'STEP 1 OF 3',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: serviceAccent,
                ),
              ),
            if (showServices && companyType && !previewMode)
              const SizedBox(height: 8),
            if (showServices && companyType)
              Text(
                categorySlug == TravelWorkProfilePolicy.categorySlug
                    ? 'Services offered by your company'
                    : l10n.providerTypeWhatWeOffer,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            if (showServices && individualType)
              Text(
                l10n.providerTypeIndividualServicesTitle,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            if (showServices) const SizedBox(height: 4),
            if (showServices)
              Text(
                  companyType
                      ? l10n.providerTypeCompanyServicesHint
                      : l10n.providerTypeIndividualServicesHint,
                  style: TextStyle(fontSize: 12, color: text2)),
            if (showServices) const SizedBox(height: 10),

            if (financialServicePath) ...[
              _FinancialLoanGroupsTile(
                groups: _loanMainGroups(
                  orderedGroups
                      .where((group) =>
                          _loanFinancingGroupSlugs.contains(group.$1))
                      .toList(),
                ),
                localeCode: localeCode,
                selected: selected,
                companyMode: companyMode,
                accentColor: serviceAccent,
                border: border,
                text2: text2,
                onToggleCapability: onToggleCapability,
                previewMode: previewMode,
              ),
              for (final (_, groupName, groupCaps) in orderedGroups.where(
                (group) => !_loanFinancingGroupSlugs.contains(group.$1),
              ))
                _FinancialCompanyGroupSection(
                  title: groupName ?? 'Other Financial Services',
                  capabilities: groupCaps,
                  localeCode: localeCode,
                  selected: selected,
                  accentColor: serviceAccent,
                  border: border,
                  text2: text2,
                  onToggleCapability: onToggleCapability,
                  previewMode: previewMode,
                ),
            ],

            if (!individualInvestmentOpportunities &&
                showServices &&
                !financialServicePath)
              for (final (groupSlug, groupName, caps) in orderedGroups) ...[
                if (groupName != null && groupName.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 14, 2, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(groupName,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: serviceAccent,
                                    letterSpacing: 0.2,
                                  )),
                        ),
                        Text(
                          previewMode
                              ? l10n.servicesCount(caps.length)
                              : l10n.providerTypeGroupCount(
                                  caps
                                      .where(
                                          (cap) => selected.contains(cap.slug))
                                      .length,
                                  caps.length,
                                ),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: text2,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ] else if (groupSlug == null && orderedGroups.length > 1) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 14, 2, 4),
                    child: Text(
                      l10n.providerTypeOtherGroup,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: serviceAccent,
                            letterSpacing: 0.2,
                          ),
                    ),
                  ),
                ],
                if (companyMode)
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border.all(color: border),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var index = 0; index < caps.length; index++)
                          _CapabilityRow(
                            cap: caps[index],
                            localeCode: localeCode,
                            isSelected: selected.contains(caps[index].slug),
                            alreadyOwned: false,
                            border: border,
                            text2: text2,
                            companyStyle: true,
                            accentColor: serviceAccent,
                            showDivider: index < caps.length - 1,
                            previewMode: previewMode,
                            onTap: () {
                              final slug = caps[index].slug;
                              if (slug == _audienceCapabilitySlug) {
                                if (!selected.contains(slug)) {
                                  onToggleCapability(slug);
                                }
                                onAudienceTap?.call();
                              } else {
                                onToggleCapability(slug);
                              }
                            },
                            audiencePlatforms:
                                caps[index].slug == _audienceCapabilitySlug
                                    ? audiencePlatforms
                                    : null,
                            audienceFollowersCount:
                                caps[index].slug == _audienceCapabilitySlug
                                    ? audienceFollowersCount
                                    : null,
                          ),
                      ],
                    ),
                  )
                else
                  for (final cap in caps)
                    _CapabilityRow(
                      cap: cap,
                      localeCode: localeCode,
                      isSelected: selected.contains(cap.slug),
                      alreadyOwned: existingSlugs.contains(cap.slug) &&
                          !(financeProviderCategory && individualType),
                      accentColor: serviceAccent,
                      border: border,
                      text2: text2,
                      previewMode: previewMode,
                      onTap: () {
                        if (cap.slug == _audienceCapabilitySlug) {
                          if (!selected.contains(cap.slug)) {
                            onToggleCapability(cap.slug);
                          }
                          onAudienceTap?.call();
                        } else {
                          onToggleCapability(cap.slug);
                        }
                      },
                      audiencePlatforms: cap.slug == _audienceCapabilitySlug
                          ? audiencePlatforms
                          : null,
                      audienceFollowersCount:
                          cap.slug == _audienceCapabilitySlug
                              ? audienceFollowersCount
                              : null,
                    ),
              ],

            // ── Jobs: role selection ───────────────────────────────
            if (showRoles) ...[
              const SizedBox(height: 0),
              if (!previewMode)
                _RoleProgressIndicator(
                  step: 1,
                  providerType:
                      providerType ?? ProviderCategoryType.individual,
                ),
              if (individualType && !previewMode)
                Text(
                  l10n.providerTypeStepOneOfThree,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: serviceAccent,
                  ),
                ),
              if (companyMode) const Divider(height: 24),
              if (companyMode)
                Text(l10n.providerTypeCompanyRolesHint,
                    style: TextStyle(fontSize: 12, color: text2)),
              const SizedBox(height: 8),
              Text(
                individualType
                    ? 'Your roles or expertise'
                    : l10n.providerTypeWhatRoles,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                companyMode
                    ? l10n.providerTypeCompanyRolesSubtitle
                    : l10n.providerTypePickRoles,
                style: TextStyle(fontSize: 12, color: text2),
              ),
              const SizedBox(height: 12),
              for (final role in roles)
                _RoleCard(
                  role: role,
                  isSelected: selectedRoles.contains(role.slug),
                  pendingProofCount: pendingProofCounts[role.slug] ?? 0,
                  approvedProofCount: approvedProofCounts[role.slug] ?? 0,
                  isRemoving: removingRoleSlugs.contains(role.slug),
                  border: border,
                  text2: text2,
                  accentColor: serviceAccent,
                  travelWorkProfile: travelWorkProfile,
                  previewMode: previewMode,
                  onTap: removingRoleSlugs.contains(role.slug)
                      ? null
                      : () => onToggleRole(role.slug),
                ),
            ],
          ],
        ),

        // ── Sticky bottom action button ─────────────────────────────
        if (previewMode)
          Positioned(
            left: 16,
            right: 16,
            bottom: 8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (companyMode && onEditDetails != null)
                  OutlinedButton(
                    onPressed: onEditDetails,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      foregroundColor: serviceAccent,
                    ),
                    child: const Text('Edit business details'),
                  ),
                if (individualType && showRoles && hasRoles)
                  OutlinedButton(
                    onPressed: onNextKind,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      foregroundColor: serviceAccent,
                    ),
                    child: const Text('Edit role details'),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: savingDraft ? null : onSaveDraft,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: serviceAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: savingDraft
                        ? const _LoadingDots()
                        : const Text('Save Draft'),
                  ),
                ),
              ],
            ),
          ),
        if (!previewMode)
          Positioned(
            left: 16,
            right: 16,
            bottom: 8,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(
                  individualType &&
                          showRoles &&
                          (!financeProviderCategory ||
                              categorySlug == 'forex_money_services')
                      ? l10n.rolesCount(showRoles ? selectedRoles.length : 0)
                      : companyMode
                          ? l10n.servicesCount(selected.length)
                          : l10n.servicesCount(selected.length),
                  style: TextStyle(fontSize: 11, color: text2)),
              const SizedBox(height: 8),
              if (individualType &&
                  showRoles &&
                  (!financeProviderCategory ||
                      categorySlug == 'forex_money_services'))
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: serviceAccent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        serviceAccent.withValues(alpha: 0.35),
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.6),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: hasRoles ? onNextKind : null,
                  child: Text(
                    hasRoles
                        ? categorySlug == TravelWorkProfilePolicy.categorySlug
                            ? l10n.travelNextDetails
                            : l10n.providerTypeNextKind
                        : l10n.selectAtLeastOneRole,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                )
              else if (individualType && financeProviderCategory && hasRoles)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: serviceAccent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        serviceAccent.withValues(alpha: 0.35),
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.6),
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: onNextKind,
                  child: Text(
                    l10n.providerTypeNextKind,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                )
              else if (companyMode)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: serviceAccent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        serviceAccent.withValues(alpha: 0.35),
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.6),
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: hasServices || hasRoles ? onSaveServices : null,
                  child: Text(
                      categorySlug == TravelWorkProfilePolicy.categorySlug
                          ? 'Next: company details'
                          : l10n.providerTypeNextCompanyDetails,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                )
              else
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: serviceAccent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        serviceAccent.withValues(alpha: 0.35),
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.6),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: (hasServices || canSaveFinancialChanges) &&
                          !savingServices
                      ? onSaveServices
                      : null,
                  child: savingServices
                      ? const _LoadingDots()
                      : Text(
                          hasServices || canSaveFinancialChanges
                              ? l10n.btnContinue
                              : l10n.providerTypeSelectService,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                ),
            ]),
          ),
      ],
    );
  }
}

class _FinancialServicesPreview extends StatelessWidget {
  const _FinancialServicesPreview({
    required this.groupedServices,
    required this.saving,
    required this.onSave,
    required this.onEdit,
    required this.accentColor,
    required this.isCompany,
    this.previewMode = false,
  });

  final Map<String, List<String>> groupedServices;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onEdit;
  final Color accentColor;
  final bool isCompany;
  final bool previewMode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : const Color(0xFFE0E6F0);
    final foreground = Theme.of(context).colorScheme.onSurface;
    final muted = isDark ? AppColors.text2Dark : const Color(0xFF596780);
    final serviceCount = groupedServices.values.fold<int>(
      0,
      (count, services) => count + services.length,
    );
    final cardColor = isDark ? AppColors.bg2Dark : Colors.white;
    final accentTint = accentColor.withValues(alpha: isDark ? 0.2 : 0.1);
    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : const Color(0xFFF6F8FC),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(13, 11, 12, 11),
            decoration: BoxDecoration(
              color: isDark ? AppColors.bg3Dark : const Color(0xFFEEF1F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accentTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                      isCompany
                          ? Icons.business_outlined
                          : Icons.person_outline_rounded,
                      size: 20,
                      color: accentColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: foreground,
                            fontSize: 14,
                          ),
                      children: [
                        TextSpan(text: '${l10n.providerTypeOfferingAs} '),
                        TextSpan(
                          text: isCompany
                              ? l10n.providerBusinessOrganization
                              : l10n.providerTypeIndividual,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    foregroundColor: accentColor,
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  child: Text(l10n.providerTypeChange),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  loanProductText(context, 'your_services'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                ),
              ),
              Text(
                loanProductText(
                  context,
                  serviceCount == 1
                      ? 'service_count_one'
                      : 'service_count_other',
                ).replaceFirst(
                  '{count}',
                  serviceCount.toString(),
                ),
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (groupedServices.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: Text(loanProductText(context, 'no_services_selected')),
            )
          else
            for (final entry in groupedServices.entries) ...[
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.fromLTRB(15, 14, 15, 15),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.35,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onEdit,
                          style: TextButton.styleFrom(
                            foregroundColor: accentColor,
                            minimumSize: const Size(44, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            textStyle:
                                const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          child: Text(loanProductText(context, 'edit')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final service in entry.value)
                          Container(
                            constraints: const BoxConstraints(minHeight: 40),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 9),
                            decoration: BoxDecoration(
                              color: accentTint,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                  color: accentColor.withValues(alpha: 0.18)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_rounded,
                                    size: 16, color: accentColor),
                                const SizedBox(width: 6),
                                Text(
                                  service,
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : isCompany
                                            ? const Color(0xFF194D82)
                                            : const Color(0xFF382B72),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.verified_user_outlined,
                  size: 18, color: Color(0xFF237143)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isCompany
                      ? loanProductText(context, 'publish_gate')
                      : loanProductText(context, 'individual_no_proof'),
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFF9AD6A8)
                        : const Color(0xFF28603D),
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  loanProductText(context, 'non_custodial_note'),
                  style: TextStyle(
                    color: muted,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: saving ? null : onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              textStyle:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            child: saving
                ? const _LoadingDots()
                : Text(
                    previewMode
                        ? 'Save Draft'
                        : loanProductText(context, 'save_selection'),
                  ),
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Saving services',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final start = index * 0.22;
            final end = (start + 0.56).clamp(0.0, 1.0);
            return FadeTransition(
              opacity: Tween<double>(begin: 0.25, end: 1).animate(
                CurvedAnimation(
                  parent: _controller,
                  curve: Interval(start, end, curve: Curves.easeInOut),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Text('●', style: TextStyle(fontSize: 10)),
              ),
            );
          }),
        ),
      );
}

// ---------------------------------------------------------------------------
// Helper widgets for the category capabilities view
// ---------------------------------------------------------------------------

class _FinancialLoanGroupsTile extends StatelessWidget {
  const _FinancialLoanGroupsTile({
    required this.groups,
    required this.localeCode,
    required this.selected,
    required this.companyMode,
    required this.accentColor,
    required this.border,
    required this.text2,
    required this.onToggleCapability,
    this.previewMode = false,
  });

  final List<(String?, String?, List<NeedCapability>)> groups;
  final String localeCode;
  final Set<String> selected;
  final bool companyMode;
  final Color accentColor;
  final Color border;
  final Color text2;
  final ValueChanged<String> onToggleCapability;
  final bool previewMode;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return const SizedBox.shrink();
    final selectedCount = groups
        .where((group) =>
            group.$3.isNotEmpty &&
            group.$3.every((service) => selected.contains(service.slug)))
        .length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.bg2Dark : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 14, 2, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text('Loans',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                            letterSpacing: 0.2,
                          )),
                ),
                Text('$selectedCount of ${groups.length}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: text2,
                          fontWeight: FontWeight.w600,
                        )),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: surface,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                for (var index = 0; index < groups.length; index++)
                  Builder(builder: (context) {
                    final (slug, name, capabilities) = groups[index];
                    final allSelected = capabilities.isNotEmpty &&
                        capabilities.every(
                            (service) => selected.contains(service.slug));
                    return Column(
                      children: [
                        if (index > 0) Divider(height: 1, color: border),
                        Material(
                          color: allSelected
                              ? accentColor.withValues(
                                  alpha: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? 0.22
                                      : 0.09,
                                )
                              : Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              for (final service in capabilities) {
                                if (allSelected) {
                                  if (selected.contains(service.slug)) {
                                    onToggleCapability(service.slug);
                                  }
                                } else if (!selected.contains(service.slug)) {
                                  onToggleCapability(service.slug);
                                }
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 9),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      color: allSelected
                                          ? accentColor
                                          : Colors.transparent,
                                      border: Border.all(
                                        color:
                                            allSelected ? accentColor : border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: allSelected
                                        ? const Icon(Icons.check_rounded,
                                            size: 13, color: Colors.white)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      name ??
                                          NeedCatalogLocalizations
                                              .serviceGroupName(
                                                  localeCode, slug ?? '') ??
                                          'Financing',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: allSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FinancialCompanyGroupSection extends StatelessWidget {
  const _FinancialCompanyGroupSection({
    required this.title,
    required this.capabilities,
    required this.localeCode,
    required this.selected,
    required this.accentColor,
    required this.border,
    required this.text2,
    required this.onToggleCapability,
    this.previewMode = false,
  });

  final String title;
  final List<NeedCapability> capabilities;
  final String localeCode;
  final Set<String> selected;
  final Color accentColor;
  final Color border;
  final Color text2;
  final ValueChanged<String> onToggleCapability;
  final bool previewMode;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedCount = capabilities
        .where((capability) => selected.contains(capability.slug))
        .length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!previewMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 4, 2, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w700,
                                )),
                  ),
                  Text('$selectedCount of ${capabilities.length}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: text2,
                            fontWeight: FontWeight.w600,
                          )),
                ],
              ),
            ),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.bg2Dark : Colors.white,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                for (var index = 0; index < capabilities.length; index++) ...[
                  if (index > 0) Divider(height: 1, color: border),
                  _CapabilityRow(
                    cap: capabilities[index],
                    localeCode: localeCode,
                    isSelected: selected.contains(capabilities[index].slug),
                    alreadyOwned: false,
                    border: border,
                    text2: text2,
                    companyStyle: true,
                    accentColor: accentColor,
                    showDivider: false,
                    previewMode: previewMode,
                    onTap: () => onToggleCapability(capabilities[index].slug),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  const _CapabilityRow({
    required this.cap,
    required this.localeCode,
    required this.isSelected,
    required this.alreadyOwned,
    required this.border,
    required this.text2,
    required this.onTap,
    this.companyStyle = false,
    this.showDivider = true,
    this.accentColor,
    this.audiencePlatforms,
    this.audienceFollowersCount,
    this.previewMode = false,
  });

  final NeedCapability cap;
  final String localeCode;
  final bool isSelected;
  final bool alreadyOwned;
  final Color border;
  final Color text2;
  final VoidCallback onTap;
  final bool companyStyle;
  final bool showDivider;
  final Color? accentColor;
  final Set<String>? audiencePlatforms;
  final int? audienceFollowersCount;
  final bool previewMode;

  @override
  Widget build(BuildContext context) {
    final bool isAudience = cap.slug == _audienceCapabilitySlug;
    final accentColor = this.accentColor ?? AppColors.accent;

    String? subtitle;
    if (isAudience &&
        audiencePlatforms != null &&
        audiencePlatforms!.isNotEmpty) {
      final l10n = AppLocalizations.of(context)!;
      final platformLabels = {
        'whatsapp': l10n.audiencePlatformWhatsApp,
        'tiktok': l10n.audiencePlatformTikTok,
        'instagram': l10n.audiencePlatformInstagram,
        'youtube': l10n.audiencePlatformYouTube,
        'facebook': l10n.audiencePlatformFacebook,
        'other': l10n.audiencePlatformOther,
      };
      const ordered = [
        'whatsapp',
        'tiktok',
        'instagram',
        'youtube',
        'facebook',
        'other',
      ];
      final selectedNames = ordered
          .where(audiencePlatforms!.contains)
          .map((p) => platformLabels[p] ?? p)
          .toList();
      subtitle = selectedNames.join(', ');
    }

    final theme = Theme.of(context);
    final selectedBackground = accentColor.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.22 : 0.09,
    );
    final selectedForDisplay = isSelected;
    final lockedExisting = alreadyOwned && !previewMode;
    final checkColor = selectedForDisplay ? accentColor : border;

    return Column(
      children: [
        Material(
          color: companyStyle && selectedForDisplay
              ? selectedBackground
              : Colors.transparent,
          child: InkWell(
            onTap: lockedExisting ? null : onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: companyStyle ? 8 : 2,
                vertical: companyStyle ? 9 : 12,
              ),
              child: Row(
                children: [
                  // Square checkbox
                  if (lockedExisting)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.success, size: 20)
                  else
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: selectedForDisplay
                            ? accentColor
                            : Colors.transparent,
                        border: Border.all(
                          color: selectedForDisplay ? accentColor : checkColor,
                          width: 1.5,
                        ),
                      ),
                      child: selectedForDisplay
                          ? const Icon(Icons.check_rounded,
                              size: 13, color: Colors.white)
                          : null,
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cap.localizedName(localeCode),
                          style: TextStyle(
                            fontWeight: selectedForDisplay && companyStyle
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: companyStyle ? 12 : 14,
                            color: alreadyOwned ? text2 : null,
                          ),
                        ),
                        if (subtitle != null && subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(fontSize: 11, color: text2),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isAudience && !alreadyOwned)
                    Icon(Icons.chevron_right_rounded, color: text2, size: 18),
                  if (alreadyOwned)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Added',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: border.withValues(alpha: 0.6),
          ),
      ],
    );
  }
}

/// A card item for a work / job role (matches Image D).
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.isSelected,
    required this.pendingProofCount,
    required this.approvedProofCount,
    required this.isRemoving,
    required this.border,
    required this.text2,
    required this.accentColor,
    this.travelWorkProfile = false,
    this.previewMode = false,
    required this.onTap,
  });

  final ProviderServiceRole role;
  final bool isSelected;
  final int pendingProofCount;
  final int approvedProofCount;
  final bool isRemoving;
  final Color border;
  final Color text2;
  final Color accentColor;
  final bool travelWorkProfile;
  final bool previewMode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = accentColor;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final requirements = role.qualifications
        .map((item) => item.isEvidence
            ? '${item.name} (verification document)'
            : item.name)
        .join(', ');
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.08)
              : (isDark ? AppColors.bg3Dark : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : border.withValues(alpha: 0.7),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            if (isRemoving)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isSelected
                      ? activeColor
                      : (isDark
                          ? theme.colorScheme.surface
                          : Colors.transparent),
                  border: Border.all(
                    color: isSelected
                        ? activeColor
                        : (isDark ? theme.colorScheme.outline : border),
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded,
                        size: 13, color: Colors.white)
                    : null,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    travelWorkProfile
                        ? NeedCatalogLocalizations.providerRoleName(
                                locale, role.slug) ??
                            role.name
                        : _roleDisplayName(context, role),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  if ((role.description ?? role.kindQuestion) != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      travelWorkProfile
                          ? NeedCatalogLocalizations.providerRoleDescription(
                              locale,
                              role.slug,
                              role.description ?? role.kindQuestion ?? '',
                            )
                          : role.categorySlug == 'pets_animal_services'
                              ? _roleQuestion(context, role)
                              : role.description ?? role.kindQuestion!,
                      style: TextStyle(fontSize: 12, color: text2),
                    ),
                  ],
                  if (previewMode && role.qualifications.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      'Requirements: $requirements',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: text2,
                      ),
                    ),
                  ],
                  if (role.requiresProof ||
                      pendingProofCount > 0 ||
                      approvedProofCount > 0) ...[
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (role.requiresProof)
                          _ProofCountPill(
                            icon: Icons.lock_outline_rounded,
                            label: l10n.providerPolicyNeedsProofTag,
                            color: Colors.amber.shade800,
                          ),
                        if (pendingProofCount > 0)
                          _ProofCountPill(
                            icon: Icons.schedule_rounded,
                            label:
                                '$pendingProofCount proof${pendingProofCount == 1 ? '' : 's'} under review',
                            color: Colors.amber.shade800,
                          ),
                        if (approvedProofCount > 0)
                          _ProofCountPill(
                            icon: Icons.verified_rounded,
                            label:
                                '$approvedProofCount approved proof${approvedProofCount == 1 ? '' : 's'}',
                            color: AppColors.success,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProofCountPill extends StatelessWidget {
  const _ProofCountPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 10, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

/// Selectable chip for kind/machine/trade selection (matches Image E).
/// Purple border and light purple fill when selected, outlined when not.
class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.label,
    required this.accentColor,
    required this.selected,
    required this.onTap,
    this.locked = false,
  });

  final String label;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = accentColor;
    final unselectedBg = isDark ? AppColors.bg3Dark : Colors.white;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.1) : unselectedBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check_rounded, size: 14, color: accent),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color:
                    selected ? accent : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            if (locked) ...[
              const SizedBox(width: 4),
              Icon(Icons.lock_outline_rounded,
                  size: 12, color: Colors.amber.shade800),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sheet E: Kind Step (Step 2 of 3)
// ---------------------------------------------------------------------------
class _KindsStepView extends StatefulWidget {
  const _KindsStepView(
      {required this.accentColor,
      this.providerType = ProviderCategoryType.individual,
      required this.roles,
      required this.selectedKindsByRole,
      required this.otherAnimalsByRole,
      this.answersByRole = const {},
      this.travelMode = false,
      required this.onOtherAnimalsChanged,
      required this.scrollController,
      required this.onNext});
  final Color accentColor;
  final ProviderCategoryType providerType;
  final List<ProviderServiceRole> roles;
  final Map<String, Set<String>> selectedKindsByRole;
  final Map<String, String> otherAnimalsByRole;
  final Map<String, String> answersByRole;
  final bool travelMode;
  final void Function(String roleSlug, String value) onOtherAnimalsChanged;
  final ScrollController scrollController;
  final VoidCallback onNext;
  @override
  State<_KindsStepView> createState() => _KindsStepViewState();
}

class _KindsStepViewState extends State<_KindsStepView> {
  void _toggleTravelKind(String roleSlug, String kindSlug) {
    final values = widget.selectedKindsByRole.putIfAbsent(
      roleSlug,
      () => <String>{},
    );
    setState(() {
      if (!values.add(kindSlug)) values.remove(kindSlug);
      if (roleSlug == TravelWorkProfilePolicy.agentRole &&
          kindSlug == 'relocation' &&
          !values.contains(kindSlug)) {
        widget.answersByRole.remove(roleSlug);
      }
    });
  }

  Widget _travelChips(
    String roleSlug,
    Map<String, String> options, {
    Set<String> locked = const {},
  }) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in options.entries)
            _KindChip(
              label: entry.value,
              accentColor: widget.accentColor,
              selected:
                  (widget.selectedKindsByRole[roleSlug] ?? const {}).contains(
                entry.key,
              ),
              locked: locked.contains(entry.key),
              onTap: () => _toggleTravelKind(roleSlug, entry.key),
            ),
        ],
      );

  Map<String, String> _catalogOptions(
    ProviderServiceRole role,
    Map<String, String> fallback,
  ) =>
      {
        for (final key in fallback.keys)
          key: NeedCatalogLocalizations.providerAnimalName(
            Localizations.localeOf(context).languageCode,
            key,
            role.kinds.where((kind) => kind.slug == key).firstOrNull?.name ??
                fallback[key]!,
          ),
      };

  Widget _travelRoleDetails(ProviderServiceRole role) {
    final l10n = AppLocalizations.of(context)!;
    final slug = role.slug;
    final kinds = widget.selectedKindsByRole.putIfAbsent(slug, () => {});
    if (slug == TravelWorkProfilePolicy.guideRole) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.travelTourQuestion),
          const SizedBox(height: 8),
          _travelChips(
            slug,
            _catalogOptions(role, TravelWorkProfilePolicy.guideTours),
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.travelAlsoDriveGuests),
            value: kinds.contains('drive_guests'),
            activeThumbColor: widget.accentColor,
            onChanged: (enabled) {
              setState(() {
                if (enabled) {
                  kinds.add('drive_guests');
                } else {
                  kinds.remove('drive_guests');
                  kinds.removeAll(TravelWorkProfilePolicy.guideVehicles.keys);
                }
              });
            },
          ),
          if (kinds.contains('drive_guests')) ...[
            Text(l10n.travelVehicleQuestion),
            const SizedBox(height: 8),
            _travelChips(
              slug,
              _catalogOptions(role, TravelWorkProfilePolicy.guideVehicles),
            ),
          ],
        ],
      );
    }
    if (slug == TravelWorkProfilePolicy.agentRole) {
      final relocation = kinds.contains('relocation');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.travelAgentQuestion),
          const SizedBox(height: 8),
          _travelChips(
            slug,
            _catalogOptions(role, TravelWorkProfilePolicy.agentServices),
            locked: const {'flights', 'hajj_umrah', 'relocation'},
          ),
          if (relocation) ...[
            const SizedBox(height: 10),
            Text(l10n.travelRelocationQuestion,
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: [
              for (final answer in {
                'yes': l10n.travelYes,
                'no': l10n.travelNoOnlyMoving,
              }.entries)
                _KindChip(
                  label: answer.value,
                  accentColor: widget.accentColor,
                  selected: widget.answersByRole[slug] == answer.key,
                  onTap: () => setState(
                    () => widget.answersByRole[slug] = answer.key,
                  ),
                ),
            ]),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.travelOperationsQuestion),
        const SizedBox(height: 8),
        _travelChips(slug,
            _catalogOptions(role, TravelWorkProfilePolicy.operationsScopes),
            locked: const {'fleet'}),
      ],
    );
  }

  String _instruction(ProviderServiceRole role) {
    final locale = Localizations.localeOf(context).languageCode;
    if (role.categorySlug == 'pets_animal_services') {
      return NeedCatalogLocalizations.providerAnimalInstructions(locale);
    }
    final q = (role.kindQuestion ?? '').toLowerCase();
    final slug = role.slug.toLowerCase();
    if (slug == 'developer' || q.contains('build') || q.contains('software')) {
      return 'Pick all that apply. Employers search by tech stack.';
    }
    if (slug == 'driver' || q.contains('vehicle') || q.contains('drive')) {
      return 'Pick all that apply. Employers search by vehicle type.';
    }
    return 'Pick all that apply. Employers search by specialty.';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? AppColors.borderDark : AppColors.borderLight;
    final text2 = dark ? AppColors.text2Dark : AppColors.text2Light;
    final missingTravelDetails = widget.travelMode
        ? TravelWorkProfilePolicy.rolesMissingDetails(
            selectedRoles: widget.roles.map((role) => role.slug).toSet(),
            kindsByRole: widget.selectedKindsByRole,
            answersByRole: widget.answersByRole,
          )
        : const <String>{};
    final ready = widget.travelMode
        ? missingTravelDetails.isEmpty
        : (widget.roles.isNotEmpty &&
            widget.roles.every((r) =>
                r.kinds.isEmpty ||
                ((widget.selectedKindsByRole[r.slug] ?? const <String>{})
                        .isNotEmpty &&
                    (!(widget.selectedKindsByRole[r.slug] ?? const <String>{})
                            .contains('other_animals') ||
                        (widget.otherAnimalsByRole[r.slug]?.trim().isNotEmpty ??
                            false)))));
    return Stack(children: [
      ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          children: [
            _RoleProgressIndicator(
              step: 2,
              totalSteps: widget.travelMode ? 3 : 4,
              providerType: widget.providerType,
            ),
            Text(widget.travelMode ? l10n.travelStepTwoOfThree : 'STEP 2 OF 4',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .6,
                    color: widget.accentColor)),
            const SizedBox(height: 12),
            Text('Role details',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final role in widget.roles)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: dark ? AppColors.bg3Dark : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: border.withValues(alpha: .6))),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_roleDisplayName(context, role),
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      if (!widget.travelMode)
                        Text(_roleQuestion(context, role),
                            style: TextStyle(fontSize: 13, color: text2)),
                      if (!widget.travelMode) const SizedBox(height: 3),
                      if (!widget.travelMode)
                        Text(_instruction(role),
                            style: TextStyle(fontSize: 11, color: text2)),
                      const SizedBox(height: 10),
                      if (widget.travelMode)
                        _travelRoleDetails(role)
                      else if (role.kinds.isEmpty)
                        Text('No extra details needed for this role.',
                            style: TextStyle(fontSize: 12, color: text2))
                      else
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final kind in role.kinds)
                            _KindChip(
                              label: _roleKindName(context, kind),
                              accentColor: widget.accentColor,
                              selected:
                                  (widget.selectedKindsByRole[role.slug] ?? {})
                                      .contains(kind.slug),
                              onTap: () => setState(() {
                                final values = widget.selectedKindsByRole
                                    .putIfAbsent(role.slug, () => <String>{});
                                if (!values.add(kind.slug)) {
                                  values.remove(kind.slug);
                                }
                              }),
                            )
                        ]),
                      if (!widget.travelMode &&
                          (widget.selectedKindsByRole[role.slug] ?? const {})
                              .contains('other_animals')) ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          initialValue: widget.otherAnimalsByRole[role.slug],
                          decoration: InputDecoration(
                            labelText: NeedCatalogLocalizations
                                .otherAnimalsDescriptionLabel(
                              Localizations.localeOf(context).languageCode,
                            ),
                            hintText: NeedCatalogLocalizations
                                .otherAnimalsDescriptionHint(
                              Localizations.localeOf(context).languageCode,
                            ),
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            widget.onOtherAnimalsChanged(role.slug, value);
                            setState(() {});
                          },
                        ),
                      ],
                      const SizedBox(height: 8),
                      if (!widget.travelMode && role.kinds.isNotEmpty)
                        Text(
                            '${(widget.selectedKindsByRole[role.slug] ?? const <String>{}).length} ${Localizations.localeOf(context).languageCode == 'fr' ? 'sélectionnés' : Localizations.localeOf(context).languageCode == 'sw' ? 'zimechaguliwa' : Localizations.localeOf(context).languageCode == 'rw' ? 'byatoranyijwe' : Localizations.localeOf(context).languageCode == 'ar' ? 'محدد' : 'selected'}',
                            style: TextStyle(
                                fontSize: 11,
                                color: text2,
                                fontWeight: FontWeight.w600)),
                    ]),
              ),
          ]),
      Positioned(
          left: 16,
          right: 16,
          bottom: 12,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: widget.accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: ready ? widget.onNext : null,
            child: Text(
                widget.travelMode
                    ? l10n.travelNextProofSave
                    : 'Next: add qualifications',
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          )),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Sheet F: Qualifications & Proof (Step 3 of 3)
// ---------------------------------------------------------------------------
class _QualificationsStepView extends StatefulWidget {
  const _QualificationsStepView({
    required this.accentColor,
    this.providerType = ProviderCategoryType.individual,
    required this.roles,
    required this.existingCapabilities,
    required this.providerRepository,
    required this.qualificationsByRole,
    required this.kindsByRole,
    required this.answersByRole,
    this.travelRequirements = const [],
    this.travelMode = false,
    required this.yearsExperienceByRole,
    required this.availabilityByRole,
    required this.languagesByRole,
    required this.willingToTravelByRole,
    required this.expectedPayAmountByRole,
    required this.expectedPayPeriodByRole,
    required this.defaultCurrency,
    required this.evidenceDrafts,
    required this.showSharedPreferencesHint,
    required this.scrollController,
    required this.onSave,
    this.onDropRoles,
    this.readOnly = false,
    this.previewMode = false,
    this.draftMode = false,
  });

  final Color accentColor;
  final ProviderCategoryType providerType;
  final List<ProviderServiceRole> roles;
  final List<ProviderCapability> existingCapabilities;
  final IProviderRepository providerRepository;
  final Map<String, Set<String>> qualificationsByRole;
  final Map<String, Set<String>> kindsByRole;
  final Map<String, String> answersByRole;
  final List<TravelProofRequirement> travelRequirements;
  final bool travelMode;
  final Map<String, String> yearsExperienceByRole;
  final Map<String, String> availabilityByRole;
  final Map<String, Set<String>> languagesByRole;
  final Map<String, bool> willingToTravelByRole;
  final Map<String, String> expectedPayAmountByRole;
  final Map<String, String> expectedPayPeriodByRole;
  final String defaultCurrency;
  final List<PendingRoleEvidenceDraft> evidenceDrafts;
  final bool showSharedPreferencesHint;
  final ScrollController scrollController;
  final VoidCallback onSave;
  final ValueChanged<List<ProviderServiceRole>>? onDropRoles;
  final bool readOnly;
  final bool previewMode;
  final bool draftMode;

  @override
  State<_QualificationsStepView> createState() =>
      _QualificationsStepViewState();
}

class _QualificationsStepViewState extends State<_QualificationsStepView> {
  final _amountController = TextEditingController();
  final Map<String, String> _claimStatusOverrides = {};
  bool _hasChanges = false;

  List<String> get _experienceOptions => widget.travelMode
      ? const ['Under 1', '1-2', '2-5', '5-10', '10+']
      : const ['Under 1', '1-2', '2-5', '0-10', '10+'];
  List<String> get _availabilityOptions => widget.travelMode
      ? const ['Full-time', 'Part-time', 'Contract', 'Weekends']
      : const ['Full-time', 'Part-time', 'Contract / project', 'Weekends only'];
  final _languageOptions = [
    'English',
    'Swahili',
    'Luganda',
    'French',
    'Arabic'
  ];
  final _payPeriods = ['hour', 'day', 'week', 'month', 'project'];

  @override
  void initState() {
    super.initState();
    final firstRoleSlug = widget.roles.firstOrNull?.slug ?? '';
    _hasChanges = widget.travelMode;
    _amountController.text =
        widget.expectedPayAmountByRole[firstRoleSlug] ?? '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String _proofKey(String roleSlug, String qualificationSlug) =>
      '$roleSlug::$qualificationSlug';

  bool _requiredProofIsReady(
    ProviderServiceRole role,
    ProviderRoleQualification qualification,
  ) {
    final proofKey = _proofKey(role.slug, qualification.slug);
    final hasDraft = widget.evidenceDrafts.any(
      (draft) => _proofKey(draft.roleSlug, draft.qualificationSlug) == proofKey,
    );
    if (hasDraft) return true;

    final capabilitySlug = role.capabilitySlug ?? 'work_${role.slug}';
    final capability = widget.existingCapabilities
        .where((item) => item.capabilitySlug == capabilitySlug)
        .firstOrNull;
    final claim = capability?.roleQualificationClaims
        .where((item) =>
            item['role_slug'] == role.slug &&
            item['qualification_slug'] == qualification.slug)
        .firstOrNull;
    final status =
        _claimStatusOverrides[proofKey] ?? claim?['status']?.toString();
    return claim?['has_evidence'] == true &&
        (status == 'pending_review' ||
            status == 'verified' ||
            (status == 'expired' && claim?['verified_at'] != null));
  }

  bool _roleProofsReady(ProviderServiceRole role) =>
      role.requiredProofQualifications.every(
        (qualification) => _requiredProofIsReady(role, qualification),
      );

  bool get _hasAnyReadyRole =>
      widget.travelMode || widget.roles.any(_roleProofsReady);

  void _handleSave() {
    if (widget.readOnly) return;
    final missing = widget.travelMode
        ? const <ProviderServiceRole>[]
        : widget.draftMode
            ? const <ProviderServiceRole>[]
            : widget.roles.where((r) => !_roleProofsReady(r)).toList();
    if (missing.isNotEmpty) {
      widget.onDropRoles?.call(missing);
    }
    widget.onSave();
  }

  Future<void> _untickQualification({
    required ProviderServiceRole role,
    required ProviderRoleQualification qualification,
    required Set<String> roleQualifications,
    required ProviderCapability? existingCapability,
    required Map<String, dynamic>? existingClaim,
    required PendingRoleEvidenceDraft? evidenceDraft,
  }) async {
    final key = _proofKey(role.slug, qualification.slug);
    final status = _claimStatusOverrides[key] ??
        existingClaim?['status']?.toString() ??
        'self_declared';
    final wasApproved = existingClaim?['has_evidence'] == true &&
        (status == 'verified' ||
            (status == 'expired' && existingClaim?['verified_at'] != null));
    if (wasApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.providerApprovedProofLocked)),
      );
      return;
    }
    final pendingEvidence =
        existingClaim?['has_evidence'] == true && status == 'pending_review';
    if (pendingEvidence) {
      return;
    }

    setState(() {
      _hasChanges = true;
      roleQualifications.remove(qualification.slug);
      if (evidenceDraft != null) widget.evidenceDrafts.remove(evidenceDraft);
    });
  }

  Future<void> _pickQualificationEvidence({
    required (ProviderServiceRole, ProviderRoleQualification) target,
  }) async {
    if (widget.readOnly || widget.previewMode || widget.draftMode) return;
    final (role, qualification) = target;
    if (!role.acceptsProofFor(qualification)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('This qualification does not accept document evidence.')),
      );
      return;
    }

    try {
      const evidenceFiles = XTypeGroup(
        label: 'Licence or certificate',
        extensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      final file = await openFile(acceptedTypeGroups: [evidenceFiles]);
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty || bytes.lengthInBytes > 5 * 1024 * 1024) {
        throw const FormatException('Choose a file no larger than 5 MB.');
      }
      final extension = file.name.split('.').last.toLowerCase();
      final mimeType = switch (extension) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'pdf' => 'application/pdf',
        _ => '',
      };
      if (mimeType.isEmpty) {
        throw const FormatException('Choose a JPG, PNG, or PDF file.');
      }
      final key = _proofKey(role.slug, qualification.slug);
      final index = widget.evidenceDrafts.indexWhere(
        (draft) => _proofKey(draft.roleSlug, draft.qualificationSlug) == key,
      );
      final draft = PendingRoleEvidenceDraft(
        roleSlug: role.slug,
        roleCapabilitySlug: role.capabilitySlug ?? 'work_${role.slug}',
        qualificationSlug: qualification.slug,
        fileName: file.name,
        mimeType: mimeType,
        bytes: bytes,
      );
      setState(() {
        _hasChanges = true;
        if (index == -1) {
          widget.evidenceDrafts.add(draft);
        } else {
          widget.evidenceDrafts[index] = draft;
        }
        widget.qualificationsByRole
            .putIfAbsent(role.slug, () => {})
            .add(qualification.slug);
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(error.toString().replaceFirst('FormatException: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text2 =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    final primaryRoleSlug = widget.roles.firstOrNull?.slug ?? '';
    final travelRequirementSlugs = widget.travelMode
        ? TravelWorkProfilePolicy.requiredFor(
            selectedRoles: widget.roles.map((role) => role.slug).toSet(),
            kindsByRole: widget.kindsByRole,
            answersByRole: widget.answersByRole,
            policy: widget.travelRequirements.isEmpty
                ? null
                : widget.travelRequirements,
          ).map((requirement) => requirement.qualificationSlug).toSet()
        : const <String>{};

    return Stack(
      children: [
        ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
          children: [
            _RoleProgressIndicator(
              step: 3,
              totalSteps: widget.travelMode ? 3 : 4,
              providerType: widget.providerType,
            ),
            Text(
              widget.travelMode ? l10n.travelStepThreeOfThree : 'STEP 3 OF 4',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: widget.accentColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.travelMode
                  ? l10n.travelNextProofSave
                  : 'Qualifications & proof',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            if (!widget.travelMode)
              Text(
                'More ticks and proofs mean better job matches.',
                style: TextStyle(fontSize: 12, color: text2),
              ),
            const SizedBox(height: 16),

            // Qualifications checkboxes per role (flat list with dividers matching Image F)
            if (widget.travelMode) ...[
              Text(l10n.travelProofSubtitle),
              const SizedBox(height: 16),
            ],
            for (final role in widget.roles) ...[
              if (widget.roles.length > 1 || role.requiresProof) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 4),
                  child: Text(
                    _roleDisplayName(context, role),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ],
              if (role.requiresProof && !widget.travelMode) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(
                        _requiredProofIsReady(
                                role, role.requiredProofQualifications.first)
                            ? Icons.check_circle_outline_rounded
                            : Icons.lock_outline_rounded,
                        size: 14,
                        color: _requiredProofIsReady(
                                role, role.requiredProofQualifications.first)
                            ? AppColors.success
                            : Colors.amber.shade800,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          _requiredProofIsReady(
                                  role, role.requiredProofQualifications.first)
                              ? l10n.providerRoleRequiredProofIncluded
                              : l10n.providerRoleRequiredProofHint,
                          style: TextStyle(
                            fontSize: 11,
                            color: _requiredProofIsReady(role,
                                    role.requiredProofQualifications.first)
                                ? AppColors.success
                                : Colors.amber.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              // Experience is captured once in the shared selector below.
              // Catalogs may still contain legacy per-role experience
              // qualifications, so omit those from this checklist.
              for (final qual in role.qualifications.where(
                (qual) =>
                    !qual.slug.contains('years_experience') &&
                    (!widget.travelMode ||
                        travelRequirementSlugs.contains(qual.slug)),
              ))
                Builder(builder: (ctx) {
                  final roleQuals = widget.qualificationsByRole
                      .putIfAbsent(role.slug, () => {});
                  if (widget.travelMode &&
                      travelRequirementSlugs.contains(qual.slug)) {
                    roleQuals.add(qual.slug);
                  }
                  final evidenceDraft = widget.evidenceDrafts
                      .where((draft) =>
                          draft.roleSlug == role.slug &&
                          draft.qualificationSlug == qual.slug)
                      .firstOrNull;
                  final capabilitySlug =
                      role.capabilitySlug ?? 'work_${role.slug}';
                  final existingCapability = widget.existingCapabilities
                      .where((capability) =>
                          capability.capabilitySlug == capabilitySlug)
                      .firstOrNull;
                  final existingClaim = existingCapability
                      ?.roleQualificationClaims
                      .where((claim) =>
                          claim['role_slug'] == role.slug &&
                          claim['qualification_slug'] == qual.slug)
                      .firstOrNull;
                  final proofKey = _proofKey(role.slug, qual.slug);
                  final existingStatus = _claimStatusOverrides[proofKey] ??
                      existingClaim?['status']?.toString();
                  final hasUploadedEvidence = evidenceDraft != null ||
                      (existingClaim?['has_evidence'] == true &&
                          existingStatus != 'withdrawn');
                  final isPendingEvidence = evidenceDraft == null &&
                      existingClaim?['has_evidence'] == true &&
                      existingStatus == 'pending_review';
                  final hasProof = hasUploadedEvidence;
                  final isChecked = roleQuals.contains(qual.slug) ||
                      evidenceDraft != null ||
                      (existingClaim?['has_evidence'] == true &&
                          existingStatus != 'withdrawn');
                  final evidenceStatus = evidenceDraft != null
                      ? AppLocalizations.of(context)!.companyEvidenceUploaded
                      : switch (existingStatus) {
                          'pending_review' => AppLocalizations.of(context)!
                              .companyVerificationPending,
                          'verified' => AppLocalizations.of(context)!
                              .companyEvidenceApproved,
                          'rejected' => AppLocalizations.of(context)!
                              .companyEvidenceRejected,
                          'expired' => AppLocalizations.of(context)!
                              .companyEvidenceExpired,
                          'withdrawn' => 'Proof withdrawn',
                          _ => AppLocalizations.of(context)!
                              .companyEvidenceNotAdded,
                        };
                  final isExistingEvidenceApproved = evidenceDraft == null &&
                      existingClaim?['has_evidence'] == true &&
                      (existingStatus == 'verified' ||
                          (existingStatus == 'expired' &&
                              existingClaim?['verified_at'] != null));
                  final acceptsProof = role.acceptsProofFor(qual);
                  final isRequiredProof =
                      role.isRequiredProofQualification(qual);

                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  final border =
                      isDark ? AppColors.borderDark : AppColors.borderLight;
                  final activeColor = widget.accentColor;

                  return Column(
                    children: [
                      InkWell(
                        onTap: widget.readOnly || isPendingEvidence || hasProof
                            ? null
                            : isChecked
                                ? () => _untickQualification(
                                      role: role,
                                      qualification: qual,
                                      roleQualifications: roleQuals,
                                      existingCapability: existingCapability,
                                      existingClaim: existingClaim,
                                      evidenceDraft: evidenceDraft,
                                    )
                                : () => setState(() {
                                      _hasChanges = true;
                                      roleQuals.add(qual.slug);
                                    }),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 2, vertical: 12),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: isChecked
                                      ? activeColor
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isChecked ? activeColor : border,
                                    width: 1.5,
                                  ),
                                ),
                                child: isChecked
                                    ? const Icon(Icons.check_rounded,
                                        size: 13, color: Colors.white)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.travelMode
                                          ? NeedCatalogLocalizations
                                              .providerQualificationName(
                                              Localizations.localeOf(context)
                                                  .languageCode,
                                              qual.slug,
                                              widget.travelRequirements
                                                      .where((requirement) =>
                                                          requirement
                                                                  .roleSlug ==
                                                              role.slug &&
                                                          requirement
                                                                  .qualificationSlug ==
                                                              qual.slug)
                                                      .firstOrNull
                                                      ?.label ??
                                                  qual.name,
                                            )
                                          : _roleQualificationName(
                                              context,
                                              qual,
                                            ),
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (isRequiredProof) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.providerPolicyNeedsProofTag,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.amber.shade800,
                                        ),
                                      ),
                                    ],
                                    if (acceptsProof)
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              evidenceStatus,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: evidenceDraft != null
                                                    ? widget.accentColor
                                                    : existingStatus ==
                                                            'rejected'
                                                        ? Theme.of(context)
                                                            .colorScheme
                                                            .error
                                                        : text2,
                                              ),
                                            ),
                                          ),
                                          if (existingStatus ==
                                                  'pending_review' &&
                                              hasUploadedEvidence) ...[
                                            const SizedBox(width: 4),
                                            Icon(Icons.lock_outline_rounded,
                                                size: 12, color: text2),
                                          ],
                                          if (isExistingEvidenceApproved) ...[
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.lock_rounded,
                                              size: 12,
                                              color: AppColors.success,
                                            ),
                                          ],
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                              if (acceptsProof &&
                                  isChecked &&
                                  !isExistingEvidenceApproved &&
                                  !isPendingEvidence)
                                IconButton(
                                  tooltip: 'Upload proof for ${qual.name}',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: widget.readOnly ||
                                          widget.previewMode ||
                                          widget.draftMode ||
                                          isExistingEvidenceApproved
                                      ? null
                                      : () => _pickQualificationEvidence(
                                            target: (role, qual),
                                          ),
                                  icon: Icon(
                                    Icons.file_upload_outlined,
                                    color: widget.accentColor,
                                    size: 20,
                                  ),
                                ),
                              if (evidenceDraft != null)
                                IconButton(
                                  tooltip: AppLocalizations.of(context)!
                                      .companyDocumentRemove,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: widget.readOnly
                                      ? null
                                      : () => setState(() {
                                            widget.evidenceDrafts
                                                .remove(evidenceDraft);
                                          }),
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: widget.accentColor,
                                    size: 20,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Divider(
                          height: 1,
                          thickness: 1,
                          color: border.withValues(alpha: 0.6)),
                    ],
                  );
                }),
              const SizedBox(height: 16),
            ],

            // Years of experience
            Text(
              widget.travelMode
                  ? l10n.travelYearsExperience
                  : 'Years of experience',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final exp in _experienceOptions)
                  Builder(builder: (ctx) {
                    final selected =
                        widget.yearsExperienceByRole[primaryRoleSlug] == exp;
                    final isDark = Theme.of(ctx).brightness == Brightness.dark;
                    final accent = widget.accentColor;
                    final border =
                        isDark ? AppColors.borderDark : AppColors.borderLight;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          widget.yearsExperienceByRole[primaryRoleSlug] =
                              selected ? '' : exp;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected
                              ? accent.withValues(alpha: 0.1)
                              : (isDark ? AppColors.bg3Dark : Colors.white),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? accent : border,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          widget.travelMode && exp == 'Under 1'
                              ? AppLocalizations.of(ctx)!.travelUnderOne
                              : exp,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? accent
                                : Theme.of(ctx).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
            const SizedBox(height: 16),

            if (widget.showSharedPreferencesHint && !widget.travelMode) ...[
              Text(
                l10n.providerWorkPreferencesSharedHint,
                style: TextStyle(
                  fontSize: 11,
                  color: text2,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Availability
            const Text(
              'Availability',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final avail in _availabilityOptions)
                  ChoiceChip(
                    label: Text(widget.travelMode
                        ? switch (avail) {
                            'Full-time' => l10n.fullTime,
                            'Part-time' => l10n.partTime,
                            'Contract' => l10n.contract,
                            'Weekends' => l10n.weekends,
                            _ => avail,
                          }
                        : avail),
                    selected:
                        widget.availabilityByRole[primaryRoleSlug] == avail,
                    selectedColor: widget.accentColor.withValues(alpha: 0.2),
                    onSelected: (val) {
                      setState(() {
                        widget.availabilityByRole[primaryRoleSlug] =
                            val ? avail : '';
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Languages spoken
            Text(
              widget.travelMode ? 'Languages' : 'Languages spoken',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final lang in _languageOptions)
                  FilterChip(
                    label: Text(lang),
                    selected:
                        (widget.languagesByRole[primaryRoleSlug] ?? {'English'})
                            .contains(lang),
                    selectedColor: widget.accentColor.withValues(alpha: 0.2),
                    onSelected: (val) {
                      final langs = widget.languagesByRole
                          .putIfAbsent(primaryRoleSlug, () => {'English'});
                      setState(() {
                        if (val) {
                          langs.add(lang);
                        } else {
                          langs.remove(lang);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Willing to travel
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(
                  widget.travelMode
                      ? l10n.travelWillingToTravel
                      : 'Willing to travel / relocate',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              value: widget.willingToTravelByRole[primaryRoleSlug] ?? false,
              thumbColor: WidgetStateProperty.resolveWith((states) {
                final scheme = Theme.of(context).colorScheme;
                return states.contains(WidgetState.selected)
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant;
              }),
              trackColor: WidgetStateProperty.resolveWith((states) {
                final scheme = Theme.of(context).colorScheme;
                if (states.contains(WidgetState.selected)) {
                  return widget.accentColor;
                }
                return Theme.of(context).brightness == Brightness.dark
                    ? scheme.surfaceContainerHighest
                    : scheme.outlineVariant;
              }),
              trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                final scheme = Theme.of(context).colorScheme;
                return states.contains(WidgetState.selected)
                    ? widget.accentColor
                    : scheme.outlineVariant;
              }),
              onChanged: (val) {
                setState(() {
                  widget.willingToTravelByRole[primaryRoleSlug] = val;
                });
              },
            ),
            const SizedBox(height: 12),

            if (!widget.travelMode) ...[
              Text(
                l10n.expectedPay,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n
                            .amountLabelWithCurrency(widget.defaultCurrency),
                        prefixText: '${widget.defaultCurrency} ',
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (val) {
                        widget.expectedPayAmountByRole[primaryRoleSlug] = val;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue:
                          widget.expectedPayPeriodByRole[primaryRoleSlug] ??
                              'month',
                      decoration: InputDecoration(
                        labelText: l10n.payPeriod,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final p in _payPeriods)
                          DropdownMenuItem(
                            value: p,
                            child: Text(
                              '/ ${switch (p) {
                                'hour' => l10n.perHour,
                                'day' => l10n.perDay,
                                'week' => l10n.perWeek,
                                'month' => l10n.perMonth,
                                'project' => l10n.perProject,
                                _ => p,
                              }}',
                            ),
                          ),
                      ],
                      onChanged: (val) {
                        setState(() {
                          widget.expectedPayPeriodByRole[primaryRoleSlug] =
                              val ?? 'month';
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),

        // Sticky Save button
        Positioned(
          left: 16,
          right: 16,
          bottom: 12,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.accentColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: !widget.readOnly &&
                    (widget.draftMode ||
                        widget.travelMode ||
                        (_hasAnyReadyRole && _hasChanges))
                ? _handleSave
                : null,
            child: Text(
              widget.draftMode
                  ? 'Save Draft'
                  : widget.readOnly
                      ? 'Switch identities to save'
                      : l10n.saveWorkProfile,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Audience Editor View
// ---------------------------------------------------------------------------
class _AudienceEditorView extends StatelessWidget {
  const _AudienceEditorView({
    this.accentColor = AppColors.accent,
    required this.audiencePlatforms,
    required this.audienceCountController,
    required this.audienceLocationController,
    required this.audienceInterestController,
    required this.scrollController,
    required this.onPlatformToggle,
    required this.onDone,
  });

  final Color accentColor;
  final Set<String> audiencePlatforms;
  final TextEditingController audienceCountController;
  final TextEditingController audienceLocationController;
  final TextEditingController audienceInterestController;
  final ScrollController scrollController;
  final void Function(String) onPlatformToggle;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text2 = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final platforms = <(String, String)>[
      ('whatsapp', l10n.audiencePlatformWhatsApp),
      ('tiktok', l10n.audiencePlatformTikTok),
      ('instagram', l10n.audiencePlatformInstagram),
      ('youtube', l10n.audiencePlatformYouTube),
      ('facebook', l10n.audiencePlatformFacebook),
      ('other', l10n.audiencePlatformOther),
    ];

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          l10n.whereIsYourAudience,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.selectAudiencePlatforms,
          style: TextStyle(fontSize: 12, color: text2),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (slug, label) in platforms)
              FilterChip(
                label: Text(label),
                selected: audiencePlatforms.contains(slug),
                onSelected: (_) => onPlatformToggle(slug),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          l10n.tellBusinessesAboutYourAudience,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: audienceCountController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.audienceFollowersMembersCount,
            prefixIcon: const Icon(Icons.people_outline_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: audienceLocationController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.audienceMainLocation,
            prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: audienceInterestController,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.audienceMainInterest,
            prefixIcon: const Icon(Icons.interests_outlined, size: 20),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onDone,
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              l10n.done,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}

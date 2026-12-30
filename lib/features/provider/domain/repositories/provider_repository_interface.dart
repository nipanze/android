// lib/features/provider/domain/repositories/provider_repository_interface.dart

import 'dart:typed_data';

import '../entities/provider_capability.dart';
import '../entities/provider_category_activation.dart';
import '../entities/provider_category_registration.dart';
import '../entities/provider_category_type.dart';
import '../entities/provider_company_profile.dart';
import '../entities/provider_opportunity.dart';
import '../entities/provider_service_role.dart';
import '../entities/travel_work_profile_policy.dart';

abstract class IProviderRepository {
  Future<bool> capabilityProfilesEnabled();
  Future<Map<String, ProviderCategoryType>> getMyCategoryTypes();
  Future<Map<String, DateTime>> getMyCategoryIdentityUpdatedAt();
  Future<void> setCategoryType(String categorySlug, ProviderCategoryType type);
  Future<void> setProviderEntitySubtype(
    String categorySlug,
    ProviderEntitySubtype subtype,
  );
  Future<Map<String, dynamic>> getMyProviderIdentity(String categorySlug);
  Future<void> saveProviderIdentityPresentation({
    required String categorySlug,
    required ProviderCategoryType type,
    required Map<String, dynamic> presentation,
  });
  Future<Map<String, dynamic>> switchProviderIdentity({
    required String categorySlug,
    required ProviderCategoryType type,
    required Map<String, dynamic> presentation,
    Map<String, dynamic>? setupDraft,
  });
  Future<ProviderCompanyProfile?> getCompanyProfile(String categorySlug);
  Future<List<Map<String, dynamic>>> getCompanyRegistrationDrafts();
  Future<Map<String, dynamic>?> getIdentityRegistrationDraft({
    required String categorySlug,
    required String identityType,
  });
  Future<void> saveIdentityRegistrationDraft({
    required String categorySlug,
    required String identityType,
    required Map<String, dynamic> draft,
  });
  Future<void> deleteIdentityRegistrationDraft({
    required String categorySlug,
    required String identityType,
  });
  Future<void> saveCompanyRegistrationDraft({
    required String categorySlug,
    required Map<String, dynamic> draft,
  });
  Future<void> deleteCompanyRegistrationDraft(String categorySlug);
  Future<String> uploadCompanyLogo({
    required String categorySlug,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  });
  Future<void> saveCompanyLogo({
    required String categorySlug,
    required String filePath,
  });
  Future<String> getCompanyLogoUrl(String filePath);
  Future<Uint8List> downloadCompanyLogo(String filePath);
  Future<List<Map<String, dynamic>>> getCompanyVerificationSubmissions(
      String categorySlug);
  Future<String> uploadCompanyVerificationDocument({
    required String categorySlug,
    required String documentType,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  });
  Future<void> submitCompanyVerificationDocument({
    required String categorySlug,
    required String documentType,
    required String filePath,
  });
  Future<String> saveCompanyDocument({
    required String categorySlug,
    required String documentType,
    required String filePath,
    required String fileName,
    String? submissionId,
  });
  Future<void> removeCompanyDocument(String submissionId);
  Future<List<Map<String, dynamic>>> getCompanyVerificationRequirements({
    required String categorySlug,
    required List<String> serviceSlugs,
  });
  Future<List<Map<String, dynamic>>> getCompanyEvidence({
    required String categorySlug,
    required List<String> serviceSlugs,
  });
  Future<void> saveCompanyCategory({
    required String categorySlug,
    required List<String> serviceSlugs,
    required List<String> roleCapabilitySlugs,
    required Map<String, dynamic> profile,
    required List<Map<String, String>> evidence,
    required Map<String, dynamic> presentation,
  });
  Future<String> uploadCompanyEvidence({
    required String categorySlug,
    required String requirementKey,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  });
  Future<String> uploadRoleQualificationEvidence({
    required String capabilitySlug,
    required String roleSlug,
    required String qualificationSlug,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  });
  Future<bool> workProfilesEnabled();
  Future<bool> isCategoryWorkProfileEnabled(String categorySlug);
  Future<List<ProviderCapability>> getProviderCapabilities();
  Future<void> addCapabilities(
    List<String> slugs, {
    String? categorySlug,
    Map<String, Map<String, dynamic>> metadataBySlug = const {},
  });
  Future<void> saveProviderCapabilitiesBulk({
    required List<Map<String, dynamic>> items,
    String? categorySlug,
    List<String> removeSlugs = const [],
  });
  Future<ProviderCapability?> findSavedCapabilityBySlug(
    String capabilitySlug, {
    Map<String, dynamic> metadata = const {},
  });
  Future<void> hideProviderCategory({
    required String categorySlug,
    required String identityType,
  });
  Future<void> restoreProviderCategory({
    required String categorySlug,
    required String identityType,
  });
  Future<void> removeCapability(String providerCapabilityId);
  Future<void> cancelCapabilityRemoval(String providerCapabilityId);
  Future<bool> hasCapability(String capabilitySlug);
  Future<void> setCapabilityPaused({
    required String providerCapabilityId,
    required bool paused,
  });
  Future<List<ProviderCategoryActivation>> getCategoryActivations();
  Future<void> beginCategoryRegistration({
    required String categorySlug,
    required String identityType,
    required List<String> serviceSlugs,
  });
  Future<Map<String, dynamic>> submitCategoryRegistration({
    required String categorySlug,
    required String identityType,
  });
  Future<List<ProviderCategoryRegistration>> getMyCategoryRegistrations();
  Future<Map<String, dynamic>> initializeCategoryActivationCheckout({
    required String paymentReference,
    required String phoneNumber,
    required String provider,
  });
  Future<Map<String, dynamic>> verifyCategoryActivationPayment({
    required String paymentReference,
  });
  Future<Map<String, dynamic>> createCategoryActivationPayment({
    required String categorySlug,
    required String identityType,
    required String paymentReference,
  });
  Future<Map<String, dynamic>> simulateCategoryActivationPayment({
    required String paymentReference,
    required String outcome,
  });
  Future<bool> isCategoryPaymentSimulationEnabled();
  Future<Map<String, dynamic>> checkNeedOfferEligibility({
    required String requestId,
  });
  Future<void> activateCapability({
    required String providerCapabilityId,
  });
  Future<String> submitCapabilityEvidence({
    required String providerCapabilityId,
    required String requirementKey,
    required String fileUrl,
  });
  Future<String> submitRoleQualificationEvidence({
    required String providerCapabilityId,
    required String roleSlug,
    required String qualificationSlug,
    required String evidenceObjectPath,
  });
  Future<void> removeRoleQualificationEvidence({
    required String providerCapabilityId,
    required String roleSlug,
    required String qualificationSlug,
  });
  Future<Map<String, dynamic>> setWorkRoleActive({
    required String providerCapabilityId,
    required String roleSlug,
    required bool active,
    List<Map<String, String>> expectedClaimStates = const [],
  });
  Future<List<ProviderOpportunity>> getProviderOpportunities();
  Future<List<ProviderServiceRole>> getServiceRoles({
    String? categorySlug,
    String? capabilitySlug,
  });
  Future<List<TravelProofRequirement>> getTravelProofRequirements();
}

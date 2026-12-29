// lib/features/provider/data/repositories/provider_repository.dart

import 'dart:developer' as dev;
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/offline_service.dart';
import '../../domain/entities/provider_capability.dart';
import '../../domain/entities/provider_category_activation.dart';
import '../../domain/entities/provider_category_registration.dart';
import '../../domain/entities/provider_category_type.dart';
import '../../domain/entities/provider_company_profile.dart';
import '../../domain/entities/provider_opportunity.dart';
import '../../domain/entities/provider_service_role.dart';
import '../../domain/entities/travel_work_profile_policy.dart';
import '../../domain/repositories/provider_repository_interface.dart';

@LazySingleton(as: IProviderRepository)
class ProviderRepository implements IProviderRepository {
  ProviderRepository(this._client) {
    OfflineService().registerSessionCache(_clearCache);
  }

  final SupabaseClient _client;
  final Map<String, List<ProviderCapability>> _capabilityCache = {};
  final Map<String, Map<String, ProviderCapability>> _lastSavedBySlug = {};
  final Map<String, List<ProviderOpportunity>> _opportunityCache = {};
  final Map<String, ProviderCompanyProfile> _companyProfileCache = {};
  bool? _capabilityProfilesEnabled;
  Map<String, ProviderCategoryType>? _categoryTypeCache;

  String? get _uid => _client.auth.currentUser?.id;

  Future<void> _uploadProviderEvidenceObject({
    required String path,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    await _client.storage.from('provider-evidence').uploadBinary(
          path,
          bytes,
          retryAttempts: 2,
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );
  }

  void _clearCache() {
    _capabilityCache.clear();
    _lastSavedBySlug.clear();
    _opportunityCache.clear();
    _companyProfileCache.clear();
    _capabilityProfilesEnabled = null;
    _categoryTypeCache = null;
  }

  @override
  Future<Map<String, ProviderCategoryType>> getMyCategoryTypes() async {
    if (_categoryTypeCache != null) return Map.of(_categoryTypeCache!);
    try {
      final rows =
          await _client.rpc(RpcNames.getMyProviderCategoryTypes) as List;
      final result = <String, ProviderCategoryType>{};
      for (final row in rows.cast<Map<String, dynamic>>()) {
        final type = ProviderCategoryType.fromValue(row['provider_type']);
        if (type != null) result[row['category_slug'].toString()] = type;
      }
      _categoryTypeCache = result;
      return Map.of(result);
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, DateTime>> getMyCategoryIdentityUpdatedAt() async {
    final uid = _uid;
    if (uid == null) return const {};
    try {
      final rows = await _client
          .from(TableNames.providerCategoryProfiles)
          .select('category_slug, updated_at')
          .eq('user_id', uid);
      return {
        for (final row in (rows as List).whereType<Map>())
          row['category_slug'].toString():
              DateTime.tryParse(row['updated_at']?.toString() ?? '') ??
                  DateTime.fromMillisecondsSinceEpoch(0),
      };
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> setCategoryType(
      String categorySlug, ProviderCategoryType type) async {
    try {
      await _client.rpc(RpcNames.setProviderCategoryType, params: {
        'p_category_slug': categorySlug,
        'p_provider_type': type.name,
      });
      _categoryTypeCache ??= {};
      _categoryTypeCache![categorySlug] = type;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> setProviderEntitySubtype(
    String categorySlug,
    ProviderEntitySubtype subtype,
  ) async {
    try {
      await _client.rpc(
        'save_provider_company_profile_extension',
        params: {
          'p_category_slug': categorySlug,
          'p_profile': {'entity_subtype': subtype.name},
        },
      );
      _companyProfileCache.remove(categorySlug);
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> getMyProviderIdentity(
      String categorySlug) async {
    try {
      final result = await _client.rpc(RpcNames.getMyProviderIdentity,
          params: {'p_category_slug': categorySlug});
      return result is Map ? result.cast<String, dynamic>() : const {};
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> saveProviderIdentityPresentation({
    required String categorySlug,
    required ProviderCategoryType type,
    required Map<String, dynamic> presentation,
  }) async {
    try {
      await _client.rpc(RpcNames.saveProviderIdentityPresentation, params: {
        'p_category_slug': categorySlug,
        'p_identity_type': type.name,
        'p_presentation': presentation,
      });
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> switchProviderIdentity({
    required String categorySlug,
    required ProviderCategoryType type,
    required Map<String, dynamic> presentation,
    Map<String, dynamic>? setupDraft,
  }) async {
    try {
      final result =
          await _client.rpc(RpcNames.switchProviderIdentity, params: {
        'p_category_slug': categorySlug,
        'p_to_identity': type.name,
        'p_presentation': presentation,
        'p_confirm': true,
        'p_setup_draft': setupDraft ?? <String, dynamic>{},
      });
      _clearCache();
      return result is Map ? result.cast<String, dynamic>() : const {};
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<ProviderCompanyProfile?> getCompanyProfile(String categorySlug) async {
    try {
      final row = await _client
          .from(TableNames.providerCompanyProfiles)
          .select()
          .eq('category_slug', categorySlug)
          .maybeSingle();
      if (row == null) return _companyProfileCache[categorySlug];
      final profile = ProviderCompanyProfile.fromMap(row);
      _companyProfileCache[categorySlug] = profile;
      return profile;
    } catch (e) {
      final cached = _companyProfileCache[categorySlug];
      if (cached != null && parseSupabaseError(e) is NetworkException) {
        return cached;
      }
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCompanyRegistrationDrafts() async {
    final uid = _uid;
    if (uid == null) return const [];
    try {
      final rows = await _client
          .from(TableNames.providerServiceRegistrationDrafts)
          .select('category_slug, identity_type, draft, updated_at')
          .eq('user_id', uid)
          .eq('identity_type', 'company')
          .gt('expires_at', DateTime.now().toUtc().toIso8601String())
          .order('updated_at', ascending: false);
      return (rows as List)
          .whereType<Map>()
          .map((row) => row.cast<String, dynamic>())
          .toList();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>?> getIdentityRegistrationDraft({
    required String categorySlug,
    required String identityType,
  }) async {
    final uid = _uid;
    if (uid == null) return null;
    try {
      final row = await _client
          .from(TableNames.providerServiceRegistrationDrafts)
          .select('category_slug, identity_type, draft, updated_at')
          .eq('user_id', uid)
          .eq('category_slug', categorySlug)
          .eq('identity_type', identityType)
          .gt('expires_at', DateTime.now().toUtc().toIso8601String())
          .maybeSingle();
      return row?.cast<String, dynamic>();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> saveIdentityRegistrationDraft({
    required String categorySlug,
    required String identityType,
    required Map<String, dynamic> draft,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('Not authenticated');
    try {
      await _client.from(TableNames.providerServiceRegistrationDrafts).upsert(
        {
          'user_id': uid,
          'category_slug': categorySlug,
          'identity_type': identityType,
          'draft': draft,
        },
        onConflict: 'user_id,category_slug,identity_type',
      );
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> deleteIdentityRegistrationDraft({
    required String categorySlug,
    required String identityType,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('Not authenticated');
    try {
      await _client
          .from(TableNames.providerServiceRegistrationDrafts)
          .delete()
          .eq('user_id', uid)
          .eq('category_slug', categorySlug)
          .eq('identity_type', identityType);
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> saveCompanyRegistrationDraft({
    required String categorySlug,
    required Map<String, dynamic> draft,
  }) async {
    await saveIdentityRegistrationDraft(
      categorySlug: categorySlug,
      identityType: 'company',
      draft: draft,
    );
  }

  @override
  Future<void> deleteCompanyRegistrationDraft(String categorySlug) async {
    await deleteIdentityRegistrationDraft(
      categorySlug: categorySlug,
      identityType: 'company',
    );
  }

  @override
  Future<String> uploadCompanyLogo({
    required String categorySlug,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('Not authenticated');
    if (bytes.isEmpty || bytes.lengthInBytes > 2 * 1024 * 1024) {
      throw const FormatException('Company logos must be 2 MB or smaller.');
    }
    final normalizedMime = mimeType.toLowerCase();
    if (!const {'image/jpeg', 'image/png'}.contains(normalizedMime)) {
      throw const FormatException('Choose a JPG or PNG image for the logo.');
    }
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path = 'evidence/$uid/$categorySlug/company/logo/'
        '${DateTime.now().microsecondsSinceEpoch}_$safeName';
    try {
      await _uploadProviderEvidenceObject(
        path: path,
        bytes: bytes,
        mimeType: normalizedMime,
      );
      return path;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> saveCompanyLogo({
    required String categorySlug,
    required String filePath,
  }) async {
    try {
      await _client.rpc(RpcNames.saveProviderCompanyLogo, params: {
        'p_category_slug': categorySlug,
        'p_logo_path': filePath,
      });
      _companyProfileCache.remove(categorySlug);
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<String> getCompanyLogoUrl(String filePath) async {
    try {
      return await _client.storage
          .from('provider-evidence')
          .createSignedUrl(filePath, 60 * 60);
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Uint8List> downloadCompanyLogo(String filePath) async {
    try {
      return await _client.storage.from('provider-evidence').download(filePath);
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCompanyVerificationSubmissions(
      String categorySlug) async {
    try {
      final uid = _uid;
      if (uid == null) throw const AuthException('Not authenticated');
      final rows = await _client
          .from(TableNames.providerCompanyVerificationSubmissions)
          .select(
              'id, document_type, file_name, file_path, status, reject_reason, reviewed_at, created_at')
          .eq('user_id', uid)
          .eq('category_slug', categorySlug);
      return (rows as List)
          .whereType<Map>()
          .map((row) => row.cast<String, dynamic>())
          .toList();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<String> uploadCompanyVerificationDocument({
    required String categorySlug,
    required String documentType,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('Not authenticated');
    if (bytes.isEmpty || bytes.lengthInBytes > 5 * 1024 * 1024) {
      throw const FormatException(
          'Evidence files must be between 1 byte and 5 MB.');
    }
    const allowed = {'image/jpeg', 'image/png', 'application/pdf'};
    if (!allowed.contains(mimeType.toLowerCase())) {
      throw const FormatException('Choose a JPG, PNG, or PDF file.');
    }
    if (!const {
      'business_registration',
      'business_licence',
      'certificate',
      'other'
    }.contains(documentType)) {
      throw const FormatException('Company document type is invalid.');
    }
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path = 'evidence/$uid/$categorySlug/company/$documentType/'
        '${DateTime.now().microsecondsSinceEpoch}_$safeName';
    try {
      await _uploadProviderEvidenceObject(
        path: path,
        bytes: bytes,
        mimeType: mimeType,
      );
      return path;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> submitCompanyVerificationDocument({
    required String categorySlug,
    required String documentType,
    required String filePath,
  }) async {
    try {
      await _client.rpc(RpcNames.submitProviderCompanyVerification, params: {
        'p_category_slug': categorySlug,
        'p_document_type': documentType,
        'p_file_path': filePath,
      });
    } catch (e) {
      await _cleanupUnrecordedEvidence(filePath);
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<String> saveCompanyDocument({
    required String categorySlug,
    required String documentType,
    required String filePath,
    required String fileName,
    String? submissionId,
  }) async {
    try {
      final result =
          await _client.rpc(RpcNames.saveProviderCompanyDocument, params: {
        'p_category_slug': categorySlug,
        'p_document_type': documentType,
        'p_file_path': filePath,
        'p_file_name': fileName,
        'p_submission_id': submissionId,
      });
      return result as String;
    } catch (e) {
      await _cleanupUnrecordedEvidence(filePath);
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> removeCompanyDocument(String submissionId) async {
    try {
      await _client.rpc(RpcNames.deleteProviderCompanyDocument,
          params: {'p_submission_id': submissionId});
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCompanyVerificationRequirements({
    required String categorySlug,
    required List<String> serviceSlugs,
  }) async {
    if (serviceSlugs.isEmpty) return const [];
    try {
      final scopeIds = {...serviceSlugs, categorySlug}.toList();
      final rows = await _client
          .from(TableNames.verificationRequirements)
          .select(
              'scope_type, scope_id, provider_type, evidence_requirements, required_evidence')
          .eq('is_active', true)
          .inFilter('provider_type', ['company', 'both']).inFilter('scope_type',
              ['category', 'capability']).inFilter('scope_id', scopeIds);
      return (rows as List)
          .whereType<Map>()
          .map((row) => row.cast<String, dynamic>())
          .toList();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCompanyEvidence({
    required String categorySlug,
    required List<String> serviceSlugs,
  }) async {
    final uid = _uid;
    if (uid == null || serviceSlugs.isEmpty) return const [];
    try {
      final rows = await _client
          .from(TableNames.providerCapabilities)
          .select(
              'id, capability_slug, provider_capability_evidence(id, requirement_key, file_url, status, reject_reason, expires_at, created_at)')
          .eq('user_id', uid)
          .eq('identity_type', 'company')
          .eq('need_capabilities.category_slug', categorySlug)
          .inFilter('capability_slug', serviceSlugs);
      return (rows as List)
          .whereType<Map>()
          .map((row) => row.cast<String, dynamic>())
          .toList();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> saveCompanyCategory({
    required String categorySlug,
    required List<String> serviceSlugs,
    required List<String> roleCapabilitySlugs,
    required Map<String, dynamic> profile,
    required List<Map<String, String>> evidence,
    required Map<String, dynamic> presentation,
  }) async {
    try {
      final params = {
        'p_category_slug': categorySlug,
        'p_services': serviceSlugs,
        'p_roles': roleCapabilitySlugs,
        'p_profile': profile,
        'p_evidence': evidence,
        'p_presentation': presentation,
      };
      try {
        await _client.rpc(RpcNames.saveCompanyCategory, params: params);
      } on PostgrestException catch (error) {
        // Older databases expose the five-argument RPC. It already persists
        // the company profile and selected services; the newer six-argument
        // wrapper additionally saves identity presentation atomically.
        // Fall back only when PostgREST confirms that the newer signature is
        // absent, so validation and network failures are never retried.
        if (error.code != 'PGRST202' ||
            !error.message.toLowerCase().contains('save_company_category')) {
          rethrow;
        }
        // The six-argument wrapper initializes a first-time company identity
        // before saving. Its older five-argument predecessor does not, so do
        // that explicit step before invoking the legacy RPC.
        if (categorySlug == 'financial_services') rethrow;
        await setCategoryType(categorySlug, ProviderCategoryType.company);
        await _client.rpc(RpcNames.saveCompanyCategory, params: {
          'p_category_slug': categorySlug,
          'p_services': serviceSlugs,
          'p_roles': roleCapabilitySlugs,
          'p_profile': profile,
          'p_evidence': evidence,
        });
        // Older deployments may also predate the standalone presentation
        // RPC. The profile and services are already saved at this point, so
        // tolerate only that missing-RPC case while preserving other errors.
        try {
          await _client.rpc(RpcNames.saveProviderIdentityPresentation, params: {
            'p_category_slug': categorySlug,
            'p_identity_type': ProviderCategoryType.company.name,
            'p_presentation': presentation,
          });
        } on PostgrestException catch (presentationError) {
          if (presentationError.code != 'PGRST202' ||
              !presentationError.message
                  .toLowerCase()
                  .contains('save_provider_identity_presentation')) {
            rethrow;
          }
        }
      }
      await _client.rpc(
        'save_provider_company_profile_extension',
        params: {
          'p_category_slug': categorySlug,
          'p_profile': profile,
        },
      );
      _clearCache();
      final existingLogoPath = _companyProfileCache[categorySlug]?.logoPath;
      _companyProfileCache[categorySlug] = ProviderCompanyProfile.fromMap({
        ...profile,
        if (profile['logo_path'] == null && existingLogoPath != null)
          'logo_path': existingLogoPath,
        'category_slug': categorySlug,
      });
    } catch (e) {
      dev.log(
        'saveCompanyCategory RPC failed: $e',
        name: 'ProviderRepository',
        error: e,
      );
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<String> uploadCompanyEvidence({
    required String categorySlug,
    required String requirementKey,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('Not authenticated');
    if (bytes.lengthInBytes > 5 * 1024 * 1024) {
      throw const FormatException('Evidence files must be 5 MB or smaller.');
    }
    const allowed = {'image/jpeg', 'image/png', 'application/pdf'};
    if (!allowed.contains(mimeType.toLowerCase())) {
      throw const FormatException('Choose a JPG, PNG, or PDF file.');
    }
    final safeKey = Uri.encodeComponent(requirementKey.trim());
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path =
        'evidence/$uid/$categorySlug/company/$safeKey/${DateTime.now().microsecondsSinceEpoch}_$safeName';
    try {
      await _uploadProviderEvidenceObject(
        path: path,
        bytes: bytes,
        mimeType: mimeType,
      );
      return path;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<String> uploadRoleQualificationEvidence({
    required String capabilitySlug,
    required String roleSlug,
    required String qualificationSlug,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('Not authenticated');
    if (bytes.isEmpty || bytes.lengthInBytes > 5 * 1024 * 1024) {
      throw const FormatException(
          'Evidence files must be between 1 byte and 5 MB.');
    }
    const allowed = {'image/jpeg', 'image/png', 'application/pdf'};
    if (!allowed.contains(mimeType.toLowerCase())) {
      throw const FormatException('Choose a JPG, PNG, or PDF file.');
    }
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path =
        'evidence/$uid/$capabilitySlug/qualifications/$roleSlug/$qualificationSlug/${DateTime.now().microsecondsSinceEpoch}_$safeName';
    try {
      await _uploadProviderEvidenceObject(
        path: path,
        bytes: bytes,
        mimeType: mimeType,
      );
      return path;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<bool> capabilityProfilesEnabled() async {
    if (_capabilityProfilesEnabled != null) {
      return _capabilityProfilesEnabled!;
    }
    try {
      final data = await _client
          .from(TableNames.systemSettings)
          .select('setting_value')
          .eq('setting_key', 'capability_profiles_enabled')
          .eq('is_public', true)
          .maybeSingle();
      final value = data?['setting_value']?.toString().toLowerCase();
      _capabilityProfilesEnabled = value == 'true' || value == '1';
      return _capabilityProfilesEnabled!;
    } catch (_) {
      _capabilityProfilesEnabled = false;
      return false;
    }
  }

  @override
  Future<bool> workProfilesEnabled() async {
    try {
      final data = await _client
          .from(TableNames.systemSettings)
          .select('setting_value')
          .eq('setting_key', 'work_profiles_enabled')
          .eq('is_public', true)
          .maybeSingle();
      final value = data?['setting_value']?.toString().toLowerCase();
      return value == 'true' || value == '1';
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> isCategoryWorkProfileEnabled(String categorySlug) async {
    try {
      final data = await _client
          .from(TableNames.systemSettings)
          .select('setting_value')
          .eq('setting_key', 'work_profiles_enabled_$categorySlug')
          .eq('is_public', true)
          .maybeSingle();
      if (data == null) {
        final globalEnabled = await workProfilesEnabled();
        return globalEnabled;
      }
      final value = data['setting_value']?.toString().toLowerCase();
      return value != 'false' && value != '0';
    } catch (_) {
      final globalEnabled = await workProfilesEnabled();
      return globalEnabled;
    }
  }

  @override
  Future<List<ProviderCapability>> getProviderCapabilities() async {
    try {
      final uid = _uid;
      if (uid == null) return const [];
      final visibleCategorySlugs = await _getVisibleProviderCategorySlugs(uid);
      if (await capabilityProfilesEnabled()) {
        try {
          final data = await _client
              .from(ViewNames.myCapabilityPolicyStatus)
              .select()
              .eq('user_id', uid)
              .order('created_at');
          final capabilities = (data as List)
              .map((e) => ProviderCapability.fromMap(e as Map<String, dynamic>))
              .toList();
          dynamic identityRows;
          try {
            identityRows = await _client
                .from(TableNames.providerCapabilities)
                .select(
                  'id, identity_type, activation_status, activated_at, '
                  'deactivated_at, deactivation_reason, suspended_at, user_hidden',
                )
                .eq('user_id', uid);
          } catch (_) {
            // Keep compatibility with databases that have not applied the
            // activation lifecycle migration yet.
            identityRows = await _client
                .from(TableNames.providerCapabilities)
                .select('id, identity_type, user_hidden')
                .eq('user_id', uid);
          }
          final lifecycleById = {
            for (final row in (identityRows as List).whereType<Map>())
              row['id'].toString(): row,
          };
          final companyDocuments = await _client
              .from(TableNames.providerCompanyVerificationSubmissions)
              .select('category_slug, status')
              .eq('user_id', uid);
          final companyDocumentStatuses = <String, Set<String>>{};
          for (final row in (companyDocuments as List).whereType<Map>()) {
            companyDocumentStatuses
                .putIfAbsent(row['category_slug'].toString(), () => <String>{})
                .add(row['status'].toString());
          }
          final withIdentity = capabilities
              .map((cap) => ProviderCapability(
                    id: cap.id,
                    userId: cap.userId,
                    capabilitySlug: cap.capabilitySlug,
                    capabilityType: cap.capabilityType,
                    identityType:
                        lifecycleById[cap.id]?['identity_type']?.toString(),
                    verificationLevel: cap.verificationLevel,
                    evidenceUrl: cap.evidenceUrl,
                    metadata: cap.metadata,
                    verifiedBy: cap.verifiedBy,
                    verifiedAt: cap.verifiedAt,
                    createdAt: cap.createdAt,
                    updatedAt: cap.updatedAt,
                    capabilityName: cap.capabilityName,
                    categorySlug: cap.categorySlug,
                    categoryName: cap.categoryName,
                    categoryIcon: cap.categoryIcon,
                    status: lifecycleById[cap.id]?['identity_type']
                                    ?.toString() ==
                                'company' &&
                            companyDocumentStatuses[cap.categorySlug]
                                    ?.contains('pending') ==
                                true
                        ? ProviderCapabilityStatus.pendingReview
                        : lifecycleById[cap.id]?['identity_type']?.toString() ==
                                    'company' &&
                                companyDocumentStatuses[cap.categorySlug]
                                        ?.contains('rejected') ==
                                    true
                            ? ProviderCapabilityStatus.rejected
                            : cap.status,
                    pendingEvidenceCount: cap.pendingEvidenceCount,
                    approvedEvidenceCount: cap.approvedEvidenceCount,
                    rejectedEvidenceCount: cap.rejectedEvidenceCount,
                    expiredEvidenceCount: cap.expiredEvidenceCount,
                    latestRejectReason: cap.latestRejectReason,
                    roleQualificationClaims: cap.roleQualificationClaims,
                    verificationPolicy: cap.verificationPolicy,
                    isActive: cap.isActive,
                    activationStatus:
                        lifecycleById[cap.id]?['activation_status']?.toString(),
                    activatedAt: DateTime.tryParse(
                      lifecycleById[cap.id]?['activated_at']?.toString() ?? '',
                    ),
                    deactivatedAt: DateTime.tryParse(
                      lifecycleById[cap.id]?['deactivated_at']?.toString() ??
                          '',
                    ),
                    deactivationReason: lifecycleById[cap.id]
                            ?['deactivation_reason']
                        ?.toString(),
                    suspendedAt: DateTime.tryParse(
                      lifecycleById[cap.id]?['suspended_at']?.toString() ?? '',
                    ),
                    isUserHidden:
                        lifecycleById[cap.id]?['user_hidden'] as bool? ?? false,
                  ))
              .where((cap) =>
                  cap.isUserHidden ||
                  visibleCategorySlugs.contains(cap.categorySlug))
              .toList();
          _capabilityCache[uid] = withIdentity;
          OfflineService().reportRequestSuccess();
          return withIdentity;
        } catch (_) {
          // Fall back to the stable base-table query when the SQL patch has
          // not landed yet or the view is temporarily unavailable.
        }
      }

      dynamic data;
      try {
        data = await _client
            .from(TableNames.providerCapabilities)
            .select(
              'id, user_id, capability_slug, identity_type, verification_level, is_active, evidence_url, '
              'metadata, verified_by, verified_at, created_at, user_hidden, '
              'need_capabilities!capability_slug(name, category_slug, verification_policy, '
              'need_categories!category_slug(name, icon))',
            )
            .eq('user_id', uid)
            .order('created_at');
      } catch (_) {
        try {
          // Keep identity_type in the compatibility path. Dropping it here
          // makes Individual services look like legacy Company selections.
          data = await _client
              .from(TableNames.providerCapabilities)
              .select(
                'id, user_id, capability_slug, identity_type, verification_level, '
                'is_active, evidence_url, metadata, verified_by, verified_at, user_hidden, '
                'created_at, need_capabilities!capability_slug(name, category_slug, '
                'need_categories!category_slug(name, icon))',
              )
              .eq('user_id', uid)
              .order('created_at');
        } catch (_) {
          // Pre-identity schemas still use the original legacy projection.
          data = await _client
              .from(TableNames.providerCapabilities)
              .select(
                'id, user_id, capability_slug, verification_level, evidence_url, '
                'metadata, verified_by, verified_at, created_at, '
                'need_capabilities!capability_slug(name, category_slug, '
                'need_categories!category_slug(name, icon))',
              )
              .eq('user_id', uid)
              .order('created_at');
        }
      }

      final capabilities = (data as List)
          .map((e) {
            final nc = e['need_capabilities'] as Map<String, dynamic>?;
            final cat = nc != null
                ? nc['need_categories'] as Map<String, dynamic>?
                : null;
            return ProviderCapability.fromMap({
              ...e,
              'capability_name': nc?['name'],
              'category_slug': nc?['category_slug'],
              'verification_policy': nc?['verification_policy'],
              'category_name': cat?['name'],
              'category_icon': cat?['icon'],
            });
          })
          .where((cap) =>
              cap.isUserHidden ||
              visibleCategorySlugs.contains(cap.categorySlug))
          .toList();
      final companyDocuments = await _client
          .from(TableNames.providerCompanyVerificationSubmissions)
          .select('category_slug, status')
          .eq('user_id', uid);
      final companyDocumentStatuses = <String, Set<String>>{};
      for (final row in (companyDocuments as List).whereType<Map>()) {
        companyDocumentStatuses
            .putIfAbsent(row['category_slug'].toString(), () => <String>{})
            .add(row['status'].toString());
      }
      final withCompanyReviewStatus = capabilities.map((cap) {
        final docStatuses = companyDocumentStatuses[cap.categorySlug];
        final status = cap.identityType == 'company' &&
                docStatuses?.contains('pending') == true
            ? ProviderCapabilityStatus.pendingReview
            : cap.identityType == 'company' &&
                    docStatuses?.contains('rejected') == true
                ? ProviderCapabilityStatus.rejected
                : cap.status;
        return ProviderCapability(
          id: cap.id,
          userId: cap.userId,
          capabilitySlug: cap.capabilitySlug,
          capabilityType: cap.capabilityType,
          identityType: cap.identityType,
          verificationLevel: cap.verificationLevel,
          evidenceUrl: cap.evidenceUrl,
          metadata: cap.metadata,
          verifiedBy: cap.verifiedBy,
          verifiedAt: cap.verifiedAt,
          createdAt: cap.createdAt,
          updatedAt: cap.updatedAt,
          capabilityName: cap.capabilityName,
          categorySlug: cap.categorySlug,
          categoryName: cap.categoryName,
          categoryIcon: cap.categoryIcon,
          status: status,
          pendingEvidenceCount: cap.pendingEvidenceCount,
          approvedEvidenceCount: cap.approvedEvidenceCount,
          rejectedEvidenceCount: cap.rejectedEvidenceCount,
          expiredEvidenceCount: cap.expiredEvidenceCount,
          latestRejectReason: cap.latestRejectReason,
          roleQualificationClaims: cap.roleQualificationClaims,
          verificationPolicy: cap.verificationPolicy,
          isActive: cap.isActive,
          isUserHidden: cap.isUserHidden,
        );
      }).toList();
      _capabilityCache[uid] = withCompanyReviewStatus;
      OfflineService().reportRequestSuccess();
      return withCompanyReviewStatus;
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      final uid = _uid;
      final cached = uid == null ? null : _capabilityCache[uid];
      if (cached != null && parseSupabaseError(e) is NetworkException) {
        return cached;
      }
      throw parseSupabaseError(e);
    }
  }

  Future<Set<String>> _getVisibleProviderCategorySlugs(String uid) async {
    try {
      final profile = await _client
          .from(TableNames.profiles)
          .select('country')
          .eq('id', uid)
          .maybeSingle();
      final country = profile?['country']?.toString().toUpperCase();
      if (country == null || country.isEmpty) return const {};
      final rows = await _client.rpc(
        'get_public_need_categories',
        params: {'p_country_code': country},
      ) as List;
      return rows
          .whereType<Map>()
          .map((row) => row['slug']?.toString())
          .whereType<String>()
          .toSet();
    } catch (_) {
      // The market catalog is authoritative; fail closed if it cannot be read.
      return const {};
    }
  }

  @override
  Future<void> addCapabilities(
    List<String> slugs, {
    String? categorySlug,
    Map<String, Map<String, dynamic>> metadataBySlug = const {},
  }) async {
    try {
      await saveProviderCapabilitiesBulk(
        categorySlug: categorySlug,
        items: slugs
            .map((slug) => {
                  'capability_slug': slug,
                  'metadata': metadataBySlug[slug] ?? const {},
                })
            .toList(),
      );
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> saveProviderCapabilitiesBulk({
    required List<Map<String, dynamic>> items,
    String? categorySlug,
    List<String> removeSlugs = const [],
  }) async {
    try {
      final response = await _client.rpc(
        RpcNames.saveProviderCapabilities,
        params: {
          'p_items': items,
          'p_category_slug': categorySlug,
          'p_remove_slugs': removeSlugs,
        },
      );
      _clearCache();
      if (items.isNotEmpty) {
        await _clearInterestsForRegisteredCategories(
          categorySlug: categorySlug,
          items: items,
        );
      }
      final uid = _uid;
      if (uid != null && response is List) {
        final bySlug = <String, ProviderCapability>{};
        for (final row in response.whereType<Map>()) {
          final cap = ProviderCapability.fromMap(
            Map<String, dynamic>.from(row),
          );
          if (cap.capabilitySlug.isNotEmpty) {
            bySlug[cap.capabilitySlug] = cap;
          }
        }
        if (bySlug.isNotEmpty) {
          _lastSavedBySlug[uid] = bySlug;
        }
      }
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  Future<void> _clearInterestsForRegisteredCategories({
    String? categorySlug,
    required List<Map<String, dynamic>> items,
  }) async {
    final uid = _uid;
    if (uid == null || items.isEmpty) return;
    try {
      final categorySlugs = <String>{
        if (categorySlug != null && categorySlug.isNotEmpty) categorySlug,
      };
      if (categorySlugs.isEmpty) {
        final capabilitySlugs = items
            .map((item) => item['capability_slug']?.toString())
            .whereType<String>()
            .where((slug) => slug.isNotEmpty)
            .toSet();
        if (capabilitySlugs.isNotEmpty) {
          final rows = await _client
              .from(TableNames.needCapabilities)
              .select('category_slug')
              .inFilter('slug', capabilitySlugs.toList());
          for (final row in (rows as List).whereType<Map>()) {
            final slug = row['category_slug']?.toString();
            if (slug != null && slug.isNotEmpty) {
              categorySlugs.add(slug);
            }
          }
        }
      }
      if (categorySlugs.isEmpty) return;
      await _client
          .from(TableNames.userInterests)
          .delete()
          .eq('user_id', uid)
          .inFilter('category_slug', categorySlugs.toList());
    } catch (_) {
      // Best-effort cleanup; SavedPlansPage also reconciles overlaps on load.
    }
  }

  @override
  Future<ProviderCapability?> findSavedCapabilityBySlug(
    String capabilitySlug, {
    Map<String, dynamic> metadata = const {},
  }) async {
    final uid = _uid;
    if (uid == null) return null;

    final cached = _lastSavedBySlug[uid]?[capabilitySlug];
    if (cached != null) return cached;

    try {
      final row = await _client
          .from(TableNames.providerCapabilities)
          .select(
            'id, user_id, capability_slug, identity_type, verification_level, '
            'is_active, evidence_url, metadata, verified_by, verified_at, created_at',
          )
          .eq('user_id', uid)
          .eq('capability_slug', capabilitySlug)
          .maybeSingle();
      if (row != null) {
        return ProviderCapability.fromMap(Map<String, dynamic>.from(row));
      }
    } catch (_) {}

    try {
      final response = await _client.rpc(
        RpcNames.saveProviderCapabilities,
        params: {
          'p_items': [
            {
              'capability_slug': capabilitySlug,
              'metadata': metadata,
            }
          ],
          'p_category_slug': null,
          'p_remove_slugs': const <String>[],
        },
      );
      if (response is List) {
        for (final row in response.whereType<Map>()) {
          final cap = ProviderCapability.fromMap(
            Map<String, dynamic>.from(row),
          );
          if (cap.capabilitySlug == capabilitySlug) {
            (_lastSavedBySlug[uid] ??= {})[capabilitySlug] = cap;
            return cap;
          }
        }
      }
    } catch (_) {}

    return null;
  }

  @override
  Future<void> setCapabilityPaused({
    required String providerCapabilityId,
    required bool paused,
  }) async {
    try {
      final uid = _uid;
      if (uid == null) throw const AuthException('Not authenticated');

      final existing = await _client
          .from(TableNames.providerCapabilities)
          .select('metadata')
          .eq('user_id', uid)
          .eq('id', providerCapabilityId)
          .maybeSingle();

      final meta =
          Map<String, dynamic>.from(existing?['metadata'] as Map? ?? {});
      meta['is_paused'] = paused;

      await _client
          .from(TableNames.providerCapabilities)
          .update({
            'metadata': meta,
            'updated_at': DateTime.now().toIso8601String()
          })
          .eq('user_id', uid)
          .eq('id', providerCapabilityId);
      _clearCache();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<List<ProviderCategoryActivation>> getCategoryActivations() async {
    try {
      final result = await _client.rpc(RpcNames.getProviderCategoryActivations);
      if (result is! List) return const [];
      return result
          .whereType<Map>()
          .map((row) =>
              ProviderCategoryActivation.fromMap(row.cast<String, dynamic>()))
          .where((item) => item.categorySlug.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> beginCategoryRegistration({
    required String categorySlug,
    required String identityType,
    required List<String> serviceSlugs,
  }) async {
    try {
      await _client.rpc(
        'begin_provider_category_registration',
        params: {
          'p_category_slug': categorySlug,
          'p_identity_type': identityType,
          'p_service_slugs': serviceSlugs,
        },
      );
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> submitCategoryRegistration({
    required String categorySlug,
    required String identityType,
  }) async {
    try {
      final result = await _client.rpc(
        'submit_provider_category_registration',
        params: {
          'p_category_slug': categorySlug,
          'p_identity_type': identityType,
        },
      );
      return result is Map
          ? result.cast<String, dynamic>()
          : const <String, dynamic>{};
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<List<ProviderCategoryRegistration>>
      getMyCategoryRegistrations() async {
    try {
      final result =
          await _client.rpc('get_my_provider_category_registrations');
      if (result is! List) return const [];
      return result
          .whereType<Map>()
          .map((row) => ProviderCategoryRegistration.fromMap(
                row.cast<String, dynamic>(),
              ))
          .where((registration) =>
              registration.id.isNotEmpty &&
              registration.categorySlug.isNotEmpty)
          .toList();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> initializeCategoryActivationCheckout({
    required String paymentReference,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'flutterwave-checkout',
        body: {
          'action': 'initialize',
          'product': 'category_activation',
          'tx_ref': paymentReference,
        },
      );
      final data = response.data;
      if (response.status < 200 ||
          response.status >= 300 ||
          data is! Map ||
          data['status'] != 'success' ||
          data['payment_link'] == null) {
        throw StateError(
          data is Map
              ? data['error']?.toString() ??
                  'Could not initialize the category activation payment.'
              : 'Could not initialize the category activation payment.',
        );
      }
      return data.cast<String, dynamic>();
    } catch (e) {
      final parsed = parseSupabaseError(e);
      if (parsed is NetworkException) {
        throw const DatabaseException(
          'Payment service is unreachable. Start the local Edge Function server (supabase functions serve flutterwave-checkout) and try again.',
        );
      }
      throw parsed;
    }
  }

  @override
  Future<Map<String, dynamic>> verifyCategoryActivationPayment({
    required String paymentReference,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'flutterwave-checkout',
        body: {
          'action': 'verify',
          'product': 'category_activation',
          'tx_ref': paymentReference,
        },
      );
      final data = response.data;
      if (response.status < 200 ||
          response.status >= 300 ||
          data is! Map ||
          (data['verified'] != true &&
              !['pending', 'failed', 'cancelled']
                  .contains(data['status']?.toString()))) {
        throw StateError(
          data is Map
              ? data['error']?.toString() ??
                  'The payment has not been confirmed yet.'
              : 'The payment has not been confirmed yet.',
        );
      }
      return data.cast<String, dynamic>();
    } catch (e) {
      final parsed = parseSupabaseError(e);
      if (parsed is NetworkException) {
        throw const DatabaseException(
          'Payment verification service is unreachable. Start the local Edge Function server (supabase functions serve flutterwave-checkout) and try again.',
        );
      }
      throw parsed;
    }
  }

  @override
  Future<Map<String, dynamic>> createCategoryActivationPayment({
    required String categorySlug,
    required String identityType,
  }) async {
    final nonce = List.generate(
      2,
      (_) => Random.secure().nextInt(0x100000000).toRadixString(16).padLeft(
            8,
            '0',
          ),
    ).join();
    final txRef = 'NIPA-CAT-${DateTime.now().microsecondsSinceEpoch}-$nonce';
    try {
      final result = await _client.rpc(
        'create_category_activation_payment',
        params: {
          'p_category_slug': categorySlug,
          'p_identity_type': identityType,
          'p_tx_ref': txRef,
        },
      );
      return result is Map
          ? result.cast<String, dynamic>()
          : <String, dynamic>{'provider_tx_ref': txRef};
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> simulateCategoryActivationPayment({
    required String paymentReference,
    required String outcome,
  }) async {
    if (!kDebugMode) {
      throw StateError('Payment simulation is available only in debug builds.');
    }
    if (!const {'successful', 'failed', 'cancelled', 'pending'}
        .contains(outcome)) {
      throw ArgumentError.value(outcome, 'outcome');
    }
    try {
      final result = await _client.rpc(
        'simulate_category_activation_payment',
        params: {
          'p_tx_ref': paymentReference,
          'p_outcome': outcome,
        },
      );
      _clearCache();
      return result is Map
          ? result.cast<String, dynamic>()
          : <String, dynamic>{'status': outcome};
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<bool> isCategoryPaymentSimulationEnabled() async {
    if (!kDebugMode) return false;
    try {
      final result = await _client.rpc(
        'is_category_payment_simulation_enabled',
      );
      return result == true;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> checkNeedOfferEligibility({
    required String requestId,
  }) async {
    try {
      final result = await _client.rpc(
        RpcNames.checkProviderNeedOfferEligibility,
        params: {'p_need_id': requestId},
      );
      return result is Map
          ? result.cast<String, dynamic>()
          : const <String, dynamic>{'eligible': false};
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> activateCapability({
    required String providerCapabilityId,
  }) async {
    try {
      await _client.rpc(
        RpcNames.activateProviderCapability,
        params: {'p_capability_id': providerCapabilityId},
      );
      _clearCache();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> hideProviderCategory({
    required String categorySlug,
    required String identityType,
  }) async {
    try {
      await _client.rpc(
        RpcNames.hideMyProviderCategory,
        params: {
          'p_category_slug': categorySlug,
          'p_identity_type': identityType,
        },
      );
      _clearCache();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> restoreProviderCategory({
    required String categorySlug,
    required String identityType,
  }) async {
    try {
      await _client.rpc(
        RpcNames.restoreMyProviderCategory,
        params: {
          'p_category_slug': categorySlug,
          'p_identity_type': identityType,
        },
      );
      _clearCache();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> removeCapability(String providerCapabilityId) async {
    try {
      final uid = _uid;
      if (uid == null) throw const AuthException('Not authenticated');
      try {
        await _client.rpc(
          RpcNames.scheduleProviderCapabilityRemoval,
          params: {
            'p_capability_id': providerCapabilityId,
            'p_grace_days': 7,
          },
        );
      } catch (_) {
        final existing = await _client
            .from(TableNames.providerCapabilities)
            .select('metadata')
            .eq('user_id', uid)
            .eq('id', providerCapabilityId)
            .maybeSingle();
        final meta =
            Map<String, dynamic>.from(existing?['metadata'] as Map? ?? {});
        final now = DateTime.now().toUtc();
        meta['is_paused'] = true;
        meta['deletion_requested_at'] = now.toIso8601String();
        meta['scheduled_deletion_at'] =
            now.add(const Duration(days: 7)).toIso8601String();
        await _client
            .from(TableNames.providerCapabilities)
            .update({
              'metadata': meta,
              'updated_at': now.toIso8601String(),
            })
            .eq('user_id', uid)
            .eq('id', providerCapabilityId);
      }
      _clearCache();
    } catch (e) {
      dev.log(
        'removeCapability error: $e',
        name: 'ProviderRepository',
        error: e,
      );
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> cancelCapabilityRemoval(String providerCapabilityId) async {
    try {
      final uid = _uid;
      if (uid == null) throw const AuthException('Not authenticated');
      try {
        await _client.rpc(
          RpcNames.cancelProviderCapabilityRemoval,
          params: {'p_capability_id': providerCapabilityId},
        );
      } catch (_) {
        final existing = await _client
            .from(TableNames.providerCapabilities)
            .select('metadata')
            .eq('user_id', uid)
            .eq('id', providerCapabilityId)
            .maybeSingle();
        final meta =
            Map<String, dynamic>.from(existing?['metadata'] as Map? ?? {});
        meta.remove('deletion_requested_at');
        meta.remove('scheduled_deletion_at');
        meta['is_paused'] = false;
        await _client
            .from(TableNames.providerCapabilities)
            .update({
              'metadata': meta,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('user_id', uid)
            .eq('id', providerCapabilityId);
      }
      _clearCache();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<bool> hasCapability(String capabilitySlug) async {
    try {
      final uid = _uid;
      if (uid == null) return false;
      final data = await _client
          .from(TableNames.providerCapabilities)
          .select('capability_slug')
          .eq('user_id', uid)
          .eq('capability_slug', capabilitySlug)
          .limit(1)
          .maybeSingle();
      return data != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> submitCapabilityEvidence({
    required String providerCapabilityId,
    required String requirementKey,
    required String fileUrl,
  }) async {
    try {
      final result = await _client.rpc(
        RpcNames.submitProviderCapabilityEvidence,
        params: {
          'p_provider_capability_id': providerCapabilityId,
          'p_requirement_key': requirementKey,
          'p_file_url': fileUrl,
        },
      );
      _clearCache();
      return result as String;
    } catch (e) {
      await _cleanupUnrecordedEvidence(fileUrl);
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<String> submitRoleQualificationEvidence({
    required String providerCapabilityId,
    required String roleSlug,
    required String qualificationSlug,
    required String evidenceObjectPath,
  }) async {
    try {
      final result = await _client.rpc(
        RpcNames.submitProviderRoleQualificationEvidence,
        params: {
          'p_provider_capability_id': providerCapabilityId,
          'p_role_slug': roleSlug,
          'p_qualification_slug': qualificationSlug,
          'p_evidence_object_path': evidenceObjectPath,
        },
      );
      _clearCache();
      return result as String;
    } catch (e) {
      await _cleanupUnrecordedEvidence(evidenceObjectPath);
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<void> removeRoleQualificationEvidence({
    required String providerCapabilityId,
    required String roleSlug,
    required String qualificationSlug,
  }) async {
    try {
      await _client
          .rpc(RpcNames.removeProviderRoleQualificationEvidence, params: {
        'p_provider_capability_id': providerCapabilityId,
        'p_role_slug': roleSlug,
        'p_qualification_slug': qualificationSlug,
      });
      _clearCache();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> setWorkRoleActive({
    required String providerCapabilityId,
    required String roleSlug,
    required bool active,
    List<Map<String, String>> expectedClaimStates = const [],
  }) async {
    try {
      final result =
          await _client.rpc('set_provider_work_role_active', params: {
        'p_provider_capability_id': providerCapabilityId,
        'p_role_slug': roleSlug,
        'p_active': active,
        'p_expected_claim_states': expectedClaimStates,
      });
      _clearCache();
      return Map<String, dynamic>.from(result as Map);
    } catch (e) {
      dev.log(
        'setWorkRoleActive RPC failed: $e',
        name: 'ProviderRepository',
        error: e,
      );
      if (e is PostgrestException &&
          e.code == 'PGRST202' &&
          e.message.contains('set_provider_work_role_active')) {
        throw const DatabaseException(
          'Role removal is not enabled on the server yet. Apply '
          'sql/patch_provider_work_role_withdrawal.sql to the Supabase project.',
        );
      }
      if (kDebugMode && e is PostgrestException) {
        throw DatabaseException(
          'Role update failed [${e.code}]: ${e.message}',
          code: e.code,
        );
      }
      throw parseSupabaseError(e);
    }
  }

  Future<void> _cleanupUnrecordedEvidence(String objectPath) async {
    try {
      await _client.rpc('cleanup_unrecorded_provider_evidence', params: {
        'p_object_path': objectPath,
      });
    } catch (_) {
      // Keep the original submission error; cleanup is best-effort.
    }
  }

  @override
  Future<List<ProviderOpportunity>> getProviderOpportunities() async {
    try {
      final uid = _uid;
      if (uid == null) return const [];
      final visibleCategorySlugs = await _getVisibleProviderCategorySlugs(uid);
      final data = await _client.rpc(
        RpcNames.getProviderOpportunities,
        params: {'p_user_id': uid},
      );
      final opportunities = (data as List)
          .map((e) => ProviderOpportunity.fromMap(e as Map<String, dynamic>))
          .where((opportunity) =>
              visibleCategorySlugs.contains(opportunity.categorySlug))
          .toList();
      _opportunityCache[uid] = opportunities;
      OfflineService().reportRequestSuccess();
      return opportunities;
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      final uid = _uid;
      final cached = uid == null ? null : _opportunityCache[uid];
      if (cached != null && parseSupabaseError(e) is NetworkException) {
        return cached;
      }
      return const [];
    }
  }

  @override
  Future<List<ProviderServiceRole>> getServiceRoles({
    String? categorySlug,
    String? capabilitySlug,
  }) async {
    try {
      var query = _client.from(TableNames.capabilityRoles).select(
            'slug, name, kind_question, category_slug, capability_slug, '
            'role_kinds(slug, name, sort_order), '
            'role_qualifications(slug, name, is_evidence, is_required_proof, sort_order)',
          );

      if (capabilitySlug != null) {
        query = query.or(
          'capability_slug.eq.$capabilitySlug,category_slug.eq.$categorySlug',
        ) as dynamic;
      } else if (categorySlug != null) {
        query = query.eq('category_slug', categorySlug) as dynamic;
      }

      final data = await (query as PostgrestFilterBuilder)
          .eq('is_active', true)
          .order('name', ascending: true);

      final roles = (data as List)
          .map((row) => ProviderServiceRole.fromMap(
                row as Map<String, dynamic>,
              ))
          .toList();
      if (roles.isNotEmpty) return roles;
    } catch (_) {}

    return ProviderServiceRole.defaultsForCategory(categorySlug);
  }

  @override
  Future<List<TravelProofRequirement>> getTravelProofRequirements() async {
    try {
      final rows = await _client
          .from(TableNames.travelRoleProofRequirements)
          .select(
            'role_slug, qualification_slug, required_kind_slug, '
            'required_answer_key, required_answer_value, display_name',
          )
          .eq('is_active', true);
      final requirements = (rows as List)
          .whereType<Map>()
          .map((row) => TravelProofRequirement.fromMap(
                row.cast<String, dynamic>(),
              ))
          .toList();
      if (requirements.isNotEmpty) return requirements;
    } catch (_) {
      // Keep the travel sheet usable before the catalog patch is deployed.
    }
    return TravelWorkProfilePolicy.requirements;
  }
}

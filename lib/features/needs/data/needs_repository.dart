import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/services/offline_service.dart';
import '../../marketplace/domain/models/marketplace_item.dart';
import '../domain/models/need_capability.dart';
import '../domain/models/need_catalog_localizations.dart';
import '../domain/models/need_category.dart';
import '../domain/models/need_offer.dart';

const _providerCatalogCategorySlugs = <String>{
  'technology_digital',
  'marketing_promotion',
  'professional_services',
  'education_training',
  'events_production',
  'photo_video_music_talent',
  'beauty_fashion_styling',
  'construction_building',
  'energy_utilities',
  'transport_logistics',
  'machinery_equipment',
  'agriculture_agribusiness',
  'pets_animal_services',
  'specialized_products',
  'travel_international',
  'domestic_household',
  'health_medical',
  'traditional_cultural',
  'financial_services',
  'investment_services',
  'investment_opportunities',
  'forex_money_services',
  'savings_cooperatives',
  'property_real_estate',
};

const _providerCategoriesMissingFromNeeds = <String>{
  'domestic_household',
  'health_medical',
  'traditional_cultural',
  'financial_services',
  'investment_services',
  'investment_opportunities',
  'forex_money_services',
  'savings_cooperatives',
  'property_real_estate',
};

List<Map<String, dynamic>> deduplicateCatalogSearchResults(
  Iterable<Map<String, dynamic>> results,
) {
  final unique = <String, Map<String, dynamic>>{};
  for (final result in results) {
    final type = result['result_type']?.toString() ?? '';
    final category = result['category_slug']?.toString() ?? '';
    final slug = result['slug']?.toString() ?? '';
    final label = result['label']?.toString() ??
        result['localized_label']?.toString() ??
        '';
    final normalizedLabel = label.trim().toLowerCase();
    final key = type == 'kind'
        ? '$type|$category|$slug'
        : '$type|$category|$normalizedLabel';

    final existing = unique[key];
    if (existing == null ||
        (type == 'service' &&
            slug == 'driving_school' &&
            existing['slug'] != 'driving_school')) {
      unique[key] = result;
    }
  }
  return unique.values.toList();
}

@lazySingleton
class NeedsRepository {
  NeedsRepository(this._client) {
    OfflineService().registerSessionCache(_clearForYouCache);
  }

  static final Map<String, List<NeedsListing>> _sessionForYouNeeds = {};

  void _clearForYouCache() => _sessionForYouNeeds.clear();

  final SupabaseClient _client;

  String? get currentViewerId => _client.auth.currentUser?.id;
  String get _uid => _client.auth.currentUser!.id;

  Future<String?> _getCountryCode() async {
    final uid = currentViewerId;
    if (uid == null) return null;
    try {
      final profile = await _client
          .from(TableNames.profiles)
          .select('country')
          .eq('id', uid)
          .maybeSingle();
      return profile?['country'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Fetch active Need categories plus Provider Services categories that are
  /// not yet present in the Needs catalog.
  Future<List<NeedCategory>> getCategories() async {
    try {
      final countryCode = await _getCountryCode();
      final data = await _client
          .from(TableNames.needCategories)
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);

      final loaded = (data as List)
          .map((e) => NeedCategory.fromMap(e, countryCode: countryCode))
          .toList();
      final loadedSlugs = loaded.map((category) => category.slug).toSet();
      final missingProviderCategories = NeedCategory.defaultCategories
          .where((category) =>
              _providerCategoriesMissingFromNeeds.contains(category.slug) &&
              !loadedSlugs.contains(category.slug))
          .toList();
      return NeedCategory.sortForDisplay(
        _dedupeBySlug([...loaded, ...missingProviderCategories]),
      );
    } catch (_) {
      return NeedCategory.sortForDisplay(
        _dedupeBySlug(NeedCategory.defaultCategories),
      );
    }
  }

  /// Fetch categories used by the Provider Services picker.
  Future<List<NeedCategory>> getProviderCategories({
    required bool includeFinancialServices,
  }) async {
    try {
      final countryCode = await _getCountryCode();
      final data = await _client
          .from(TableNames.needCategories)
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      final categories = (data as List)
          .map((row) => NeedCategory.fromMap(row, countryCode: countryCode))
          .where((category) =>
              _providerCatalogCategorySlugs.contains(category.slug) &&
              (includeFinancialServices ||
                  category.slug != 'financial_services'))
          .toList();
      return NeedCategory.sortForDisplay(_dedupeBySlug(categories));
    } catch (_) {
      final categories = await getCategories();
      return NeedCategory.sortForDisplay(_dedupeBySlug(categories
          .where((category) =>
              _providerCatalogCategorySlugs.contains(category.slug) &&
              (includeFinancialServices ||
                  category.slug != 'financial_services'))
          .toList()));
    }
  }

  Future<List<Map<String, dynamic>>> searchProviderCatalog(
    String query, {
    String? localeCode,
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    try {
      final rows = await _client.from('v_catalog_search').select();
      final matchingResults = (rows as List).whereType<Map>().map((row) {
        final item = row.cast<String, dynamic>();
        final slug = item['slug']?.toString() ?? '';
        final type = item['result_type']?.toString();
        final localizedParent = NeedCatalogLocalizations.categoryName(
          localeCode,
          item['category_slug']?.toString() ?? '',
        );
        final translated = type == 'category'
            ? NeedCatalogLocalizations.categoryName(localeCode, slug)
            : (type == 'service' || type == 'role')
                ? NeedCatalogLocalizations.capabilityName(localeCode, slug)
                : null;
        if (translated != null) item['localized_label'] = translated;
        if (localizedParent != null) {
          item['localized_parent_category'] = localizedParent;
        }
        return item;
      }).where((row) {
        final haystack = [
          row['label']?.toString() ?? '',
          row['localized_label']?.toString() ?? '',
          row['parent_category']?.toString() ?? '',
          row['localized_parent_category']?.toString() ?? '',
          ...((row['aliases'] as List?) ?? const []).map((v) => v.toString()),
        ].join(' ').toLowerCase();
        return haystack.contains(normalized);
      }).toList();
      return deduplicateCatalogSearchResults(matchingResults).take(50).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> requestCatalogItem(String query) async {
    final uid = currentViewerId;
    final value = query.trim();
    if (uid == null || value.isEmpty) return;
    await _client.from('catalog_requests').insert({
      'user_id': uid,
      'query': value.length > 160 ? value.substring(0, 160) : value,
    });
  }

  Future<void> reportProviderCatalogContent(String categorySlug) async {
    final uid = currentViewerId;
    if (uid == null) return;
    await _client.from('provider_content_reports').insert({
      'user_id': uid,
      'category_slug': categorySlug,
    });
  }

  /// Fetch capabilities for a category
  Future<List<NeedCapability>> getCapabilities({
    String? categorySlug,
    bool includeFinancialServices = true,
  }) async {
    if (categorySlug == 'financial_services' && !includeFinancialServices) {
      return const [];
    }
    try {
      final countryCode = await _getCountryCode();
      var query = _client.from(TableNames.needCapabilities).select();
      if (categorySlug != null) {
        query = query.eq('category_slug', categorySlug) as dynamic;
      }
      final data = await (query as PostgrestFilterBuilder)
          .eq('is_active', true)
          .order('sort_order', ascending: true)
          .order('service_sort_order', ascending: true)
          .order('name', ascending: true);

      return _dedupeBySlug(
        (data as List)
            .map((e) => NeedCapability.fromMap(e, countryCode: countryCode))
            .where((capability) =>
                includeFinancialServices ||
                capability.categorySlug != 'financial_services')
            .toList(),
      );
    } catch (_) {
      if (categorySlug != null) {
        return _dedupeBySlug(NeedCapability.defaults
            .where((c) => c.categorySlug == categorySlug)
            .toList());
      }
      return _dedupeBySlug(NeedCapability.defaults);
    }
  }

  List<T> _dedupeBySlug<T>(List<T> items) {
    final seen = <String>{};
    final result = <T>[];
    for (final item in items) {
      final slug = switch (item) {
        final NeedCategory category => category.slug,
        final NeedCapability capability => capability.slug,
        _ => item.toString(),
      };
      if (seen.add(slug)) result.add(item);
    }
    return result;
  }

  /// Create a need request
  Future<String> createRequest({
    required String title,
    required String specification,
    required String categorySlug,
    required String categoryName,
    String? capabilitySlug,
    Map<String, dynamic> details = const {},
    required int budget,
    required String currency,
    required String location,
    required String urgency,
    required String country,
  }) async {
    try {
      final data = await _client
          .from(TableNames.needsRequests)
          .insert({
            'requester_id': _uid,
            'title': title.trim(),
            'specification': specification.trim(),
            'category_slug': categorySlug,
            'category': categoryName,
            if (capabilitySlug != null) 'capability_slug': capabilitySlug,
            'details': details,
            'budget': budget,
            'currency': currency,
            'location': location.trim(),
            'urgency': urgency,
            'country': country,
          })
          .select('request_id')
          .single();

      return data['request_id'] as String;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  /// Fetch recent requests owned by the signed-in user for reusable form
  /// suggestions. The explicit requester filter also keeps this query scoped
  /// to the current user's own drafts.
  Future<List<NeedsListing>> getMyRecentRequests({int limit = 12}) async {
    try {
      final data = await _client
          .from(TableNames.needsRequests)
          .select(
            'request_id, title, specification, category, category_slug, '
            'capability_slug, details, budget, currency, location, urgency, listed_at',
          )
          .eq('requester_id', _uid)
          .order('listed_at', ascending: false)
          .limit(limit);

      return (data as List)
          .map((row) => NeedsListing.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  /// Get public or private offers for a need request
  Future<List<NeedOffer>> getOffers(String needId) async {
    try {
      final data = await _client.rpc(
        RpcNames.getPublicNeedOffers,
        params: {'p_need_id': needId},
      );

      return (data as List).map((e) => NeedOffer.fromMap(e)).toList();
    } catch (e) {
      return const [];
    }
  }

  /// Place an offer on a Need request
  Future<String> makeOffer({
    required String needId,
    required int price,
    required String currency,
    required String timelineText,
    required String message,
  }) async {
    try {
      final data = await _client
          .from(TableNames.needOffers)
          .insert({
            'need_id': needId,
            'offer_maker_id': _uid,
            'price': price,
            'currency': currency,
            'timeline_text': timelineText.trim(),
            'message': message.trim(),
          })
          .select('id')
          .single();

      return data['id'] as String;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  /// Accept an offer on a Need request
  Future<String> acceptOffer({
    required String needId,
    required String offerId,
  }) async {
    try {
      final result = await _client.rpc(
        RpcNames.acceptNeedOffer,
        params: {
          'p_need_id': needId,
          'p_offer_id': offerId,
        },
      );
      return result as String;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  /// Unlock contact details for an accepted offer
  Future<String> unlockContact({required String offerId}) async {
    try {
      final result = await _client.rpc(
        RpcNames.unlockNeedContact,
        params: {'p_offer_id': offerId},
      );
      return result as String;
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  /// Check user provider capabilities
  Future<List<String>> getUserCapabilities() async {
    try {
      final userId = currentViewerId;
      if (userId == null) return const [];
      final data = await _client
          .from(TableNames.providerCapabilities)
          .select('capability_slug')
          .eq('user_id', userId);

      return (data as List).map((e) => e['capability_slug'] as String).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Returns active categories added since this account was created that the
  /// user has not explored or added a capability for.
  Future<List<NeedCategory>> getNewCategoriesForCurrentUser() async {
    try {
      final userId = currentViewerId;
      if (userId == null) return const [];

      final profile = await _client
          .from(TableNames.profiles)
          .select('created_at,country')
          .eq('id', userId)
          .maybeSingle();
      final memberSince = DateTime.tryParse(
        profile?['created_at'] as String? ?? '',
      );
      if (memberSince == null) return const [];

      final countryCode = profile?['country'] as String?;
      final rows = await _client
          .from(TableNames.needCategories)
          .select()
          .eq('is_active', true)
          .gt('created_at', memberSince.toIso8601String())
          .order('sort_order', ascending: true);
      final categories = (rows as List)
          .map((row) => NeedCategory.fromMap(
                Map<String, dynamic>.from(row as Map),
                countryCode: countryCode,
              ))
          .toList();
      if (categories.isEmpty) return const [];

      final categorySlugs =
          categories.map((category) => category.slug).toList();
      final capabilityRows = await _client
          .from(TableNames.providerCapabilities)
          .select('need_capabilities!inner(category_slug)')
          .eq('user_id', userId);
      final capabilityCategories = (capabilityRows as List)
          .map((row) => row['need_capabilities'])
          .whereType<Map>()
          .map((capability) => capability['category_slug'] as String?)
          .whereType<String>()
          .toSet();

      final interestRows = await _client
          .from(TableNames.userInterests)
          .select('category_slug')
          .eq('user_id', userId)
          .inFilter('kind', ['explicit', 'follow'])
          .inFilter('category_slug', categorySlugs);
      final eventRows = await _client
          .from(TableNames.userInterestEvents)
          .select('category_slug')
          .eq('user_id', userId)
          .inFilter('category_slug', categorySlugs);
      final exploredCategories = {
        ...capabilityCategories,
        ...(interestRows as List).map((row) => row['category_slug'] as String),
        ...(eventRows as List).map((row) => row['category_slug'] as String),
      };

      return categories
          .where((category) => !exploredCategories.contains(category.slug))
          .toList();
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  /// Add a self-declared capability
  Future<void> addCapability(String capabilitySlug) async {
    try {
      await _client.from(TableNames.providerCapabilities).upsert({
        'user_id': _uid,
        'capability_slug': capabilitySlug,
        'verification_level': 'self_declared',
      });
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }

  /// Get personalized 'For You' needs.
  ///
  /// If the network is offline or the RPC fails, return the last successful
  /// fallback results from the session cache so the user keeps seeing recently
  /// loaded content instead of an empty screen.
  Future<List<NeedsListing>> getForYouNeeds(
      {String country = 'UG', int limit = 10}) async {
    final cached = _sessionForYouNeeds[country];
    if (cached != null && cached.isNotEmpty) {
      return List<NeedsListing>.from(cached);
    }

    try {
      final data = await _client.rpc(
        RpcNames.getForYouNeeds,
        params: {'p_country': country, 'p_limit': limit},
      );
      final listings = (data as List)
          .map((e) => NeedsListing.fromMap(e as Map<String, dynamic>))
          .toList();
      _sessionForYouNeeds[country] = listings;
      OfflineService().reportRequestSuccess();
      return listings;
    } catch (error) {
      OfflineService().reportRequestFailure(error);
      final fallback = _sessionForYouNeeds[country];
      if (fallback != null && fallback.isNotEmpty) {
        return List<NeedsListing>.from(fallback);
      }

      try {
        final fallbackRows = await _client
            .from('v_needs_listings')
            .select()
            .order('listed_at', ascending: false)
            .limit(limit);
        final listings = (fallbackRows as List)
            .map((e) => NeedsListing.fromMap(e as Map<String, dynamic>))
            .toList();
        if (listings.isNotEmpty) {
          _sessionForYouNeeds[country] = listings;
          OfflineService().reportRequestSuccess();
        }
        return listings;
      } catch (fallbackError) {
        OfflineService().reportRequestFailure(fallbackError);
        final lastKnown = _sessionForYouNeeds[country];
        if (lastKnown != null && lastKnown.isNotEmpty) {
          return List<NeedsListing>.from(lastKnown);
        }
        return const [];
      }
    }
  }

  /// Record interest event for personalization
  Future<void> recordInterestEvent(String categorySlug, String event) async {
    try {
      if (currentViewerId == null) return;
      await _client.rpc(
        RpcNames.recordInterestEvent,
        params: {'p_category_slug': categorySlug, 'p_event': event},
      );
    } catch (e) {
      throw parseSupabaseError(e);
    }
  }
}

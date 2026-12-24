// lib/features/pricing/data/subscription_price_repository.dart

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/country_constants.dart';

/// Holds live prices for a single country fetched from `subscription_prices`.
class SubscriptionPriceData {
  const SubscriptionPriceData({
    required this.countryCode,
    required this.currencyCode,
    required this.providerAmount,
    required this.proAmount,
    required this.providerMinorUnits,
    required this.proMinorUnits,
    this.dailyProviderAmount = 0,
    this.weeklyProviderAmount = 0,
    this.monthlyProviderAmount = 0,
    this.dailyProviderEnabled = false,
    this.weeklyProviderEnabled = false,
    this.monthlyProviderEnabled = false,
  });

  final String countryCode;
  final String currencyCode;
  final double providerAmount;
  final double proAmount;
  final int providerMinorUnits;
  final int proMinorUnits;
  final double dailyProviderAmount;
  final double weeklyProviderAmount;
  final double monthlyProviderAmount;
  final bool dailyProviderEnabled;
  final bool weeklyProviderEnabled;
  final bool monthlyProviderEnabled;

  String formatProviderAmount(double amount) => '${_fmt(amount)} $currencyCode';

  /// Formatted display strings, e.g. "UGX 19,900"
  String get providerAmountFormatted => '${_fmt(providerAmount)} $currencyCode';

  String get proAmountFormatted => '${_fmt(proAmount)} $currencyCode';

  static String _fmt(double v) {
    // Integer-safe: show comma-separated whole number
    final asInt = v.round();
    return asInt.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (m) => ',',
        );
  }

  /// Build fallback from hardcoded [CountryInfo] constants so the app
  /// always has usable values even when offline or before the DB row exists.
  factory SubscriptionPriceData.fromCountryInfo(CountryInfo info) {
    // Parse amounts from the formatted strings stored in constants,
    // e.g. "UGX 19,900"  →  19900
    double parsePriceStr(String formatted) {
      final stripped = formatted
          .replaceAll(RegExp(r'[A-Z]+'), '')
          .replaceAll(',', '')
          .trim();
      return double.tryParse(stripped) ?? 0;
    }

    final provider = parsePriceStr(info.providerPriceFormatted);
    final pro = parsePriceStr(info.proPriceFormatted);
    return SubscriptionPriceData(
      countryCode: info.code,
      currencyCode: info.currency,
      providerAmount: provider,
      proAmount: pro,
      providerMinorUnits: provider.round(),
      proMinorUnits: pro.round(),
    );
  }
}

/// Fetches subscription prices from the `subscription_prices` table.
/// Results are cached in memory for [_ttl] to avoid repeated round-trips
/// while navigating the pricing page.
@lazySingleton
class SubscriptionPriceRepository {
  SubscriptionPriceRepository(this._client);

  final SupabaseClient _client;

  static const _ttl = Duration(minutes: 5);
  final Map<String, _CacheEntry> _cache = {};

  /// Returns DB prices for [countryCode], or falls back to hardcoded
  /// [CountryInfo] values on any error so the UI is never blocked.
  Future<SubscriptionPriceData> getPricesForCountry(
    String countryCode, {
    bool forceRefresh = false,
  }) async {
    final upper = countryCode.toUpperCase();
    final entry = _cache[upper];
    if (!forceRefresh &&
        entry != null &&
        DateTime.now().isBefore(entry.expiresAt)) {
      return entry.data;
    }

    final info = EastAfricaCountries.findByCode(upper);
    var currency = info.currency;
    final fallback = SubscriptionPriceData.fromCountryInfo(info);
    var provider = fallback.providerAmount;
    var pro = fallback.proAmount;
    var providerMinor = fallback.providerMinorUnits;
    var proMinor = fallback.proMinorUnits;

    // Keep the legacy subscription prices independent from the provider plan
    // options. A missing/failed legacy query must not hide the new durations.
    try {
      final rows = await _client
          .from(TableNames.subscriptionPrices)
          .select('plan, price_amount, price_minor_units, currency_code')
          .eq('country_code', upper);
      for (final row in (rows as List<dynamic>)) {
        final plan = row['plan'] as String?;
        final amount = (row['price_amount'] as num?)?.toDouble();
        final minor = (row['price_minor_units'] as num?)?.toInt();
        if (row['currency_code'] is String) {
          currency = row['currency_code'] as String;
        }
        if (amount == null || minor == null) continue;
        if (plan == 'provider' || plan == 'lender') {
          provider = amount;
          providerMinor = minor;
        } else if (plan == 'pro') {
          pro = amount;
          proMinor = minor;
        }
      }
    } catch (_) {
      // The country constants remain the fallback for legacy plans.
    }

    double daily = 0;
    double weekly = 0;
    double monthly = 0;
    bool dailyEnabled = false;
    bool weeklyEnabled = false;
    bool monthlyEnabled = false;
    try {
      final options = await _client
          .from('provider_plan_options')
          .select('duration_type, price_minor_units, currency_code, enabled')
          .eq('country_code', upper)
          .eq('enabled', true);
      for (final row in (options as List<dynamic>)) {
        final duration = row['duration_type']?.toString();
        final amount = (row['price_minor_units'] as num?)?.toDouble() ?? 0;
        if (row['currency_code'] is String) {
          currency = row['currency_code'] as String;
        }
        if (duration == 'daily') {
          daily = amount;
          dailyEnabled = true;
        } else if (duration == 'weekly') {
          weekly = amount;
          weeklyEnabled = true;
        } else if (duration == 'monthly') {
          monthly = amount;
          monthlyEnabled = true;
        }
      }
    } catch (_) {
      // Older deployments do not expose provider_plan_options yet.
    }

    final data = SubscriptionPriceData(
      countryCode: upper,
      currencyCode: currency,
      providerAmount: provider,
      proAmount: pro,
      providerMinorUnits: providerMinor,
      proMinorUnits: proMinor,
      dailyProviderAmount: daily,
      weeklyProviderAmount: weekly,
      monthlyProviderAmount: monthly,
      dailyProviderEnabled: dailyEnabled,
      weeklyProviderEnabled: weeklyEnabled,
      monthlyProviderEnabled: monthlyEnabled,
    );

    _cache[upper] = _CacheEntry(
      data: data,
      expiresAt: DateTime.now().add(_ttl),
    );
    return data;
  }

  /// Clears cached entry for a country (e.g. after admin save propagates).
  void invalidate(String countryCode) =>
      _cache.remove(countryCode.toUpperCase());

  /// Clears the entire in-memory cache.
  void invalidateAll() => _cache.clear();
}

class _CacheEntry {
  const _CacheEntry({required this.data, required this.expiresAt});
  final SubscriptionPriceData data;
  final DateTime expiresAt;
}

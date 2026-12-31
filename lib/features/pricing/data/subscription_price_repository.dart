import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Prices and availability returned by the backend for one country.
class SubscriptionPriceData {
  const SubscriptionPriceData({
    required this.countryCode,
    required this.currencyCode,
    required this.providerAmount,
    required this.proAmount,
    required this.providerMinorUnits,
    required this.proMinorUnits,
    required this.providerEnabled,
    required this.proEnabled,
    required this.dailyProviderAmount,
    required this.weeklyProviderAmount,
    required this.monthlyProviderAmount,
    required this.dailyProviderEnabled,
    required this.weeklyProviderEnabled,
    required this.monthlyProviderEnabled,
  });

  final String countryCode;
  final String currencyCode;
  final double providerAmount;
  final double proAmount;
  final int providerMinorUnits;
  final int proMinorUnits;
  final bool providerEnabled;
  final bool proEnabled;
  final double dailyProviderAmount;
  final double weeklyProviderAmount;
  final double monthlyProviderAmount;
  final bool dailyProviderEnabled;
  final bool weeklyProviderEnabled;
  final bool monthlyProviderEnabled;

  String formatProviderAmount(double amount) => _formatCurrencyAmount(amount);

  String get providerAmountFormatted => _formatCurrencyAmount(providerAmount);

  String get proAmountFormatted => _formatCurrencyAmount(proAmount);

  String _formatCurrencyAmount(double amount) {
    final formattedAmount = _fmt(amount);
    final currency = currencyCode.trim().toUpperCase();
    return currency.isEmpty ? formattedAmount : '$currency $formattedAmount';
  }

  static String _fmt(double value) => value.round().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

  factory SubscriptionPriceData.unavailable(String countryCode) =>
      SubscriptionPriceData(
        countryCode: countryCode,
        currencyCode: '',
        providerAmount: 0,
        proAmount: 0,
        providerMinorUnits: 0,
        proMinorUnits: 0,
        providerEnabled: false,
        proEnabled: false,
        dailyProviderAmount: 0,
        weeklyProviderAmount: 0,
        monthlyProviderAmount: 0,
        dailyProviderEnabled: false,
        weeklyProviderEnabled: false,
        monthlyProviderEnabled: false,
      );
}

/// Fetches admin-configured Provider and Pro prices from backend tables.
@lazySingleton
class SubscriptionPriceRepository {
  SubscriptionPriceRepository(this._client);

  final SupabaseClient _client;
  static const _ttl = Duration(minutes: 5);
  final Map<String, _CacheEntry> _cache = {};

  Future<SubscriptionPriceData> getPricesForCountry(
    String countryCode, {
    bool forceRefresh = false,
  }) async {
    final upper = countryCode.toUpperCase();
    final cached = _cache[upper];
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().isBefore(cached.expiresAt)) {
      return cached.data;
    }

    var currency = '';
    final options = await _client
        .from('provider_plan_options')
        .select('duration_type, price_minor_units, currency_code, enabled')
        .eq('country_code', upper)
        .eq('enabled', true);

    var daily = 0.0;
    var weekly = 0.0;
    var monthly = 0.0;
    var dailyEnabled = false;
    var weeklyEnabled = false;
    var monthlyEnabled = false;
    for (final row in (options as List<dynamic>)) {
      final duration = row['duration_type']?.toString();
      final amount = (row['price_minor_units'] as num?)?.toDouble() ?? 0;
      final rowCurrency = row['currency_code'] as String?;
      if (rowCurrency != null && rowCurrency.isNotEmpty) currency = rowCurrency;
      if (amount <= 0) continue;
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

    final proOptions = await _client
        .from('pro_membership_options')
        .select('price_minor_units, currency_code, enabled')
        .eq('country_code', upper)
        .eq('enabled', true);

    var pro = 0.0;
    var proMinor = 0;
    var proEnabled = false;
    for (final row in (proOptions as List<dynamic>)) {
      final minor = (row['price_minor_units'] as num?)?.toInt();
      final rowCurrency = row['currency_code'] as String?;
      if (rowCurrency != null && rowCurrency.isNotEmpty) currency = rowCurrency;
      if (minor == null || minor <= 0) continue;
      pro = minor.toDouble();
      proMinor = minor;
      proEnabled = row['enabled'] == true;
    }

    final data = SubscriptionPriceData(
      countryCode: upper,
      currencyCode: currency,
      providerAmount: monthly,
      proAmount: pro,
      providerMinorUnits: monthly.round(),
      proMinorUnits: proMinor,
      providerEnabled: monthlyEnabled,
      proEnabled: proEnabled,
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

  void invalidate(String countryCode) =>
      _cache.remove(countryCode.toUpperCase());

  void invalidateAll() => _cache.clear();
}

class _CacheEntry {
  const _CacheEntry({required this.data, required this.expiresAt});
  final SubscriptionPriceData data;
  final DateTime expiresAt;
}

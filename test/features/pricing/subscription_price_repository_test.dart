import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nipanze/features/pricing/data/subscription_price_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('formats subscription amounts with currency first for each currency',
      () {
    const prices = SubscriptionPriceData(
      countryCode: 'KE',
      currencyCode: 'kes',
      providerAmount: 1990,
      proAmount: 34900,
      providerMinorUnits: 1990,
      proMinorUnits: 34900,
      providerEnabled: true,
      proEnabled: true,
      dailyProviderAmount: 1990,
      weeklyProviderAmount: 5970,
      monthlyProviderAmount: 19900,
      dailyProviderEnabled: true,
      weeklyProviderEnabled: true,
      monthlyProviderEnabled: true,
    );

    expect(prices.formatProviderAmount(1990), 'KES 1,990');
    expect(prices.formatProviderAmount(5970), 'KES 5,970');
    expect(prices.providerAmountFormatted, 'KES 1,990');
    expect(prices.proAmountFormatted, 'KES 34,900');
  });

  test('loads Provider and Pro prices from admin-configured options', () async {
    final requestedTables = <String>[];
    final httpClient = MockClient((request) async {
      final table = request.url.pathSegments.last;
      requestedTables.add(table);
      final rows = switch (table) {
        'provider_plan_options' => [
            {
              'duration_type': 'daily',
              'price_minor_units': 1990,
              'currency_code': 'UGX',
              'enabled': true,
            },
            {
              'duration_type': 'weekly',
              'price_minor_units': 5970,
              'currency_code': 'UGX',
              'enabled': true,
            },
            {
              'duration_type': 'monthly',
              'price_minor_units': 19900,
              'currency_code': 'UGX',
              'enabled': true,
            },
          ],
        'pro_membership_options' => [
            {
              'price_minor_units': 34900,
              'currency_code': 'UGX',
              'enabled': true,
            },
          ],
        _ => throw StateError('Unexpected table request: $table'),
      };
      return http.Response(
        jsonEncode(rows),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    });
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      httpClient: httpClient,
    );

    try {
      final prices =
          await SubscriptionPriceRepository(client).getPricesForCountry('UG');

      expect(requestedTables, [
        'provider_plan_options',
        'pro_membership_options',
      ]);
      expect(prices.dailyProviderAmount, 1990);
      expect(prices.weeklyProviderAmount, 5970);
      expect(prices.monthlyProviderAmount, 19900);
      expect(prices.proAmount, 34900);
      expect(prices.currencyCode, 'UGX');
      expect(prices.proEnabled, isTrue);
      expect(prices.proAmountFormatted, 'UGX 34,900');
      expect(prices.providerAmountFormatted, 'UGX 19,900');
      expect(prices.formatProviderAmount(450), 'UGX 450');
    } finally {
      await client.dispose();
    }
  });
}

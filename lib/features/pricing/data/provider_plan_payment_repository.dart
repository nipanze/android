import 'package:supabase_flutter/supabase_flutter.dart';

class ProviderPlanPaymentRepository {
  ProviderPlanPaymentRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> verifyPayment(String reference) async {
    final response = await _client.functions.invoke(
      'pesajet-checkout',
      body: {
        'action': 'verify',
        'product': 'provider_plan',
        'reference': reference,
      },
    );
    final data = response.data;
    if (response.status < 200 ||
        response.status >= 300 ||
        data is! Map) {
      throw StateError(
        data is Map
            ? data['error']?.toString() ?? 'Could not verify payment status.'
            : 'Could not verify payment status.',
      );
    }
    return data.cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> verifyLatestPendingPayment() async {
    final response = await _client.functions.invoke(
      'pesajet-checkout',
      body: {
        'action': 'verify_latest',
        'product': 'provider_plan',
      },
    );
    final data = response.data;
    if (response.status < 200 ||
        response.status >= 300 ||
        data is! Map) {
      throw StateError(
        data is Map
            ? data['error']?.toString() ??
                'Could not verify the pending Provider Plan payment.'
            : 'Could not verify the pending Provider Plan payment.',
      );
    }
    return data.cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> initializePayment({
    required String durationType,
    required String reference,
    required String provider,
    required String phoneNumber,
    required int expectedAmountMinorUnits,
    required String expectedCurrencyCode,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Sign in before starting a Provider Plan payment.');
    }
    final pending = await _client
        .from('provider_plan_payments')
        .select(
          'provider_tx_ref, amount_minor_units, currency_code, duration_type, status',
        )
        .eq('user_id', userId)
        .eq('duration_type', durationType)
        .eq('status', 'pending')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    final Map<String, dynamic> payment;
    if (pending != null) {
      payment = pending;
    } else {
      final created = await _client.rpc(
          'create_provider_plan_payment',
          params: {
            'p_duration_type': durationType,
            'p_tx_ref': reference,
          },
        );
      if (created is! Map) {
        throw StateError('Could not create the Provider Plan payment.');
      }
      payment = created.cast<String, dynamic>();
    }
    if (payment['duration_type'] != durationType ||
        payment['amount_minor_units'] != expectedAmountMinorUnits ||
        payment['currency_code']?.toString().toUpperCase() !=
            expectedCurrencyCode.toUpperCase()) {
      throw StateError(
        'The configured Provider Plan price changed. Refresh the pricing page before paying.',
      );
    }
    final paymentReference = payment['provider_tx_ref']?.toString();
    if (payment['status'] == 'already_confirmed') {
      return {
        'verified': true,
        'status': 'already_confirmed',
        'reference': paymentReference,
      };
    }
    if (payment['status'] != 'pending' ||
        paymentReference == null ||
        paymentReference.isEmpty) {
      throw StateError('Could not prepare the Provider Plan payment.');
    }

    final response = await _client.functions.invoke(
      'pesajet-checkout',
      body: {
        'action': 'initialize',
        'product': 'provider_plan',
        'reference': paymentReference,
        'phoneNumber': phoneNumber,
        'provider': provider,
      },
    );
    final data = response.data;
    if (response.status < 200 ||
        response.status >= 300 ||
        data is! Map ||
        (data['status'] != 'pending' &&
            !(data['verified'] == true &&
                data['status'] == 'already_confirmed'))) {
      throw StateError(
        data is Map
            ? data['error']?.toString() ??
                'Could not initialize the Provider Plan payment.'
            : 'Could not initialize the Provider Plan payment.',
      );
    }
    return data.cast<String, dynamic>();
  }
}

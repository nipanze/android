import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/core/errors/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('userFacingErrorMessage', () {
    test('returns message directly for AppException', () {
      const exception = KycRequiredException();
      expect(userFacingErrorMessage(exception),
          'Verification is required before continuing.');
    });

    test('never leaks raw text for unknown errors', () {
      final message = userFacingErrorMessage(Exception('internal_sql_detail'));
      expect(message.toLowerCase(), isNot(contains('internal_sql_detail')));
    });
  });

  group('parseSupabaseError', () {
    test('keeps Edge Function not-found errors distinct from offline errors',
        () {
      final result = parseSupabaseError(const FunctionException(
        status: 404,
        details: {'error': 'Function not found'},
      ));
      expect(result, isA<DatabaseException>());
      expect(result, isNot(isA<NetworkException>()));
      expect(result.message, 'Payment service is not deployed on the server.');
    });

    test('keeps Edge Function gateway errors distinct from offline errors', () {
      final result = parseSupabaseError(const FunctionException(
        status: 502,
        details: {'error': 'Gateway unavailable'},
      ));
      expect(result, isA<DatabaseException>());
      expect(result, isNot(isA<NetworkException>()));
      expect(result.message, 'Gateway unavailable');
    });

    test('does not report browser XHR errors as confirmed offline status', () {
      final result = parseSupabaseError(Exception('XMLHttpRequest error'));
      expect(result, isA<DatabaseException>());
      expect(result, isNot(isA<NetworkException>()));
      expect(result.message, contains('Could not reach the payment service'));
    });

    test('maps network failures to NetworkException', () {
      final result = parseSupabaseError(const SocketException('no route'));
      expect(result, isA<NetworkException>());

      final timeout = parseSupabaseError(TimeoutException('slow'));
      expect(timeout, isA<NetworkException>());
    });

    test('maps NIPANZE_KYC_REQUIRED to KycRequiredException', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'NIPANZE_KYC_REQUIRED',
        code: 'P0001',
      ));
      expect(result, isA<KycRequiredException>());
    });

    test('maps NIPANZE_SUBSCRIPTION_REQUIRED to SubscriptionRequiredException',
        () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'NIPANZE_LENDER_SUBSCRIPTION_REQUIRED',
        code: 'P0001',
      ));
      expect(result, isA<SubscriptionRequiredException>());
      expect(result.message,
          'A Provider subscription is required for this action.');
    });

    test('maps legacy lender bid subscription failures to Provider or Pro', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_SUBSCRIPTION_REQUIRED: A Lender or Pro subscription is required to make bids.',
        code: 'P0014',
      ));
      expect(result, isA<SubscriptionRequiredException>());
      expect(result.message, contains('Provider or Pro'));
    });

    test('maps Provider bid subscription failures to Provider or Pro', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_SUBSCRIPTION_REQUIRED: A Provider or Pro subscription is required to make bids.',
        code: 'P0014',
      ));
      expect(result, isA<SubscriptionRequiredException>());
      expect(result.message, contains('Provider or Pro'));
    });

    test('maps inactive Provider and Pro offer entitlement clearly', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_SUBSCRIPTION_REQUIRED: An active Provider Plan or Pro membership is required to make offers.',
        code: 'P0204',
      ));
      expect(result, isA<DatabaseException>());
      expect(
        result.message,
        'An active Provider Plan or Pro membership is required to make offers.',
      );
    });

    test('maps blocked offer failures to a clear validation message', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'NIPANZE_BLOCKED: You cannot make a bid on this listing.',
        code: 'P0017',
      ));
      expect(result, isA<ValidationException>());
      expect(result.message, 'You cannot make an offer on this request.');
    });

    test('maps stale listing acceptance failures to a clear message', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_LISTING_NOT_ACTIVE_OR_EXPIRED: This listing is no longer accepting offers.',
        code: 'P0022',
      ));
      expect(result.message, 'This listing is no longer accepting offers.');
    });

    test('maps NIPANZE_PRO_REQUIRED to Pro subscription error', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'NIPANZE_PRO_REQUIRED',
        code: 'P0104',
      ));
      expect(result, isA<SubscriptionRequiredException>());
      expect(result.message, contains('Pro'));
    });

    test('maps NIPANZE_SELF_OFFER to ValidationException', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'NIPANZE_SELF_OFFER',
        code: 'P0112',
      ));
      expect(result, isA<ValidationException>());
    });

    test('maps NIPANZE_MAX_REQUESTS to DatabaseException', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'NIPANZE_MAX_REQUESTS',
        code: 'P0001',
      ));
      expect(result, isA<DatabaseException>());
      expect(result.message, contains('active request limit'));
    });

    test('maps Provider Plan request cap to actionable message', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_MAX_REQUESTS: You have reached your limit of 8 active requests. Close an existing request to create another.',
        code: 'P0002',
      ));
      expect(
        result.message,
        'You have reached your limit of 8 active requests. '
        'Close an existing request to create another.',
      );
    });

    test('maps Provider Plan response cap to actionable message', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_MAX_RESPONSES: You have reached your limit of 10 active responses. Close an existing response to make another offer.',
        code: 'P0002',
      ));
      expect(
        result.message,
        'You have reached your limit of 10 active responses. '
        'Close an existing response to make another offer.',
      );
    });

    test('maps expired Provider Plan to renewal message', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_PROVIDER_PLAN_EXPIRED: Your Provider Plan has expired. Renew to continue making new offers. Your existing activities remain accessible.',
        code: 'P0204',
      ));
      expect(
        result.message,
        'Your Provider Plan has expired. Renew to continue making new offers. '
        'Your existing activities remain accessible.',
      );
    });

    test('maps expired Pro membership to renewal message', () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'NIPANZE_PRO_PLAN_EXPIRED: Your Pro membership has expired. Renew to continue making new offers. Your existing activities remain accessible.',
        code: 'P0204',
      ));
      expect(
        result.message,
        'Your Pro membership has expired. Renew to continue making new offers. '
        'Your existing activities remain accessible.',
      );
    });

    test('maps generic 23505 to duplicate entry error', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'duplicate key value',
        code: '23505',
      ));
      expect(result, isA<DatabaseException>());
    });

    test('maps PGRST116 to ListingNotFoundException', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'no rows',
        code: 'PGRST116',
      ));
      expect(result, isA<ListingNotFoundException>());
    });

    test('maps forex not enabled code to PermissionException', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'forex disabled',
        code: 'P0102',
      ));
      expect(result, isA<PermissionException>());
      expect(result.message, contains('Forex is not yet enabled'));
    });

    test('maps storage policy violations to PermissionException', () {
      final result = parseSupabaseError(const StorageException(
        'new row violates row-level security policy',
        statusCode: '403',
      ));
      expect(result, isA<PermissionException>());
    });

    test('maps P0213 evidence upload limit to rate-limit ValidationException',
        () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'Evidence upload limit reached. Try again later.',
        code: 'P0213',
      ));
      expect(result, isA<ValidationException>());
      expect(
        result.message,
        'Evidence upload limit reached. Please try again later.',
      );
    });

    test('disambiguates P0213 capability verification errors from upload limit',
        () {
      final result = parseSupabaseError(const PostgrestException(
        message:
            'Cannot declare provider capability: identity_verification_required',
        code: 'P0213',
      ));
      expect(result, isA<ValidationException>());
      expect(result.message, contains('Verify your identity'));
    });

    test('maps P0221 capability verification errors accurately', () {
      final phoneResult = parseSupabaseError(const PostgrestException(
        message:
            'Cannot declare provider capability: phone_verification_required',
        code: 'P0221',
      ));
      expect(phoneResult, isA<ValidationException>());
      expect(phoneResult.message, contains('Verify your phone number'));

      final providerResult = parseSupabaseError(const PostgrestException(
        message:
            'Cannot declare provider capability: provider_verification_required',
        code: 'P0221',
      ));
      expect(providerResult, isA<ValidationException>());
      expect(
          providerResult.message, contains('Complete provider verification'));
    });

    test('maps 23514 market and plan category restrictions clearly', () {
      final offerResult = parseSupabaseError(const PostgrestException(
        message: 'This category is not available for offers in market UG.',
        code: '23514',
      ));
      expect(offerResult, isA<ValidationException>());
      expect(
        offerResult.message,
        'This category is not available for offers in your current market or plan.',
      );

      final postResult = parseSupabaseError(const PostgrestException(
        message:
            'Category health_medical is not available for posting in market KE.',
        code: '23514',
      ));
      expect(postResult, isA<ValidationException>());
      expect(
        postResult.message,
        'This category is not available for posting in your current market or plan.',
      );

      final providerResult = parseSupabaseError(const PostgrestException(
        message:
            'Provider service category for capability legal_advice is not available in the provider market.',
        code: '23514',
      ));
      expect(providerResult, isA<ValidationException>());
      expect(
        providerResult.message,
        'This service category is not available in your current market or plan.',
      );
    });

    test('maps P0205 evidence size/type and folder errors clearly', () {
      final typeResult = parseSupabaseError(const PostgrestException(
        message: 'Evidence must be JPG, PNG, or PDF and no larger than 5 MB.',
        code: 'P0205',
      ));
      expect(typeResult, isA<ValidationException>());
      expect(
        typeResult.message,
        'Evidence must be a JPG, PNG, or PDF file no larger than 5 MB.',
      );

      final folderResult = parseSupabaseError(const PostgrestException(
        message: 'Evidence must use the provider capability folder.',
        code: 'P0205',
      ));
      expect(folderResult, isA<ValidationException>());
      expect(
        folderResult.message,
        'A company document could not be verified. Replace it and try again.',
      );
    });

    test('falls back to generic DatabaseException', () {
      final result = parseSupabaseError(const PostgrestException(
        message: 'some unknown db problem',
        code: 'XX000',
      ));
      expect(result, isA<DatabaseException>());
      expect(result.message, 'Something went wrong. Please try again.');
    });
  });
}

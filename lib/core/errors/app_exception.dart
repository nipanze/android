import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;
import 'package:supabase_flutter/supabase_flutter.dart' as sb
    show AuthException;

/// Typed exception hierarchy for Nipanze.
/// All exceptions carry a user-friendly [message] — internal codes are never shown to users.
abstract class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'You’re offline · Connect to continue.',
  ]);
}

class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.code});
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class PermissionException extends AppException {
  const PermissionException(
      [super.message = 'You do not have permission to perform this action.']);
}

class KycRequiredException extends AppException {
  const KycRequiredException()
      : super('Verification is required before continuing.');
}

class SubscriptionRequiredException extends AppException {
  const SubscriptionRequiredException(String plan)
      : super('A $plan subscription is required for this action.');
}

class ListingNotFoundException extends AppException {
  const ListingNotFoundException() : super('This request could not be found.');
}

String userFacingErrorMessage(Object error) {
  if (error is AppException) return error.message;
  return parseSupabaseError(error).message;
}

/// Returns true when [message] corresponds to a network/offline error.
/// Used by UI layers to suppress duplicate SnackBars when the global
/// [OfflineConnectionListener] has already shown an offline notification.
bool isNetworkErrorMessage(String message) =>
    message.contains('offline') ||
    message.contains('Connect to continue') ||
    message.contains('Check your internet');

/// Parses Supabase exceptions into user-friendly [AppException]s.
/// Raw Supabase error codes and messages are NEVER returned to the UI.
AppException parseSupabaseError(Object error) {
  if (error is AppException) return error;

  // Handle Edge Function HTTP errors before generic string matching so that
  // real server errors (400/401/404/409/500/502) are never misclassified as
  // "You're offline · Connect to continue." on Flutter Web.
  if (error is FunctionException) {
    final details = error.details;
    if (error.status == 404) {
      return const DatabaseException(
        'Payment service is not deployed on the server.',
      );
    }
    Map<dynamic, dynamic>? detailsMap;
    if (details is Map) {
      detailsMap = details;
    } else if (details is String && details.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(details);
        if (decoded is Map) detailsMap = decoded;
      } catch (_) {
        detailsMap = null;
      }
    }
    if (detailsMap != null && detailsMap['error'] != null) {
      final msg = detailsMap['error'].toString().trim();
      if (msg.isNotEmpty) {
        return error.status == 401
            ? AuthException(msg)
            : DatabaseException(msg);
      }
    }
    if (error.status >= 500) {
      final raw = details?.toString().toLowerCase() ?? '';
      if (raw.contains('name resolution failed') ||
          error.status == 502 ||
          error.status == 503 ||
          error.status == 504) {
        return const DatabaseException(
          'Payment service is temporarily unavailable. Please try again later.',
        );
      }
    }
    final reason = error.reasonPhrase?.trim();
    if (reason != null && reason.isNotEmpty) {
      return DatabaseException(reason);
    }
  }

  // Treat low-level network/socket failures as NetworkException so UI shows a
  // clear, actionable message when the app cannot reach the service.
  final errorText = error.toString().toLowerCase();
  if (errorText.contains('clientexception') ||
      errorText.contains('xmlhttprequest error')) {
    return const DatabaseException(
      'Could not reach the payment service. Check your connection or service configuration.',
    );
  }
  try {
    if (error is SocketException) {
      return const NetworkException(
        'You’re offline · Connect to continue.',
      );
    }
    if (error is TimeoutException) {
      return const NetworkException(
        'You’re offline · Connect to continue.',
      );
    }
    if (errorText.contains('connection refused') ||
        errorText.contains('failed host lookup') ||
        errorText.contains('connection timed out') ||
        errorText.contains('connection closed') ||
        errorText.contains('socketexception')) {
      return const NetworkException(
        'You’re offline · Connect to continue.',
      );
    }
  } catch (_) {
    // ignore and fall through to other handlers
  }
  if (error is sb.AuthException) {
    return _parseAuthError(error.message);
  }
  if (error is PostgrestException) {
    return _parsePostgrestError(error.code ?? '', error.message);
  }
  if (error is StorageException) {
    // Storage policy violations (403) surface as StorageException
    final msg = error.message.toLowerCase();
    if (msg.contains('policy') ||
        msg.contains('unauthorized') ||
        msg.contains('403') ||
        msg.contains('violates')) {
      return const PermissionException(
          'Upload permission denied. Please contact support.');
    }
    return const DatabaseException('File upload failed. Please try again.');
  }
  // Supabase web client sometimes wraps StorageException or PostgrestException inside a generic
  // Exception — check the string representation as a fallback.
  final errStr = error.toString().toLowerCase();
  if (errStr.contains('storageerror') ||
      (errStr.contains('storage') && errStr.contains('policy')) ||
      (errStr.contains('storage') && errStr.contains('upload')) ||
      errStr.contains('bucket not found') ||
      errStr.contains('404') ||
      errStr.contains('403')) {
    return const DatabaseException('File upload failed. Please try again.');
  }
  if (errStr.contains('permission denied') || errStr.contains('42501')) {
    return const PermissionException();
  }
  return const DatabaseException('Something went wrong. Please try again.');
}

AppException _parseAuthError(String message) {
  final lower = message.toLowerCase();
  if (lower.contains('invalid login')) {
    return const AuthException('Invalid email or password.');
  }
  if (lower.contains('email not confirmed')) {
    return const AuthException(
        'Please verify your email address before signing in.');
  }
  if (lower.contains('user already registered')) {
    return const AuthException('An account with this email already exists.');
  }
  if (lower.contains('rate limit')) {
    return const AuthException(
        'Too many attempts. Please wait a moment and try again.');
  }
  return const AuthException('Authentication failed. Please try again.');
}

AppException _parsePostgrestError(String code, String message) {
  final forex = _parseForexError(code, message);
  if (forex != null) return forex;

  // Marketplace identity enforcement triggers use P0211. The database blocks
  // the write correctly; surface the reason instead of a generic failure.
  if (code == 'P0211' ||
      message.toLowerCase().contains('identity verification required')) {
    return const KycRequiredException();
  }

  // Provider identity RPCs use P0216 for deliberate, user-correctable
  // validation failures. Keep these distinct from unexpected database errors.
  if (code == 'P0216') {
    final lower = message.toLowerCase();
    if (lower.contains('identity switch is unavailable')) {
      return const ValidationException(
        'This category is already using that identity. Refresh your services and try again.',
      );
    }
    if (lower.contains('switch limit')) {
      return const ValidationException(
        'You have reached the identity switch limit for this category. Try again later.',
      );
    }
    if (lower.contains('provider profiles are disabled') ||
        lower.contains('provider capability profiles are disabled')) {
      return const DatabaseException(
        'Provider identity changes are temporarily unavailable. Please try again later.',
      );
    }
    if (lower.contains('category is unavailable') ||
        lower.contains('unknown or retired provider category')) {
      return const ValidationException(
        'This service category is no longer available. Refresh and choose another category.',
      );
    }
    if (lower.contains('display name is required') ||
        lower.contains('company name is required') ||
        lower.contains(
            'representative details and authorization are required') ||
        lower.contains('invalid identity presentation')) {
      return const ValidationException(
        'Complete the identity name and representative details, then try again.',
      );
    }
    if (lower.contains('choose this identity for the category first') ||
        lower.contains('use the identity switch review')) {
      return const ValidationException(
        'Your saved identity changed. Reopen this category and review the switch again.',
      );
    }
    return const ValidationException(
      'The identity details could not be saved. Check them and try again.',
    );
  }

  // PostgREST reports an unavailable RPC as PGRST202. The app cannot complete
  // an identity switch until the corresponding database patch is installed.
  if (code == 'PGRST202' &&
      message.toLowerCase().contains('switch_provider_identity')) {
    return const DatabaseException(
      'Identity switching is not enabled on the server yet. Apply the provider identity switch database patch, then try again.',
    );
  }
  if (code == 'PGRST202' &&
      message.toLowerCase().contains('save_company_category')) {
    return const DatabaseException(
      'Company profile saving is not enabled on the server yet. Apply the company profile presentation database patch, then try again.',
    );
  }

  // Company category RPC validation codes are emitted by the provider SQL
  // functions. Keep these failures actionable instead of collapsing them to
  // the generic database message.
  if (code == 'P0201') {
    return const ValidationException(
      'The selected company services could not be saved. Refresh the category and try again.',
    );
  }
  if (code == 'P0202') {
    final lower = message.toLowerCase();
    if (lower.contains('choose company')) {
      return const ValidationException(
        'Choose Business / Organization for this category, then try again.',
      );
    }
    return const DatabaseException(
      'Company services are not enabled for this category or market yet.',
    );
  }
  if (code == 'P0203') {
    return const ValidationException(
      'A selected service is no longer available. Refresh the category and try again.',
    );
  }
  if (message.contains('NIPANZE_PROVIDER_PLAN_EXPIRED')) {
    return const DatabaseException(
      'Your Provider Plan has expired. Renew to continue making new offers. '
      'Your existing activities remain accessible.',
    );
  }
  if (message.contains('NIPANZE_PRO_PLAN_EXPIRED')) {
    return const DatabaseException(
      'Your Pro membership has expired. Renew to continue making new offers. '
      'Your existing activities remain accessible.',
    );
  }
  if (message.contains('NIPANZE_SUBSCRIPTION_REQUIRED') &&
      message.contains('active Provider Plan or Pro membership')) {
    return const DatabaseException(
      'An active Provider Plan or Pro membership is required to make offers.',
    );
  }
  if (code == 'P0204') {
    return const ValidationException(
      'Check the company name, registration number, team size, years in business, and service area.',
    );
  }
  if (code == 'P0205') {
    if (message.toLowerCase().contains('jpg, png, or pdf')) {
      return const ValidationException(
        'Evidence must be a JPG, PNG, or PDF file no larger than 5 MB.',
      );
    }
    return const ValidationException(
      'A company document could not be verified. Replace it and try again.',
    );
  }
  if (code == 'P0213') {
    final lower = message.toLowerCase();
    if (lower.contains('cannot declare provider capability')) {
      return _parseCapabilityVerificationError(lower);
    }
    if (lower.contains('tier a company providers') ||
        lower.contains('business registration')) {
      return const ValidationException(
        'Upload your business registration certificate and business licence before saving.',
      );
    }
    if (lower.contains('phone verification required')) {
      return const ValidationException(
        'Verify your phone number before posting a request.',
      );
    }
    return const ValidationException(
      'Evidence upload limit reached. Please try again later.',
    );
  }
  if (code == 'P0221') {
    return _parseCapabilityVerificationError(message.toLowerCase());
  }
  if (code == 'P0214') {
    return const ValidationException(
      'Individual profiles cannot offer company services.',
    );
  }
  if (code == 'P0217') {
    return const ValidationException('Company or business name is required.');
  }
  if (code == 'P0218') {
    return const ValidationException(
      'Company name must be 80 characters or fewer.',
    );
  }
  if (code == 'P0219') {
    return const ValidationException(
      'Add your representative name and confirm authorization, then try again.',
    );
  }
  if (code == 'P0220') {
    return const ValidationException(
      'The evidence file could not be found. Upload it again and retry.',
    );
  }

  if (code == '23514' &&
      message.toLowerCase().contains('chk_lr_repayment_plan')) {
    return const ValidationException(
      'Daily repayments are not enabled on the server yet. Choose another plan or contact support.',
    );
  }
  if (code == '23514' &&
      message
          .toLowerCase()
          .contains('borrower_information_employment_status_check')) {
    return const ValidationException(
      'Retired employment status is not enabled on the server yet. Apply the borrower status database patch, then try again.',
    );
  }
  if (code == 'P0001') {
    final lower = message.toLowerCase();
    if (lower.contains('is currently disabled in') ||
        lower.contains('is not available on your current plan')) {
      return ValidationException(message);
    }
  }
  if (code == '23514' &&
      message.toLowerCase().contains('not available for offers in market')) {
    return const ValidationException(
      'This category is not available for offers in your current market or plan.',
    );
  }
  if (code == '23514' &&
      message.toLowerCase().contains('not available for posting in market')) {
    return const ValidationException(
      'This category is not available for posting in your current market or plan.',
    );
  }
  if (code == '23514' &&
      message.toLowerCase().contains('not available in the provider market')) {
    return const ValidationException(
      'This service category is not available in your current market or plan.',
    );
  }
  if (code == '23514') {
    return const ValidationException(
      'One of the selected values is not enabled on the server yet. Apply the latest database updates, then try again.',
    );
  }
  if (code == 'PGRST204') {
    final missingColumn = RegExp(
      r"Could not find the '([^']+)' column of '([^']+)'",
      caseSensitive: false,
    ).firstMatch(message);
    if (missingColumn != null) {
      return DatabaseException(
        'The server database is missing the '
        '${missingColumn.group(2)}.${missingColumn.group(1)} column. '
        'Apply the matching database patch, then try again.',
      );
    }
  }
  if (code == 'PGRST205') {
    final missingTable = RegExp(
      r"Could not find the table '([^']+)'",
      caseSensitive: false,
    ).firstMatch(message);
    if (missingTable != null) {
      return DatabaseException(
        'The server database is missing the ${missingTable.group(1)} table. '
        'Apply the matching database patch, then try again.',
      );
    }
  }
  if (code == 'PGRST204' ||
      code == 'PGRST205' ||
      code == '42703' ||
      code == '42P01' ||
      code == '42P10' ||
      code == '42883') {
    return const DatabaseException(
      'The server database is missing an update required by this form. Apply the latest database patches, then try again.',
    );
  }

  // Nipanze-specific trigger codes (aligned to v4.0)
  if (message.contains('NIPANZE_KYC_REQUIRED')) {
    return const KycRequiredException();
  }
  if (message.contains('NIPANZE_ACCOUNT_INACTIVE')) {
    return const PermissionException('Your account is not active.');
  }
  if (message.contains('NIPANZE_LENDER_SUBSCRIPTION_REQUIRED')) {
    return const SubscriptionRequiredException('Provider');
  }
  if (message.contains('NIPANZE_SUBSCRIPTION_REQUIRED') &&
      (message.toLowerCase().contains('lender or pro subscription') ||
          message.toLowerCase().contains('provider or pro subscription'))) {
    return const SubscriptionRequiredException('Provider or Pro');
  }
  if (message.contains('NIPANZE_SUBSCRIPTION_REQUIRED') ||
      message.contains('NIPANZE_PROVIDER_SUBSCRIPTION_REQUIRED')) {
    return const SubscriptionRequiredException('Provider');
  }
  if (message.contains('NIPANZE_PROVIDER_PLAN_REQUIRED')) {
    return const SubscriptionRequiredException('Provider');
  }
  if (message.contains('NIPANZE_PRO_REQUIRED')) {
    return const SubscriptionRequiredException('Pro');
  }
  if (message.contains('NIPANZE_MAX_REQUESTS')) {
    final limit = RegExp(r'limit of (\d+) active requests').firstMatch(message);
    if (limit != null) {
      return DatabaseException(
        'You have reached your limit of ${limit.group(1)} active requests. '
        'Close an existing request to create another.',
      );
    }
    final count = RegExp(r'(\d+) of (\d+) active requests').firstMatch(message);
    if (count != null) {
      return DatabaseException(
        'You have ${count.group(1)} of ${count.group(2)} active requests.',
      );
    }
    return const DatabaseException(
        'You have reached the active request limit.');
  }
  if (message.contains('NIPANZE_MAX_RESPONSES')) {
    final limit =
        RegExp(r'limit of (\d+) active responses').firstMatch(message);
    if (limit != null) {
      return DatabaseException(
        'You have reached your limit of ${limit.group(1)} active responses. '
        'Close an existing response to make another offer.',
      );
    }
    final count =
        RegExp(r'(\d+) of (\d+) active responses').firstMatch(message);
    if (count != null) {
      return DatabaseException(
        'You have ${count.group(1)} of ${count.group(2)} active responses.',
      );
    }
    return const DatabaseException(
        'You have reached the active response limit.');
  }
  if (message.contains('NIPANZE_SELF_OFFER') ||
      message.contains('NIPANZE_SELF_BID')) {
    return const ValidationException(
        'You cannot make an offer on your own request.');
  }
  if (message.contains('NIPANZE_BLOCKED')) {
    return const ValidationException(
      'You cannot make an offer on this request.',
    );
  }
  if (message.contains('NIPANZE_MIN_OFFER')) {
    return const ValidationException(
        'Offer amount is below the platform minimum.');
  }
  if (message.contains('NIPANZE_OFFER_LOCKED')) {
    return const DatabaseException(
        'This offer has already been accepted and cannot be modified.');
  }
  if (message.contains('NIPANZE_ALREADY_REVEALED')) {
    return const DatabaseException(
        'Contact details have already been revealed.');
  }
  if (message.contains('NIPANZE_LISTING_NOT_ACTIVE') ||
      message.contains('NIPANZE_LISTING_EXPIRED')) {
    return const DatabaseException(
        'This listing is no longer accepting offers.');
  }
  if (message.contains('NIPANZE_CONTACT_NOT_ALLOWED')) {
    return const PermissionException(
        'Contact details are only available after an offer is accepted.');
  }

  // Generic Postgres codes
  if (code == '23505') {
    return const DatabaseException('A duplicate entry already exists.');
  }
  if (code == '42501') return const PermissionException();
  if (code == 'PGRST116') return const ListingNotFoundException();

  return const DatabaseException('Something went wrong. Please try again.');
}

AppException? _parseForexError(String code, String message) {
  if (code == 'P0101' || message.contains('NIPANZE_ACCOUNT_INACTIVE')) {
    return const PermissionException('Your account is not active.');
  }
  if (code == 'P0102' || message.contains('NIPANZE_FOREX_NOT_ENABLED')) {
    return const PermissionException(
      'Forex is not yet enabled in this market.',
    );
  }
  if (code == 'P0103' || message.contains('NIPANZE_CURRENCY_NOT_TRADEABLE')) {
    return const ValidationException(
      'One or both currencies are not cleared for forex trading yet.',
    );
  }
  if (code == 'P0104' || message.contains('NIPANZE_PRO_REQUIRED')) {
    return const SubscriptionRequiredException('Pro');
  }
  if (code == 'P0105' ||
      message.contains('NIPANZE_FOREX_REQUEST_TERMS_LOCKED')) {
    return const DatabaseException(
      'This forex request is locked and cannot be edited.',
    );
  }
  if (code == 'P0106' ||
      message.contains('NIPANZE_FOREX_REQUEST_COUNTRY_LOCKED')) {
    return const DatabaseException(
      'This forex request country is locked after publishing.',
    );
  }
  if (code == 'P0110' ||
      code == 'P0122' ||
      message.contains('NIPANZE_FOREX_LISTING_NOT_ACTIVE')) {
    return const DatabaseException(
      'This forex request is no longer accepting offers.',
    );
  }
  if (code == 'P0111' || message.contains('NIPANZE_FOREX_LISTING_EXPIRED')) {
    return const DatabaseException('This forex request has expired.');
  }
  if (code == 'P0112' || message.contains('NIPANZE_SELF_OFFER')) {
    return const ValidationException(
      'You cannot make an offer on your own forex request.',
    );
  }
  if (code == 'P0113' ||
      (message.contains('NIPANZE_SUBSCRIPTION_REQUIRED') &&
          message.toLowerCase().contains('forex'))) {
    return const SubscriptionRequiredException('Provider');
  }
  if (code == 'P0114' ||
      message.contains('NIPANZE_FOREX_OFFER_TERMS_REQUIRED')) {
    return const ValidationException(
      'Enter both a rate and available amount for your forex offer.',
    );
  }
  if (code == 'P0115' || message.contains('NIPANZE_FOREX_OFFER_TERMS_LOCKED')) {
    return const DatabaseException(
      'Forex offer terms are locked after submission.',
    );
  }
  if (code == 'P0116' || message.contains('NIPANZE_FOREX_OFFER_LOCKED')) {
    return const DatabaseException(
      'This accepted forex offer cannot be modified.',
    );
  }
  if (code == 'P0120' ||
      code == 'P0123' ||
      message.contains('NIPANZE_FOREX_LISTING_NOT_FOUND') ||
      message.contains('NIPANZE_FOREX_OFFER_NOT_FOUND')) {
    return const ListingNotFoundException();
  }
  if (code == 'P0121' ||
      code == 'P0124' ||
      code == 'P0146' ||
      message.contains('NIPANZE_UNAUTHORIZED')) {
    return const PermissionException();
  }
  if (code == 'P0141' ||
      message.contains('NIPANZE_FOREX_AGREEMENT_NOT_FOUND')) {
    return const DatabaseException('This forex agreement could not be found.');
  }
  if (code == 'P0145' ||
      message.contains('NIPANZE_FOREX_AGREEMENT_NOT_LOCKED')) {
    return const DatabaseException(
      'This forex agreement must be locked before contact can be unlocked.',
    );
  }
  if (code.startsWith('P01')) {
    return const DatabaseException(
      'This forex action could not be completed. Please review the request and try again.',
    );
  }
  return null;
}

AppException _parseCapabilityVerificationError(String lowerMessage) {
  if (lowerMessage.contains('identity_verification_required')) {
    return const ValidationException(
      'Verify your identity before offering this service or role.',
    );
  }
  if (lowerMessage.contains('phone_verification_required')) {
    return const ValidationException(
      'Verify your phone number before offering this service or role.',
    );
  }
  if (lowerMessage.contains('provider_verification_required')) {
    return const ValidationException(
      'Complete provider verification before offering this service or role.',
    );
  }
  if (lowerMessage.contains('authentication_required')) {
    return const ValidationException(
      'Sign in again before saving your work profile.',
    );
  }
  return const ValidationException(
    'Verification is required before offering this service or role.',
  );
}

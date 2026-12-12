import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/marketplace/domain/models/loan_listing.dart';
import 'package:nipanze/features/marketplace/domain/models/marketplace_item.dart';
import 'package:nipanze/features/marketplace/domain/policies/marketplace_action_visibility_policy.dart';
import 'package:nipanze/shared/models/forex_listing_model.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12);
  NeedsListing need({
    String type = 'general',
    String status = 'active',
    DateTime? expiresAt,
  }) =>
      NeedsListing(
        requestId: 'need-1',
        title: 'Need',
        specification: '',
        category: 'Other',
        budget: 10,
        currency: 'UGX',
        location: 'Kampala',
        urgency: 'Flexible',
        listedAt: now,
        requestType: type,
        status: status,
        expiresAt: expiresAt,
      );
  bool visible(NeedsListing n, MarketplaceActionSurface surface,
          {bool recommendation = false, bool registered = true}) =>
      MarketplaceActionVisibilityPolicy.canMakeNeedsOffer(
        item: MarketplaceItem.needs(n),
        surface: surface,
        hasRegisteredMatchingService: registered,
        isInterestRecommendation: recommendation,
        now: now,
      );

  test('active genuine Needs request is offerable on detail and drawer', () {
    expect(visible(need(), MarketplaceActionSurface.requestDetail), isTrue);
    expect(visible(need(), MarketplaceActionSurface.drawer), isTrue);
  });
  test('feed cards hide offer action but eligible recommendations allow it',
      () {
    expect(visible(need(), MarketplaceActionSurface.feedCard), isFalse);
    expect(visible(need(), MarketplaceActionSurface.recommendation), isTrue);
    expect(
        visible(need(), MarketplaceActionSurface.requestDetail,
            recommendation: true),
        isTrue);
  });
  test('hides action without a registered service in the request category', () {
    expect(
      visible(need(), MarketplaceActionSurface.requestDetail,
          registered: false),
      isFalse,
    );
  });
  test('non-general, expired, matched and closed requests are hidden', () {
    expect(
        visible(need(type: 'interest'), MarketplaceActionSurface.requestDetail),
        isFalse);
    expect(
        visible(need(expiresAt: now), MarketplaceActionSurface.requestDetail),
        isFalse);
    expect(
        visible(
            need(status: 'matched'), MarketplaceActionSurface.requestDetail),
        isFalse);
    expect(
        visible(need(status: 'closed'), MarketplaceActionSurface.requestDetail),
        isFalse);
  });
  test('missing request type does not become offerable by default', () {
    final record = NeedsListing.fromMap({
      'request_id': 'need-1',
      'title': 'Category content',
      'status': 'active',
      'expires_at': now.add(const Duration(days: 1)).toIso8601String(),
    });
    expect(visible(record, MarketplaceActionSurface.requestDetail), isFalse);
  });
  test('loan and forex modules cannot use Needs offer action', () {
    expect(
        MarketplaceActionVisibilityPolicy.canMakeNeedsOffer(
          item: MarketplaceItem.loan(LoanListing(
            requestId: 'loan',
            title: '',
            purpose: '',
            district: '',
            country: 'UG',
            durationMonths: 1,
            requestedAmount: 1,
            incomeSource: '',
            preferredRepaymentPlan: '',
            repaymentAmountPerPeriod: 1,
            repaymentTimeline: '',
            status: 'active',
            listedAt: now,
            numberOfOffers: 0,
          )),
          surface: MarketplaceActionSurface.requestDetail,
          hasRegisteredMatchingService: true,
          now: now,
        ),
        isFalse);
    expect(
        MarketplaceActionVisibilityPolicy.canMakeNeedsOffer(
          item: MarketplaceItem.forex(ForexListingModel(
            requestId: 'forex',
            currencyHeld: 'UGX',
            currencyNeeded: 'USD',
            amount: 1,
            country: 'UG',
            district: '',
            settlementPreference: '',
            status: 'active',
            numberOfOffers: 0,
            listedAt: now,
          )),
          surface: MarketplaceActionSurface.requestDetail,
          hasRegisteredMatchingService: true,
          now: now,
        ),
        isFalse);
  });
}

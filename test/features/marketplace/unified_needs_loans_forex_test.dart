import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/errors/app_exception.dart';
import 'package:nipanze/features/marketplace/data/marketplace_repository.dart';
import 'package:nipanze/features/marketplace/domain/models/loan_listing.dart';
import 'package:nipanze/features/marketplace/domain/models/marketplace_item.dart';
import 'package:nipanze/features/marketplace/presentation/cubit/marketplace_cubit.dart';
import 'package:nipanze/features/needs/domain/models/need_category.dart';
import 'package:nipanze/shared/models/forex_listing_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockMarketplaceRepository extends Mock
    implements MarketplaceRepository {}

void main() {
  group('NeedsListing request_type', () {
    test('defaults requestType to general when omitted', () {
      final listing = NeedsListing.fromMap({
        'request_id': 'need-1',
        'title': 'Solar panels',
        'specification': 'Need 4 panels',
        'category': 'Energy & Utilities',
        'budget': 1000000,
        'currency': 'UGX',
        'location': 'Kampala',
        'urgency': 'This week',
        'listed_at': '2026-12-01T10:00:00Z',
      });

      expect(listing.requestType, 'general');
    });

    test('parses explicit request_type for loan and forex rows', () {
      final loanNeed = NeedsListing.fromMap({
        'request_id': 'loan-1',
        'title': 'Working capital',
        'specification': 'Stock',
        'category': 'Loans and Financing',
        'category_slug': 'financial_services',
        'budget': 500000,
        'currency': 'UGX',
        'location': 'Kampala',
        'urgency': '6 months',
        'listed_at': '2026-12-01T10:00:00Z',
        'request_type': 'loan',
      });

      expect(loanNeed.requestType, 'loan');
    });
  });

  group('Canonical NeedCategory defaults', () {
    test('financial_services and forex_money_services match Tier C defaults',
        () {
      final loans = NeedCategory.findBySlug('financial_services');
      final forex = NeedCategory.findBySlug('forex_money_services');

      expect(loans.name, 'Loans and Financing');
      expect(loans.verificationTier, 'C');
      expect(loans.providerVerificationRequired, isTrue);

      expect(forex.name, 'Forex and Money Services');
      expect(forex.verificationTier, 'C');
      expect(forex.providerVerificationRequired, isFalse);
    });
  });

  group('MarketplaceCubit forex_money_services support', () {
    late _MockMarketplaceRepository mockRepo;
    late MarketplaceItem loanItem;
    late MarketplaceItem forexItem;

    setUp(() {
      mockRepo = _MockMarketplaceRepository();
      final now = DateTime.now();
      loanItem = MarketplaceItem.loan(
        LoanListing(
          requestId: 'loan-1',
          title: 'Business Loan',
          purpose: 'Expansion',
          district: 'Kampala',
          country: 'UG',
          durationMonths: 6,
          requestedAmount: 500000,
          incomeSource: 'Business',
          preferredRepaymentPlan: 'Monthly',
          repaymentAmountPerPeriod: 90000,
          repaymentTimeline: '6 months',
          status: 'active',
          listedAt: now,
          expiresAt: now.add(const Duration(days: 5)),
          numberOfOffers: 0,
        ),
      );
      forexItem = MarketplaceItem.forex(
        ForexListingModel(
          requestId: 'forex-1',
          country: 'UG',
          district: 'Kampala',
          currencyHeld: 'USD',
          currencyNeeded: 'UGX',
          amount: 1000,
          settlementPreference: 'mobile_money',
          settlementMethod: 'mobile_money',
          status: 'active',
          numberOfOffers: 0,
          listedAt: now,
          expiresAt: now.add(const Duration(days: 5)),
        ),
      );
      when(() => mockRepo.currentViewerId).thenReturn('viewer-1');
      when(() => mockRepo.watchListings(
            module: any(named: 'module'),
            country: any(named: 'country'),
          )).thenAnswer((_) => const Stream.empty());
      when(() => mockRepo.watchForexListings(
            module: any(named: 'module'),
            country: any(named: 'country'),
          )).thenAnswer((_) => const Stream.empty());
      when(() => mockRepo.getListings(
            district: any(named: 'district'),
            module: any(named: 'module'),
            country: any(named: 'country'),
          )).thenAnswer((_) async => [loanItem, forexItem]);
    });

    test('matches forex_money_services in For You and provider filters',
        () async {
      final cubit = MarketplaceCubit(mockRepo);
      addTearDown(cubit.close);

      cubit.setForYouPreferences(
        interestSlugs: const {},
        providerSlugs: const {'forex_money_services'},
        providerIdentityTypes: const {'forex_money_services': 'company'},
        iLend: false,
      );
      await cubit.load();

      final loaded = cubit.state as MarketplaceLoaded;
      expect(loaded.listings.map((e) => e.requestId), ['forex-1']);
      expect(cubit.forYouReason(forexItem), 'You exchange currency');
      expect(cubit.forYouProviderIdentityType(forexItem), 'company');

      await cubit.setProviderCategoryFilter(
        categorySlug: 'financial_services',
        identityType: 'individual',
        module: MarketplaceModule.loan,
      );
      final filteredLoans = cubit.state as MarketplaceLoaded;
      expect(filteredLoans.listings.map((e) => e.requestId), ['loan-1']);

      await cubit.setProviderCategoryFilter(
        categorySlug: 'forex_money_services',
        identityType: 'company',
        module: MarketplaceModule.forex,
      );
      final filteredForex = cubit.state as MarketplaceLoaded;
      expect(filteredForex.listings.map((e) => e.requestId), ['forex-1']);
    });
  });

  group('parseSupabaseError per-country loan/forex controls', () {
    test('surfaces P0001 market and plan enforcement messages cleanly', () {
      const disabledErr = PostgrestException(
        message: 'Loans and Financing is currently disabled in KE.',
        code: 'P0001',
      );
      const planErr = PostgrestException(
        message: 'Forex and Money Services is not available on your current plan.',
        code: 'P0001',
      );

      final parsedDisabled = parseSupabaseError(disabledErr);
      final parsedPlan = parseSupabaseError(planErr);

      expect(parsedDisabled, isA<ValidationException>());
      expect(
        parsedDisabled.message,
        'Loans and Financing is currently disabled in KE.',
      );
      expect(parsedPlan, isA<ValidationException>());
      expect(
        parsedPlan.message,
        'Forex and Money Services is not available on your current plan.',
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_activation.dart';
import 'package:nipanze/features/provider/domain/services/provider_activation_policy.dart';

void main() {
  const policy = ProviderActivationPolicy();

  test('calculates category activation costs from category tiers', () {
    expect(policy.costForTier('A'), 1);
    expect(policy.costForTier('b'), 2);
    expect(policy.costForTier('C'), 3);
    expect(policy.activatedPoints(['A', 'A', 'A', 'B']), 5);
  });

  test('applies distinct individual and company point allowances', () {
    expect(policy.allowanceFor('individual'), 5);
    expect(policy.allowanceFor('company'), 12);
    expect(policy.requiredPlanFor('individual'), 'provider');
    expect(policy.requiredPlanFor('company'), 'pro');
    expect(policy.subscriptionMatches('individual', 'lender'), isTrue);
    expect(policy.subscriptionMatches('individual', 'pro'), isFalse);
    expect(policy.subscriptionMatches('company', 'pro'), isTrue);
    expect(policy.subscriptionMatches('company', 'lender'), isFalse);
  });

  test('accepts a legacy lender plan response during migration', () {
    expect(policy.subscriptionMatches('individual', 'lender'), isTrue);
  });

  test('reports remaining points and points needed to upgrade', () {
    expect(policy.remainingPoints('individual', ['C', 'B']), 0);
    expect(
      policy.additionalPointsNeeded(
        identityType: 'individual',
        activeTiers: ['C', 'B'],
        requestedTier: 'A',
      ),
      1,
    );
    expect(
      policy.additionalPointsNeeded(
        identityType: 'company',
        activeTiers: ['C', 'C', 'C'],
        requestedTier: 'B',
      ),
      0,
    );
  });

  test('cannot fit an activation that would exceed the allowance', () {
    expect(
      policy.additionalPointsNeeded(
        identityType: 'individual',
        activeTiers: ['C', 'B'],
        requestedTier: 'A',
      ),
      greaterThan(0),
    );
    expect(
      policy.additionalPointsNeeded(
        identityType: 'company',
        activeTiers: ['C', 'C', 'C', 'C'],
        requestedTier: 'A',
      ),
      1,
    );
  });

  test('reads administrator supplied policy values', () {
    final configured = ProviderActivationPolicy.fromMap({
      'individual_allowance': 7,
      'company_allowance': 15,
      'tier_costs': {'A': 2, 'B': 4, 'C': 5},
      'individual_plan': 'provider',
      'company_plan': 'pro',
    });
    expect(configured.allowanceFor('individual'), 7);
    expect(configured.costForTier('A'), 2);
    expect(configured.requiredPlanFor('individual'), 'provider');
  });

  test('matches Individual 5-point and Company Pro 12-point examples', () {
    // Individual Provider: Travel & International (C=3) + Business & Professional Services (B=2) = 5/5
    final individualTiers = ['C', 'B'];
    expect(policy.activatedPoints(individualTiers), 5);
    expect(policy.remainingPoints('individual', individualTiers), 0);

    // Company Pro: Travel (C=3) + Property (C=3) + Machinery (B=2) + Construction (B=2) + Events (A=1) + Education (A=1) = 12/12
    final companyTiers = ['C', 'C', 'B', 'B', 'A', 'A'];
    expect(policy.activatedPoints(companyTiers), 12);
    expect(policy.remainingPoints('company', companyTiers), 0);
  });

  test('parses ProviderCategoryActivation records', () {
    final activation = ProviderCategoryActivation.fromMap({
      'id': 'act-1',
      'category_slug': 'travel_international',
      'identity_type': 'individual',
      'tier': 'c',
      'points_cost': 3,
      'activated_at': '2026-12-20T00:00:00Z',
    });
    expect(activation.categorySlug, 'travel_international');
    expect(activation.identityType, 'individual');
    expect(activation.tier, 'C');
    expect(activation.pointsCost, 3);
    expect(activation.activatedAt, isNotNull);
  });
}

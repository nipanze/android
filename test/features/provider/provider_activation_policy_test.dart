import 'package:flutter_test/flutter_test.dart';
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
    expect(policy.requiredPlanFor('individual'), 'lender');
    expect(policy.requiredPlanFor('company'), 'pro');
    expect(policy.subscriptionMatches('individual', 'lender'), isTrue);
    expect(policy.subscriptionMatches('individual', 'pro'), isFalse);
    expect(policy.subscriptionMatches('company', 'pro'), isTrue);
    expect(policy.subscriptionMatches('company', 'lender'), isFalse);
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
}

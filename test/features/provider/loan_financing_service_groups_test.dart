import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/loan_financing_service_groups.dart';

void main() {
  test('defines exactly the four canonical Loans and Financing groups', () {
    expect(
      LoanFinancingServiceGroups.groups.map((group) => group.name).toList(),
      [
        'Personal Financing',
        'Business Financing',
        'Asset Financing',
        'Property Financing',
      ],
    );
    expect(
      LoanFinancingServiceGroups.groups
          .map((group) => group.slug)
          .toSet()
          .length,
      4,
    );
  });

  test('maps legacy capability records only to canonical group labels', () {
    final canonicalSlugs =
        LoanFinancingServiceGroups.groups.map((group) => group.slug).toSet();
    for (final capabilitySlug
        in LoanFinancingServiceGroups.capabilityGroupSlugs.keys) {
      expect(
        canonicalSlugs,
        contains(
          LoanFinancingServiceGroups.groupSlugForCapability(capabilitySlug),
        ),
      );
      expect(
        LoanFinancingServiceGroups.groupNameForCapability(capabilitySlug),
        isNotNull,
      );
    }
    expect(
      LoanFinancingServiceGroups.groupNameForCapability(
          'forex_currency_exchange'),
      isNull,
    );
  });
}

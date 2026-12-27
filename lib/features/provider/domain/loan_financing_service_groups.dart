class LoanFinancingServiceGroup {
  const LoanFinancingServiceGroup(this.slug, this.name);

  final String slug;
  final String name;
}

abstract final class LoanFinancingServiceGroups {
  static const categorySlug = 'financial_services';

  static const groups = <LoanFinancingServiceGroup>[
    LoanFinancingServiceGroup('personal_financing', 'Personal Financing'),
    LoanFinancingServiceGroup('business_financing', 'Business Financing'),
    LoanFinancingServiceGroup('asset_financing', 'Asset Financing'),
    LoanFinancingServiceGroup('property_financing', 'Property Financing'),
  ];

  static const capabilityGroupSlugs = <String, String>{
    'personal_financing': 'personal_financing',
    'personal_loan_services': 'personal_financing',
    'emergency_loan_services': 'personal_financing',
    'salary_loan_services': 'personal_financing',
    'medical_financing': 'personal_financing',
    'agricultural_loan_services': 'personal_financing',
    'livestock_financing': 'personal_financing',
    'crop_financing': 'personal_financing',
    'farm_equipment_financing': 'personal_financing',
    'school_fees_financing': 'personal_financing',
    'university_financing': 'personal_financing',
    'education_loan_services': 'personal_financing',
    'travel_financing': 'personal_financing',
    'wedding_financing': 'personal_financing',
    'other_lifestyle_financing': 'personal_financing',
    'loan_services': 'personal_financing',
    'bank_loan_agent': 'personal_financing',
    'money_lender_private_lender': 'personal_financing',
    'other_financial_services': 'personal_financing',
    'business_financing': 'business_financing',
    'business_startup_financing': 'business_financing',
    'working_capital_financing': 'business_financing',
    'business_expansion_financing': 'business_financing',
    'sme_financing': 'business_financing',
    'asset_financing': 'asset_financing',
    'boda_boda_financing': 'asset_financing',
    'car_financing': 'asset_financing',
    'tuk_tuk_financing': 'asset_financing',
    'motorcycle_financing': 'asset_financing',
    'smartphone_financing': 'asset_financing',
    'laptop_financing': 'asset_financing',
    'heavy_machinery_financing': 'asset_financing',
    'equipment_financing': 'asset_financing',
    'property_financing': 'property_financing',
    'mortgage_financing': 'property_financing',
    'land_financing': 'property_financing',
    'property_development_financing': 'property_financing',
  };

  static String? groupSlugForCapability(String capabilitySlug) =>
      capabilityGroupSlugs[capabilitySlug];

  static String? groupNameForCapability(String capabilitySlug) {
    final groupSlug = groupSlugForCapability(capabilitySlug);
    for (final group in groups) {
      if (group.slug == groupSlug) return group.name;
    }
    return null;
  }
}

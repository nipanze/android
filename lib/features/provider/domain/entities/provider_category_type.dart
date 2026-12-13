enum ProviderCategoryType {
  individual,
  company;

  static ProviderCategoryType? fromValue(Object? value) => switch (value) {
        'individual' => ProviderCategoryType.individual,
        'company' => ProviderCategoryType.company,
        _ => null,
      };
}

enum ProviderEntitySubtype {
  company,
  organization;

  static ProviderEntitySubtype? fromValue(Object? value) => switch (value) {
        'company' => ProviderEntitySubtype.company,
        'organization' => ProviderEntitySubtype.organization,
        _ => null,
      };
}

class ProviderCategoryRegistration {
  const ProviderCategoryRegistration({
    required this.id,
    required this.categorySlug,
    required this.identityType,
    required this.serviceSlugs,
    required this.reference,
    required this.status,
    this.verificationStatus = 'pending',
    this.activationStatus = 'not_purchased',
    required this.submittedAt,
    this.verificationReason,
    this.activationPriceMinorUnits,
    this.currencyCode,
    this.currencySymbol,
    this.countryCode,
    this.paymentStatus,
    this.paymentReference,
    this.activationActive = false,
  });

  final String id;
  final String categorySlug;
  final String identityType;
  final List<String> serviceSlugs;
  final String reference;
  final String status;
  final String verificationStatus;
  final String activationStatus;
  final DateTime? submittedAt;
  final String? verificationReason;
  final int? activationPriceMinorUnits;
  final String? currencyCode;
  final String? currencySymbol;
  final String? countryCode;
  final String? paymentStatus;
  final String? paymentReference;
  final bool activationActive;

  ProviderCategoryRegistration copyWith({
    int? activationPriceMinorUnits,
    String? currencyCode,
    String? currencySymbol,
    String? countryCode,
  }) {
    return ProviderCategoryRegistration(
      id: id,
      categorySlug: categorySlug,
      identityType: identityType,
      serviceSlugs: serviceSlugs,
      reference: reference,
      status: status,
      verificationStatus: verificationStatus,
      activationStatus: activationStatus,
      submittedAt: submittedAt,
      verificationReason: verificationReason,
      activationPriceMinorUnits:
          activationPriceMinorUnits ?? this.activationPriceMinorUnits,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      countryCode: countryCode ?? this.countryCode,
      paymentStatus: paymentStatus,
      paymentReference: paymentReference,
      activationActive: activationActive,
    );
  }

  factory ProviderCategoryRegistration.fromMap(Map<String, dynamic> map) {
    return ProviderCategoryRegistration(
      id: map['id']?.toString() ?? '',
      categorySlug: map['category_slug']?.toString() ?? '',
      identityType: map['identity_type']?.toString() ?? 'individual',
      serviceSlugs: (map['service_slugs'] as List? ?? const [])
          .map((slug) => slug.toString())
          .toList(),
      reference: map['registration_reference']?.toString() ?? '',
      status: map['status']?.toString() ?? 'registration_submitted',
      verificationStatus: map['verification_status']?.toString() ??
          _legacyVerificationStatus(map['status']?.toString()),
      activationStatus: map['activation_status']?.toString() ??
          (map['activation_active'] == true ? 'active' : 'not_purchased'),
      submittedAt: DateTime.tryParse(map['submitted_at']?.toString() ?? ''),
      verificationReason: map['verification_reason']?.toString(),
      activationPriceMinorUnits:
          (map['activation_price_minor_units'] as num?)?.toInt(),
      currencyCode: map['currency_code']?.toString(),
      currencySymbol: map['currency_symbol']?.toString(),
      countryCode: map['country_code']?.toString(),
      paymentStatus: map['payment_status']?.toString(),
      paymentReference: map['payment_reference']?.toString(),
      activationActive:
          (map['activation_status']?.toString() ?? 'active') == 'active' &&
              (map['activation_active'] == true ||
                  map['activation_status']?.toString() == 'active'),
    );
  }

  static ProviderCategoryRegistration withFallbackActivationPrice(
    ProviderCategoryRegistration registration, {
    String? marketCountryCode,
  }) {
    if (registration.verificationStatus != 'approved' ||
        registration.paymentStatus == 'pending' ||
        registration.activationActive) {
      return registration;
    }

    final hasPrice = (registration.activationPriceMinorUnits ?? 0) > 0 &&
        (registration.currencyCode?.trim().isNotEmpty ?? false);
    if (hasPrice) return registration;

    final selectedCountry = marketCountryCode?.trim();
    final registrationCountry = registration.countryCode?.trim();
    final countryCode = (selectedCountry?.isNotEmpty == true
            ? selectedCountry
            : registrationCountry?.isNotEmpty == true
                ? registrationCountry
                : 'UG')
        ?.toUpperCase();
    const tierPrices = <String, Map<String, int>>{
      'UG': {'A': 10000, 'B': 15000, 'C': 20000},
      'KE': {'A': 30000, 'B': 45000, 'C': 60000},
      'TZ': {'A': 700000, 'B': 1000000, 'C': 1400000},
      'RW': {'A': 3500, 'B': 5000, 'C': 7000},
      'NG': {'A': 350000, 'B': 500000, 'C': 650000},
      'ZA': {'A': 4500, 'B': 6500, 'C': 8000},
      'EG': {'A': 12500, 'B': 17500, 'C': 22500},
    };
    const tierCurrencies = <String, String>{
      'UG': 'UGX',
      'KE': 'KES',
      'TZ': 'TZS',
      'RW': 'RWF',
      'NG': 'NGN',
      'ZA': 'ZAR',
      'EG': 'EGP',
    };
    const tierSymbols = <String, String>{
      'UG': 'USh',
      'KE': 'KSh',
      'TZ': 'TSh',
      'RW': 'RWF',
      'NG': '₦',
      'ZA': 'R',
      'EG': 'E£',
    };
    const categoryTiers = <String, String>{
      'domestic_household': 'A',
      'traditional_cultural': 'A',
      'marketing_promotion': 'A',
      'education_training': 'A',
      'events_production': 'A',
      'photo_video_music_talent': 'A',
      'beauty_fashion_styling': 'A',
      'machinery_equipment': 'B',
      'business_professional_services': 'B',
      'procurement_sourcing': 'B',
      'transport_logistics': 'B',
      'construction_building': 'B',
      'technology_digital': 'B',
      'agriculture_agribusiness': 'B',
      'energy_utilities': 'B',
      'pets_animal_services': 'B',
      'financial_services': 'C',
      'forex_money_services': 'C',
      'travel_international': 'C',
      'business_investment': 'C',
      'health_medical': 'C',
      'property_real_estate': 'C',
      'investment_services': 'C',
      'investment_opportunities': 'C',
      'savings_cooperatives': 'C',
    };

    final tier = categoryTiers[registration.categorySlug];
    final prices = tierPrices[countryCode];
    final amount = tier == null ? null : prices?[tier];
    if (amount == null) return registration;

    return registration.copyWith(
      activationPriceMinorUnits: amount,
      currencyCode: tierCurrencies[countryCode],
      currencySymbol: tierSymbols[countryCode],
      countryCode: countryCode,
    );
  }

  static String _legacyVerificationStatus(String? status) => switch (status) {
        'verification_pending' || 'registration_submitted' => 'pending',
        'verification_changes_required' => 'changes_required',
        'verification_approved' ||
        'payment_pending' ||
        'payment_confirmed' ||
        'activation_active' =>
          'approved',
        'verification_rejected' => 'rejected',
        _ => 'not_submitted',
      };
}

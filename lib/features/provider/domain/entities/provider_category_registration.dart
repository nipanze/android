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

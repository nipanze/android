class ProviderCategoryRegistration {
  const ProviderCategoryRegistration({
    required this.id,
    required this.categorySlug,
    required this.identityType,
    required this.serviceSlugs,
    required this.reference,
    required this.status,
    required this.submittedAt,
    this.verificationReason,
    this.tier,
    this.activationPriceMinorUnits,
    this.currencyCode,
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
  final DateTime? submittedAt;
  final String? verificationReason;
  final String? tier;
  final int? activationPriceMinorUnits;
  final String? currencyCode;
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
      submittedAt: DateTime.tryParse(map['submitted_at']?.toString() ?? ''),
      verificationReason: map['verification_reason']?.toString(),
      tier: map['tier']?.toString(),
      activationPriceMinorUnits:
          (map['activation_price_minor_units'] as num?)?.toInt(),
      currencyCode: map['currency_code']?.toString(),
      paymentStatus: map['payment_status']?.toString(),
      paymentReference: map['payment_reference']?.toString(),
      activationActive: map['activation_active'] == true,
    );
  }
}

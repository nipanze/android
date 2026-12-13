import 'provider_category_type.dart';

class ProviderCompanyProfile {
  const ProviderCompanyProfile({
    required this.categorySlug,
    this.entitySubtype = ProviderEntitySubtype.company,
    this.companyName,
    this.logoPath,
    this.registrationNumber,
    this.organizationType,
    this.description,
    this.contactEmail,
    this.contactPhone,
    this.representativePosition,
    this.teamSize,
    this.yearsInBusiness,
    this.serviceAreas = const [],
  });

  factory ProviderCompanyProfile.fromMap(Map<String, dynamic> map) =>
      ProviderCompanyProfile(
        categorySlug: map['category_slug']?.toString() ?? '',
        entitySubtype: ProviderEntitySubtype.fromValue(map['entity_subtype']) ??
            ProviderEntitySubtype.company,
        companyName: map['company_name']?.toString(),
        logoPath: map['logo_path']?.toString(),
        registrationNumber: map['registration_number']?.toString(),
        organizationType: map['organization_type']?.toString(),
        description: map['description']?.toString(),
        contactEmail: map['contact_email']?.toString(),
        contactPhone: map['contact_phone']?.toString(),
        representativePosition: map['representative_position']?.toString(),
        teamSize: map['team_size']?.toString(),
        yearsInBusiness: map['years_in_business']?.toString(),
        serviceAreas: (map['service_areas'] as List? ?? const [])
            .map((value) => value.toString())
            .toList(),
      );

  final String categorySlug;
  final ProviderEntitySubtype entitySubtype;
  final String? companyName;
  final String? logoPath;
  final String? registrationNumber;
  final String? organizationType;
  final String? description;
  final String? contactEmail;
  final String? contactPhone;
  final String? representativePosition;
  final String? teamSize;
  final String? yearsInBusiness;
  final List<String> serviceAreas;

  Map<String, dynamic> toJson() => {
        'entity_subtype': entitySubtype.name,
        'company_name': _emptyToNull(companyName),
        'logo_path': _emptyToNull(logoPath),
        'registration_number': _emptyToNull(registrationNumber),
        'organization_type': _emptyToNull(organizationType),
        'description': _emptyToNull(description),
        'contact_email': _emptyToNull(contactEmail),
        'contact_phone': _emptyToNull(contactPhone),
        'representative_position': _emptyToNull(representativePosition),
        'team_size': teamSize,
        'years_in_business': yearsInBusiness,
        'service_areas': serviceAreas,
      };

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

/// Permanent category-level activation record, stored independently of
/// individual [ProviderCapability] rows and verification submissions.
class ProviderCategoryActivation {
  const ProviderCategoryActivation({
    required this.categorySlug,
    required this.identityType,
    this.id,
    this.activatedAt,
  });

  final String? id;
  final String categorySlug;
  final String identityType;
  final DateTime? activatedAt;

  factory ProviderCategoryActivation.fromMap(Map<String, dynamic> map) {
    return ProviderCategoryActivation(
      id: map['id']?.toString(),
      categorySlug: map['category_slug']?.toString() ?? '',
      identityType: map['identity_type']?.toString() ?? 'individual',
      activatedAt: DateTime.tryParse(map['activated_at']?.toString() ?? ''),
    );
  }
}

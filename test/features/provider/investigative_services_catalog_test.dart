import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/entities/provider_service_role.dart';

void main() {
  test('Business individual Investigator role offers investigation specialties',
      () {
    final role = ProviderServiceRole.defaultsForCategory(
            'business_professional_services')
        .singleWhere((item) => item.slug == 'investigator');

    expect(role.name, 'Investigator');
    expect(role.capabilitySlug, 'work_investigator');
    expect(
      role.kinds.map((kind) => kind.slug),
      containsAll([
        'corporate_fraud_theft',
        'business_due_diligence',
        'insurance_claims',
        'background_reference_checks',
      ]),
    );
  });
}

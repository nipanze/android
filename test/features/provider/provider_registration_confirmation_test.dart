import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_registration.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/pages/provider_registration_confirmation_page.dart';

class _RegistrationRepository implements IProviderRepository {
  _RegistrationRepository(this.registration);

  final ProviderCategoryRegistration registration;

  @override
  Future<List<ProviderCategoryRegistration>>
      getMyCategoryRegistrations() async => [registration];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProviderCategoryRegistration _registration(
  String status, {
  int amountMinorUnits = 1250000,
  String currencyCode = 'UGX',
}) =>
    ProviderCategoryRegistration(
      id: 'registration-1',
      categorySlug: 'construction_building',
      identityType: 'individual',
      serviceSlugs: const ['building_contractors', 'electrical_works'],
      reference: 'NIPA-ABC123',
      status: status,
      submittedAt: DateTime(2026, 12, 24),
      tier: 'B',
      activationPriceMinorUnits: amountMinorUnits,
      currencyCode: currencyCode,
    );

Widget _app(ProviderCategoryRegistration registration) => MaterialApp(
      home: ProviderRegistrationConfirmationPage(
        repository: _RegistrationRepository(registration),
        categorySlug: registration.categorySlug,
        identityType: registration.identityType,
        categoryName: 'Construction & Building',
      ),
    );

void main() {
  testWidgets('registration review shows pricing but no payment prompt',
      (tester) async {
    await tester.pumpWidget(_app(_registration('registration_submitted')));
    await tester.pumpAndSettle();

    expect(
      find.text('Your Provider Registration Has Been Submitted!'),
      findsOneWidget,
    );
    expect(find.text('NIPA-ABC123'), findsOneWidget);
    expect(find.text('Construction & Building'), findsWidgets);
    expect(find.text('Building Contractors'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('UGX 1,250,000'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('UGX 1,250,000'), findsOneWidget);
    expect(
      find.text(
          'Payment will be available after verification approval. Your category is not active yet.'),
      findsOneWidget,
    );
    expect(find.text('Pay category activation'), findsNothing);
  });

  testWidgets('approved registration unlocks its category payment action',
      (tester) async {
    await tester.pumpWidget(_app(_registration('verification_approved')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('UGX 1,250,000'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('UGX 1,250,000'), findsOneWidget);
    expect(find.text('Pay category activation'), findsOneWidget);
  });

  testWidgets('prices with minor units show the amount users will be charged',
      (tester) async {
    await tester.pumpWidget(_app(_registration(
      'registration_submitted',
      amountMinorUnits: 1250000,
      currencyCode: 'KES',
    )));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('KES 12,500.00'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('KES 12,500.00'), findsOneWidget);
  });
}

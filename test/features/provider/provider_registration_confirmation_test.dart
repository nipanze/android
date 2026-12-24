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
      verificationStatus: switch (status) {
        'verification_approved' => 'approved',
        'verification_rejected' => 'rejected',
        _ => 'pending',
      },
      activationStatus:
          status == 'payment_confirmed' ? 'payment_confirmed' : 'not_purchased',
      paymentStatus: status == 'payment_confirmed' ? 'successful' : null,
      verificationReason: status == 'verification_rejected'
          ? 'Missing business licence.'
          : null,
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
  testWidgets('submitted registration shows price and permits separate payment',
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
    expect(find.text('Pay category activation'), findsOneWidget);
    expect(
      find.textContaining(
          'payment does not approve your provider registration'),
      findsNothing,
    );
  });

  testWidgets('payment confirmation does not approve provider verification',
      (tester) async {
    await tester.pumpWidget(_app(_registration('payment_confirmed')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('UGX 1,250,000'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('UGX 1,250,000'), findsOneWidget);
    expect(
      find.textContaining(
          'Payment is confirmed. Verification is reviewed separately'),
      findsOneWidget,
    );
    expect(find.text('This category is permanently activated.'), findsNothing);
    expect(find.text('Pay category activation'), findsNothing);
  });

  testWidgets('rejected verification shows the reason and resubmission path',
      (tester) async {
    await tester.pumpWidget(_app(_registration('verification_rejected')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Missing business licence.'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Missing business licence.'), findsOneWidget);
    expect(find.text('Edit registration and resubmit'), findsOneWidget);
    expect(find.text('Pay category activation'), findsNothing);
    expect(find.text('UGX 1,250,000'), findsNothing);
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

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
  String? currencySymbol,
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
      currencySymbol: currencySymbol,
    );

Widget _app(ProviderCategoryRegistration registration) => MaterialApp(
      home: ProviderRegistrationConfirmationPage(
        repository: _RegistrationRepository(registration),
        categorySlug: registration.categorySlug,
        identityType: registration.identityType,
        categoryName: 'Construction & Building',
      ),
    );

ProviderCategoryRegistration _financialRegistration() =>
    ProviderCategoryRegistration(
      id: 'financial-registration',
      categorySlug: 'financial_services',
      identityType: 'company',
      serviceSlugs: const [
        'personal_loan_services',
        'working_capital_financing',
        'boda_boda_financing',
        'mortgage_financing',
      ],
      reference: 'NIPA-FINANCE',
      status: 'registration_submitted',
      submittedAt: DateTime(2026, 12, 24),
      verificationStatus: 'pending',
      activationStatus: 'not_purchased',
    );

void main() {
  testWidgets(
      'financial registration summary shows only the four canonical groups',
      (tester) async {
    final registration = _financialRegistration();
    await tester.pumpWidget(
      MaterialApp(
        home: ProviderRegistrationConfirmationPage(
          repository: _RegistrationRepository(registration),
          categorySlug: registration.categorySlug,
          identityType: registration.identityType,
          categoryName: 'Loans & Financing',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Loans and Financing'), findsOneWidget);
    expect(find.text('Personal Financing'), findsOneWidget);
    expect(find.text('Business Financing'), findsOneWidget);
    expect(find.text('Asset Financing'), findsOneWidget);
    expect(find.text('Property Financing'), findsOneWidget);
    expect(find.text('Working Capital Financing'), findsNothing);
    expect(find.text('Boda Boda Financing'), findsNothing);
    expect(find.text('Mortgage Financing'), findsNothing);
  });

  testWidgets('pending verification hides category activation price',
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
    expect(find.text('UGX 1,250,000'), findsNothing);
    expect(find.text('Pay category activation'), findsNothing);
    expect(
      find.textContaining(
          'payment does not approve your provider registration'),
      findsNothing,
    );
  });

  testWidgets('payment confirmation does not replace provider verification',
      (tester) async {
    await tester.pumpWidget(_app(_registration('payment_confirmed')));
    await tester.pumpAndSettle();

    expect(find.text('UGX 1,250,000'), findsNothing);
    expect(find.textContaining('Payment'), findsWidgets);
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
      'verification_approved',
      amountMinorUnits: 1250000,
      currencyCode: 'KES',
      currencySymbol: 'KSh',
    )));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('KES 12,500.00 (KSh)'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('KES 12,500.00 (KSh)'), findsOneWidget);
  });
}

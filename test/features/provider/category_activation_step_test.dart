import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/theme/app_theme.dart';
import 'package:nipanze/features/provider/domain/entities/provider_capability.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_registration.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/widgets/category_activation_step.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_flow_progress.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _MockProviderRepository extends Mock implements IProviderRepository {}

const _teal = Color(0xFF0F766E);

ProviderCategoryRegistration _reg({
  String categorySlug = 'construction_building',
  String identityType = 'individual',
  String verificationStatus = 'approved',
  bool activationActive = false,
  String? paymentStatus,
  String? paymentReference,
  int? activationPriceMinorUnits = 15000,
  String? currencyCode = 'UGX',
  String? currencySymbol = 'USh',
  String? countryCode,
}) =>
    ProviderCategoryRegistration(
      id: 'reg-1',
      categorySlug: categorySlug,
      identityType: identityType,
      serviceSlugs: const ['plumbing'],
      reference: 'REG-1',
      status: activationActive ? 'activated' : 'approved',
      verificationStatus: verificationStatus,
      activationActive: activationActive,
      paymentStatus: paymentStatus,
      paymentReference: paymentReference,
      activationPriceMinorUnits: activationPriceMinorUnits,
      currencyCode: currencyCode,
      currencySymbol: currencySymbol,
      countryCode: countryCode,
      submittedAt: DateTime.utc(2026, 12, 12),
    );

Widget _wrap(Widget child, {ThemeMode themeMode = ThemeMode.dark}) =>
    MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  late _MockProviderRepository mockRepo;

  setUp(() {
    mockRepo = _MockProviderRepository();
    when(() => mockRepo.getProviderCapabilities())
        .thenAnswer((_) async => const []);
  });

  testWidgets('Individual Step 4 approved matches mockup semantics',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [_reg(identityType: 'individual')],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final progress = tester.widget<ProviderFlowProgress>(
      find.byType(ProviderFlowProgress),
    );
    expect(progress.providerType, ProviderCategoryType.individual);
    expect(progress.themeVariant.accentColor, AppColors.accent);
    expect(progress.activeSegmentColor, _teal);
    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    expect(find.text('One step left'), findsOneWidget);
    expect(find.text('Pay once to activate this category.'), findsOneWidget);
    expect(find.text('Verification'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('Payment required'), findsOneWidget);
    expect(find.text('UGX 15,000'), findsOneWidget);
    expect(
      find.text(
        'One-time payment, separate from Provider Plan and Pro subscriptions.',
      ),
      findsOneWidget,
    );
    expect(find.text('Activation'), findsOneWidget);
    expect(find.text('Starts after payment'), findsOneWidget);
    expect(find.text('Pay UGX 15,000'), findsOneWidget);

    final payBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Pay UGX 15,000'),
    );
    expect(payBtn.style?.backgroundColor?.resolve({}), _teal);
    expect(payBtn.onPressed, isNotNull);
  });

  testWidgets('Company Step 4 approved uses purple progress and teal card',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [_reg(identityType: 'company')],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.company,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final progress = tester.widget<ProviderFlowProgress>(
      find.byType(ProviderFlowProgress),
    );
    expect(progress.providerType, ProviderCategoryType.company);
    expect(progress.themeVariant.accentColor, AppColors.proPurple);
    expect(progress.activeSegmentColor, _teal);
    expect(find.text('One step left'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Payment required'), findsOneWidget);

    final payBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Pay UGX 15,000'),
    );
    expect(payBtn.style?.backgroundColor?.resolve({}), _teal);
  });

  testWidgets('Step 4 pending payment replaces Pay with status check',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          identityType: 'individual',
          paymentStatus: 'pending',
          paymentReference: 'NIPA-TX-TEST-123',
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Payment pending confirmation'), findsOneWidget);
    expect(find.text('Check payment status'), findsWidgets);
    expect(find.text('Pay UGX 15,000'), findsNothing);

    when(
      () => mockRepo.verifyCategoryActivationPayment(
        paymentReference: 'NIPA-TX-TEST-123',
      ),
    ).thenAnswer((_) async => {'verified': false, 'status': 'pending'});

    final statusButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Check payment status'),
    );
    expect(statusButton.onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Check payment status'));
    await tester.pumpAndSettle();
    verify(
      () => mockRepo.verifyCategoryActivationPayment(
        paymentReference: 'NIPA-TX-TEST-123',
      ),
    ).called(1);
    expect(find.text('Payment pending confirmation'), findsOneWidget);
  });

  testWidgets('Step 4 pending payment can reopen Mobile Money checkout',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          identityType: 'individual',
          paymentStatus: 'pending',
          paymentReference: 'NIPA-TX-PENDING-456',
        ),
      ],
    );
    when(
      () => mockRepo.createCategoryActivationPayment(
        categorySlug: 'construction_building',
        identityType: 'individual',
        paymentReference: any(named: 'paymentReference'),
      ),
    ).thenAnswer(
      (_) async => {
        'status': 'pending',
        'provider_tx_ref': 'NIPA-TX-PENDING-456',
      },
    );
    when(
      () => mockRepo.initializeCategoryActivationCheckout(
        paymentReference: 'NIPA-TX-PENDING-456',
        phoneNumber: any(named: 'phoneNumber'),
        provider: 'mtn',
      ),
    ).thenAnswer(
      (_) async => {
        'status': 'pending',
        'reference': 'NIPA-TX-PENDING-456',
        'transactionId': 'PESAJET-TX-456',
      },
    );
    when(
      () => mockRepo.verifyCategoryActivationPayment(
        paymentReference: 'NIPA-TX-PENDING-456',
      ),
    ).thenAnswer(
      (_) async => {'verified': false, 'status': 'pending'},
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Payment pending confirmation'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Retry'));
    await tester.pumpAndSettle();

    // Opens the Nipanze checkout drawer first.
    expect(find.text('Complete your payment'), findsOneWidget);
    expect(find.text('MTN MoMo'), findsOneWidget);
    expect(find.text('Airtel Money'), findsOneWidget);
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Pay UGX 15,000'),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    verify(
      () => mockRepo.initializeCategoryActivationCheckout(
        paymentReference: 'NIPA-TX-PENDING-456',
        phoneNumber: '+256',
        provider: 'mtn',
      ),
    ).called(1);
    expect(find.text('Payment pending'), findsOneWidget);
    await tester.tap(find.text('Continue in the background'));
  });

  testWidgets(
      'Step 4 displays the activation amount in the selected market currency',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          activationPriceMinorUnits: 45000,
          currencyCode: 'KES',
          currencySymbol: 'KSh',
          countryCode: 'KE',
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          countryCode: 'KE',
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KES 450.00'), findsOneWidget);
    final payButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Pay KES 450.00'),
    );
    expect(payButton.onPressed, isNotNull);
  });

  testWidgets('Step 4 does not invent a price when the registration omits it',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          categorySlug: 'technology_digital',
          activationPriceMinorUnits: null,
          currencyCode: null,
          currencySymbol: null,
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'technology_digital',
          categoryName: 'Technology & Digital',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Activation pricing is not available for your market yet.'),
      findsOneWidget,
    );
    final retryButton = find.widgetWithText(OutlinedButton, 'Retry');
    expect(retryButton, findsOneWidget);
    final payButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Pay to Activate'),
    );
    expect(payButton.onPressed, isNull);

    await tester.tap(retryButton);
    await tester.pumpAndSettle();
    verify(() => mockRepo.getMyCategoryRegistrations()).called(2);
  });

  testWidgets(
      'Step 4 keeps payment unavailable for categories without configured pricing',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          categorySlug: 'uncatalogued_category',
          activationPriceMinorUnits: null,
          currencyCode: null,
          currencySymbol: null,
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'uncatalogued_category',
          categoryName: 'Uncatalogued Category',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Activation pricing is not available for your market yet.'),
      findsOneWidget,
    );
    final retryButton = find.widgetWithText(OutlinedButton, 'Retry');
    expect(retryButton, findsOneWidget);
    final payButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Pay to Activate'),
    );
    expect(payButton.onPressed, isNull);
  });

  testWidgets(
      'Step 4 after payment shows Approved, Paid, Activated & Manage Services',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          identityType: 'company',
          activationActive: true,
          paymentStatus: 'paid',
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.company,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final progress = tester.widget<ProviderFlowProgress>(
      find.byType(ProviderFlowProgress),
    );
    expect(progress.activeSegmentColor, isNull);
    expect(find.text('Category activated'), findsOneWidget);
    expect(
      find.text('You can now offer services in Construction & Building.'),
      findsOneWidget,
    );
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('PAID · UGX 15,000'), findsOneWidget);
    expect(find.text('ACTIVATED'), findsOneWidget);
    expect(find.text('Payment required'), findsNothing);
    expect(find.text('Pay UGX 15,000'), findsNothing);
    expect(find.text('Manage Services'), findsOneWidget);

    final manageBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Manage Services'),
    );
    expect(manageBtn.style?.backgroundColor?.resolve({}), _teal);
  });

  testWidgets('Step 4 pending verification matches mockup exactly',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          identityType: 'company',
          verificationStatus: 'pending',
          activationActive: false,
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.company,
          providerRepository: mockRepo,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final progress = tester.widget<ProviderFlowProgress>(
      find.byType(ProviderFlowProgress),
    );
    expect(progress.activeSegmentColor, AppColors.warning);
    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    expect(find.text('We are reviewing your documents'), findsOneWidget);
    expect(find.text('Nothing to do right now.'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);
    expect(find.text('Price shown after approval'), findsOneWidget);
    expect(find.text('Construction & Building'), findsOneWidget);
    expect(find.text('Back to Provider Services'), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Back to Provider Services'),
      findsOneWidget,
    );
    expect(find.text('Pay UGX 15,000'), findsNothing);
  });

  testWidgets('Step 4 shows actual required proof review states',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [_reg(verificationStatus: 'approved')],
    );
    when(() => mockRepo.getProviderCapabilities()).thenAnswer(
      (_) async => [
        ProviderCapability(
          id: 'proof-pending',
          userId: 'user-1',
          capabilitySlug: 'plumbing',
          capabilityName: 'Plumbing License',
          categorySlug: 'construction_building',
          verificationLevel: ProviderVerificationLevel.selfDeclared,
          verificationPolicy: ProviderVerificationPolicy.requiredProof,
          status: ProviderCapabilityStatus.pendingReview,
          pendingEvidenceCount: 1,
          createdAt: DateTime.utc(2026, 12, 12),
        ),
        ProviderCapability(
          id: 'proof-approved',
          userId: 'user-1',
          capabilitySlug: 'electrical',
          capabilityName: 'Electrical Certificate',
          categorySlug: 'construction_building',
          verificationLevel: ProviderVerificationLevel.providerVerified,
          verificationPolicy: ProviderVerificationPolicy.requiredProof,
          status: ProviderCapabilityStatus.providerVerified,
          approvedEvidenceCount: 1,
          createdAt: DateTime.utc(2026, 12, 12),
        ),
        ProviderCapability(
          id: 'proof-rejected',
          userId: 'user-1',
          capabilitySlug: 'welding',
          capabilityName: 'Welding Certificate',
          categorySlug: 'construction_building',
          verificationLevel: ProviderVerificationLevel.selfDeclared,
          verificationPolicy: ProviderVerificationPolicy.requiredProof,
          status: ProviderCapabilityStatus.rejected,
          rejectedEvidenceCount: 1,
          latestRejectReason: 'Certificate is unreadable',
          createdAt: DateTime.utc(2026, 12, 12),
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          allowActivationWithoutRoleApproval: true,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('We are reviewing your documents'), findsOneWidget);
    expect(find.text('Plumbing License'), findsOneWidget);
    expect(find.text('Electrical Certificate'), findsOneWidget);
    expect(find.text('Welding Certificate'), findsOneWidget);
    expect(find.text('Under review'), findsOneWidget);
    expect(find.text('Approved'), findsWidgets);
    expect(find.text('Rejected'), findsWidgets);
    expect(find.text('Certificate is unreadable'), findsOneWidget);
    expect(find.text('Pay UGX 15,000'), findsNothing);
  });

  testWidgets('Step 4 rejected documents shows reason and Update Documents',
      (tester) async {
    var updated = false;
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        ProviderCategoryRegistration(
          id: 'reg-rej',
          categorySlug: 'construction_building',
          identityType: 'company',
          serviceSlugs: const ['plumbing'],
          reference: 'REG-REJ',
          status: 'verification_rejected',
          verificationStatus: 'rejected',
          verificationReason: 'Blurry business certificate',
          activationActive: false,
          submittedAt: DateTime.utc(2026, 12, 12),
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          providerType: ProviderCategoryType.company,
          providerRepository: mockRepo,
          onResubmit: () => updated = true,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final progress = tester.widget<ProviderFlowProgress>(
      find.byType(ProviderFlowProgress),
    );
    expect(progress.activeSegmentColor, AppColors.danger);
    expect(find.text('Your documents need changes'), findsOneWidget);
    expect(find.text('Reason: Blurry business certificate'), findsOneWidget);
    expect(find.text('Not approved'), findsOneWidget);
    expect(find.text('Available after approval'), findsOneWidget);
    expect(find.text('Construction & Building'), findsOneWidget);
    expect(find.text('Pay UGX 15,000'), findsNothing);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Update Documents'));
    expect(updated, isTrue);
  });

  testWidgets('Job Step 4 hides non-proof roles and shows proof progress',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          categorySlug: 'technology_digital',
          identityType: 'individual',
          verificationStatus: 'approved',
        ),
      ],
    );
    when(() => mockRepo.getProviderCapabilities()).thenAnswer(
      (_) async => [
        ProviderCapability(
          id: 'role-open',
          userId: 'user-1',
          capabilitySlug: 'work_it_technician',
          capabilityType: 'work',
          capabilityName: 'IT Technician',
          categorySlug: 'technology_digital',
          verificationLevel: ProviderVerificationLevel.selfDeclared,
          verificationPolicy: ProviderVerificationPolicy.open,
          status: ProviderCapabilityStatus.active,
          createdAt: DateTime.utc(2026, 12, 12),
        ),
        ProviderCapability(
          id: 'role-proof',
          userId: 'user-1',
          capabilitySlug: 'work_security_specialist',
          capabilityType: 'work',
          capabilityName: 'Security Specialist',
          categorySlug: 'technology_digital',
          verificationLevel: ProviderVerificationLevel.selfDeclared,
          verificationPolicy: ProviderVerificationPolicy.requiredProof,
          status: ProviderCapabilityStatus.inactive,
          roleQualificationClaims: const [
            {
              'qualification_slug': 'security_certification',
              'qualification_name': 'Security Certification',
              'is_required_proof': true,
              'has_evidence': false,
              'status': 'not_submitted',
            },
          ],
          createdAt: DateTime.utc(2026, 12, 12),
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'technology_digital',
          categoryName: 'Technology & Digital',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          allowActivationWithoutRoleApproval: true,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('One step left'), findsOneWidget);
    expect(find.text('IT Technician'), findsNothing);
    expect(
      find.text('Security Specialist · Security Certification'),
      findsOneWidget,
    );
    expect(find.text('Approved'), findsWidgets);
    expect(find.text('Not uploaded'), findsOneWidget);
    expect(find.text('Pay UGX 15,000'), findsOneWidget);
  });

  testWidgets(
      'Health Job Step 4 requires proof approval before allowing payment',
      (tester) async {
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer(
      (_) async => [
        _reg(
          categorySlug: 'health_medical',
          identityType: 'individual',
          verificationStatus: 'under_review',
        ),
      ],
    );
    when(() => mockRepo.getProviderCapabilities()).thenAnswer(
      (_) async => [
        ProviderCapability(
          id: 'role-health',
          userId: 'user-1',
          capabilitySlug: 'work_nurse',
          capabilityType: 'work',
          capabilityName: 'Nurse',
          categorySlug: 'health_medical',
          verificationLevel: ProviderVerificationLevel.selfDeclared,
          verificationPolicy: ProviderVerificationPolicy.requiredProof,
          status: ProviderCapabilityStatus.pendingReview,
          pendingEvidenceCount: 1,
          roleQualificationClaims: const [
            {
              'qualification_slug': 'medical_licence',
              'qualification_name': 'Medical Licence',
              'is_required_proof': true,
              'has_evidence': true,
              'status': 'pending_review',
            },
          ],
          createdAt: DateTime.utc(2026, 12, 12),
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        CategoryActivationStep(
          categorySlug: 'health_medical',
          categoryName: 'Health & Medical',
          providerType: ProviderCategoryType.individual,
          providerRepository: mockRepo,
          allowActivationWithoutRoleApproval: false,
          pollInterval: const Duration(hours: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('We are reviewing your documents'), findsOneWidget);
    expect(find.text('Nurse · Medical Licence'), findsOneWidget);
    expect(find.text('Under review'), findsOneWidget);
    expect(find.text('Pay UGX 15,000'), findsNothing);
  });
}

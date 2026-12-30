import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nipanze/core/theme/app_theme.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_registration.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/pages/add_service_sheet.dart';
import 'package:nipanze/features/provider/presentation/provider_identity_theme.dart';
import 'package:nipanze/features/provider/presentation/widgets/category_activation_step.dart';
import 'package:nipanze/features/provider/presentation/widgets/company_details_step.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_flow_progress.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_type_sheet.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _TestProviderRepository implements IProviderRepository {
  _TestProviderRepository({this.registrations = const []});

  final List<ProviderCategoryRegistration> registrations;
  final List<String> initializedPaymentReferences = [];

  @override
  Future<List<ProviderCategoryRegistration>>
      getMyCategoryRegistrations() async => registrations;

  @override
  Future<Map<String, dynamic>> createCategoryActivationPayment({
    required String categorySlug,
    required String identityType,
    required String paymentReference,
  }) async =>
      {
        'status': 'pending',
        'provider_tx_ref': paymentReference,
      };

  @override
  Future<Map<String, dynamic>> initializeCategoryActivationCheckout({
    required String paymentReference,
    required String phoneNumber,
    required String provider,
  }) async {
    initializedPaymentReferences.add(paymentReference);
    return {
      'status': 'pending',
      'reference': paymentReference,
      'transactionId': 'PESAJET-TX-TEST-0001',
    };
  }

  @override
  Future<Map<String, dynamic>> verifyCategoryActivationPayment({
    required String paymentReference,
  }) async =>
      {'verified': false, 'status': 'pending'};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('switch confirmation invokes the switch and supports cancel',
      (tester) async {
    var confirmCount = 0;
    var cancelCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: IdentitySwitchConfirmStep(
            categoryName: 'Loans',
            from: ProviderCategoryType.company,
            to: ProviderCategoryType.individual,
            pendingOffers: 0,
            onConfirm: () => confirmCount++,
            onCancel: () => cancelCount++,
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(
      tester.element(find.byType(IdentitySwitchConfirmStep)),
    )!;
    expect(find.text(l10n.providerIdentityConfirm), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text(l10n.providerIdentityConfirm));
    expect(confirmCount, 1);

    await tester.tap(find.text('Cancel'));
    expect(cancelCount, 1);
  });

  testWidgets('existing identity has a clear no-switch return action',
      (tester) async {
    var continueCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ProviderTypeStep(
            selected: ProviderCategoryType.company,
            saving: false,
            error: null,
            onSelect: (_) {},
            onContinue: () => continueCount++,
            initialDisplayName: 'Acme',
            companyPreviewName: 'Acme',
            categoryName: 'Loans',
            currentType: ProviderCategoryType.company,
            entitySubtype: null,
            onEntitySubtypeSelect: (_) {},
          ),
        ),
      ),
    );

    final l10n =
        AppLocalizations.of(tester.element(find.byType(ProviderTypeStep)))!;
    final returnLabel =
        l10n.providerTypeKeepAndReturn(l10n.providerBusinessOrganization);
    expect(find.text(returnLabel), findsOneWidget);

    final returnButton = tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, returnLabel));
    expect(returnButton.onPressed, isNotNull);
    await tester.tap(find.text(returnLabel));
    expect(continueCount, 1);
  });

  testWidgets('identity cards use matching purple and blue accents',
      (tester) async {
    for (final (providerType, expectedAccent) in [
      (ProviderCategoryType.company, AppColors.proPurple),
      (ProviderCategoryType.individual, AppColors.accent),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProviderTypeCard(
              type: providerType,
              title: 'Provider',
              description: 'Provider details',
              selected: true,
              onTap: () {},
            ),
          ),
        ),
      );

      final card = tester.widget<Container>(
        find.descendant(
          of: find.byType(ProviderTypeCard),
          matching: find.byType(Container).first,
        ),
      );
      final decoration = card.decoration! as BoxDecoration;
      expect(decoration.border!.top.color, expectedAccent);
    }
  });

  testWidgets('progress uses purple for companies and blue for individuals',
      (tester) async {
    for (final (providerType, expectedAccent) in [
      (ProviderCategoryType.company, AppColors.proPurple),
      (ProviderCategoryType.individual, AppColors.accent),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProviderFlowProgress(
              step: 2,
              providerType: providerType,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final segments = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(ProviderFlowProgress),
          matching: find.byType(Container),
        ),
      );
      final colors = segments
          .map((segment) => (segment.decoration! as BoxDecoration).color)
          .toList();

      expect(colors, [
        expectedAccent,
        expectedAccent,
        isNot(expectedAccent),
        isNot(expectedAccent),
      ]);
      expect(find.text('STEP 2 OF 4'), findsOneWidget);
      expect(
        DefaultTextStyle.of(tester.element(find.text('STEP 2 OF 4')))
            .style
            .color,
        expectedAccent,
      );
    }
  });

  testWidgets('company categories advance from details to verification',
      (tester) async {
    var saveCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CompanyDetailsStep(
            categorySlug: 'business_services',
            serviceCount: 1,
            roleCount: 0,
            initialProfile: null,
            companyName: 'Acme',
            providerRepository: _TestProviderRepository(),
            onDraftChanged: (_) {},
            onSave: ({required profile}) async {
              saveCount++;
            },
          ),
        ),
      ),
    );

    expect(find.text('STEP 2 OF 4'), findsOneWidget);
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 3 OF 4'), findsOneWidget);
    expect(find.text('Back to details'), findsNothing);

    final saveLabel =
        AppLocalizations.of(tester.element(find.byType(CompanyDetailsStep)))!
            .companySave;
    await tester.tap(find.text(saveLabel));
    await tester.pump();
    expect(saveCount, 1);
  });

  testWidgets('company categories advance to step 4 and show payment details',
      (tester) async {
    var saveCount = 0;
    final repo = _TestProviderRepository(
      registrations: const [
        ProviderCategoryRegistration(
          id: 'reg-1',
          categorySlug: 'business_services',
          identityType: 'company',
          serviceSlugs: ['accounting_tax'],
          reference: 'REG-001',
          status: 'verification_approved',
          verificationStatus: 'approved',
          activationStatus: 'not_purchased',
          submittedAt: null,
          activationPriceMinorUnits: 50000,
          currencyCode: 'UGX',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CompanyDetailsStep(
            categorySlug: 'business_services',
            categoryName: 'Business & Professional Services',
            serviceCount: 1,
            serviceNames: const ['Accounting & Tax'],
            roleCount: 0,
            initialProfile: null,
            companyName: 'Acme',
            enableCategoryActivationStep: true,
            providerRepository: repo,
            onDraftChanged: (_) {},
            onSave: ({required profile}) async {
              saveCount++;
            },
          ),
        ),
      ),
    );

    expect(find.text('STEP 2 OF 4'), findsOneWidget);
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 3 OF 4'), findsOneWidget);

    final l10n =
        AppLocalizations.of(tester.element(find.byType(CompanyDetailsStep)))!;
    await tester.tap(find.text(l10n.companySave));
    await tester.pumpAndSettle();
    expect(saveCount, 1);

    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    expect(find.text(l10n.providerStep4ApprovedTitle), findsOneWidget);
    expect(find.text(l10n.companyEvidenceApproved), findsOneWidget);
    expect(find.text('UGX 50,000'), findsOneWidget);
    expect(find.text(l10n.providerFinalPaymentRequired), findsOneWidget);
    expect(find.text('REG-001'), findsNothing);
    expect(
      find.text(l10n.categoryActivationCheckServices('Accounting & Tax')),
      findsNothing,
    );
  });

  testWidgets(
      'individual activation starts PesaJet Mobile Money and remains pending until verified',
      (tester) async {
    final repo = _TestProviderRepository(
      registrations: const [
        ProviderCategoryRegistration(
          id: 'reg-ind-1',
          categorySlug: 'home_services',
          identityType: 'individual',
          serviceSlugs: ['plumbing'],
          reference: 'REG-IND-001',
          status: 'verification_approved',
          verificationStatus: 'approved',
          activationStatus: 'not_purchased',
          submittedAt: null,
          activationPriceMinorUnits: 25000,
          currencyCode: 'UGX',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CategoryActivationStep(
            categorySlug: 'home_services',
            categoryName: 'Home Services',
            serviceNames: const ['Plumbing'],
            providerType: ProviderCategoryType.individual,
            providerRepository: repo,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(CategoryActivationStep)),
    )!;
    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    expect(find.text(l10n.providerStep4ApprovedTitle), findsOneWidget);
    expect(find.text(l10n.providerStep4ApprovedSubtitle), findsOneWidget);
    expect(find.text(l10n.providerFinalPaymentRequired), findsOneWidget);
    expect(
      find.text(l10n.providerStep4OneTimeSeparate),
      findsOneWidget,
    );
    expect(find.text(l10n.companyEvidenceApproved), findsOneWidget);
    expect(find.text('UGX 25,000'), findsOneWidget);
    expect(find.text('REG-IND-001'), findsNothing);
    expect(
      find.text(l10n.categoryActivationCheckServices('Plumbing')),
      findsNothing,
    );

    await tester.tap(find.text(l10n.providerStep4PayAmount('UGX 25,000')));
    await tester.pumpAndSettle();
    expect(find.text('Complete your payment'), findsOneWidget);
    expect(find.text('Airtel Money'), findsOneWidget);
    final payButton = find.widgetWithText(ElevatedButton, 'Pay UGX 25,000');
    await tester.ensureVisible(payButton);
    await tester.pumpAndSettle();
    await tester.tap(
      payButton,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Payment pending'), findsOneWidget);
    expect(
      repo.initializedPaymentReferences,
      isNotEmpty,
    );
    await tester.tap(find.text('Continue in the background'));
  });

  testWidgets(
      'category activation recognises existing account-level entitlement across identities',
      (tester) async {
    // Activated previously as Individual, now registering as Company.
    final repo = _TestProviderRepository(
      registrations: const [
        ProviderCategoryRegistration(
          id: 'reg-ind-paid',
          categorySlug: 'business_services',
          identityType: 'individual',
          serviceSlugs: ['accounting_tax'],
          reference: 'REG-IND-PAID',
          status: 'activation_active',
          verificationStatus: 'approved',
          activationStatus: 'active',
          submittedAt: null,
          activationActive: true,
        ),
        ProviderCategoryRegistration(
          id: 'reg-co-new',
          categorySlug: 'business_services',
          identityType: 'company',
          serviceSlugs: ['accounting_tax'],
          reference: 'REG-CO-NEW',
          status: 'verification_approved',
          verificationStatus: 'approved',
          activationStatus: 'not_purchased',
          submittedAt: null,
          activationPriceMinorUnits: 50000,
          currencyCode: 'UGX',
          activationActive: false,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CategoryActivationStep(
            categorySlug: 'business_services',
            categoryName: 'Business & Professional Services',
            serviceNames: const ['Accounting & Tax'],
            providerType: ProviderCategoryType.company,
            providerRepository: repo,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(CategoryActivationStep)),
    )!;
    expect(find.text(l10n.providerStep4ActivatedTitle), findsOneWidget);
    expect(find.text(l10n.companyEvidenceApproved), findsOneWidget);
    expect(
        find.text(l10n.providerStep4PaidAmount('UGX 50,000')), findsOneWidget);
    expect(find.text(l10n.providerStep4Activated), findsOneWidget);
    expect(find.text(l10n.providerStep4PayToActivate), findsNothing);
    expect(find.text(l10n.providerActionManageServices), findsOneWidget);
  });

  testWidgets(
      'category activation disables payment until verification approved',
      (tester) async {
    final repo = _TestProviderRepository(
      registrations: const [
        ProviderCategoryRegistration(
          id: 'reg-pending',
          categorySlug: 'business_services',
          identityType: 'company',
          serviceSlugs: ['accounting_tax'],
          reference: 'REG-PENDING',
          status: 'verification_pending',
          verificationStatus: 'pending',
          activationStatus: 'not_purchased',
          submittedAt: null,
          activationPriceMinorUnits: 50000,
          currencyCode: 'UGX',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CategoryActivationStep(
            categorySlug: 'business_services',
            categoryName: 'Business & Professional Services',
            serviceNames: const ['Accounting & Tax'],
            providerType: ProviderCategoryType.company,
            providerRepository: repo,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(CategoryActivationStep)),
    )!;
    expect(find.text(l10n.providerStep4UnderReviewTitle), findsOneWidget);
    expect(find.text(l10n.providerStep4UnderReviewSubtitle), findsOneWidget);
    expect(find.text(l10n.providerCapabilityPendingReview), findsOneWidget);
    expect(find.text(l10n.providerStep4PriceAfterApproval), findsOneWidget);
    expect(find.text('REG-PENDING'), findsNothing);
    expect(find.text('UGX 50,000'), findsNothing);
    expect(find.text(l10n.providerStep4PayToActivate), findsNothing);
    expect(find.text(l10n.providerFinalBackToServices), findsOneWidget);
  });

  testWidgets(
      'approved activation without local pricing shows retry and no payment',
      (tester) async {
    final repo = _TestProviderRepository(
      registrations: const [
        ProviderCategoryRegistration(
          id: 'reg-no-price',
          categorySlug: 'business_services',
          identityType: 'company',
          serviceSlugs: ['accounting_tax'],
          reference: 'REG-NO-PRICE',
          status: 'verification_approved',
          verificationStatus: 'approved',
          activationStatus: 'not_purchased',
          submittedAt: null,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CategoryActivationStep(
            categorySlug: 'business_services',
            categoryName: 'Business & Professional Services',
            countryCode: 'KE',
            providerType: ProviderCategoryType.company,
            providerRepository: repo,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(CategoryActivationStep)),
    )!;
    expect(find.text(l10n.categoryActivationPriceUnavailable), findsOneWidget);
    expect(find.text(l10n.categoryActivationRetry), findsWidgets);
    final paymentButton = tester.widget<FilledButton>(find.widgetWithText(
      FilledButton,
      l10n.providerStep4PayToActivate,
    ));
    expect(paymentButton.onPressed, isNull);
    expect(find.text('UGX'), findsNothing);
  });

  testWidgets('category activation shows rejection reason and resubmit action',
      (tester) async {
    var resubmitted = false;
    final repo = _TestProviderRepository(
      registrations: const [
        ProviderCategoryRegistration(
          id: 'reg-rejected',
          categorySlug: 'business_services',
          identityType: 'company',
          serviceSlugs: ['accounting_tax'],
          reference: 'REG-REJECTED',
          status: 'verification_rejected',
          verificationStatus: 'rejected',
          verificationReason: 'Blurry business certificate',
          activationStatus: 'not_purchased',
          submittedAt: null,
          activationPriceMinorUnits: 50000,
          currencyCode: 'UGX',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CategoryActivationStep(
            categorySlug: 'business_services',
            categoryName: 'Business & Professional Services',
            providerType: ProviderCategoryType.company,
            providerRepository: repo,
            onResubmit: () => resubmitted = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(CategoryActivationStep)),
    )!;
    expect(find.text(l10n.providerStep4RejectedTitle), findsOneWidget);
    expect(
      find.text(
          l10n.providerStep4RejectedSubtitle('Blurry business certificate')),
      findsOneWidget,
    );
    expect(find.text(l10n.providerStep4NotApproved), findsOneWidget);
    expect(find.text(l10n.providerStep4AvailableAfterApproval), findsOneWidget);
    await tester.tap(find.text(l10n.providerStep4UpdateDocuments));
    expect(resubmitted, isTrue);
  });

  test(
      'ProviderIdentityTheme resolves blue for individual and purple for company',
      () {
    final individual =
        ProviderIdentityTheme.resolve(ProviderCategoryType.individual);
    final company = ProviderIdentityTheme.resolve(ProviderCategoryType.company);

    expect(individual.accent, AppColors.accent);
    expect(company.accent, AppColors.proPurple);
  });

  test('ProviderFlowTheme resolves business purple and individual blue', () {
    expect(
      ProviderFlowTheme.fromProviderType(ProviderCategoryType.company),
      ProviderFlowTheme.business,
    );
    expect(
      ProviderFlowTheme.fromProviderType(ProviderCategoryType.individual),
      ProviderFlowTheme.individual,
    );
    expect(ProviderFlowTheme.business.accentColor, AppColors.proPurple);
    expect(ProviderFlowTheme.individual.accentColor, AppColors.accent);
  });

  testWidgets('progress updates segments and counter forward and backward',
      (tester) async {
    Future<void> pumpStep(int step, ProviderCategoryType type) {
      return tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ProviderFlowProgress(
              step: step,
              providerType: type,
            ),
          ),
        ),
      );
    }

    await pumpStep(1, ProviderCategoryType.company);
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 4'), findsOneWidget);

    await pumpStep(4, ProviderCategoryType.company);
    await tester.pumpAndSettle();
    expect(find.text('STEP 4 OF 4'), findsOneWidget);

    final forwardColors = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(ProviderFlowProgress),
            matching: find.byType(Container),
          ),
        )
        .map((segment) => (segment.decoration! as BoxDecoration).color)
        .toList();
    expect(forwardColors, [
      AppColors.proPurple,
      AppColors.proPurple,
      AppColors.proPurple,
      AppColors.proPurple,
    ]);

    await pumpStep(2, ProviderCategoryType.individual);
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 OF 4'), findsOneWidget);

    final backColors = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(ProviderFlowProgress),
            matching: find.byType(Container),
          ),
        )
        .map((segment) => (segment.decoration! as BoxDecoration).color)
        .toList();
    expect(backColors, [
      AppColors.accent,
      AppColors.accent,
      isNot(AppColors.accent),
      isNot(AppColors.accent),
    ]);
  });

  testWidgets('progress supports 4-step override for both identities',
      (tester) async {
    for (final (providerType, expectedAccent) in [
      (ProviderCategoryType.individual, AppColors.accent),
      (ProviderCategoryType.company, AppColors.proPurple),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProviderFlowProgress(
              step: 2,
              totalSteps: 4,
              providerType: providerType,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final segments = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(ProviderFlowProgress),
          matching: find.byType(Container),
        ),
      );
      final colors = segments
          .map((segment) => (segment.decoration! as BoxDecoration).color)
          .toList();

      expect(colors, [
        expectedAccent,
        expectedAccent,
        isNot(expectedAccent),
        isNot(expectedAccent),
      ]);
      expect(find.text('STEP 2 OF 4'), findsOneWidget);
    }
  });
}

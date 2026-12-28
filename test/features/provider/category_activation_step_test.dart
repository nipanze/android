import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/theme/app_theme.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_registration.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/widgets/category_activation_step.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_flow_progress.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _MockProviderRepository extends Mock implements IProviderRepository {}

const _teal = Color(0xFF0F766E);
const _tealOnDark = Color(0xFF2DD4BF);

ProviderCategoryRegistration _reg({
  String categorySlug = 'construction_building',
  String identityType = 'individual',
  String verificationStatus = 'approved',
  bool activationActive = false,
  String? paymentStatus,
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
    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Provider Verification Approved'), findsOneWidget);
    expect(find.text('Category activation fee'), findsOneWidget);
    expect(find.text('Construction & Building'), findsOneWidget);
    expect(find.text('Payment required'), findsOneWidget);
    expect(find.text('UGX 15,000 (USh)'), findsOneWidget);
    expect(find.text('Continue to Payment'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    expect(find.text('Activated'), findsNothing);

    final feeTitle = tester.widget<Text>(find.text('Category activation fee'));
    expect(feeTitle.style?.color, _tealOnDark);

    final continueBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue to Payment'),
    );
    expect(continueBtn.style?.backgroundColor?.resolve({}), _teal);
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
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Payment required'), findsOneWidget);

    final feeTitle = tester.widget<Text>(find.text('Category activation fee'));
    expect(feeTitle.style?.color, _tealOnDark);

    final continueBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue to Payment'),
    );
    expect(continueBtn.style?.backgroundColor?.resolve({}), _teal);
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

    expect(find.text('KES 450.00 (KSh)'), findsOneWidget);
    final continueButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue to Payment'),
    );
    expect(continueButton.onPressed, isNotNull);
  });

  testWidgets(
      'Step 4 does not invent a price when the registration omits it',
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
    final continueButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue to Payment'),
    );
    expect(continueButton.onPressed, isNull);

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
    final continueButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue to Payment'),
    );
    expect(continueButton.onPressed, isNull);
  });

  testWidgets(
      'Step 4 after payment shows Approved, Activated, Paid & Manage Services',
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

    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Provider Verification Approved'), findsOneWidget);
    expect(find.text('Activated'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Payment required'), findsNothing);
    expect(find.text('Continue to Payment'), findsNothing);
    expect(find.text('Not now'), findsNothing);
    expect(find.text('Manage Services'), findsOneWidget);
    expect(
      find.text(
        'This one-time payment is separate from Provider Plan and Pro subscriptions and covers this category across your account.',
      ),
      findsOneWidget,
    );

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

    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);
    expect(find.text('Provider Verification Pending'), findsOneWidget);
    expect(
      find.text(
        'Your provider documents have been submitted and are being reviewed. You can pay the category activation fee once they are approved.',
      ),
      findsOneWidget,
    );
    expect(find.text('What happens next'), findsOneWidget);
    expect(find.text('1. We review your documents'), findsOneWidget);
    expect(find.text('2. You pay the activation fee'), findsOneWidget);
    expect(find.text('3. You start offering services'), findsOneWidget);
    expect(find.text('Refresh status'), findsNothing);
    expect(find.text('Back to Provider Services'), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Back to Provider Services'),
      findsOneWidget,
    );
    expect(find.text('Continue to Payment'), findsNothing);
  });
}

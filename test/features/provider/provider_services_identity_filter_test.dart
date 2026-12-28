import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/di/injection.dart';
import 'package:nipanze/core/theme/app_theme.dart';
import 'package:nipanze/features/account/data/profile_repository.dart';
import 'package:nipanze/features/account/domain/models/user_profile.dart';
import 'package:nipanze/features/account/presentation/cubit/profile_cubit.dart';
import 'package:nipanze/features/needs/data/needs_repository.dart';
import 'package:nipanze/features/needs/domain/models/need_category.dart';
import 'package:nipanze/features/provider/domain/entities/provider_capability.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_activation.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_registration.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/cubit/capabilities_cubit.dart';
import 'package:nipanze/features/provider/presentation/pages/provider_services_page.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _MockProviderRepository extends Mock implements IProviderRepository {}

class _MockNeedsRepository extends Mock implements NeedsRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

ProviderCapability _cap({
  required String id,
  required String slug,
  required String name,
  required String categorySlug,
  required String categoryName,
  required String identityType,
  bool isWork = false,
  bool isUserHidden = false,
  String activationStatus = 'active',
  ProviderCapabilityStatus status = ProviderCapabilityStatus.active,
}) =>
    ProviderCapability(
      id: id,
      userId: 'user-1',
      capabilitySlug: slug,
      capabilityName: name,
      categorySlug: categorySlug,
      categoryName: categoryName,
      identityType: identityType,
      isActive: activationStatus == 'active',
      capabilityType: isWork ? 'work' : 'service',
      activationStatus: activationStatus,
      status: status,
      verificationLevel: ProviderVerificationLevel.providerVerified,
      isUserHidden: isUserHidden,
      createdAt: DateTime.utc(2026, 12, 1),
    );

ProviderCategoryRegistration _reg({
  required String id,
  required String categorySlug,
  required String identityType,
  String status = 'draft',
  String verificationStatus = 'pending',
  String activationStatus = 'not_purchased',
  bool activationActive = false,
  String? paymentStatus,
}) =>
    ProviderCategoryRegistration(
      id: id,
      categorySlug: categorySlug,
      identityType: identityType,
      serviceSlugs: const ['svc'],
      reference: 'REF-$id',
      status: status,
      verificationStatus: verificationStatus,
      activationStatus: activationStatus,
      activationActive: activationActive,
      paymentStatus: paymentStatus,
      submittedAt: DateTime.utc(2026, 12, 1),
    );

Widget _wrap() => MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ProviderServicesPage(),
    );

void main() {
  late _MockProviderRepository mockRepo;
  late _MockNeedsRepository mockNeedsRepo;
  late _MockProfileRepository mockProfileRepo;

  setUp(() async {
    await getIt.reset();
    mockRepo = _MockProviderRepository();
    mockNeedsRepo = _MockNeedsRepository();
    mockProfileRepo = _MockProfileRepository();

    when(() => mockRepo.capabilityProfilesEnabled())
        .thenAnswer((_) async => true);
    when(() => mockRepo.workProfilesEnabled()).thenAnswer((_) async => true);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer(
      (_) async => const {
        'technology_digital': ProviderCategoryType.company,
        'construction_building': ProviderCategoryType.company,
      },
    );
    when(() => mockRepo.getProviderOpportunities()).thenAnswer((_) async => []);

    when(() => mockNeedsRepo.getCategories()).thenAnswer(
      (_) async => const [
        NeedCategory(
          slug: 'technology_digital',
          name: 'Technology & Digital',
          icon: '💻',
          verificationTier: 'B',
        ),
        NeedCategory(
          slug: 'construction_building',
          name: 'Construction & Building',
          icon: '🏗️',
          verificationTier: 'B',
        ),
      ],
    );

    when(() => mockProfileRepo.getProfile()).thenAnswer(
      (_) async => const UserProfile(
        id: 'user-1',
        email: 'provider@example.com',
        accountStatus: 'active',
        fullName: 'Test Provider',
        subscriptionPlan: 'free',
        subscriptionStatus: 'active',
      ),
    );

    getIt.registerSingleton<IProviderRepository>(mockRepo);
    getIt.registerSingleton<NeedsRepository>(mockNeedsRepo);
    getIt.registerSingleton<ProfileRepository>(mockProfileRepo);
    getIt.registerFactory<CapabilitiesCubit>(() => CapabilitiesCubit(mockRepo));
    getIt.registerFactory<ProfileCubit>(() => ProfileCubit(mockProfileRepo));
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('No identity switch is rendered; drafts do not create cards',
      (tester) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'c1',
            slug: 'web_dev',
            name: 'Web Development',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'individual',
          ),
          _cap(
            id: 'c2',
            slug: 'plumbing',
            name: 'Plumbing',
            categorySlug: 'construction_building',
            categoryName: 'Construction & Building',
            identityType: 'company',
          ),
        ]);
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => []);
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer((_) async => [
          _reg(
            id: 'r1',
            categorySlug: 'technology_digital',
            identityType: 'individual',
            status: 'draft',
          ),
          _reg(
            id: 'r2',
            categorySlug: 'construction_building',
            identityType: 'company',
            status: 'draft',
          ),
        ]);

    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('Individual'), findsNothing);
    expect(find.text('Company'), findsNothing);
    expect(find.text('All 0'), findsOneWidget);
    expect(find.text('Web Development'), findsNothing);
    expect(find.text('Plumbing'), findsNothing);
  });

  testWidgets(
      'Completed registration awaiting activation shows card with Activate Category; drafts stay hidden',
      (tester) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'co-approved-unpaid',
            slug: 'plumbing',
            name: 'Plumbing',
            categorySlug: 'construction_building',
            categoryName: 'Construction & Building',
            identityType: 'company',
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'ind-draft',
            slug: 'it_tech',
            name: 'IT Technician',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'individual',
            isWork: true,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'co-draft-same-cat',
            slug: 'cloud',
            name: 'Cloud Hosting',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'company',
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
        ]);
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => []);
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer((_) async => [
          _reg(
            id: 'r-co-approved',
            categorySlug: 'construction_building',
            identityType: 'company',
            status: 'verification_approved',
            verificationStatus: 'approved',
            activationStatus: 'not_purchased',
            activationActive: false,
          ),
          _reg(
            id: 'r-ind-draft',
            categorySlug: 'technology_digital',
            identityType: 'individual',
            status: 'draft',
          ),
          _reg(
            id: 'r-co-draft',
            categorySlug: 'technology_digital',
            identityType: 'company',
            status: 'draft',
          ),
        ]);

    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('All 1'), findsOneWidget);
    expect(find.text('Services 1'), findsOneWidget);
    expect(find.text('Jobs 0'), findsOneWidget);
    expect(find.text('Plumbing'), findsOneWidget);
    expect(find.text('Activate Category'), findsOneWidget);
    expect(find.text('IT Technician'), findsNothing);
    expect(find.text('Cloud Hosting'), findsNothing);
  });

  testWidgets(
      'Draft never suppresses completed registration in the same category',
      (tester) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'ind-completed',
            slug: 'it_tech',
            name: 'IT Technician',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'individual',
            isWork: true,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'co-draft',
            slug: 'cloud',
            name: 'Cloud Hosting',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'company',
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
        ]);
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => []);
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer((_) async => [
          _reg(
            id: 'r-ind-completed',
            categorySlug: 'technology_digital',
            identityType: 'individual',
            status: 'verification_approved',
            verificationStatus: 'approved',
            activationStatus: 'not_purchased',
            activationActive: false,
          ),
          _reg(
            id: 'r-co-draft',
            categorySlug: 'technology_digital',
            identityType: 'company',
            status: 'draft',
          ),
        ]);

    // categoryTypes maps technology_digital -> company, but company is a draft,
    // so the completed Individual registration must still display.
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('All 1'), findsOneWidget);
    expect(find.text('Jobs 1'), findsOneWidget);
    expect(find.text('IT Technician'), findsOneWidget);
    expect(find.text('Activate Category'), findsOneWidget);
    expect(find.text('Cloud Hosting'), findsNothing);
  });

  testWidgets(
      'Both identities activated in one category show ONE card using wizard identity',
      (tester) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'ind-1',
            slug: 'it_tech',
            name: 'IT Technician',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'individual',
            isWork: true,
          ),
          _cap(
            id: 'co-1',
            slug: 'cloud',
            name: 'Cloud Services',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'company',
          ),
        ]);
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          const ProviderCategoryActivation(
            categorySlug: 'technology_digital',
            identityType: 'individual',
          ),
          const ProviderCategoryActivation(
            categorySlug: 'technology_digital',
            identityType: 'company',
          ),
        ]);
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer((_) async => [
          _reg(
            id: 'r-ind',
            categorySlug: 'technology_digital',
            identityType: 'individual',
            status: 'activation_active',
            verificationStatus: 'approved',
            activationStatus: 'active',
            activationActive: true,
          ),
          _reg(
            id: 'r-co',
            categorySlug: 'technology_digital',
            identityType: 'company',
            status: 'activation_active',
            verificationStatus: 'approved',
            activationStatus: 'active',
            activationActive: true,
          ),
        ]);

    // categoryTypes maps technology_digital -> company in setUp.
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('All 1'), findsOneWidget);
    expect(find.text('Services 1'), findsOneWidget);
    expect(find.text('Jobs 0'), findsOneWidget);
    expect(find.text('Cloud Services'), findsOneWidget);
    expect(find.text('IT Technician'), findsNothing);
  });

  testWidgets(
      'Service card reflects the active category identity after a switch',
      (tester) async {
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer(
      (_) async => const {
        'technology_digital': ProviderCategoryType.individual,
      },
    );
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'co-service',
            slug: 'cloud',
            name: 'Cloud Services',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            identityType: 'company',
          ),
        ]);
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => []);
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer((_) async => [
          _reg(
            id: 'r-co',
            categorySlug: 'technology_digital',
            identityType: 'company',
            status: 'verification_approved',
            verificationStatus: 'approved',
          ),
        ]);

    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('Individual · Technology & Digital'), findsOneWidget);
    expect(find.text('Cloud Services'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/di/injection.dart';
import 'package:nipanze/features/account/data/profile_repository.dart';
import 'package:nipanze/features/account/domain/models/user_profile.dart';
import 'package:nipanze/features/account/presentation/cubit/profile_cubit.dart';
import 'package:nipanze/features/needs/data/needs_repository.dart';
import 'package:nipanze/features/needs/domain/models/need_category.dart';
import 'package:nipanze/features/provider/domain/entities/provider_capability.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_activation.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/domain/services/provider_activation_policy.dart';
import 'package:nipanze/features/provider/presentation/cubit/capabilities_cubit.dart';
import 'package:nipanze/features/provider/presentation/cubit/capabilities_state.dart';
import 'package:nipanze/features/provider/presentation/pages/provider_services_page.dart';
import 'package:nipanze/features/provider/presentation/widgets/capability_badge.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _MockProviderRepository extends Mock implements IProviderRepository {}

class _MockNeedsRepository extends Mock implements NeedsRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

ProviderCapability _cap({
  String id = 'cap-1',
  String slug = 'plumbing',
  String capabilityName = 'Plumbing',
  String categorySlug = 'home_services',
  String categoryName = 'Home Services',
  bool isActive = false,
  String? activationStatus = 'inactive',
  DateTime? activatedAt,
  ProviderVerificationLevel verificationLevel =
      ProviderVerificationLevel.selfDeclared,
  ProviderCapabilityStatus? status,
  int pendingEvidenceCount = 0,
  int rejectedEvidenceCount = 0,
  bool isWork = false,
}) =>
    ProviderCapability(
      id: id,
      userId: 'user-1',
      capabilitySlug: slug,
      capabilityName: capabilityName,
      categorySlug: categorySlug,
      categoryName: categoryName,
      verificationLevel: verificationLevel,
      createdAt: DateTime.utc(2026, 12, 12),
      isActive: isActive,
      activationStatus: activationStatus,
      activatedAt: activatedAt,
      status: status,
      pendingEvidenceCount: pendingEvidenceCount,
      rejectedEvidenceCount: rejectedEvidenceCount,
      capabilityType: isWork ? 'work' : 'service',
    );

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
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
    when(() => mockRepo.workProfilesEnabled()).thenAnswer((_) async => false);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer(
        (_) async => {'home_services': ProviderCategoryType.individual});
    when(() => mockRepo.getProviderOpportunities()).thenAnswer((_) async => []);
    when(() => mockRepo.getActivationPolicy()).thenAnswer((_) async => {
          'individual_allowance': 5,
          'company_allowance': 12,
          'tier_costs': {'A': 1, 'B': 2, 'C': 3},
          'individual_plan': 'provider',
          'company_plan': 'pro',
        });

    when(() => mockNeedsRepo.getCategories()).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'home_services',
            name: 'Home Services',
            icon: '🔧',
            verificationTier: 'B',
          ),
          NeedCategory(
            slug: 'legal_compliance',
            name: 'Legal & Compliance',
            icon: '⚖️',
            verificationTier: 'C',
          ),
        ]);

    when(() => mockProfileRepo.getProfile())
        .thenAnswer((_) async => const UserProfile(
              id: 'user-1',
              email: 'provider@example.com',
              accountStatus: 'active',
              fullName: 'Test Provider',
              subscriptionPlan: 'lender',
              subscriptionStatus: 'active',
            ));

    getIt.registerSingleton<IProviderRepository>(mockRepo);
    getIt.registerSingleton<NeedsRepository>(mockNeedsRepo);
    getIt.registerSingleton<ProfileRepository>(mockProfileRepo);
    getIt.registerFactory<CapabilitiesCubit>(() => CapabilitiesCubit(mockRepo));
    getIt.registerFactory<ProfileCubit>(() => ProfileCubit(mockProfileRepo));
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
      'CapabilityBadge renders all 6 contextual states without duplicates',
      (tester) async {
    Future<void> pumpBadge({
      required ProviderCapability cap,
      bool subscriptionValid = true,
      bool hasExpiredSubscription = false,
    }) =>
        tester.pumpWidget(_wrap(CapabilityBadge(
          capability: cap,
          categoryTier: 'B',
          activationCost: 2,
          subscriptionValid: subscriptionValid,
          hasExpiredSubscription: hasExpiredSubscription,
          onActivate: () {},
          onTap: () {},
          onAddProof: () {},
          onEdit: () {},
          onRenewSubscription: () {},
        )));

    // 1. Not activated
    await pumpBadge(
      cap: _cap(
          activationStatus: 'inactive',
          status: ProviderCapabilityStatus.inactive),
    );
    expect(find.text('Activate Services'), findsOneWidget);
    expect(find.text('Tier B · 2 pts'), findsOneWidget);

    // 2. Verification pending
    await pumpBadge(
      cap: _cap(
        activationStatus: 'pending_verification',
        status: ProviderCapabilityStatus.pendingReview,
        pendingEvidenceCount: 1,
      ),
    );
    expect(find.text('View Status'), findsOneWidget);
    expect(find.text('Activate Services'), findsNothing);

    // 3. Evidence rejected
    await pumpBadge(
      cap: _cap(
        activationStatus: 'inactive',
        status: ProviderCapabilityStatus.rejected,
        rejectedEvidenceCount: 1,
      ),
    );
    expect(find.text('Resubmit Evidence'), findsOneWidget);
    expect(find.text('Activate Services'), findsNothing);

    // 4. Ready to activate
    await pumpBadge(
      cap: _cap(
        activationStatus: 'ready',
        status: ProviderCapabilityStatus.ready,
        verificationLevel: ProviderVerificationLevel.providerVerified,
      ),
    );
    expect(find.text('Activate Services'), findsOneWidget);

    // 5. Active
    await pumpBadge(
      cap: _cap(
        isActive: true,
        activationStatus: 'active',
        status: ProviderCapabilityStatus.active,
      ),
    );
    expect(find.text('Manage Services'), findsOneWidget);
    expect(find.text('Activate Services'), findsNothing);
    expect(find.text('Renew Subscription'), findsNothing);

    // Active services stay active even if the account subscription check
    // is stale or has expired.
    await pumpBadge(
      cap: _cap(
        isActive: true,
        activationStatus: 'active',
        status: ProviderCapabilityStatus.active,
      ),
      subscriptionValid: false,
      hasExpiredSubscription: true,
    );
    expect(find.text('Manage Services'), findsOneWidget);
    expect(find.text('Renew Subscription'), findsNothing);

    // 6. Subscription expired vs Free plan
    await pumpBadge(
      cap: _cap(
        activationStatus: 'expired',
        status: ProviderCapabilityStatus.expired,
      ),
      subscriptionValid: false,
      hasExpiredSubscription: true,
    );
    expect(find.text('Renew Subscription'), findsOneWidget);
    expect(find.text('Activate Services'), findsNothing);

    await pumpBadge(
      cap: _cap(
        activationStatus: 'inactive',
        status: ProviderCapabilityStatus.ready,
      ),
      subscriptionValid: false,
      hasExpiredSubscription: false,
    );
    expect(find.text('Explore Plans'), findsOneWidget);
  });

  test(
      'CapabilitiesCubit preserves CapabilitiesLoaded when activateCapability throws',
      () async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(activationStatus: 'inactive'),
        ]);
    when(() => mockRepo.activateCapability(
          providerCapabilityId: any(named: 'providerCapabilityId'),
        )).thenThrow(Exception('Activation limit reached'));

    final cubit = CapabilitiesCubit(mockRepo);
    await cubit.loadWithOpportunities();
    expect(cubit.state, isA<CapabilitiesLoaded>());
    expect((cubit.state as CapabilitiesLoaded).activationPolicy,
        isA<ProviderActivationPolicy>());

    await expectLater(
      cubit.activateCapability(providerCapabilityId: 'cap-1'),
      throwsException,
    );
    expect(cubit.state, isA<CapabilitiesLoaded>());
    await cubit.close();
  });

  test(
      'CapabilitiesCubit marks activation active before refreshing capabilities',
      () async {
    final inactiveCapability = _cap(
      activationStatus: 'inactive',
      status: ProviderCapabilityStatus.inactive,
    );
    final refreshStarted = Completer<void>();
    final refreshedCapabilities = Completer<List<ProviderCapability>>();
    var capabilityReads = 0;
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) {
      capabilityReads++;
      if (capabilityReads == 1) return Future.value([inactiveCapability]);
      refreshStarted.complete();
      return refreshedCapabilities.future;
    });
    when(() => mockRepo.activateCapability(
          providerCapabilityId: 'cap-1',
        )).thenAnswer((_) async {});

    final cubit = CapabilitiesCubit(mockRepo);
    await cubit.loadWithOpportunities();

    final activation = cubit.activateCapability(providerCapabilityId: 'cap-1');
    await refreshStarted.future;

    final activeCapability =
        (cubit.state as CapabilitiesLoaded).capabilities.single;
    expect(activeCapability.activationStatus, 'active');
    expect(activeCapability.isActive, isTrue);
    expect(
      resolveCapabilityActionState(
        capability: activeCapability,
        displayStatus: activeCapability.status,
      ),
      ProviderCapabilityActionState.active,
    );

    refreshedCapabilities.complete([inactiveCapability]);
    await activation;
    final capabilityAfterStaleRefresh =
        (cubit.state as CapabilitiesLoaded).capabilities.single;
    expect(capabilityAfterStaleRefresh.activationStatus, 'active');
    expect(capabilityAfterStaleRefresh.isActive, isTrue);
    await cubit.close();
  });

  testWidgets(
      'ProviderServicesPage sorts operational cards before inactive cards',
      (tester) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'inactive',
            slug: 'inactive_service',
            capabilityName: 'Inactive Service',
            categorySlug: 'legal_compliance',
            categoryName: 'Legal & Compliance',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'active',
            slug: 'active_service',
            capabilityName: 'Active Service',
            categorySlug: 'home_services',
            categoryName: 'Home Services',
            isActive: true,
            activationStatus: 'active',
            status: ProviderCapabilityStatus.active,
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'home_services': ProviderCategoryType.individual,
          'legal_compliance': ProviderCategoryType.individual,
        });

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    final activeTop = tester.getTopLeft(find.text('Active Service')).dy;
    final inactiveTop = tester.getTopLeft(find.text('Inactive Service')).dy;
    expect(activeTop, lessThan(inactiveTop));
  });

  testWidgets(
      'ProviderServicesPage shows slim allowance row, safety toolkit, and return-to-request banner',
      (tester) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'cap-1',
            categorySlug: 'home_services',
            isActive: true,
            activationStatus: 'active',
            status: ProviderCapabilityStatus.active,
          ),
          _cap(
            id: 'cap-3',
            slug: 'carpentry',
            categorySlug: 'home_services',
            isActive: false,
            activationStatus: 'expired',
            activatedAt: DateTime.utc(2026, 12, 12),
            status: ProviderCapabilityStatus.expired,
          ),
          _cap(
            id: 'cap-2',
            slug: 'legal_advice',
            categorySlug: 'legal_compliance',
            categoryName: 'Legal & Compliance',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
        ]);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProviderServicesPage(
          originRequestId: 'req-123',
          intendedAction: 'makeOffer',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Return to Request'), findsOneWidget);
    expect(find.textContaining('3 points left'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.shield_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Safety Toolkit'), findsOneWidget);
    expect(find.text('Safety tips'), findsOneWidget);
    expect(find.text('Report a user'), findsOneWidget);
    expect(find.text('Report a problem'), findsOneWidget);
    expect(find.text('Contact support'), findsOneWidget);
  });

  testWidgets(
      'ProviderServicesPage displays Allocated/Used/Remaining, Activated status, and confirmation dialog before activating',
      (tester) async {
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          ProviderCategoryActivation(
            categorySlug: 'home_services',
            identityType: 'individual',
            tier: 'B',
            pointsCost: 2,
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
        ]);
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'cap-1',
            categorySlug: 'home_services',
            categoryName: 'Home Services',
            isActive: true,
            activationStatus: 'active',
            status: ProviderCapabilityStatus.active,
          ),
          _cap(
            id: 'cap-2',
            slug: 'legal_advice',
            capabilityName: 'Legal Advice',
            categorySlug: 'legal_compliance',
            categoryName: 'Legal & Compliance',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'home_services': ProviderCategoryType.individual,
          'legal_compliance': ProviderCategoryType.individual,
        });
    when(() => mockRepo.activateCapability(
          providerCapabilityId: 'cap-2',
        )).thenAnswer((_) async {});

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
          'Your Category Points · Allocated: 5 · Used: 2 · Remaining: 3'),
      findsOneWidget,
    );
    expect(find.text('Activated'), findsOneWidget);
    expect(find.text('Not activated'), findsWidgets);

    await tester.tap(find.text('Activate Services'));
    await tester.pumpAndSettle();

    // Confirmation dialog shows tier, cost, and remaining balance before calling RPC.
    expect(find.text('Activate Legal & Compliance'), findsOneWidget);
    expect(find.textContaining('Category tier: Tier C'), findsOneWidget);
    expect(find.textContaining('3 point(s)'), findsOneWidget);
    verifyNever(() => mockRepo.activateCapability(
          providerCapabilityId: any(named: 'providerCapabilityId'),
        ));

    await tester.tap(find.text('Confirm Activation'));
    await tester.pumpAndSettle();

    verify(() => mockRepo.activateCapability(providerCapabilityId: 'cap-2'))
        .called(1);
  });

  testWidgets(
      'ProviderServicesPage explains additional points required when allowance is insufficient',
      (tester) async {
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          ProviderCategoryActivation(
            categorySlug: 'travel_international',
            identityType: 'individual',
            tier: 'C',
            pointsCost: 3,
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
          ProviderCategoryActivation(
            categorySlug: 'home_services',
            identityType: 'individual',
            tier: 'B',
            pointsCost: 2,
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
        ]);
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'cap-2',
            slug: 'legal_advice',
            capabilityName: 'Legal Advice',
            categorySlug: 'legal_compliance',
            categoryName: 'Legal & Compliance',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'legal_compliance': ProviderCategoryType.individual,
        });

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
          'Your Category Points · Allocated: 5 · Used: 5 · Remaining: 0'),
      findsOneWidget,
    );

    await tester.tap(find.text('Activate Services'));
    await tester.pumpAndSettle();

    expect(find.text('Activation Limit Reached'), findsOneWidget);
    expect(find.textContaining('3 additional activation point(s)'),
        findsOneWidget);
    verifyNever(() => mockRepo.activateCapability(
          providerCapabilityId: any(named: 'providerCapabilityId'),
        ));
  });

  testWidgets(
      'Company Pro counts activated parent categories once (12 - (2+2+3) = 5) and ignores active jobs and unactivated verified categories',
      (tester) async {
    when(() => mockProfileRepo.getProfile())
        .thenAnswer((_) async => const UserProfile(
              id: 'user-1',
              email: 'company@example.com',
              accountStatus: 'active',
              fullName: 'Company Pro',
              subscriptionPlan: 'pro',
              subscriptionStatus: 'active',
            ));
    when(() => mockNeedsRepo.getCategories()).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'business_professional_services',
            name: 'Business & Professional Services',
            icon: '💼',
            verificationTier: 'B',
          ),
          NeedCategory(
            slug: 'construction_building',
            name: 'Construction & Building',
            icon: '🏗️',
            verificationTier: 'B',
          ),
          NeedCategory(
            slug: 'financial_services',
            name: 'Loans and Financing',
            icon: '💰',
            verificationTier: 'C',
          ),
          NeedCategory(
            slug: 'technology_digital',
            name: 'Technology & Digital',
            icon: '💻',
            verificationTier: 'B',
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'business_professional_services': ProviderCategoryType.company,
          'construction_building': ProviderCategoryType.company,
          'financial_services': ProviderCategoryType.company,
          'technology_digital': ProviderCategoryType.individual,
        });

    // 1. Active job + 3 company-verified but NOT yet activated categories -> 0 used, 12 left.
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => []);
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'job-1',
            slug: 'it_technician',
            capabilityName: 'IT Technician',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            isActive: true,
            activationStatus: 'active',
            activatedAt: DateTime.utc(2026, 12, 12),
            status: ProviderCapabilityStatus.active,
            isWork: true,
          ),
          _cap(
            id: 'svc-1',
            slug: 'accounting_tax',
            capabilityName: 'Accounting & Tax',
            categorySlug: 'business_professional_services',
            categoryName: 'Business & Professional Services',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'svc-2',
            slug: 'plumbing',
            capabilityName: 'Plumbing',
            categorySlug: 'construction_building',
            categoryName: 'Construction & Building',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'svc-3',
            slug: 'personal_financing',
            capabilityName: 'Personal Financing',
            categorySlug: 'financial_services',
            categoryName: 'Loans and Financing',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
        ]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
          'Your Category Points · Allocated: 12 · Used: 0 · Remaining: 12'),
      findsOneWidget,
    );

    // 2. All 3 company categories activated (with 2 services in Construction) -> 2+2+3 = 7 used, 5 left.
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          ProviderCategoryActivation(
            categorySlug: 'business_professional_services',
            identityType: 'company',
            tier: 'B',
            pointsCost: 2,
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
          ProviderCategoryActivation(
            categorySlug: 'construction_building',
            identityType: 'company',
            tier: 'B',
            pointsCost: 2,
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
          ProviderCategoryActivation(
            categorySlug: 'financial_services',
            identityType: 'company',
            tier: 'C',
            pointsCost: 3,
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
        ]);
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'job-1',
            slug: 'it_technician',
            capabilityName: 'IT Technician',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            isActive: true,
            activationStatus: 'active',
            activatedAt: DateTime.utc(2026, 12, 12),
            status: ProviderCapabilityStatus.active,
            isWork: true,
          ),
          _cap(
            id: 'svc-1',
            slug: 'accounting_tax',
            capabilityName: 'Accounting & Tax',
            categorySlug: 'business_professional_services',
            categoryName: 'Business & Professional Services',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            isActive: true,
            activationStatus: 'active',
            activatedAt: DateTime.utc(2026, 12, 12),
            status: ProviderCapabilityStatus.active,
          ),
          _cap(
            id: 'svc-2a',
            slug: 'plumbing',
            capabilityName: 'Plumbing',
            categorySlug: 'construction_building',
            categoryName: 'Construction & Building',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            isActive: true,
            activationStatus: 'active',
            activatedAt: DateTime.utc(2026, 12, 12),
            status: ProviderCapabilityStatus.active,
          ),
          _cap(
            id: 'svc-2b',
            slug: 'electrical',
            capabilityName: 'Electrical',
            categorySlug: 'construction_building',
            categoryName: 'Construction & Building',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            isActive: true,
            activationStatus: 'active',
            activatedAt: DateTime.utc(2026, 12, 12),
            status: ProviderCapabilityStatus.active,
          ),
          _cap(
            id: 'svc-3',
            slug: 'personal_financing',
            capabilityName: 'Personal Financing',
            categorySlug: 'financial_services',
            categoryName: 'Loans and Financing',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            isActive: true,
            activationStatus: 'active',
            activatedAt: DateTime.utc(2026, 12, 12),
            status: ProviderCapabilityStatus.active,
          ),
        ]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
          'Your Category Points · Allocated: 12 · Used: 7 · Remaining: 5'),
      findsOneWidget,
    );
  });

  testWidgets(
      'ProviderServicesPage shows removal countdown on card and supports Cancel Removal',
      (tester) async {
    final deleteAt = DateTime.now().add(const Duration(days: 7));
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => []);
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          ProviderCapability(
            id: 'cap-del-1',
            userId: 'user-1',
            capabilitySlug: 'plumbing',
            capabilityName: 'Plumbing',
            categorySlug: 'construction_building',
            categoryName: 'Construction & Building',
            verificationLevel: ProviderVerificationLevel.providerVerified,
            createdAt: DateTime.utc(2026, 12, 12),
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
            metadata: {
              'is_paused': true,
              'scheduled_deletion_at': deleteAt.toIso8601String(),
            },
            scheduledDeletionAt: deleteAt,
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'construction_building': ProviderCategoryType.company,
        });
    when(() => mockRepo.cancelCapabilityRemoval('cap-del-1'))
        .thenAnswer((_) async {});

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Deleting in 7 days'), findsOneWidget);
    expect(find.text('Cancel Removal'), findsOneWidget);

    await tester.tap(find.text('Cancel Removal'));
    await tester.pumpAndSettle();

    verify(() => mockRepo.cancelCapabilityRemoval('cap-del-1')).called(1);
  });

  testWidgets(
      'Activated service on expired subscription stays Active and exposes Pause/Resume and Manage Services',
      (tester) async {
    var paused = false;
    await tester.pumpWidget(_wrap(GroupedWorkCapabilityCard(
      capabilities: [
        _cap(
          id: 'cap-const-1',
          slug: 'plumbing',
          capabilityName: 'Plumbing',
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          verificationLevel: ProviderVerificationLevel.providerVerified,
          isActive: false,
          activationStatus: 'expired',
          activatedAt: DateTime.utc(2026, 12, 12),
          status: ProviderCapabilityStatus.expired,
        ),
      ],
      providerType: ProviderCategoryType.company,
      subscriptionValid: false,
      hasExpiredSubscription: true,
      opportunityCount: 0,
      onTap: (_) {},
      onEdit: (_) {},
      onTogglePause: (_, value) => paused = value,
      onRemove: (_) {},
    )));
    await tester.pumpAndSettle();

    expect(find.text('Active'), findsNothing);
    expect(find.text('Inactive'), findsNothing);
    expect(find.text('Manage Services'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(paused, isTrue);
  });
}

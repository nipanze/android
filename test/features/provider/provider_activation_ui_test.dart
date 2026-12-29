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
import 'package:nipanze/features/provider/domain/entities/provider_category_registration.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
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
  bool isUserHidden = false,
  Map<String, dynamic> metadata = const {},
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
      metadata: metadata,
      activatedAt: activatedAt,
      status: status,
      pendingEvidenceCount: pendingEvidenceCount,
      rejectedEvidenceCount: rejectedEvidenceCount,
      capabilityType: isWork ? 'work' : 'service',
      isUserHidden: isUserHidden,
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
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => []);
    when(() => mockRepo.getMyCategoryRegistrations())
        .thenAnswer((_) async => []);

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
      bool categoryActivated = false,
      bool requiresCategoryActivation = false,
    }) =>
        tester.pumpWidget(_wrap(CapabilityBadge(
          capability: cap,
          subscriptionValid: subscriptionValid,
          hasExpiredSubscription: hasExpiredSubscription,
          categoryActivated: categoryActivated,
          requiresCategoryActivation: requiresCategoryActivation,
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
    expect(find.text('Activate Category'), findsOneWidget);
    expect(find.textContaining('pts'), findsNothing);

    // 2. Verification pending
    await pumpBadge(
      cap: _cap(
        activationStatus: 'pending_verification',
        status: ProviderCapabilityStatus.pendingReview,
        pendingEvidenceCount: 1,
      ),
    );
    expect(
      find.widgetWithText(OutlinedButton, 'Pending review'),
      findsOneWidget,
    );
    expect(find.text('Activate Category'), findsNothing);

    // 3. Evidence rejected
    await pumpBadge(
      cap: _cap(
        activationStatus: 'inactive',
        status: ProviderCapabilityStatus.rejected,
        rejectedEvidenceCount: 1,
      ),
    );
    expect(find.text('Resubmit Evidence'), findsOneWidget);
    expect(find.text('Activate Category'), findsNothing);

    // 4. Ready to activate
    await pumpBadge(
      cap: _cap(
        activationStatus: 'ready',
        status: ProviderCapabilityStatus.ready,
        verificationLevel: ProviderVerificationLevel.providerVerified,
      ),
    );
    expect(find.text('Activate Category'), findsOneWidget);

    // 5. Active
    await pumpBadge(
      cap: _cap(
        isActive: true,
        activationStatus: 'active',
        status: ProviderCapabilityStatus.active,
      ),
    );
    expect(find.text('Manage Services'), findsOneWidget);
    expect(find.text('Activate Category'), findsNothing);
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
        isWork: true,
      ),
      subscriptionValid: false,
      hasExpiredSubscription: true,
    );
    expect(find.text('Renew Subscription'), findsOneWidget);
    expect(find.text('Activate Category'), findsNothing);

    await pumpBadge(
      cap: _cap(
        activationStatus: 'inactive',
        status: ProviderCapabilityStatus.ready,
        isWork: true,
      ),
      subscriptionValid: false,
      hasExpiredSubscription: false,
    );
    expect(find.text('Explore Plans'), findsOneWidget);
  });

  testWidgets('Jobs use category actions without activation status pills',
      (tester) async {
    var activationCalls = 0;
    var manageCalls = 0;
    Future<void> pumpJob({required bool categoryActivated}) =>
        tester.pumpWidget(
          _wrap(CapabilityBadge(
            capability: _cap(
              slug: 'work_it_technician',
              capabilityName: 'IT Technician',
              categorySlug: 'technology_digital',
              categoryName: 'Technology & Digital',
              activationStatus: 'inactive',
              status: ProviderCapabilityStatus.inactive,
              isWork: true,
            ),
            categoryActivated: categoryActivated,
            requiresCategoryActivation: !categoryActivated,
            onActivate: () => activationCalls++,
            onTap: () => manageCalls++,
            onEdit: () => manageCalls++,
          )),
        );

    await pumpJob(categoryActivated: false);
    expect(find.text('Activate Category'), findsOneWidget);
    expect(find.text('Manage Job Profile'), findsNothing);
    expect(find.text('Activated'), findsNothing);
    expect(find.text('Not activated'), findsNothing);
    await tester.tap(find.text('Activate Category'));
    expect(activationCalls, 1);

    await tester.pumpWidget(
      _wrap(CapabilityBadge(
        capability: _cap(
          slug: 'work_it_technician',
          capabilityName: 'IT Technician',
          categorySlug: 'technology_digital',
          categoryName: 'Technology & Digital',
          isActive: true,
          activationStatus: 'active',
          status: ProviderCapabilityStatus.active,
          isWork: true,
        ),
        requiresCategoryActivation: true,
        onActivate: () {},
        onTap: () {},
        onEdit: () {},
      )),
    );
    expect(find.text('Activate Category'), findsOneWidget);
    expect(find.text('Manage Services'), findsNothing);

    await pumpJob(categoryActivated: true);
    expect(find.text('Manage Services'), findsOneWidget);
    expect(find.text('Activate Category'), findsNothing);
    expect(find.text('Activated'), findsNothing);
    await tester.tap(find.text('Manage Services'));
    expect(manageCalls, 1);
  });

  testWidgets('card primary actions share a fixed size and open their flow',
      (tester) async {
    var pendingCalls = 0;
    var manageCalls = 0;

    Future<Size> measureAction({
      required ProviderCapabilityStatus status,
      required String label,
      bool categoryActivated = false,
      bool pendingReviewOverride = false,
      VoidCallback? onViewPendingStatus,
      VoidCallback? onTap,
    }) async {
      await tester.pumpWidget(_wrap(CapabilityBadge(
        capability: _cap(status: status),
        categoryActivated: categoryActivated,
        requiresCategoryActivation: !categoryActivated,
        pendingReviewOverride: pendingReviewOverride,
        onActivate: () {},
        onViewPendingStatus: onViewPendingStatus,
        onTap: onTap ?? () {},
        onEdit: () {},
      )));
      final action = find.widgetWithText(OutlinedButton, label);
      expect(action, findsOneWidget);
      return tester.getSize(action);
    }

    final inactiveSize = await measureAction(
      status: ProviderCapabilityStatus.inactive,
      label: 'Activate Category',
    );
    final pendingSize = await measureAction(
      status: ProviderCapabilityStatus.pendingReview,
      label: 'Pending review',
      pendingReviewOverride: true,
      onViewPendingStatus: () => pendingCalls++,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Pending review'));
    expect(pendingCalls, 1);

    final activeSize = await measureAction(
      status: ProviderCapabilityStatus.active,
      label: 'Manage Services',
      categoryActivated: true,
      onTap: () => manageCalls++,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Manage Services'));
    expect(manageCalls, 1);
    expect(inactiveSize, const Size(160, 40));
    expect(pendingSize, inactiveSize);
    expect(activeSize, inactiveSize);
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
    expect((cubit.state as CapabilitiesLoaded).categoryActivations, isEmpty);

    await expectLater(
      cubit.activateCapability(providerCapabilityId: 'cap-1'),
      throwsException,
    );
    expect(cubit.state, isA<CapabilitiesLoaded>());
    await cubit.close();
  });

  testWidgets(
      'Provider Services uses category actions for company services and individual jobs',
      (tester) async {
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'home_services': ProviderCategoryType.company,
          'events_celebrations': ProviderCategoryType.company,
        });
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          ProviderCategoryActivation(
            categorySlug: 'home_services',
            identityType: 'company',
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
          ProviderCategoryActivation(
            categorySlug: 'technology_digital',
            identityType: 'individual',
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
          ProviderCategoryActivation(
            categorySlug: 'events_celebrations',
            identityType: 'individual',
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
        ]);
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'company-active',
            categorySlug: 'home_services',
            categoryName: 'Home Services',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'company-inactive',
            slug: 'wedding_planning',
            categorySlug: 'events_celebrations',
            categoryName: 'Events & Celebrations',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
          _cap(
            id: 'job-active',
            slug: 'work_it_technician',
            capabilityName: 'IT Technician',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
            isWork: true,
          ),
          _cap(
            id: 'job-inactive',
            slug: 'work_teacher',
            capabilityName: 'Teacher',
            categorySlug: 'education_training',
            categoryName: 'Education & Training',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
            isWork: true,
          ),
        ]);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Manage Services'), findsNWidgets(2));
    expect(find.text('Activate Category'), findsNWidgets(2));
    expect(find.text('Activated'), findsNothing);
    expect(find.text('Not activated'), findsNothing);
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
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          ProviderCategoryActivation(
            categorySlug: 'home_services',
            identityType: 'individual',
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
        ]);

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
      'ProviderServicesPage shows the return banner and safety toolkit without points',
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
    expect(find.textContaining('points'), findsNothing);

    await tester.tap(find.byIcon(Icons.shield_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Safety Toolkit'), findsOneWidget);
    expect(find.text('Safety tips'), findsOneWidget);
    expect(find.text('Report a user'), findsOneWidget);
    expect(find.text('Report a problem'), findsOneWidget);
    expect(find.text('Contact support'), findsOneWidget);
  });

  testWidgets(
      'ProviderServicesPage shows activated categories and a registration action without point balances',
      (tester) async {
    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          ProviderCategoryActivation(
            categorySlug: 'home_services',
            identityType: 'individual',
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

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('points'), findsNothing);
    expect(find.textContaining('pts'), findsNothing);
    expect(find.text('Activated'), findsNothing);
    expect(find.text('Not activated'), findsNothing);
  });

  testWidgets(
      'Pending verification keeps service actions separate from activation state',
      (tester) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'cap-pending',
            slug: 'accounting_tax',
            capabilityName: 'Accounting & Tax',
            categorySlug: 'business_professional_services',
            categoryName: 'Business & Professional Services',
            isActive: false,
            activationStatus: 'inactive',
            status: ProviderCapabilityStatus.inactive,
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'business_professional_services': ProviderCategoryType.company,
        });
    when(() => mockRepo.getMyCategoryRegistrations()).thenAnswer((_) async => [
          const ProviderCategoryRegistration(
            id: 'registration-pending',
            categorySlug: 'business_professional_services',
            identityType: 'company',
            serviceSlugs: ['accounting_tax'],
            reference: 'REG-1',
            status: 'verification_pending',
            verificationStatus: 'pending',
            submittedAt: null,
          ),
        ]);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accounting & Tax'), findsOneWidget);
    expect(find.text('Activate Category'), findsNothing);
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets(
      'ProviderServicesPage keeps multiple activated categories without an allowance indicator',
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

    expect(find.textContaining('points'), findsNothing);

    when(() => mockRepo.getCategoryActivations()).thenAnswer((_) async => [
          ProviderCategoryActivation(
            categorySlug: 'business_professional_services',
            identityType: 'company',
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
          ProviderCategoryActivation(
            categorySlug: 'construction_building',
            identityType: 'company',
            activatedAt: DateTime.utc(2026, 12, 12),
          ),
          ProviderCategoryActivation(
            categorySlug: 'financial_services',
            identityType: 'company',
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

    expect(find.textContaining('points'), findsNothing);
    expect(find.textContaining('pts'), findsNothing);
    expect(find.text('Activated'), findsNothing);
    expect(find.text('Not activated'), findsNothing);
    expect(find.text('Manage Services'), findsWidgets);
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

  testWidgets('service removal confirms before scheduling deletion', (
    tester,
  ) async {
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            id: 'service-to-remove',
            categorySlug: 'home_services',
            categoryName: 'Home Services',
            isActive: true,
            activationStatus: 'active',
          ),
        ]);
    when(() => mockRepo.removeCapability('service-to-remove'))
        .thenAnswer((_) async {});

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('7-day countdown'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => mockRepo.removeCapability(any()));

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove Service').last);
    await tester.pumpAndSettle();

    verify(() => mockRepo.removeCapability('service-to-remove')).called(1);
  });

  testWidgets('hidden categories can be restored from the Hidden filter', (
    tester,
  ) async {
    var hidden = true;
    when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async => [
          _cap(
            categorySlug: 'home_services',
            categoryName: 'Home Services',
            isActive: !hidden,
            activationStatus: 'active',
            isUserHidden: hidden,
          ),
        ]);
    when(() => mockRepo.restoreProviderCategory(
          categorySlug: 'home_services',
          identityType: 'individual',
        )).thenAnswer((_) async {
      hidden = false;
    });

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProviderServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hidden 1'));
    await tester.pumpAndSettle();
    expect(find.text('Home Services'), findsOneWidget);
    expect(find.text('Restore'), findsOneWidget);

    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();

    verify(() => mockRepo.restoreProviderCategory(
          categorySlug: 'home_services',
          identityType: 'individual',
        )).called(1);
    expect(find.text('Category restored successfully.'), findsOneWidget);
    expect(find.text('Home Services'), findsNothing);
    await tester.tap(find.text('All 1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Home Services'), findsOneWidget);
  });

  testWidgets('Expired service exposes Edit and Remove but not Pause',
      (tester) async {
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
      onTogglePause: (_, __) {},
      onRemove: (_) {},
    )));
    await tester.pumpAndSettle();

    expect(find.text('Active'), findsNothing);
    expect(find.text('Inactive'), findsNothing);
    expect(find.text('Manage Services'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets(
      'Active service menu uses activation status during verification review',
      (tester) async {
    await tester.pumpWidget(_wrap(GroupedWorkCapabilityCard(
      capabilities: [
        _cap(
          id: 'cap-pending-active',
          slug: 'plumbing',
          capabilityName: 'Plumbing',
          categorySlug: 'construction_building',
          categoryName: 'Construction & Building',
          isActive: true,
          activationStatus: 'active',
          status: ProviderCapabilityStatus.pendingReview,
        ),
      ],
      providerType: ProviderCategoryType.company,
      pendingReviewOverride: true,
      categoryActivated: true,
      opportunityCount: 0,
      onTap: (_) {},
      onEdit: (_) {},
      onTogglePause: (_, __) {},
      onRemove: (_) {},
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets('Work menu actions follow confirmed category activation',
      (tester) async {
    Future<void> openMenu({
      required bool categoryActivated,
      required String activationStatus,
      ProviderCapabilityStatus status = ProviderCapabilityStatus.active,
      Map<String, dynamic> metadata = const {},
      bool pendingReviewOverride = false,
    }) async {
      await tester.pumpWidget(_wrap(GroupedWorkCapabilityCard(
        capabilities: [
          _cap(
            id: 'cap-job',
            slug: 'work_security_specialist',
            capabilityName: 'Security Specialist',
            categorySlug: 'technology_digital',
            categoryName: 'Technology & Digital',
            isActive: true,
            activationStatus: activationStatus,
            status: status,
            isWork: true,
            metadata: metadata,
          ),
        ],
        providerType: ProviderCategoryType.individual,
        pendingReviewOverride: pendingReviewOverride,
        categoryActivated: categoryActivated,
        requiresCategoryActivation: !categoryActivated,
        opportunityCount: 0,
        onTap: (_) {},
        onEdit: (_) {},
        onActivate: (_) {},
        onTogglePause: (_, __) {},
        onRemove: (_) {},
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
    }

    await openMenu(
      categoryActivated: false,
      activationStatus: 'active',
    );
    expect(find.text('Activate Category'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Resume'), findsNothing);
    expect(find.text('Remove'), findsOneWidget);

    await tester.tapAt(const Offset(0, 0));
    await tester.pumpAndSettle();
    await openMenu(
      categoryActivated: true,
      activationStatus: 'active',
      status: ProviderCapabilityStatus.pendingReview,
      pendingReviewOverride: true,
    );
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);

    await tester.tapAt(const Offset(0, 0));
    await tester.pumpAndSettle();
    await openMenu(
      categoryActivated: true,
      activationStatus: 'active',
      metadata: const {'is_paused': true},
    );
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  });
}

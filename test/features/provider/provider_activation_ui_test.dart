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
          'individual_plan': 'lender',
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
}

// test/features/provider/capabilities_test.dart

import 'dart:typed_data';
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:bloc_test/bloc_test.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nipanze/core/di/injection.dart';
import 'package:nipanze/core/theme/app_theme.dart';
import 'package:nipanze/features/account/data/profile_repository.dart';
import 'package:nipanze/features/account/domain/models/user_profile.dart';
import 'package:nipanze/features/account/presentation/cubit/profile_cubit.dart';
import 'package:nipanze/features/auth/domain/models/nipanze_user.dart';
import 'package:nipanze/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nipanze/features/kyc/data/verification_service.dart';
import 'package:nipanze/features/kyc/domain/models/verification_requirement.dart';
import 'package:nipanze/features/needs/data/needs_repository.dart';
import 'package:nipanze/features/needs/domain/models/need_capability.dart';
import 'package:nipanze/features/needs/domain/models/need_category.dart';
import 'package:nipanze/features/provider/domain/entities/provider_capability.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/entities/provider_opportunity.dart';
import 'package:nipanze/features/provider/domain/entities/provider_service_role.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/cubit/capabilities_cubit.dart';
import 'package:nipanze/features/provider/presentation/cubit/capabilities_state.dart';
import 'package:nipanze/features/provider/presentation/pages/add_service_sheet.dart';
import 'package:nipanze/features/provider/presentation/pages/capability_detail_sheet.dart';
import 'package:nipanze/features/provider/presentation/pages/provider_services_page.dart';
import 'package:nipanze/features/provider/presentation/widgets/capability_badge.dart';
import 'package:nipanze/features/provider/presentation/widgets/company_details_step.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_flow_progress.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_opportunities_section.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_type_sheet.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_verification_chip.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class MockProviderRepository extends Mock implements IProviderRepository {}

class MockNeedsRepository extends Mock implements NeedsRepository {}

class MockProfileRepository extends Mock implements ProfileRepository {}

class MockAuthBloc extends Mock implements AuthBloc {}

class MockVerificationService extends Mock implements VerificationService {}

class _InMemoryFileSelectorPlatform extends FileSelectorPlatform {
  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async =>
      XFile.fromData(
        Uint8List.fromList([37, 80, 68, 70]),
        path: 'registration.pdf',
        mimeType: 'application/pdf',
      );
}

void main() {
  late MockProviderRepository mockRepo;
  late MockAuthBloc mockAuthBloc;
  late MockVerificationService mockVerificationService;

  const testUser = NipanzeUser(
    id: 'test-user',
    email: 'test@nipanze.ug',
    phone: '+256700000000',
    kycStatus: KycStatus.approved,
    isEmailVerified: true,
  );

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(ProviderCategoryType.individual);
    registerFallbackValue(ProviderEntitySubtype.company);
  });

  test('Foreman trade test certificate is proof-enabled', () {
    final role = ProviderServiceRole.defaults
        .singleWhere((item) => item.slug == 'foreman_supervisor');
    final certificate = role.qualifications
        .singleWhere((item) => item.slug == 'trade_test_certificate');
    expect(certificate.isEvidence, isTrue);
  });

  test('Hair stylist certificate and salon licence accept proof uploads', () {
    final role = ProviderServiceRole.defaults
        .singleWhere((item) => item.slug == 'hair_stylist');
    final proofQualifications = role.qualifications
        .where((item) =>
            item.slug == 'cosmetology_certificate' ||
            item.slug == 'salon_licence')
        .toList();
    expect(proofQualifications, hasLength(2));
    expect(proofQualifications.every((item) => item.isEvidence), isTrue);
  });

  test('IT Technician certification qualifications accept proof uploads', () {
    final role = ProviderServiceRole.defaults
        .singleWhere((item) => item.slug == 'it_technician');
    final qualifications = role.qualifications
        .where((item) => item.slug == 'comptia_a_n' || item.slug == 'ccna')
        .toList();

    expect(qualifications, hasLength(2));
    expect(qualifications.every((item) => item.isEvidence), isTrue);
    expect(
      role.qualifications
          .singleWhere((item) => item.slug == 'own_toolkit')
          .isEvidence,
      isFalse,
    );
    expect(
      ProviderServiceRole.defaults
          .expand((role) => role.qualifications)
          .where((qualification) => qualification.isEvidence)
          .length,
      63,
    );
  });

  setUp(() async {
    await getIt.reset();
    mockRepo = MockProviderRepository();
    when(() => mockRepo.capabilityProfilesEnabled())
        .thenAnswer((_) async => false);
    when(() => mockRepo.workProfilesEnabled()).thenAnswer((_) async => false);
    when(() => mockRepo.getServiceRoles(
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
        )).thenAnswer((_) async => []);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => false);
    when(() => mockRepo.getMyCategoryIdentityUpdatedAt())
        .thenAnswer((_) async => {});
    when(() => mockRepo.getCategoryActivations())
        .thenAnswer((_) async => const []);
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.state)
        .thenReturn(const AuthAuthenticated(user: testUser));
    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
    mockVerificationService = MockVerificationService();
    when(() => mockVerificationService.canPerform(
          action: any(named: 'action'),
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
          user: any(named: 'user'),
        )).thenAnswer((_) async => const VerificationCheckResult(
          allowed: true,
        ));
    getIt.registerSingleton<VerificationService>(mockVerificationService);
  });

  Widget withAuthenticatedUser(Widget child) => BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: child,
      );

  void setupMockNeedsRepo(MockNeedsRepository repo) {
    when(() => repo.getProviderCategories(
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((_) => repo.getCategories());
    when(repo.getCategories).thenAnswer((_) async => const []);
    when(() => repo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((_) async => const []);
  }

  testWidgets('company identity switch requires a subtype before review',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'transport_logistics',
            name: 'Transport & Logistics',
            icon: '🚚',
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'transport_logistics': ProviderCategoryType.individual,
        });
    when(() => mockRepo.getMyProviderIdentity(any()))
        .thenAnswer((_) async => const {});
    when(() => needsRepo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((_) async => const []);
    when(() => mockRepo.getServiceRoles(
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
        )).thenAnswer((_) async => const []);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => true);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AddServiceSheet(
          existingSlugs: const {},
          needsRepository: needsRepo,
          providerRepository: mockRepo,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport & Logistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Business / Organization').first);
    await tester.tap(find.text('Business / Organization').first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Switch to Business / Organization'),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AddServiceSheet)),
    )!;
    expect(find.text(l10n.providerTypeChooseOne), findsOneWidget);
    expect(
        find.text(l10n.providerIdentitySwitchingCategoryBadge), findsNothing);
    verifyNever(() => mockRepo.switchProviderIdentity(
          categorySlug: any(named: 'categorySlug'),
          type: ProviderCategoryType.company,
          presentation: any(named: 'presentation'),
        ));
    verifyNever(() => mockRepo.setProviderEntitySubtype(
          any(),
          any(),
        ));
  });

  testWidgets(
      'provider type card announces its selected state and responds to tap',
      (tester) async {
    var selected = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ProviderTypeCard(
            type: ProviderCategoryType.company,
            title: 'Company / Organization',
            description: 'A registered business, agency, team or institution.',
            selected: selected,
            isCurrent: true,
            currentLabel: 'Current',
            onTap: () => setState(() => selected = true),
          ),
        ),
      ),
    ));
    final semantics = tester.getSemantics(find.byType(ProviderTypeCard));
    expect(semantics.label, 'Company / Organization, Current');
    expect(
        semantics.hint, 'A registered business, agency, team or institution.');
    expect(semantics.getSemanticsData().flagsCollection.isSelected,
        Tristate.isFalse);
    expect(find.text('Current'), findsOneWidget);
    await tester.tap(find.byType(ProviderTypeCard));
    await tester.pump();
    final selectedSemantics =
        tester.getSemantics(find.byType(ProviderTypeCard));
    expect(selectedSemantics.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue);
    expect(selectedSemantics.getSemanticsData().flagsCollection.isSelected,
        Tristate.isTrue);
  });

  testWidgets(
      'exploring another identity across categories returns without writes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'transport_logistics',
            name: 'Transport & Logistics',
            icon: '🚚',
          ),
          NeedCategory(
            slug: 'education_training',
            name: 'Education & Training',
            icon: '📚',
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'transport_logistics': ProviderCategoryType.individual,
        });
    when(mockRepo.getMyCategoryIdentityUpdatedAt)
        .thenAnswer((_) async => const {});
    when(() => mockRepo.getMyProviderIdentity(any()))
        .thenAnswer((_) async => const {});
    when(() => needsRepo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((invocation) async {
      final categorySlug = invocation.namedArguments[#categorySlug] as String;
      return categorySlug == 'transport_logistics'
          ? const [
              NeedCapability(
                slug: 'passenger_transport',
                categorySlug: 'transport_logistics',
                name: 'Passenger Transport',
                isActive: true,
              ),
            ]
          : const [];
    });
    when(() => mockRepo.getServiceRoles(
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
        )).thenAnswer((_) async => const []);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => true);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AddServiceSheet(
          existingSlugs: const {},
          needsRepository: needsRepo,
          providerRepository: mockRepo,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport & Logistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Business / Organization').first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Explore Business / Organization'),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('PREVIEW MODE'), findsOneWidget);
    expect(find.text('Return to Individual'), findsOneWidget);
    expect(find.text('Services offered by your company'), findsOneWidget);
    expect(find.text('Passenger Transport'), findsOneWidget);
    expect(find.text('STEP 1 OF 4'), findsNothing);
    expect(find.textContaining('Next:'), findsNothing);
    expect(find.text('What roles do you do?'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('PREVIEW MODE'), findsOneWidget);
    await tester.tap(find.text('Education & Training'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PREVIEW MODE'), findsOneWidget);
    expect(find.text('Education & Training'), findsOneWidget);

    await tester.tap(find.text('Return to Individual'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PREVIEW MODE'), findsNothing);
    expect(find.text('Transport & Logistics'), findsWidgets);

    verifyNever(
        () => mockRepo.setCategoryType(any(), ProviderCategoryType.company));
    verifyNever(() => mockRepo.setProviderEntitySubtype(
        any(), ProviderEntitySubtype.company));
    verifyNever(() => mockRepo.switchProviderIdentity(
          categorySlug: any(named: 'categorySlug'),
          type: ProviderCategoryType.company,
          presentation: any(named: 'presentation'),
        ));
    verifyNever(() => mockRepo.beginCategoryRegistration(
          categorySlug: any(named: 'categorySlug'),
          identityType: any(named: 'identityType'),
          serviceSlugs: any(named: 'serviceSlugs'),
        ));
    verifyNever(() => mockRepo.saveCompanyCategory(
          categorySlug: any(named: 'categorySlug'),
          serviceSlugs: any(named: 'serviceSlugs'),
          roleCapabilitySlugs: any(named: 'roleCapabilitySlugs'),
          profile: any(named: 'profile'),
          evidence: any(named: 'evidence'),
          presentation: any(named: 'presentation'),
        ));
    verifyNever(() => mockRepo.getCompanyProfile('transport_logistics'));
    verifyNever(() =>
        mockRepo.getCompanyVerificationSubmissions('transport_logistics'));
  });

  testWidgets(
      'business identity can preview individual across categories without writes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'transport_logistics',
            name: 'Transport & Logistics',
            icon: '🚚',
          ),
          NeedCategory(
            slug: 'education_training',
            name: 'Education & Training',
            icon: '📚',
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'transport_logistics': ProviderCategoryType.company,
        });
    when(mockRepo.getMyCategoryIdentityUpdatedAt)
        .thenAnswer((_) async => const {});
    when(() => mockRepo.getMyProviderIdentity(any()))
        .thenAnswer((_) async => const {});
    when(() => needsRepo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((invocation) async {
      final categorySlug = invocation.namedArguments[#categorySlug] as String;
      return categorySlug == 'transport_logistics'
          ? const [
              NeedCapability(
                slug: 'passenger_transport',
                categorySlug: 'transport_logistics',
                name: 'Passenger Transport',
                isActive: true,
              ),
            ]
          : const [];
    });
    when(() => mockRepo.getServiceRoles(
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
        )).thenAnswer((_) async => const []);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => true);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AddServiceSheet(
          existingSlugs: const {},
          needsRepository: needsRepo,
          providerRepository: mockRepo,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport & Logistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Individual').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Explore Individual'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        "PREVIEW MODE – You're exploring another identity. Your current identity remains active.",
      ),
      findsOneWidget,
    );
    expect(find.text('Return to Business / Organization'), findsOneWidget);
    expect(find.text('Driver'), findsOneWidget);
    expect(find.text('Passenger Transport'), findsOneWidget);
    expect(find.text('STEP 1 OF 4'), findsNothing);
    expect(find.textContaining('Next:'), findsNothing);
    expect(find.text('Qualifications & proof'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Education & Training'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PREVIEW MODE'), findsOneWidget);
    expect(find.text('Education & Training'), findsOneWidget);

    await tester.tap(find.text('Return to Business / Organization'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PREVIEW MODE'), findsNothing);
    expect(find.text('Transport & Logistics'), findsWidgets);

    verifyNever(
        () => mockRepo.setCategoryType(any(), ProviderCategoryType.individual));
    verifyNever(() => mockRepo.switchProviderIdentity(
          categorySlug: any(named: 'categorySlug'),
          type: ProviderCategoryType.individual,
          presentation: any(named: 'presentation'),
        ));
    verifyNever(() => mockRepo.beginCategoryRegistration(
          categorySlug: any(named: 'categorySlug'),
          identityType: 'individual',
          serviceSlugs: any(named: 'serviceSlugs'),
        ));
  });

  testWidgets('both preview identities save separate editable drafts',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'transport_logistics',
            name: 'Transport & Logistics',
            icon: '🚚',
          ),
        ]);
    when(() => mockRepo.capabilityProfilesEnabled())
        .thenAnswer((_) async => true);
    var activeIdentity = ProviderCategoryType.individual;
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'transport_logistics': activeIdentity,
        });
    when(() => mockRepo.getMyProviderIdentity(any()))
        .thenAnswer((_) async => const {});
    when(() => mockRepo.getServiceRoles(
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
        )).thenAnswer((_) async => const [
          ProviderServiceRole(
            slug: 'driver',
            name: 'Driver',
            categorySlug: 'transport_logistics',
            capabilitySlug: 'work_driver',
          ),
        ]);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => true);
    when(() => needsRepo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((_) async => const [
          NeedCapability(
            slug: 'passenger_transport',
            categorySlug: 'transport_logistics',
            name: 'Passenger Transport',
          ),
        ]);

    final savedDrafts = <String, Map<String, dynamic>>{};
    when(() => mockRepo.getIdentityRegistrationDraft(
              categorySlug: any(named: 'categorySlug'),
              identityType: any(named: 'identityType'),
            ))
        .thenAnswer((invocation) async =>
            savedDrafts[invocation.namedArguments[#identityType] as String]);
    when(() => mockRepo.saveIdentityRegistrationDraft(
          categorySlug: any(named: 'categorySlug'),
          identityType: any(named: 'identityType'),
          draft: any(named: 'draft'),
        )).thenAnswer((invocation) async {
      final identityType = invocation.namedArguments[#identityType] as String;
      final categorySlug = invocation.namedArguments[#categorySlug] as String;
      savedDrafts[identityType] = {
        'category_slug': categorySlug,
        'identity_type': identityType,
        'draft': invocation.namedArguments[#draft] as Map<String, dynamic>,
      };
    });

    for (final active in [
      ProviderCategoryType.individual,
      ProviderCategoryType.company,
    ]) {
      activeIdentity = active;
      final destination = active == ProviderCategoryType.individual
          ? ProviderCategoryType.company
          : ProviderCategoryType.individual;
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AddServiceSheet(
            key: ValueKey(active.name),
            existingSlugs: const {},
            initialUserId: testUser.id,
            needsRepository: needsRepo,
            providerRepository: mockRepo,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transport & Logistics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      final destinationName = destination == ProviderCategoryType.company
          ? 'Business / Organization'
          : 'Individual';
      await tester.tap(find.text(destinationName).first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Explore $destinationName'),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('PREVIEW MODE'), findsOneWidget);
      if (destination == ProviderCategoryType.company) {
        await tester.tap(find.text('Passenger Transport'));
      } else {
        await tester.tap(find.text('Driver'));
      }
      await tester.pump();
      final saveDraftButton = find.widgetWithText(ElevatedButton, 'Save Draft');
      await tester.ensureVisible(saveDraftButton);
      await tester.pumpAndSettle();
      final saveDraft =
          tester.widget<ElevatedButton>(saveDraftButton).onPressed;
      expect(saveDraft, isNotNull);
      saveDraft!();
      await tester.pumpAndSettle();

      final row = savedDrafts[destination.name]!;
      final payload = row['draft'] as Map<String, dynamic>;
      if (destination == ProviderCategoryType.company) {
        expect(payload['selected_services'], contains('passenger_transport'));
      } else {
        expect(payload['selected_roles'], contains('driver'));
      }
      expect(row['identity_type'], destination.name);
      expect(activeIdentity, active);
      await tester.tap(find.text(
          'Return to ${active == ProviderCategoryType.company ? 'Business / Organization' : 'Individual'}'));
      await tester.pumpAndSettle();
    }

    verifyNever(() => mockRepo.setCategoryType(
          any(),
          any<ProviderCategoryType>(),
        ));
    verifyNever(() => mockRepo.switchProviderIdentity(
          categorySlug: any(named: 'categorySlug'),
          type: any(named: 'type'),
          presentation: any(named: 'presentation'),
        ));
    verifyNever(() => mockRepo.beginCategoryRegistration(
          categorySlug: any(named: 'categorySlug'),
          identityType: any(named: 'identityType'),
          serviceSlugs: any(named: 'serviceSlugs'),
        ));
    verifyNever(() => mockRepo.saveCompanyCategory(
          categorySlug: any(named: 'categorySlug'),
          serviceSlugs: any(named: 'serviceSlugs'),
          roleCapabilitySlugs: any(named: 'roleCapabilitySlugs'),
          profile: any(named: 'profile'),
          evidence: any(named: 'evidence'),
          presentation: any(named: 'presentation'),
        ));
  });

  testWidgets(
      'category picker shows activated identities without registration counts',
      (tester) async {
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'machinery_equipment',
            name: 'Machinery & Equipment',
            icon: '🚜',
          ),
        ]);
    when(() => mockRepo.capabilityProfilesEnabled())
        .thenAnswer((_) async => true);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'machinery_equipment': ProviderCategoryType.company,
        });

    ProviderCapability activatedCapability(ProviderCategoryType identity) =>
        ProviderCapability(
          id: identity.name,
          userId: testUser.id,
          capabilitySlug: '${identity.name}_excavator_hire',
          capabilityType: 'service',
          identityType: identity.name,
          verificationLevel: ProviderVerificationLevel.selfDeclared,
          createdAt: DateTime.utc(2026, 12, 12),
          categorySlug: 'machinery_equipment',
          isActive: true,
          activationStatus: 'active',
          activatedAt: DateTime.utc(2026, 12, 12),
        );

    await tester.pumpWidget(withAuthenticatedUser(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AddServiceSheet(
          existingSlugs: const {},
          existingCapabilities: [
            activatedCapability(ProviderCategoryType.company),
            activatedCapability(ProviderCategoryType.individual),
          ],
          needsRepository: needsRepo,
          providerRepository: mockRepo,
        ),
      ),
    )));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Business / Organization · Active'), findsOneWidget);
    expect(find.byTooltip('Individual · Active'), findsOneWidget);
    expect(find.byIcon(Icons.business_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);

    expect(find.text('2'), findsNothing);
  });

  testWidgets('Individual category sheet hides saved services and shows roles',
      (tester) async {
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'machinery_equipment',
            name: 'Machinery & Equipment',
            icon: '🚜',
          ),
        ]);
    when(() => needsRepo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((_) async => const [
          NeedCapability(
            slug: 'excavator_hire',
            categorySlug: 'machinery_equipment',
            name: 'Excavator Hire',
            serviceGroupSlug: 'earthmoving',
            serviceGroupName: 'Earthmoving',
          ),
        ]);
    when(() => mockRepo.capabilityProfilesEnabled())
        .thenAnswer((_) async => true);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'machinery_equipment': ProviderCategoryType.individual,
        });
    when(() => mockRepo.getMyProviderIdentity('machinery_equipment'))
        .thenAnswer((_) async => const {});
    when(() => mockRepo.saveProviderIdentityPresentation(
          categorySlug: any(named: 'categorySlug'),
          type: ProviderCategoryType.individual,
          presentation: any(named: 'presentation'),
        )).thenAnswer((_) async {});
    when(() => mockRepo.setCategoryType(
          'machinery_equipment',
          ProviderCategoryType.individual,
        )).thenAnswer((_) async {});
    when(() => mockRepo.workProfilesEnabled()).thenAnswer((_) async => true);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => true);

    await tester.pumpWidget(withAuthenticatedUser(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AddServiceSheet(
          existingSlugs: const {'excavator_hire'},
          preselectedCategorySlug: 'machinery_equipment',
          needsRepository: needsRepo,
          providerRepository: mockRepo,
        ),
      ),
    )));
    await tester.pumpAndSettle();

    expect(find.text('Your roles or expertise'), findsOneWidget);
    expect(find.text('Machine Operator'), findsOneWidget);
    expect(find.text('What we offer'), findsNothing);
    expect(find.text('Excavator Hire'), findsNothing);
  });

  testWidgets(
      'Role detail step restores saved capability kinds and backs to role selection',
      (tester) async {
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'technology_digital',
            name: 'Technology & Digital',
            icon: '💻',
          ),
        ]);
    when(() => mockRepo.capabilityProfilesEnabled())
        .thenAnswer((_) async => true);
    when(() => mockRepo.workProfilesEnabled()).thenAnswer((_) async => true);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => true);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'technology_digital': ProviderCategoryType.individual,
        });
    when(() => mockRepo.getMyProviderIdentity('technology_digital'))
        .thenAnswer((_) async => const {});

    final savedCapabilities = [
      ProviderCapability(
        id: 'work-it',
        userId: testUser.id,
        capabilitySlug: 'work_it_technician',
        capabilityType: 'work',
        identityType: 'individual',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.utc(2026, 12, 1),
        categorySlug: 'technology_digital',
        metadata: const {
          'roles': [
            {
              'role_id': 'it_technician',
              'kind_ids': ['hardware_repair'],
            },
          ],
        },
      ),
      ProviderCapability(
        id: 'work-security',
        userId: testUser.id,
        capabilitySlug: 'work_security_specialist',
        capabilityType: 'work',
        identityType: 'individual',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.utc(2026, 12, 1),
        categorySlug: 'technology_digital',
        metadata: const {
          'role_id': 'security_specialist',
          'kind_ids': ['penetration_testing'],
        },
      ),
    ];

    await tester.pumpWidget(withAuthenticatedUser(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AddServiceSheet(
          existingSlugs: const {
            'work_it_technician',
            'work_security_specialist',
          },
          existingCapabilities: savedCapabilities,
          preselectedCategorySlug: 'technology_digital',
          needsRepository: needsRepo,
          providerRepository: mockRepo,
          capabilityProfilesEnabled: true,
          workProfilesEnabled: true,
        ),
      ),
    )));
    await tester.pumpAndSettle();

    expect(find.text('Your roles or expertise'), findsOneWidget);
    await tester.tap(find.text('Next: choose your kind'));
    await tester.pumpAndSettle();

    expect(find.text('Role details'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('Your roles or expertise'), findsOneWidget);
  });

  testWidgets('Company category sheet restores saved services as selected',
      (tester) async {
    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'machinery_equipment',
            name: 'Machinery & Equipment',
            icon: '🚜',
          ),
        ]);
    when(() => needsRepo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((_) async => const [
          NeedCapability(
            slug: 'excavator_hire',
            categorySlug: 'machinery_equipment',
            name: 'Excavator Hire',
            serviceGroupSlug: 'earthmoving',
            serviceGroupName: 'Earthmoving',
          ),
        ]);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'machinery_equipment': ProviderCategoryType.company,
        });
    when(() => mockRepo.getMyProviderIdentity('machinery_equipment'))
        .thenAnswer((_) async => const {});

    final savedService = ProviderCapability(
      id: 'company-excavator',
      userId: testUser.id,
      capabilitySlug: 'excavator_hire',
      capabilityType: 'service',
      identityType: 'company',
      verificationLevel: ProviderVerificationLevel.selfDeclared,
      createdAt: DateTime.utc(2026, 12, 1),
      categorySlug: 'machinery_equipment',
    );

    await tester.pumpWidget(withAuthenticatedUser(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AddServiceSheet(
          existingSlugs: const {'excavator_hire'},
          existingCapabilities: [savedService],
          preselectedCategorySlug: 'machinery_equipment',
          needsRepository: needsRepo,
          providerRepository: mockRepo,
        ),
      ),
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Earthmoving'));
    await tester.pumpAndSettle();

    expect(find.text('Services offered by your company'), findsOneWidget);
    expect(find.text('Excavator Hire'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('1 services'), findsOneWidget);

    await tester.tap(find.text('Next: company details'));
    await tester.pumpAndSettle();
    expect(find.text('Company details'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Services offered by your company'), findsOneWidget);
    expect(find.text('1 services'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets(
      'Company category sheet selects multiple services without proof prompts',
      (tester) async {
    when(() => mockVerificationService.canPerform(
          action: any(named: 'action'),
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
          user: any(named: 'user'),
        )).thenAnswer((_) async => const VerificationCheckResult(
          allowed: false,
          reason: 'identity_verification_required',
          missingRequirements: ['identity_verification_required'],
        ));

    final needsRepo = MockNeedsRepository();
    setupMockNeedsRepo(needsRepo);
    when(needsRepo.getCategories).thenAnswer((_) async => const [
          NeedCategory(
            slug: 'machinery_equipment',
            name: 'Machinery & Equipment',
            icon: '🚜',
          ),
        ]);
    when(() => needsRepo.getCapabilities(
          categorySlug: any(named: 'categorySlug'),
          includeFinancialServices: any(named: 'includeFinancialServices'),
        )).thenAnswer((_) async => const [
          NeedCapability(
            slug: 'excavator_hire',
            categorySlug: 'machinery_equipment',
            name: 'Excavator Hire',
            serviceGroupSlug: 'earthmoving',
            serviceGroupName: 'Earthmoving',
            verificationPolicy: 'required_proof',
          ),
          NeedCapability(
            slug: 'loader_hire',
            categorySlug: 'machinery_equipment',
            name: 'Loader Hire',
            serviceGroupSlug: 'plant_hire',
            serviceGroupName: 'Plant Hire',
            verificationPolicy: 'required_proof',
          ),
        ]);
    when(() => mockRepo.capabilityProfilesEnabled())
        .thenAnswer((_) async => true);
    when(() => mockRepo.getMyCategoryTypes()).thenAnswer((_) async => {
          'machinery_equipment': ProviderCategoryType.company,
        });
    when(() => mockRepo.getMyProviderIdentity('machinery_equipment'))
        .thenAnswer((_) async => const {});
    when(() => mockRepo.saveProviderIdentityPresentation(
          categorySlug: any(named: 'categorySlug'),
          type: ProviderCategoryType.company,
          presentation: any(named: 'presentation'),
        )).thenAnswer((_) async {});
    when(() => mockRepo.setCategoryType(
          'machinery_equipment',
          ProviderCategoryType.company,
        )).thenAnswer((_) async {});
    when(() => mockRepo.workProfilesEnabled()).thenAnswer((_) async => true);
    when(() => mockRepo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => true);
    when(() => mockRepo.getCompanyVerificationSubmissions(any()))
        .thenAnswer((_) async => []);
    when(() => mockRepo.getCompanyProfile(any())).thenAnswer((_) async => null);
    Map<String, dynamic>? persistedRegistrationDraft;
    when(() => mockRepo.getCompanyRegistrationDrafts()).thenAnswer(
      (_) async => persistedRegistrationDraft == null
          ? []
          : [
              {
                'category_slug': 'machinery_equipment',
                'draft': persistedRegistrationDraft,
              },
            ],
    );
    when(() => mockRepo.saveCompanyRegistrationDraft(
          categorySlug: any(named: 'categorySlug'),
          draft: any(named: 'draft'),
        )).thenAnswer((invocation) async {
      persistedRegistrationDraft =
          invocation.namedArguments[#draft] as Map<String, dynamic>;
    });
    when(() => mockRepo.deleteCompanyRegistrationDraft(any()))
        .thenAnswer((_) async {
      persistedRegistrationDraft = null;
    });
    when(() => mockRepo.beginCategoryRegistration(
          categorySlug: any(named: 'categorySlug'),
          identityType: any(named: 'identityType'),
          serviceSlugs: any(named: 'serviceSlugs'),
        )).thenAnswer(
      (_) async {},
    );
    when(() => mockRepo.submitCategoryRegistration(
          categorySlug: any(named: 'categorySlug'),
          identityType: any(named: 'identityType'),
        )).thenAnswer(
      (_) async => const <String, dynamic>{
        'id': 'reg-1',
        'status': 'submitted',
      },
    );
    when(() => mockRepo.saveCompanyCategory(
          categorySlug: any(named: 'categorySlug'),
          serviceSlugs: any(named: 'serviceSlugs'),
          roleCapabilitySlugs: any(named: 'roleCapabilitySlugs'),
          profile: any(named: 'profile'),
          evidence: any(named: 'evidence'),
          presentation: any(named: 'presentation'),
        )).thenAnswer((_) async {});
    await tester.pumpWidget(withAuthenticatedUser(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => AddServiceSheet.show(
              context,
              existingSlugs: const {},
              preselectedCategorySlug: 'machinery_equipment',
              initialContactEmail: 'rep@example.com',
              initialContactPhone: '+256700000000',
              initialUserId: testUser.id,
              needsRepository: needsRepo,
              providerRepository: mockRepo,
            ),
            child: const Text('Open registration'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('Open registration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Earthmoving'));
    await tester.pumpAndSettle();

    expect(find.text('Services offered by your company'), findsOneWidget);
    expect(find.text('Excavator Hire'), findsOneWidget);
    expect(find.text('Loader Hire'), findsOneWidget);
    expect(find.text('Earthmoving'), findsOneWidget);
    expect(find.text('Plant Hire'), findsOneWidget);
    expect(find.text('Needs proof'), findsNothing);
    expect(find.text('What roles do you do?'), findsNothing);
    expect(find.text('STEP 1 OF 4'), findsOneWidget);
    expect(find.text('Machine Operator'), findsNothing);
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Next: company details'),
          )
          .onPressed,
      isNull,
    );
    await tester.ensureVisible(find.text('Excavator Hire'));
    await tester.tap(find.text('Excavator Hire'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Loader Hire'));
    await tester.tap(find.text('Loader Hire'));
    await tester.pumpAndSettle();
    expect(find.text('2 services'), findsOneWidget);

    await tester.tap(find.text('Next: company details'));
    await tester.pumpAndSettle();
    expect(find.text('Company details'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Acme Travel');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Next: review and verify'),
          )
          .onPressed,
      isNotNull,
    );
    expect(find.text('Review services'), findsNothing);
    expect(find.text('Company / business name *'), findsOneWidget);
    final companyDetailsList = find.byType(Scrollable).first;
    final businessEmail = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Email',
    );
    await tester.scrollUntilVisible(
      businessEmail,
      200,
      scrollable: companyDetailsList,
    );
    List<String?> fieldValues() => tester
        .widgetList<TextField>(find.byType(TextField))
        .map((field) => field.controller?.text)
        .toList();
    expect(fieldValues(), contains('rep@example.com'));
    await tester.enterText(businessEmail, 'custom@example.com');
    await tester.scrollUntilVisible(
      find.text('+256700000000'),
      200,
      scrollable: companyDetailsList,
    );
    expect(find.text('+256700000000'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    expect(find.text('Company verification'), findsWidgets);

    Navigator.of(tester.element(find.byType(AddServiceSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.text('Open registration'));
    await tester.pumpAndSettle();
    expect(find.text('Company details'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller?.text,
      'Acme Travel',
    );
    final reopenedDetailsList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Business contact details'),
      200,
      scrollable: reopenedDetailsList,
    );
    expect(fieldValues(), contains('custom@example.com'));
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save company profile'));
    await tester.tap(find.text('Save company profile'));
    await tester.pumpAndSettle();
    verify(() => mockRepo.deleteCompanyRegistrationDraft('machinery_equipment'))
        .called(1);
    expect(persistedRegistrationDraft, isNull);
  });

  testWidgets(
      'Travel company uses the company details design before verification',
      (tester) async {
    List<Color?> progressColors() => tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(ProviderFlowProgress),
            matching: find.byType(Container),
          ),
        )
        .map((bar) => (bar.decoration! as BoxDecoration).color)
        .toList();
    var representativeAuthorized = false;
    var saved = false;

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => CompanyDetailsStep(
            categorySlug: 'travel_international',
            serviceCount: 2,
            roleCount: 0,
            initialProfile: null,
            companyName: '',
            representativeName: 'Test Representative',
            representativeAuthorized: representativeAuthorized,
            onPresentationChanged: (presentation) => setState(() {
              representativeAuthorized =
                  presentation['representative_authorized'] == true;
            }),
            providerRepository: mockRepo,
            onDraftChanged: (_) {},
            onSave: ({required profile}) async {
              saved = true;
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Company details'), findsOneWidget);
    expect(progressColors().take(2), everyElement(AppColors.proPurple));
    expect(progressColors().last, isNot(AppColors.proPurple));
    final continueButton =
        find.widgetWithText(FilledButton, 'Next: proof and save');
    await tester.enterText(find.byType(TextField).first, 'Acme Travel');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);

    final companyDetailsList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Business contact details'),
      200,
      scrollable: companyDetailsList,
    );
    expect(find.text('Business contact details'), findsOneWidget);
    expect(find.text('Business registration certificate'), findsNothing);
    expect(find.text('Next: proof and save'), findsOneWidget);

    await tester.tap(find.text('Next: proof and save'));
    await tester.pumpAndSettle();

    expect(find.text('Verification'), findsOneWidget);
    expect(find.text('STEP 3 OF 4'), findsOneWidget);
    expect(progressColors().take(3), everyElement(AppColors.proPurple));
    expect(progressColors().skip(3), everyElement(isNot(AppColors.proPurple)));
    expect(find.text('Business registration certificate'), findsOneWidget);
    expect(find.text('I am authorized to represent this business'),
        findsOneWidget);

    final saveButton =
        find.widgetWithText(FilledButton, 'Save company profile');
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);
    final authorizationSwitch = tester.widget<Switch>(find.byType(Switch));
    expect(
      authorizationSwitch.activeTrackColor,
      AppColors.proPurple.withValues(alpha: 0.35),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);

    await tester.tap(saveButton);
    await tester.pump();
    expect(saved, isTrue);
  });

  testWidgets('Company proof uploads use the general company-document flow',
      (tester) async {
    final originalFileSelector = FileSelectorPlatform.instance;
    FileSelectorPlatform.instance = _InMemoryFileSelectorPlatform();
    addTearDown(() => FileSelectorPlatform.instance = originalFileSelector);

    when(() => mockRepo.getCompanyVerificationSubmissions(any()))
        .thenAnswer((_) async => [
              {
                'id': 'company-doc-1',
                'document_type': 'business_registration',
                'file_name': 'registration.pdf',
                'status': 'pending',
                'created_at': '2026-10-01T00:00:00Z',
              }
            ]);
    when(() => mockRepo.uploadCompanyVerificationDocument(
          categorySlug: any(named: 'categorySlug'),
          documentType: any(named: 'documentType'),
          fileName: any(named: 'fileName'),
          mimeType: any(named: 'mimeType'),
          bytes: any(named: 'bytes'),
        )).thenAnswer((_) async => 'company-evidence-path');
    when(() => mockRepo.saveCompanyDocument(
          categorySlug: any(named: 'categorySlug'),
          documentType: any(named: 'documentType'),
          filePath: any(named: 'filePath'),
          fileName: any(named: 'fileName'),
          submissionId: any(named: 'submissionId'),
        )).thenAnswer((_) async => 'company-doc-1');

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CompanyDetailsStep(
          categorySlug: 'machinery_equipment',
          requireCompanyDocuments: true,
          serviceCount: 2,
          roleCount: 0,
          initialProfile: null,
          companyName: 'Acme Builders',
          providerRepository: mockRepo,
          onDraftChanged: (_) {},
          onSave: ({required profile}) async {},
          onEditCompanyName: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    final companyDetailsList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Company verification').first,
      200,
      scrollable: companyDetailsList,
    );
    await tester.scrollUntilVisible(
      find.byTooltip('Upload').first,
      100,
      scrollable: companyDetailsList,
    );
    await tester.tap(find.byTooltip('Upload').first);
    await tester.pumpAndSettle();

    verify(() => mockRepo.uploadCompanyVerificationDocument(
          categorySlug: 'machinery_equipment',
          documentType: 'business_registration',
          fileName: 'registration.pdf',
          mimeType: 'application/pdf',
          bytes: any(named: 'bytes'),
        )).called(1);
    verify(() => mockRepo.saveCompanyDocument(
          categorySlug: 'machinery_equipment',
          documentType: 'business_registration',
          filePath: 'company-evidence-path',
          fileName: 'registration.pdf',
          submissionId: null,
        )).called(1);
    await tester.scrollUntilVisible(
      find.text('Pending review').first,
      100,
      scrollable: companyDetailsList,
    );
    expect(find.text('Pending review'), findsWidgets);
    expect(find.text('Verified'), findsNothing);
  });

  group('ProviderCapability Entity', () {
    test('shows an open unverified capability as active', () {
      final map = {
        'id': 'cap-1',
        'user_id': 'u-1',
        'capability_slug': 'excavator_hire',
        'verification_level': 'self_declared',
        'created_at': '2026-09-01T12:00:00Z',
        'capability_name': 'Excavator Hire',
        'category_slug': 'machinery_equipment',
        'category_name': 'Machinery & Equipment',
        'category_icon': '🚜',
      };
      final cap = ProviderCapability.fromMap(map);
      expect(cap.id, 'cap-1');
      expect(cap.userId, 'u-1');
      expect(cap.capabilitySlug, 'excavator_hire');
      expect(cap.verificationLevel, ProviderVerificationLevel.selfDeclared);
      expect(cap.status, ProviderCapabilityStatus.active);
      expect(cap.isVerified, false);
      expect(cap.capabilityName, 'Excavator Hire');
      expect(cap.categoryName, 'Machinery & Equipment');
      expect(cap.categoryIcon, '🚜');
    });

    test('reads reversible hidden state without changing verification data',
        () {
      final cap = ProviderCapability.fromMap({
        'id': 'cap-hidden',
        'user_id': 'u-1',
        'capability_slug': 'excavator_hire',
        'verification_level': 'provider_verified',
        'verified_by': 'admin-1',
        'verified_at': '2026-09-02T12:00:00Z',
        'is_active': false,
        'user_hidden': true,
        'created_at': '2026-09-01T12:00:00Z',
      });

      expect(cap.isUserHidden, isTrue);
      expect(cap.isActive, isFalse);
      expect(cap.isVerified, isTrue);
      expect(cap.verifiedBy, 'admin-1');
    });

    group('NeedCapability provider catalog fields', () {
      test('parses Provider Services v2 group and ordering metadata', () {
        final capability = NeedCapability.fromMap({
          'slug': 'software_development',
          'category_slug': 'technology_digital',
          'name': 'Software Development',
          'is_active': true,
          'ui_group_slug': 'technology_digital',
          'service_group_slug': 'build',
          'service_group_name': 'Build',
          'service_sort_order': 10,
        });

        expect(capability.uiGroupSlug, 'technology_digital');
        expect(capability.serviceGroupSlug, 'build');
        expect(capability.serviceGroupName, 'Build');
        expect(capability.serviceSortOrder, 10);
      });
    });

    test('parses fromMap correctly for provider-verified', () {
      final map = {
        'id': 'cap-2',
        'user_id': 'u-1',
        'capability_slug': 'visa_assistance',
        'verification_level': 'provider_verified',
        'verified_by': 'admin-1',
        'verified_at': '2026-09-02T12:00:00Z',
        'created_at': '2026-09-01T12:00:00Z',
      };
      final cap = ProviderCapability.fromMap(map);
      expect(cap.verificationLevel, ProviderVerificationLevel.providerVerified);
      expect(cap.isVerified, true);
      expect(cap.verifiedBy, 'admin-1');
    });

    test('parses independently reviewed role qualifications', () {
      final cap = ProviderCapability.fromMap({
        'id': 'cap-3',
        'user_id': 'u-1',
        'capability_slug': 'software_development',
        'verification_level': 'self_declared',
        'created_at': '2026-09-01T12:00:00Z',
        'role_qualification_claims': [
          {
            'role_slug': 'developer',
            'qualification_slug': 'portfolio_or_github_link',
            'qualification_name': 'Portfolio or GitHub link',
            'status': 'verified',
            'has_evidence': true,
          },
          {
            'role_slug': 'developer',
            'qualification_slug': 'cloud_certification_aws_azure_gcp',
            'qualification_name': 'Cloud certification (AWS/Azure/GCP)',
            'status': 'pending_review',
            'has_evidence': true,
          },
        ],
      });

      expect(cap.status, ProviderCapabilityStatus.active);
      expect(cap.isVerified, isFalse);
      expect(cap.roleQualificationClaims, hasLength(2));
      expect(cap.roleQualificationClaims.first['status'], 'verified');
      expect(cap.roleQualificationClaims.last['status'], 'pending_review');
    });

    test('required proof capability remains inactive until approved', () {
      final cap = ProviderCapability.fromMap({
        'id': 'cap-required',
        'user_id': 'u-1',
        'capability_slug': 'architecture_services',
        'verification_level': 'self_declared',
        'verification_policy': 'required_proof',
        'is_active': false,
        'capability_status': 'self_declared',
        'created_at': '2026-09-01T12:00:00Z',
      });
      expect(cap.verificationPolicy, ProviderVerificationPolicy.requiredProof);
      expect(cap.isActive, isFalse);
      expect(cap.status, ProviderCapabilityStatus.inactive);
    });

    test('pending optional proof remains active and has no verified badge', () {
      final cap = ProviderCapability.fromMap({
        'id': 'cap-optional',
        'user_id': 'u-1',
        'capability_slug': 'cybersecurity_services',
        'verification_level': 'self_declared',
        'verification_policy': 'optional_proof',
        'is_active': true,
        'capability_status': 'pending_review',
        'created_at': '2026-09-01T12:00:00Z',
      });
      expect(cap.isActive, isTrue);
      expect(cap.status, ProviderCapabilityStatus.pendingReview);
      expect(cap.isVerified, isFalse);
    });
  });

  group('ProviderOpportunity Entity', () {
    test('parses opportunityCount and open_needs_count correctly', () {
      final map1 = {
        'capability_slug': 'excavator_hire',
        'opportunity_count': 5,
        'capability_name': 'Excavator Hire',
      };
      final opp1 = ProviderOpportunity.fromMap(map1);
      expect(opp1.opportunityCount, 5);

      final map2 = {
        'capability_slug': 'heavy_haulage',
        'open_needs_count': 3,
      };
      final opp2 = ProviderOpportunity.fromMap(map2);
      expect(opp2.opportunityCount, 3);
    });
  });

  group('CapabilitiesCubit', () {
    final testCaps = [
      ProviderCapability(
        id: 'cap-1',
        userId: 'u-1',
        capabilitySlug: 'excavator_hire',
        verificationLevel: ProviderVerificationLevel.providerVerified,
        createdAt: DateTime.now(),
        capabilityName: 'Excavator Hire',
        categoryName: 'Machinery & Equipment',
        categoryIcon: '🚜',
      ),
    ];

    final testOpps = [
      const ProviderOpportunity(
        capabilitySlug: 'excavator_hire',
        opportunityCount: 3,
        capabilityName: 'Excavator Hire',
      ),
    ];

    blocTest<CapabilitiesCubit, CapabilitiesState>(
      'emits [CapabilitiesLoading, CapabilitiesLoaded] on load()',
      build: () {
        when(() => mockRepo.getProviderCapabilities())
            .thenAnswer((_) async => testCaps);
        when(() => mockRepo.getProviderOpportunities())
            .thenAnswer((_) async => const <ProviderOpportunity>[]);
        return CapabilitiesCubit(mockRepo);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<CapabilitiesLoading>(),
        isA<CapabilitiesLoaded>()
            .having((s) => s.capabilities.length, 'length', 1),
      ],
    );

    blocTest<CapabilitiesCubit, CapabilitiesState>(
      'emits [CapabilitiesLoading, CapabilitiesLoaded] with opportunities on loadWithOpportunities()',
      build: () {
        when(() => mockRepo.getProviderCapabilities())
            .thenAnswer((_) async => testCaps);
        when(() => mockRepo.getProviderOpportunities())
            .thenAnswer((_) async => testOpps);
        return CapabilitiesCubit(mockRepo);
      },
      act: (cubit) => cubit.loadWithOpportunities(),
      expect: () => [
        isA<CapabilitiesLoading>(),
        isA<CapabilitiesLoaded>()
            .having((s) => s.capabilities.length, 'capabilities', 1)
            .having((s) => s.opportunities.length, 'opportunities', 1),
      ],
    );

    blocTest<CapabilitiesCubit, CapabilitiesState>(
      'keeps loaded services visible when refresh fails',
      build: () {
        var loadCount = 0;
        when(() => mockRepo.getProviderCapabilities()).thenAnswer((_) async {
          if (loadCount++ == 0) return testCaps;
          throw Exception('offline');
        });
        when(() => mockRepo.getProviderOpportunities())
            .thenAnswer((_) async => testOpps);
        return CapabilitiesCubit(mockRepo);
      },
      act: (cubit) async {
        await cubit.loadWithOpportunities();
        await cubit.loadWithOpportunities();
      },
      expect: () => [
        isA<CapabilitiesLoading>(),
        isA<CapabilitiesLoaded>()
            .having((s) => s.capabilities.length, 'capability count', 1),
      ],
    );

    blocTest<CapabilitiesCubit, CapabilitiesState>(
      'addCapabilities calls repo then reloads',
      build: () {
        when(() => mockRepo.addCapabilities(any())).thenAnswer((_) async {});
        when(() => mockRepo.getProviderCapabilities())
            .thenAnswer((_) async => testCaps);
        when(() => mockRepo.getProviderOpportunities())
            .thenAnswer((_) async => const <ProviderOpportunity>[]);
        return CapabilitiesCubit(mockRepo);
      },
      act: (cubit) => cubit.addCapabilities(['excavator_hire']),
      verify: (_) {
        verify(() => mockRepo.addCapabilities(['excavator_hire'])).called(1);
      },
    );

    blocTest<CapabilitiesCubit, CapabilitiesState>(
      'removeCapability calls repo then reloads',
      build: () {
        when(() => mockRepo.removeCapability(any())).thenAnswer((_) async {});
        when(() => mockRepo.getProviderCapabilities())
            .thenAnswer((_) async => []);
        when(() => mockRepo.getProviderOpportunities())
            .thenAnswer((_) async => const <ProviderOpportunity>[]);
        return CapabilitiesCubit(mockRepo);
      },
      act: (cubit) => cubit.removeCapability('excavator_hire'),
      verify: (_) {
        verify(() => mockRepo.removeCapability('excavator_hire')).called(1);
      },
    );
  });

  void setupMockProviderRepo(MockProviderRepository repo) {
    when(() => repo.capabilityProfilesEnabled()).thenAnswer((_) async => true);
    when(() => repo.workProfilesEnabled()).thenAnswer((_) async => false);
    when(() => repo.getProviderCapabilities())
        .thenAnswer((_) async => const <ProviderCapability>[]);
    when(() => repo.getProviderOpportunities())
        .thenAnswer((_) async => const <ProviderOpportunity>[]);
    when(() => repo.getServiceRoles(
          categorySlug: any(named: 'categorySlug'),
          capabilitySlug: any(named: 'capabilitySlug'),
        )).thenAnswer((_) async => []);
    when(() => repo.isCategoryWorkProfileEnabled(any()))
        .thenAnswer((_) async => false);
    when(() => repo.getCategoryActivations()).thenAnswer((_) async => const []);
  }

  group('Provider Services flow', () {
    Future<void> initializeSupabaseForTest() async {
      SharedPreferences.setMockInitialValues({});
      await Supabase.initialize(
        url: 'https://test.supabase.co',
        anonKey: 'test-anon-key',
        authOptions: const FlutterAuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(Supabase.instance.dispose);
    }

    testWidgets('Screen A shows filter chips and Add Service FAB',
        (tester) async {
      final mockProviderRepo = MockProviderRepository();
      setupMockProviderRepo(mockProviderRepo);
      final mockNeedsRepo = MockNeedsRepository();
      setupMockNeedsRepo(mockNeedsRepo);
      final mockProfileRepo = MockProfileRepository();

      getIt.registerSingleton<IProviderRepository>(mockProviderRepo);
      getIt.registerSingleton<NeedsRepository>(mockNeedsRepo);
      getIt.registerSingleton<CapabilitiesCubit>(
          CapabilitiesCubit(mockProviderRepo));
      getIt.registerSingleton<ProfileCubit>(ProfileCubit(mockProfileRepo));

      addTearDown(getIt.reset);

      when(mockProfileRepo.getProfile)
          .thenAnswer((_) async => const UserProfile(
                id: 'u-1',
                email: 'user@test.com',
                accountStatus: 'active',
              ));
      when(mockNeedsRepo.getCategories).thenAnswer((_) async => const [
            NeedCategory(
              slug: 'machinery_equipment',
              name: 'Machinery & Equipment',
              icon: '🚜',
              sortOrder: 1,
              isActive: true,
            ),
          ]);
      when(() => mockNeedsRepo.getCapabilities(
              categorySlug: any(named: 'categorySlug'),
              includeFinancialServices: any(named: 'includeFinancialServices')))
          .thenAnswer((_) async => const [
                NeedCapability(
                  slug: 'excavator_hire',
                  categorySlug: 'machinery_equipment',
                  name: 'Excavator Hire',
                  isActive: true,
                ),
              ]);

      await tester.pumpWidget(withAuthenticatedUser(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProviderServicesPage(),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Screen A — no legacy tabs, filter chips and FAB are present.
      expect(find.text('Offer Services'), findsNothing);
      expect(find.text('Available for Jobs'), findsNothing);
      expect(find.text('Add Service'), findsOneWidget);
      expect(find.text('All 0'), findsOneWidget);
    });

    testWidgets(
        'AddServiceSheet Professional Services hides marketing capabilities without repetition',
        (tester) async {
      await initializeSupabaseForTest();
      final mockProviderRepo = MockProviderRepository();
      setupMockProviderRepo(mockProviderRepo);
      final mockNeedsRepo = MockNeedsRepository();
      setupMockNeedsRepo(mockNeedsRepo);
      final mockProfileRepo = MockProfileRepository();

      getIt.registerSingleton<IProviderRepository>(mockProviderRepo);
      getIt.registerSingleton<NeedsRepository>(mockNeedsRepo);
      getIt.registerSingleton<CapabilitiesCubit>(
          CapabilitiesCubit(mockProviderRepo));
      getIt.registerSingleton<ProfileCubit>(ProfileCubit(mockProfileRepo));

      addTearDown(getIt.reset);

      when(mockProfileRepo.getProfile)
          .thenAnswer((_) async => const UserProfile(
                id: 'u-1',
                email: 'user@test.com',
                accountStatus: 'active',
              ));
      when(mockNeedsRepo.getCategories).thenAnswer((_) async => const [
            NeedCategory(
              slug: 'business_professional_services',
              name: 'Professional & Business Services',
              icon: '🧑‍💼',
              sortOrder: 2,
              isActive: true,
            ),
          ]);
      when(() => mockNeedsRepo.getCapabilities(
              categorySlug: any(named: 'categorySlug'),
              includeFinancialServices: any(named: 'includeFinancialServices')))
          .thenAnswer((_) async => const [
                NeedCapability(
                  slug: 'company_registration',
                  categorySlug: 'business_professional_services',
                  name: 'Company Registration',
                  isActive: true,
                  serviceGroupSlug: 'finance_legal',
                  serviceGroupName: 'Finance & Legal',
                ),
                NeedCapability(
                  slug: 'legal_services',
                  categorySlug: 'business_professional_services',
                  name: 'Legal Services',
                  isActive: true,
                  serviceGroupSlug: 'finance_legal',
                  serviceGroupName: 'Finance & Legal',
                ),
                NeedCapability(
                  slug: 'marketing_services',
                  categorySlug: 'business_professional_services',
                  name: 'Marketing & Promotion',
                  isActive: true,
                ),
                NeedCapability(
                  slug: 'advertising_campaigns',
                  categorySlug: 'business_professional_services',
                  name: 'Advertising Campaigns',
                  isActive: true,
                ),
                NeedCapability(
                  slug: 'tiktok_promotion',
                  categorySlug: 'business_professional_services',
                  name: 'TikTok Promotion',
                  isActive: true,
                ),
              ]);

      when(() => mockProviderRepo.getMyCategoryTypes())
          .thenAnswer((_) async => {
                'business_professional_services': ProviderCategoryType.company,
              });

      await tester.pumpWidget(withAuthenticatedUser(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProviderServicesPage(),
        ),
      ));
      await tester.pumpAndSettle();

      // Screen A is shown — open the AddServiceSheet via FAB.
      await tester.tap(find.text('Add Service'));
      await tester.pumpAndSettle();

      // Tap Professional Services category in the sheet.
      await tester.tap(find.text('Professional & Business Services'));
      await tester.pumpAndSettle();

      // Should see professional capabilities only.
      expect(find.text('Company Registration'), findsOneWidget);
      expect(find.text('Legal Services'), findsOneWidget);
      expect(find.text('Finance & Legal'), findsOneWidget);

      // Should NOT see individual marketing sub-items directly in Professional.
      expect(find.text('Advertising Campaigns'), findsNothing);
      expect(find.text('TikTok Promotion'), findsNothing);
    });

    testWidgets(
        'AddServiceSheet Marketing & Promotion category filters out redundant marketing_services tile and opens audience editor',
        (tester) async {
      await initializeSupabaseForTest();
      final mockProviderRepo = MockProviderRepository();
      setupMockProviderRepo(mockProviderRepo);
      final mockNeedsRepo = MockNeedsRepository();
      setupMockNeedsRepo(mockNeedsRepo);
      final mockProfileRepo = MockProfileRepository();

      getIt.registerSingleton<IProviderRepository>(mockProviderRepo);
      getIt.registerSingleton<NeedsRepository>(mockNeedsRepo);
      getIt.registerSingleton<CapabilitiesCubit>(
          CapabilitiesCubit(mockProviderRepo));
      getIt.registerSingleton<ProfileCubit>(ProfileCubit(mockProfileRepo));

      addTearDown(getIt.reset);

      when(mockProfileRepo.getProfile)
          .thenAnswer((_) async => const UserProfile(
                id: 'u-1',
                email: 'user@test.com',
                accountStatus: 'active',
              ));
      when(mockNeedsRepo.getCategories).thenAnswer((_) async => const [
            NeedCategory(
              slug: 'marketing_promotion',
              name: 'Marketing & Promotion',
              icon: '📣',
              sortOrder: 2,
              isActive: true,
            ),
          ]);
      when(() => mockNeedsRepo.getCapabilities(
              categorySlug: any(named: 'categorySlug'),
              includeFinancialServices: any(named: 'includeFinancialServices')))
          .thenAnswer((_) async => const [
                NeedCapability(
                  slug: 'advertising_campaigns',
                  categorySlug: 'marketing_promotion',
                  name: 'Advertising Campaigns',
                  isActive: true,
                ),
                NeedCapability(
                  slug: 'marketing_services',
                  categorySlug: 'marketing_promotion',
                  name: 'Marketing & Promotion',
                  isActive: true,
                ),
                NeedCapability(
                  slug: 'i_have_an_audience',
                  categorySlug: 'marketing_promotion',
                  name: 'I Have an Audience',
                  isActive: true,
                ),
              ]);

      when(() => mockProviderRepo.getMyCategoryTypes())
          .thenAnswer((_) async => {
                'marketing_promotion': ProviderCategoryType.company,
              });

      await tester.pumpWidget(withAuthenticatedUser(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProviderServicesPage(),
        ),
      ));
      await tester.pumpAndSettle();

      // Screen A — open AddServiceSheet via FAB then tap Marketing & Promotion.
      await tester.tap(find.text('Add Service'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Marketing & Promotion'));
      await tester.pumpAndSettle();

      // Should see Advertising Campaigns and I Have an Audience
      expect(find.text('Advertising Campaigns'), findsOneWidget);
      expect(find.text('I Have an Audience'), findsOneWidget);

      // Tap "I Have an Audience" row to open audience editor
      await tester.tap(find.text('I Have an Audience'));
      await tester.pumpAndSettle();

      // Should show audience editor with platforms like WhatsApp, TikTok, etc.
      expect(find.text('Where is your audience?'), findsOneWidget);
      expect(find.text('TikTok'), findsOneWidget);
      expect(find.text('WhatsApp'), findsOneWidget);

      // Tap TikTok and WhatsApp
      await tester.tap(find.text('TikTok'));
      await tester.tap(find.text('WhatsApp'));
      await tester.pumpAndSettle();

      // Tap back arrow to return to Marketing & Promotion list
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      // Back on Marketing & Promotion list, subtitle reflects selected platforms
      expect(find.text('Advertising Campaigns'), findsOneWidget);
      expect(find.text('WhatsApp, TikTok'), findsOneWidget);
    });
  });

  group('Provider Widgets', () {
    Widget createLocalizedWidget(Widget child) {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      );
    }

    testWidgets('ProviderVerificationChip renders verified state',
        (tester) async {
      await tester.pumpWidget(createLocalizedWidget(
        const ProviderVerificationChip(
          level: ProviderVerificationLevel.providerVerified,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      expect(find.text('Provider Verified'), findsOneWidget);
    });

    testWidgets('CapabilityDetailSheet styles the selected provider type row',
        (tester) async {
      final cap = ProviderCapability(
        id: 'cap-identity-1',
        userId: 'u-1',
        capabilitySlug: 'excavator_hire',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Excavator Hire',
        categoryName: 'Machinery & Equipment',
        categoryIcon: '🚜',
      );

      await tester.pumpWidget(createLocalizedWidget(CapabilityDetailSheet(
        capability: cap,
        onEdit: () {},
        onTogglePause: (_) {},
        onRemove: () {},
        providerType: ProviderCategoryType.company,
      )));
      await tester.pumpAndSettle();

      expect(find.text('Offering as Business / Organization'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
      expect(find.byIcon(Icons.badge_outlined), findsOneWidget);
    });

    testWidgets('CompanyDetailsStep lists individually typed company documents',
        (tester) async {
      await tester.pumpWidget(createLocalizedWidget(CompanyDetailsStep(
        categorySlug: 'machinery_equipment',
        serviceCount: 1,
        roleCount: 0,
        initialProfile: null,
        companyName: 'Acme Builders',
        onEditCompanyName: () {},
        verificationSubmissions: const [
          {
            'id': 'doc-1',
            'document_type': 'business_registration',
            'file_name': 'safety-certificate.pdf',
            'status': 'pending',
            'created_at': '2026-01-01T00:00:00Z',
          },
          {
            'id': 'doc-2',
            'document_type': 'business_licence',
            'file_name': 'supporting-document.pdf',
            'status': 'rejected',
            'reject_reason': 'The document is unclear.',
            'created_at': '2026-01-02T00:00:00Z',
          },
        ],
        providerRepository: mockRepo,
        onDraftChanged: (_) {},
        onSave: ({required profile}) async {},
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next: review and verify'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Company verification').first,
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Company verification'), findsWidgets);
      expect(find.text('Business registration certificate'), findsOneWidget);
      expect(find.text('Licences or authorization documents'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('safety-certificate.pdf'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('safety-certificate.pdf'), findsOneWidget);
      expect(find.textContaining('supporting-document.pdf'), findsOneWidget);
      expect(find.text('The document is unclear.'), findsOneWidget);
      expect(find.text('Pending review'), findsWidgets);
      expect(find.text('Replace'), findsOneWidget);
      expect(find.byTooltip('Remove'), findsNWidgets(2));
    });

    testWidgets('Pending qualification evidence cannot be replaced or removed',
        (tester) async {
      final capability = ProviderCapability(
        id: 'cap-role-evidence',
        userId: 'u-1',
        capabilitySlug: 'work_machine_operator',
        capabilityType: 'work',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        roleQualificationClaims: const [
          {
            'role_slug': 'machine_operator',
            'qualification_slug': 'operator_licence',
            'qualification_name': 'Operator licence',
            'is_evidence': true,
            'status': 'pending_review',
            'has_evidence': true,
          },
        ],
      );
      String? proofRole;
      String? proofQualification;
      String? removedRole;
      String? removedQualification;

      await tester.pumpWidget(createLocalizedWidget(CapabilityDetailSheet(
        capability: capability,
        onEdit: () {},
        onTogglePause: (_) {},
        onRemove: () {},
        onAddRoleProof: (role, qualification) {
          proofRole = role;
          proofQualification = qualification;
        },
        onRemoveRoleProof: (role, qualification) {
          removedRole = role;
          removedQualification = qualification;
        },
      )));
      await tester.pumpAndSettle();

      expect(find.text('Operator licence'), findsOneWidget);
      expect(find.text('Pending review'), findsOneWidget);
      expect(find.text('Replace'), findsNothing);
      expect(find.byTooltip('Remove'), findsNothing);
      expect(proofRole, isNull);
      expect(proofQualification, isNull);
      expect(removedRole, isNull);
      expect(removedQualification, isNull);
    });

    testWidgets('ProviderVerificationChip renders active state',
        (tester) async {
      await tester.pumpWidget(createLocalizedWidget(
        const ProviderVerificationChip(
          level: ProviderVerificationLevel.selfDeclared,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('ProviderVerificationChip hides self-declared label',
        (tester) async {
      await tester.pumpWidget(createLocalizedWidget(
        const ProviderVerificationChip(
          level: ProviderVerificationLevel.selfDeclared,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Self-declared'), findsNothing);
    });

    testWidgets('CapabilityBadge renders capability details and chip',
        (tester) async {
      final cap = ProviderCapability(
        id: 'cap-1',
        userId: 'u-1',
        capabilitySlug: 'excavator_hire',
        verificationLevel: ProviderVerificationLevel.providerVerified,
        createdAt: DateTime.now(),
        capabilityName: 'Excavator Hire',
        categoryName: 'Machinery & Equipment',
        categoryIcon: '🚜',
      );

      await tester.pumpWidget(createLocalizedWidget(
        CapabilityBadge(
          capability: cap,
          opportunityCount: 4,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Excavator Hire'), findsOneWidget);
      expect(find.text('Machinery & Equipment'), findsOneWidget);
      expect(find.text('🚜'), findsOneWidget);
      expect(find.text('Provider Verified'), findsNothing);
      expect(find.text('4 opportunities'), findsOneWidget);
    });

    testWidgets(
        'Loans and Financing service selection exposes the same four groups for both identities',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final needsRepo = MockNeedsRepository();
      setupMockNeedsRepo(needsRepo);
      when(needsRepo.getCategories).thenAnswer((_) async => const [
            NeedCategory(
              slug: 'financial_services',
              name: 'Loans and Financing',
              icon: '💰',
            ),
          ]);
      when(() => needsRepo.getCapabilities(
            categorySlug: 'financial_services',
            includeFinancialServices: true,
          )).thenAnswer((_) async => const [
            NeedCapability(
              slug: 'personal_loan_services',
              categorySlug: 'financial_services',
              name: 'Personal Loan Services',
              isActive: true,
            ),
            NeedCapability(
              slug: 'working_capital_financing',
              categorySlug: 'financial_services',
              name: 'Working Capital Financing',
              isActive: true,
            ),
            NeedCapability(
              slug: 'boda_boda_financing',
              categorySlug: 'financial_services',
              name: 'Boda Boda Financing',
              isActive: true,
            ),
            NeedCapability(
              slug: 'mortgage_financing',
              categorySlug: 'financial_services',
              name: 'Mortgage Financing',
              isActive: true,
            ),
          ]);

      for (final identity in [
        ProviderCategoryType.individual,
        ProviderCategoryType.company,
      ]) {
        await tester.pumpWidget(withAuthenticatedUser(MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AddServiceSheet(
              existingSlugs: const {},
              preselectedCategorySlug: 'financial_services',
              key: ValueKey(identity),
              initialProviderType: identity,
              needsRepository: needsRepo,
              providerRepository: mockRepo,
            ),
          ),
        )));
        await tester.pumpAndSettle();

        if (identity == ProviderCategoryType.company) {
          await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
          await tester.pumpAndSettle();
        }
        expect(find.text('Personal Financing'), findsOneWidget);
        expect(find.text('Business Financing'), findsOneWidget);
        expect(find.text('Asset Financing'), findsOneWidget);
        expect(find.text('Property Financing'), findsOneWidget);
        expect(find.text('Working Capital Financing'), findsNothing);
        expect(find.text('Boda Boda Financing'), findsNothing);
        if (identity == ProviderCategoryType.individual) {
          expect(find.text('Services you provide'), findsOneWidget);
          expect(
            find.text('Select the services you provide to clients.'),
            findsOneWidget,
          );
        } else {
          expect(find.text('Services offered by your company'), findsOneWidget);
          expect(
            find.text('Select the services your business offers to clients.'),
            findsOneWidget,
          );
        }
      }
    });

    testWidgets('financial services card uses Loans settings labels',
        (tester) async {
      ProviderCapability capability({
        required String id,
        required String slug,
        required String name,
      }) =>
          ProviderCapability(
            id: id,
            userId: 'user-1',
            capabilitySlug: slug,
            verificationLevel: ProviderVerificationLevel.selfDeclared,
            createdAt: DateTime.now(),
            capabilityName: name,
            categorySlug: 'financial_services',
            categoryName: 'Loans and Financing',
          );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [
            capability(
              id: 'personal-financing',
              slug: 'personal_loan_services',
              name: 'Personal Loans',
            ),
            capability(
              id: 'financial-advisory',
              slug: 'financial_advisory',
              name: 'Financial Advisory',
            ),
          ],
          providerType: ProviderCategoryType.company,
          showFinancialParents: true,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Personal Financing'), findsOneWidget);
      expect(find.text('Financial Advisory'), findsNothing);
      expect(find.text('Personal Loans'), findsNothing);

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [
            capability(
              id: 'legacy-loan-services',
              slug: 'loan_services',
              name: 'Loan Services',
            ),
          ],
          providerType: ProviderCategoryType.company,
          showFinancialParents: true,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Personal Financing'), findsOneWidget);
      expect(find.text('Loan Services'), findsNothing);
      expect(find.text('Personal Loans'), findsNothing);
    });

    testWidgets(
        'Grouped work card always identifies the provider as Individual',
        (tester) async {
      final job = ProviderCapability(
        id: 'work-job-1',
        userId: 'user-1',
        capabilitySlug: 'work_fleet_manager',
        capabilityType: 'work',
        identityType: 'company',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Fleet / Operations Manager',
        categorySlug: 'transport_logistics',
        categoryName: 'Transport & Logistics',
      );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [job],
          providerType: ProviderCategoryType.company,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('Individual · Transport & Logistics'),
          findsOneWidget);
      expect(
          find.textContaining('Company · Transport & Logistics'), findsNothing);
    });

    testWidgets('Grouped work card wraps category names on narrow layouts',
        (tester) async {
      final job = ProviderCapability(
        id: 'work-job-2',
        userId: 'user-1',
        capabilitySlug: 'work_administrator',
        capabilityType: 'work',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Business Administrator',
        categorySlug: 'business_professional_services',
        categoryName: 'Business & Professional Services',
      );

      await tester.pumpWidget(createLocalizedWidget(
        SizedBox(
          width: 320,
          child: GroupedWorkCapabilityCard(
            capabilities: [job],
            providerType: ProviderCategoryType.individual,
            opportunityCount: 0,
            onTap: (_) {},
            onEdit: (_) {},
            onTogglePause: (_, __) {},
            onRemove: (_) {},
          ),
        ),
      ));
      await tester.pumpAndSettle();

      final categoryHeader = find.text(
        'Individual · Business & Professional Services',
      );
      expect(categoryHeader, findsOneWidget);
      expect(tester.getSize(categoryHeader).height, greaterThan(14));
      expect(tester.takeException(), isNull);
    });

    testWidgets('GroupedWorkCapabilityCard hides work role specificity chips',
        (tester) async {
      final unapproved = ProviderCapability(
        id: 'cap-sec-pending',
        userId: 'user-1',
        capabilitySlug: 'work_security_specialist',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Security Specialist',
        categorySlug: 'technology_digital',
        categoryName: 'Technology & Digital',
        metadata: const {
          'kind_ids': ['penetration_testing'],
        },
        roleQualificationClaims: const [
          {
            'role_slug': 'security_specialist',
            'qualification_slug': 'ceh',
            'status': 'pending_review',
            'has_evidence': true,
          },
        ],
      );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [unapproved],
          providerType: ProviderCategoryType.individual,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Penetration Testing'), findsNothing);

      final approved = ProviderCapability(
        id: 'cap-sec-approved',
        userId: 'user-1',
        capabilitySlug: 'work_security_specialist',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Security Specialist',
        categorySlug: 'technology_digital',
        categoryName: 'Technology & Digital',
        metadata: const {
          'kind_ids': ['penetration_testing'],
        },
        roleQualificationClaims: const [
          {
            'role_slug': 'security_specialist',
            'qualification_slug': 'ceh',
            'status': 'verified',
            'has_evidence': true,
          },
        ],
      );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [approved],
          providerType: ProviderCategoryType.individual,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Penetration Testing'), findsNothing);

      final noCredentials = ProviderCapability(
        id: 'cap-it-tech',
        userId: 'user-1',
        capabilitySlug: 'work_it_technician',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'IT Technician',
        categorySlug: 'technology_digital',
        categoryName: 'Technology & Digital',
        metadata: const {
          'kind_ids': ['hardware_repair'],
        },
      );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [noCredentials],
          providerType: ProviderCategoryType.individual,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Hardware Repair'), findsNothing);

      final inactiveSecurity = ProviderCapability(
        id: 'cap-sec-inactive',
        userId: 'user-1',
        capabilitySlug: 'work_security_specialist',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        status: ProviderCapabilityStatus.inactive,
        verificationPolicy: ProviderVerificationPolicy.requiredProof,
        isActive: false,
        createdAt: DateTime.now(),
        capabilityName: 'Security Specialist',
        categorySlug: 'technology_digital',
        categoryName: 'Technology & Digital',
        metadata: const {
          'kind_ids': ['penetration_testing'],
        },
      );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [inactiveSecurity],
          providerType: ProviderCategoryType.individual,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsNothing);
      expect(find.text('Inactive'), findsNothing);

      final operationalSecurity = ProviderCapability(
        id: 'cap-sec-active',
        userId: 'user-1',
        capabilitySlug: 'work_security_specialist',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        status: ProviderCapabilityStatus.active,
        isActive: true,
        activationStatus: 'active',
        createdAt: DateTime.now(),
        capabilityName: 'Security Specialist',
        categorySlug: 'technology_digital',
        categoryName: 'Technology & Digital',
      );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [operationalSecurity],
          providerType: ProviderCategoryType.individual,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsNothing);

      final onlyRequiredProofRole = ProviderCapability(
        id: 'cap-sec-only',
        userId: 'user-1',
        capabilitySlug: 'work_security_specialist',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        status: ProviderCapabilityStatus.active,
        verificationPolicy: ProviderVerificationPolicy.requiredProof,
        createdAt: DateTime.now(),
        capabilityName: 'Security Specialist',
        categorySlug: 'technology_digital',
        categoryName: 'Technology & Digital',
        metadata: const {
          'kind_ids': ['penetration_testing'],
        },
      );

      await tester.pumpWidget(createLocalizedWidget(
        GroupedWorkCapabilityCard(
          capabilities: [onlyRequiredProofRole],
          providerType: ProviderCategoryType.individual,
          opportunityCount: 0,
          onTap: (_) {},
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Not activated'), findsNothing);
      expect(find.text('Active'), findsNothing);
    });

    testWidgets('CapabilityBadge labels services hidden for Individual',
        (tester) async {
      final cap = ProviderCapability(
        id: 'cap-hidden',
        userId: 'user-1',
        capabilitySlug: 'excavator_hire',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Excavator Hire',
      );
      await tester.pumpWidget(createLocalizedWidget(CapabilityBadge(
        capability: cap,
        hiddenForCompanyOnly: true,
      )));
      expect(find.text('Hidden: offered as Company only'), findsOneWidget);
    });

    testWidgets(
        'CapabilityBadge hides claimed and reviewed '
        'qualification details', (tester) async {
      final cap = ProviderCapability(
        id: 'cap-qualification-1',
        userId: 'u-1',
        capabilitySlug: 'software_development',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Software Development',
        metadata: {
          'engagements': ['work'],
          'roles': [
            {
              'role_id': 'developer',
              'kind_ids': ['backend'],
              'qualification_ids': [
                'portfolio_or_github_link',
                'cloud_certification_aws_azure_gcp',
              ],
            },
          ],
        },
        roleQualificationClaims: const [
          {
            'role_slug': 'developer',
            'qualification_slug': 'portfolio_or_github_link',
            'qualification_name': 'Portfolio or GitHub link',
            'status': 'verified',
          },
          {
            'role_slug': 'developer',
            'qualification_slug': 'cloud_certification_aws_azure_gcp',
            'qualification_name': 'Cloud certification',
            'status': 'pending_review',
          },
        ],
      );

      await tester.pumpWidget(createLocalizedWidget(
        CapabilityBadge(
          capability: cap,
          showProfileDetails: true,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Self-declared'), findsNothing);
      expect(find.textContaining('Portfolio or GitHub link'), findsNothing);
      expect(find.textContaining('Nipanze verified'), findsNothing);
      expect(find.textContaining('Nipanze review pending'), findsNothing);
      expect(cap.isVerified, isFalse);
    });

    testWidgets('ProviderOpportunitiesSection renders opportunities',
        (tester) async {
      final opps = [
        const ProviderOpportunity(
          capabilitySlug: 'excavator_hire',
          opportunityCount: 3,
          capabilityName: 'Excavator Hire',
          categoryIcon: '🚜',
        ),
        const ProviderOpportunity(
          capabilitySlug: 'heavy_haulage',
          opportunityCount: 2,
          capabilityName: 'Heavy Haulage',
          categoryIcon: '🚚',
        ),
      ];

      await tester.pumpWidget(createLocalizedWidget(
        ProviderOpportunitiesSection(opportunities: opps),
      ));
      await tester.pumpAndSettle();

      expect(
          find.text('People are looking for what you provide'), findsOneWidget);
      expect(find.text('Excavator Hire'), findsOneWidget);
      expect(find.text('3 opportunities'), findsOneWidget);
      expect(find.text('Heavy Haulage'), findsOneWidget);
      expect(find.text('2 opportunities'), findsOneWidget);
    });

    testWidgets(
        'CapabilityBadge renders Driving School under Professional Services',
        (tester) async {
      final cap = ProviderCapability(
        id: 'cap-driving-1',
        userId: 'u-1',
        capabilitySlug: 'driving_school',
        verificationLevel: ProviderVerificationLevel.providerVerified,
        createdAt: DateTime.now(),
        capabilityName: 'Driving School / Driver Training',
        categorySlug: 'business_professional_services',
        categoryName: 'Professional Services',
        categoryIcon: '🧑‍💼',
      );

      await tester.pumpWidget(createLocalizedWidget(
        CapabilityBadge(
          capability: cap,
          opportunityCount: 5,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Driving School / Driver Training'), findsOneWidget);
      expect(find.text('Professional Services'), findsOneWidget);
      expect(find.text('🧑‍💼'), findsOneWidget);
      expect(find.text('5 opportunities'), findsOneWidget);
    });

    testWidgets(
        'Screen A renders summary with filter chips and capability cards when enabled',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await Supabase.initialize(
        url: 'http://localhost:54321',
        anonKey: 'test-anon-key',
        authOptions: const FlutterAuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(Supabase.instance.dispose);
      final mockProviderRepo = MockProviderRepository();
      setupMockProviderRepo(mockProviderRepo);
      final mockNeedsRepo = MockNeedsRepository();
      setupMockNeedsRepo(mockNeedsRepo);
      final mockProfileRepo = MockProfileRepository();

      getIt.registerSingleton<IProviderRepository>(mockProviderRepo);
      getIt.registerSingleton<NeedsRepository>(mockNeedsRepo);
      getIt.registerSingleton<CapabilitiesCubit>(
          CapabilitiesCubit(mockProviderRepo));
      getIt.registerSingleton<ProfileCubit>(ProfileCubit(mockProfileRepo));

      addTearDown(getIt.reset);

      final testService = ProviderCapability(
        id: 'cap-service-1',
        userId: 'u-1',
        capabilitySlug: 'excavator_hire',
        capabilityType: 'service',
        verificationLevel: ProviderVerificationLevel.providerVerified,
        createdAt: DateTime.now(),
        capabilityName: 'Excavator Hire',
        categorySlug: 'machinery_equipment',
        categoryName: 'Machinery & Equipment',
        categoryIcon: '🚜',
        identityType: 'company',
      );

      final testJob = ProviderCapability(
        id: 'cap-job-1',
        userId: 'u-1',
        capabilitySlug: 'work_machine_operator',
        capabilityType: 'work',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        capabilityName: 'Machine Operator',
        categorySlug: 'machinery_equipment',
        categoryName: 'Machinery & Equipment',
        categoryIcon: '🚜',
        metadata: {
          'kind_ids': ['excavator', 'loader'],
          'years_experience': 4,
        },
      );

      when(mockProviderRepo.capabilityProfilesEnabled)
          .thenAnswer((_) async => true);
      when(mockProviderRepo.workProfilesEnabled).thenAnswer((_) async => true);
      when(mockProviderRepo.getProviderCapabilities)
          .thenAnswer((_) async => [testService, testJob]);
      when(mockProviderRepo.getProviderOpportunities).thenAnswer((_) async => [
            const ProviderOpportunity(
              capabilitySlug: 'work_machine_operator',
              opportunityCount: 2,
              capabilityName: 'Machine Operator',
            ),
          ]);
      when(mockProviderRepo.getMyCategoryTypes).thenAnswer((_) async => {
            'machinery_equipment': ProviderCategoryType.company,
          });
      when(mockProfileRepo.getProfile)
          .thenAnswer((_) async => const UserProfile(
                id: 'u-1',
                email: 'user@test.com',
                accountStatus: 'active',
              ));
      when(mockNeedsRepo.getCategories).thenAnswer((_) async => const []);

      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProviderServicesPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Screen A keeps profiles saved under another identity visible as
      // separate cards, instead of hiding them when the category identity
      // changes.
      expect(find.text('All 2'), findsOneWidget);
      expect(find.text('Services 1'), findsOneWidget);
      expect(find.text('Jobs 1'), findsOneWidget);

      // Cards
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Excavator Hire'), findsOneWidget);
      expect(find.text('Machine Operator'), findsOneWidget);

      // Tags
      expect(find.text('Service'), findsOneWidget);
      expect(find.text('Job'), findsOneWidget);

      // Work profile strip
      // Filter by Services only
      await tester.tap(find.text('Services 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Excavator Hire'), findsOneWidget);
      expect(find.text('Machine Operator'), findsNothing);

      // Tap card to open CapabilityDetailSheet
      await tester.tap(find.text('Excavator Hire'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Provider Verified'), findsWidgets);
      expect(find.text('Edit'), findsOneWidget);
    });

    test(
        'ProviderServiceRole category taxonomy differentiates Machinery, Technology, and Travel',
        () {
      final machineryRoles =
          ProviderServiceRole.defaultsForCategory('machinery_equipment');
      expect(machineryRoles.any((r) => r.slug == 'machine_operator'), isTrue);
      final operatorRole =
          machineryRoles.firstWhere((r) => r.slug == 'machine_operator');
      expect(operatorRole.kinds.any((k) => k.slug == 'excavator'), isTrue);
      expect(
          operatorRole.qualifications
              .any((q) => q.slug == 'operator_licence_certificate'),
          isTrue);

      final techRoles =
          ProviderServiceRole.defaultsForCategory('technology_digital');
      expect(techRoles.any((r) => r.slug == 'developer'), isTrue);
      final devRole = techRoles.firstWhere((r) => r.slug == 'developer');
      expect(devRole.kinds.any((k) => k.slug == 'frontend'), isTrue);
      expect(devRole.kinds.any((k) => k.slug == 'backend'), isTrue);

      final travelRoles =
          ProviderServiceRole.defaultsForCategory('travel_international');
      expect(
          travelRoles.any((r) => r.slug == 'travel_agent_consultant'), isTrue);
      final travelRole =
          travelRoles.firstWhere((r) => r.slug == 'travel_agent_consultant');
      expect(travelRole.kinds.any((k) => k.slug == 'flights'), isTrue);
      expect(travelRole.kinds.any((k) => k.slug == 'tours_packages'), isTrue);
      final visaRole =
          travelRoles.firstWhere((r) => r.slug == 'visa_assistance_specialist');
      expect(
        visaRole.kinds.any((kind) => kind.slug == 'visa_applications'),
        isTrue,
      );
    });

    test('ProviderServiceRole removes duplicate qualification labels', () {
      final role = ProviderServiceRole.fromMap({
        'slug': 'developer',
        'name': 'Developer',
        'role_qualifications': [
          {
            'slug': 'degree_diploma_in_it_or_cs',
            'name': 'Degree / Diploma in IT or CS',
            'is_evidence': false,
          },
          {
            'slug': 'it_cs_degree_diploma',
            'name': 'Degree / Diploma in IT or CS',
            'is_evidence': true,
          },
          {
            'slug': 'cloud_certification',
            'name': 'Cloud certification',
            'is_evidence': false,
          },
          {
            'slug': 'cloud_certification_aws_azure_gcp',
            'name': 'Cloud certification (AWS/Azure/GCP)',
            'is_evidence': true,
          },
        ],
      });

      expect(role.qualifications, hasLength(2));
      expect(role.qualifications[0].slug, 'degree_diploma_in_it_or_cs');
      expect(role.qualifications[0].isEvidence, isTrue);
      expect(
          role.qualifications[1].name, 'Cloud certification (AWS/Azure/GCP)');
      expect(role.qualifications[1].isEvidence, isTrue);
    });

    testWidgets(
        'CapabilityDetailSheet renders work profile for job role with Edit work profile action',
        (tester) async {
      final jobCap = ProviderCapability(
        id: 'cap-job-1',
        userId: 'u-1',
        capabilitySlug: 'work_machine_operator',
        capabilityName: 'Machine Operator',
        categorySlug: 'machinery_equipment',
        categoryName: 'Machinery & Equipment',
        categoryIcon: '🚜',
        capabilityType: 'work',
        status: ProviderCapabilityStatus.pendingReview,
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        createdAt: DateTime.now(),
        metadata: {
          'kind_ids': ['excavator', 'loader'],
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CapabilityDetailSheet(
              capability: jobCap,
              opportunityCount: 3,
              onEdit: () {},
              onTogglePause: (_) {},
              onRemove: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Machine Operator'), findsOneWidget);
      expect(find.textContaining('Machinery & Equipment'), findsOneWidget);
      expect(find.text('Edit work profile'), findsOneWidget);
      expect(find.text('Pause jobs for this role'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
      expect(
          find.text('WHAT IS NEEDED FOR THE VERIFIED BADGE'), findsOneWidget);
      expect(find.text('Add proof'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.text('3 open jobs match this profile'))
            .style
            ?.color,
        AppColors.accent,
      );
    });

    testWidgets('Unpurchased service menu offers Edit and Remove only',
        (tester) async {
      final cap = ProviderCapability(
        id: 'cap-service-1',
        userId: 'u-1',
        capabilitySlug: 'excavator_hire',
        capabilityName: 'Excavator Hire',
        categorySlug: 'machinery_equipment',
        categoryName: 'Machinery & Equipment',
        verificationLevel: ProviderVerificationLevel.selfDeclared,
        status: ProviderCapabilityStatus.active,
        isActive: true,
        activationStatus: 'active',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CapabilityBadge(
              capability: cap,
              requiresCategoryActivation: true,
              onEdit: () {},
              onTogglePause: (_) {},
              onRemove: () {},
              onActivate: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final popupFinder = find.byIcon(Icons.more_vert_rounded);
      expect(popupFinder, findsOneWidget);

      await tester.tap(popupFinder);
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);
      expect(find.text('Remove Service'), findsOneWidget);
      expect(find.text('Activate Category'), findsOneWidget);
    });

    testWidgets('Service menu actions follow activation and pause state',
        (tester) async {
      ProviderCapability capability({
        required bool isActive,
        required String activationStatus,
        Map<String, dynamic> metadata = const {},
      }) =>
          ProviderCapability(
            id: 'cap-status',
            userId: 'u-1',
            capabilitySlug: 'accounting_tax',
            capabilityName: 'Accounting & Tax',
            categorySlug: 'business_professional_services',
            categoryName: 'Business & Professional Services',
            verificationLevel: ProviderVerificationLevel.selfDeclared,
            status: ProviderCapabilityStatus.pendingReview,
            isActive: isActive,
            activationStatus: activationStatus,
            metadata: metadata,
            createdAt: DateTime.now(),
          );

      Future<void> openMenu(ProviderCapability capability) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: CapabilityBadge(
                capability: capability,
                categoryActivated: true,
                onEdit: () {},
                onTogglePause: (_) {},
                onRemove: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();
      }

      await openMenu(capability(isActive: true, activationStatus: 'active'));
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Resume'), findsNothing);
      expect(find.text('Remove Service'), findsOneWidget);

      await tester.tapAt(const Offset(0, 0));
      await tester.pumpAndSettle();
      await openMenu(capability(
        isActive: false,
        activationStatus: 'active',
        metadata: const {'is_paused': true},
      ));
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Remove Service'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/di/injection.dart';
import 'package:nipanze/features/discovery/data/discovery_repository.dart';
import 'package:nipanze/features/discovery/presentation/pages/saved_plans_page.dart';
import 'package:nipanze/features/needs/data/needs_repository.dart';
import 'package:nipanze/features/needs/domain/models/need_category.dart';
import 'package:nipanze/features/provider/domain/entities/provider_capability.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _MockDiscoveryRepository extends Mock implements DiscoveryRepository {}

class _MockNeedsRepository extends Mock implements NeedsRepository {}

class _MockProviderRepository extends Mock implements IProviderRepository {}

ProviderCapability _cap({
  required String id,
  required String categorySlug,
  bool isActive = true,
  ProviderCapabilityStatus status = ProviderCapabilityStatus.active,
  String? activationStatus,
  Map<String, dynamic> metadata = const {},
  DateTime? scheduledDeletionAt,
}) {
  return ProviderCapability(
    id: id,
    userId: 'user-1',
    capabilitySlug: 'cap_$id',
    categorySlug: categorySlug,
    verificationLevel: ProviderVerificationLevel.selfDeclared,
    createdAt: DateTime(2026, 1, 1),
    isActive: isActive,
    status: status,
    activationStatus: activationStatus,
    metadata: metadata,
    scheduledDeletionAt: scheduledDeletionAt,
  );
}

void main() {
  group('registeredProviderCategorySlugs', () {
    test('includes active and inactive registered categories, excludes paused and scheduled removals', () {
      final result = registeredProviderCategorySlugs([
        _cap(
          id: '1',
          categorySlug: 'technology_digital',
          isActive: true,
          status: ProviderCapabilityStatus.providerVerified,
        ),
        _cap(
          id: '2',
          categorySlug: 'construction_building',
          isActive: false,
          status: ProviderCapabilityStatus.inactive,
          activationStatus: 'inactive',
        ),
        _cap(
          id: '3',
          categorySlug: 'financial_services',
          isActive: false,
          status: ProviderCapabilityStatus.subscriptionRequired,
        ),
        _cap(
          id: '4',
          categorySlug: 'events_celebrations',
          isActive: true,
          metadata: const {'is_paused': true},
        ),
        _cap(
          id: '5',
          categorySlug: 'domestic_household',
          isActive: true,
          activationStatus: 'paused',
        ),
        _cap(
          id: '6',
          categorySlug: 'travel_international',
          isActive: true,
          scheduledDeletionAt: DateTime(2026, 12, 31),
        ),
      ]);

      expect(result, {
        'technology_digital',
        'construction_building',
        'financial_services',
      });
    });
  });

  group('SavedPlansPage', () {
    late _MockDiscoveryRepository discoveryRepo;
    late _MockNeedsRepository needsRepo;
    late _MockProviderRepository providerRepo;

    setUp(() async {
      await getIt.reset();
      discoveryRepo = _MockDiscoveryRepository();
      needsRepo = _MockNeedsRepository();
      providerRepo = _MockProviderRepository();

      getIt.registerSingleton<DiscoveryRepository>(discoveryRepo);
      getIt.registerSingleton<NeedsRepository>(needsRepo);
      getIt.registerSingleton<IProviderRepository>(providerRepo);

      when(() => discoveryRepo.getPlans()).thenAnswer((_) async => []);
      when(() => discoveryRepo.clearInterestCategories(any()))
          .thenAnswer((_) async {});
      when(() => needsRepo.getCategories()).thenAnswer(
        (_) async => const [
          NeedCategory(
            slug: 'transport_logistics',
            name: 'Transport & Logistics',
            icon: '🚚',
          ),
          NeedCategory(
            slug: 'technology_digital',
            name: 'Technology & Digital',
            icon: '💻',
          ),
          NeedCategory(
            slug: 'construction_building',
            name: 'Construction & Building',
            icon: '🏗️',
          ),
          NeedCategory(
            slug: 'business_professional_services',
            name: 'Business & Professional Services',
            icon: '💼',
          ),
          NeedCategory(
            slug: 'financial_services',
            name: 'Loans and Financing',
            icon: '💰',
          ),
        ],
      );
    });

    tearDown(() async {
      await getIt.reset();
    });

    testWidgets(
      'deactivates categories registered in Provider Services from Saved interests',
      (tester) async {
        when(() => discoveryRepo.getSavedInterestCategories()).thenAnswer(
          (_) async => {
            'transport_logistics',
            'business_professional_services',
          },
        );
        when(() => providerRepo.getProviderCapabilities()).thenAnswer(
          (_) async => [
            _cap(
              id: 'job-1',
              categorySlug: 'technology_digital',
              isActive: true,
              status: ProviderCapabilityStatus.providerVerified,
            ),
            _cap(
              id: 'svc-1',
              categorySlug: 'construction_building',
              isActive: false,
              status: ProviderCapabilityStatus.inactive,
            ),
            _cap(
              id: 'svc-2',
              categorySlug: 'business_professional_services',
              isActive: false,
              status: ProviderCapabilityStatus.subscriptionRequired,
            ),
            _cap(
              id: 'svc-3',
              categorySlug: 'financial_services',
              isActive: false,
              status: ProviderCapabilityStatus.inactive,
            ),
          ],
        );

        await tester.pumpWidget(
          const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SavedPlansPage(),
          ),
        );
        await tester.pumpAndSettle();

        verify(
          () => discoveryRepo.clearInterestCategories(
            {'business_professional_services'},
          ),
        ).called(1);

        expect(find.text('1 selected'), findsOneWidget);
        expect(find.text('Transport & Logistics'), findsOneWidget);
        expect(find.text('Technology & Digital'), findsNothing);
        expect(find.text('Construction & Building'), findsNothing);
        expect(find.text('Business & Professional Services'), findsNothing);
        expect(find.text('Loans and Financing'), findsNothing);
      },
    );
  });
}

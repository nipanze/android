import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/entities/provider_capability.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/entities/provider_company_profile.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/pages/add_service_sheet.dart';
import 'package:nipanze/features/provider/presentation/widgets/capability_badge.dart';
import 'package:nipanze/features/provider/presentation/widgets/company_details_step.dart';
import 'package:nipanze/l10n/app_localizations.dart';

Widget _localizedApp(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SizedBox(width: 390, height: 820, child: child)),
    );

class _ProviderRepositoryStub implements IProviderRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LogoRepositoryStub implements IProviderRepository {
  _LogoRepositoryStub({
    required this.savedProfile,
    required this.logoBytes,
  });

  final ProviderCompanyProfile? savedProfile;
  final Uint8List logoBytes;

  @override
  Future<ProviderCompanyProfile?> getCompanyProfile(String categorySlug) async =>
      savedProfile;

  @override
  Future<Uint8List> downloadCompanyLogo(String filePath) async => logoBytes;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('legacy company profiles default to the company subtype', () {
    final profile = ProviderCompanyProfile.fromMap({
      'category_slug': 'transport_logistics',
      'company_name': 'Acme Services',
    });

    expect(profile.entitySubtype, ProviderEntitySubtype.company);
  });

  test('organization profile details round-trip through profile mapping', () {
    final profile = ProviderCompanyProfile.fromMap({
      'category_slug': 'education_training',
      'entity_subtype': 'organization',
      'company_name': 'Learning Foundation',
      'organization_type': 'Foundation',
      'description': 'Community learning programs',
      'contact_email': 'hello@example.org',
      'contact_phone': '+254700000000',
      'representative_position': 'Director',
    });

    expect(profile.entitySubtype, ProviderEntitySubtype.organization);
    expect(profile.toJson(), containsPair('entity_subtype', 'organization'));
    expect(profile.toJson(), containsPair('organization_type', 'Foundation'));
    expect(profile.toJson(),
        containsPair('description', 'Community learning programs'));
    expect(
        profile.toJson(), containsPair('contact_email', 'hello@example.org'));
    expect(profile.toJson(), containsPair('contact_phone', '+254700000000'));
    expect(
        profile.toJson(), containsPair('representative_position', 'Director'));
  });

  testWidgets('business subtype selection cards are fully selectable',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    ProviderEntitySubtype? selected;
    var continued = false;
    await tester.pumpWidget(_localizedApp(
      StatefulBuilder(
        builder: (context, setState) => ProviderTypeStep(
          selected: ProviderCategoryType.company,
          saving: false,
          error: null,
          onSelect: (_) {},
          onContinue: () => continued = true,
          initialDisplayName: '',
          companyPreviewName: '',
          categoryName: 'Transport & Logistics',
          currentType: null,
          entitySubtype: selected,
          onEntitySubtypeSelect: (value) => setState(() => selected = value),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final continueButton = tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'));
    expect(continueButton.onPressed, isNull);

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RadioListTile<ProviderEntitySubtype>).last);
    await tester.pump();

    final selectedContinueButton = tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'));
    expect(selectedContinueButton.onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    expect(continued, isTrue);
  });

  testWidgets('company name is shown as a read-only identity preview',
      (tester) async {
    var explored = false;
    var switched = false;
    await tester.pumpWidget(_localizedApp(
      ProviderTypeStep(
        selected: ProviderCategoryType.company,
        saving: false,
        error: null,
        onSelect: (_) {},
        onContinue: () {},
        onExplore: () => explored = true,
        onSwitch: () => switched = true,
        initialDisplayName: '',
        companyPreviewName: 'Acme Services',
        categoryName: 'Transport & Logistics',
        currentType: ProviderCategoryType.individual,
        entitySubtype: ProviderEntitySubtype.company,
        onEntitySubtypeSelect: (_) {},
      ),
    ));

    expect(find.text('Business / Organization'), findsOneWidget);
    expect(find.text('Acme Services'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Transport & Logistics'), findsOneWidget);
    await tester.tap(
        find.widgetWithText(OutlinedButton, 'Explore Business / Organization'));
    expect(explored, isTrue);
    expect(switched, isFalse);
    await tester.tap(
        find.widgetWithText(FilledButton, 'Switch to Business / Organization'));
    expect(switched, isTrue);
  });

  testWidgets('company details keeps the saved name editable', (tester) async {
    await tester.pumpWidget(_localizedApp(
      CompanyDetailsStep(
        categorySlug: 'transport_logistics',
        serviceCount: 2,
        roleCount: 1,
        initialProfile: const ProviderCompanyProfile(
          categorySlug: 'transport_logistics',
          companyName: 'Acme Services',
        ),
        companyName: 'Acme Services',
        providerRepository: _ProviderRepositoryStub(),
        onDraftChanged: (_) {},
        onSave: ({required profile}) async {},
      ),
    ));

    expect(find.text('Acme Services'), findsOneWidget);
    expect(find.text('Company / business name *'), findsOneWidget);
    final nameField = tester.widget<TextField>(find.byType(TextField).first);
    expect(nameField.controller?.text, 'Acme Services');
    expect(nameField.readOnly, isFalse);
  });

  testWidgets('company preview details are read-only and cannot be saved',
      (tester) async {
    var saved = false;
    await tester.pumpWidget(_localizedApp(
      CompanyDetailsStep(
        categorySlug: 'education_training',
        entitySubtype: ProviderEntitySubtype.organization,
        serviceCount: 1,
        roleCount: 0,
        initialProfile: ProviderCompanyProfile.fromMap({
          'category_slug': 'education_training',
          'entity_subtype': 'organization',
          'company_name': 'Learning Foundation',
        }),
        companyName: 'Learning Foundation',
        providerRepository: _ProviderRepositoryStub(),
        onDraftChanged: (_) {},
        onSave: ({required profile}) async {
          saved = true;
        },
        previewMode: true,
      ),
    ));

    expect(
      tester.widget<TextField>(find.byType(TextField).first).readOnly,
      isTrue,
    );
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    expect(find.text('Review and verify'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(
              FilledButton,
              'Switch identities to save',
            ),
          )
          .onPressed,
      isNull,
    );
    expect(saved, isFalse);
  });

  testWidgets('organization details use organization-specific labels',
      (tester) async {
    await tester.pumpWidget(_localizedApp(
      CompanyDetailsStep(
        categorySlug: 'education_training',
        entitySubtype: ProviderEntitySubtype.organization,
        serviceCount: 1,
        roleCount: 0,
        initialProfile: ProviderCompanyProfile.fromMap({
          'category_slug': 'education_training',
          'entity_subtype': 'organization',
          'company_name': 'Learning Foundation',
          'organization_type': 'Foundation',
        }),
        companyName: 'Learning Foundation',
        providerRepository: _ProviderRepositoryStub(),
        onDraftChanged: (_) {},
        onSave: ({required profile}) async {},
      ),
    ));

    expect(find.text('Organization name *'), findsOneWidget);
    expect(find.text('Organization type'), findsOneWidget);
    expect(find.text('Organization details'), findsOneWidget);
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Organization legitimacy review'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Organization legitimacy review'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Organization registration / institutional legitimacy'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Organization registration / institutional legitimacy'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('provider service card displays organization subtype',
      (tester) async {
    final capability = ProviderCapability(
      id: 'provider-capability-1',
      userId: 'provider-1',
      capabilitySlug: 'education_training',
      capabilityName: 'Training Services',
      categorySlug: 'education_training',
      categoryName: 'Education & Training',
      identityType: 'company',
      verificationLevel: ProviderVerificationLevel.selfDeclared,
      createdAt: DateTime(2026, 12, 13),
    );

    await tester.pumpWidget(_localizedApp(
      GroupedWorkCapabilityCard(
        capabilities: [capability],
        providerType: ProviderCategoryType.company,
        providerEntitySubtype: ProviderEntitySubtype.organization,
        opportunityCount: 0,
        onTap: (_) {},
        onEdit: (_) {},
        onTogglePause: (_, __) {},
        onRemove: (_) {},
      ),
    ));

    expect(find.text('Organization · Education & Training'), findsOneWidget);
  });

  testWidgets(
      'IdentitySwitchConfirmStep matches redesigned layout with transition chips, Kept safe, and What changes',
      (tester) async {
    var confirmed = false;
    var cancelled = false;

    await tester.pumpWidget(_localizedApp(
      IdentitySwitchConfirmStep(
        categoryName: 'Construction & Building',
        from: ProviderCategoryType.individual,
        to: ProviderCategoryType.company,
        pendingOffers: 0,
        onConfirm: () => confirmed = true,
        onCancel: () => cancelled = true,
      ),
    ));

    // Badge and title
    expect(find.text('SWITCHING IN THIS CATEGORY'), findsOneWidget);
    expect(find.text('Switch to Business / Organization?'), findsOneWidget);
    expect(
        find.text(
            'Only Construction & Building changes. Your other categories stay exactly as they are.'),
        findsOneWidget);

    // Visual Transition Chips
    expect(find.text('Individual'), findsOneWidget);
    expect(find.text('Business / Organization'), findsWidgets);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);

    // Kept safe section
    expect(find.text('Kept safe'), findsOneWidget);
    expect(find.text('Your service information. Nothing is deleted.'),
        findsOneWidget);
    expect(find.text('Accepted deals, reviews and history.'), findsOneWidget);
    expect(find.text('Your personal job roles stay active.'), findsOneWidget);
    expect(find.byIcon(Icons.gpp_good_outlined), findsOneWidget);

    // What changes section
    expect(find.text('What changes'), findsOneWidget);
    expect(
        find.text(
            'Your Individual services here become inactive. You can restore them later.'),
        findsOneWidget);
    expect(
        find.text('New offers will use your Business / Organization identity.'),
        findsOneWidget);
    expect(
        find.text(
            'Verification may be asked again. It does not carry over between identities.'),
        findsOneWidget);
    expect(find.byIcon(Icons.sync_rounded), findsOneWidget);

    // Action buttons
    expect(find.widgetWithText(FilledButton, 'Confirm switch'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Cancel'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm switch'));
    expect(confirmed, isTrue);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    expect(cancelled, isTrue);
  });

  testWidgets(
      'IdentitySwitchConfirmStep renders in dark theme without overflow',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: 820,
            child: IdentitySwitchConfirmStep(
              categoryName: 'Construction & Building',
              from: ProviderCategoryType.individual,
              to: ProviderCategoryType.company,
              pendingOffers: 2,
              onConfirm: () {},
              onCancel: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('SWITCHING IN THIS CATEGORY'), findsOneWidget);
    expect(find.text('Kept safe'), findsOneWidget);
    expect(find.text('What changes'), findsOneWidget);
    expect(
        find.text(
            'You have 2 pending offers. They stay as sent; you can withdraw them yourself.'),
        findsOneWidget);
  });

  testWidgets(
      'switch errors are shown and confirmation is disabled while saving',
      (tester) async {
    var confirmCount = 0;
    const error = 'Identity switch failed: service unavailable';

    await tester.pumpWidget(_localizedApp(
      IdentitySwitchConfirmStep(
        categoryName: 'Construction & Building',
        from: ProviderCategoryType.company,
        to: ProviderCategoryType.individual,
        pendingOffers: 0,
        error: error,
        onConfirm: () => confirmCount++,
        onCancel: () {},
      ),
    ));

    expect(find.text(error), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull);

    await tester.pumpWidget(_localizedApp(
      IdentitySwitchConfirmStep(
        categoryName: 'Construction & Building',
        from: ProviderCategoryType.company,
        to: ProviderCategoryType.individual,
        pendingOffers: 0,
        saving: true,
        onConfirm: () => confirmCount++,
        onCancel: () {},
      ),
    ));

    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    await tester.tap(find.byType(FilledButton));
    expect(confirmCount, 0);
  });

  testWidgets('already-active identity error cannot be retried as a switch',
      (tester) async {
    const error =
        'This category is already using that identity. Refresh your services and try again.';

    await tester.pumpWidget(_localizedApp(
      IdentitySwitchConfirmStep(
        categoryName: 'Construction & Building',
        from: ProviderCategoryType.individual,
        to: ProviderCategoryType.company,
        pendingOffers: 0,
        error: error,
        onConfirm: () {},
        onCancel: () {},
      ),
    ));

    expect(find.text(error), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('IdentitySwitchConfirmStep renders in Swahili and Arabic',
      (tester) async {
    for (final locale in [const Locale('sw'), const Locale('ar')]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 820,
              child: IdentitySwitchConfirmStep(
                categoryName: 'Construction & Building',
                from: ProviderCategoryType.individual,
                to: ProviderCategoryType.company,
                pendingOffers: 0,
                onConfirm: () {},
                onCancel: () {},
              ),
            ),
          ),
        ),
      );

      if (locale.languageCode == 'sw') {
        expect(find.text('KUBADILISHA KATIKA KATEGORIA HII'), findsOneWidget);
        expect(find.text('Vilivyolindwa'), findsOneWidget);
        expect(find.text('Kinachobadilika'), findsOneWidget);
        expect(find.text('Biashara / Shirika'), findsWidgets);
        expect(find.text('Mtu binafsi'), findsOneWidget);
      } else {
        expect(find.text('التبديل في هذا القسم'), findsOneWidget);
        expect(find.text('محفوظ بأمان'), findsOneWidget);
        expect(find.text('ما الذي يتغير'), findsOneWidget);
        expect(find.text('شركة / منظمة'), findsWidgets);
        expect(find.text('فرد'), findsOneWidget);
      }
    }
  });

  testWidgets(
      'company details loads and displays an already-uploaded database logo',
      (tester) async {
    final transparentPng = Uint8List.fromList(const [
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
      0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
      0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
      0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
      0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
      0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
      0x42, 0x60, 0x82,
    ]);
    await tester.pumpWidget(_localizedApp(
      CompanyDetailsStep(
        categorySlug: 'transport_logistics',
        serviceCount: 1,
        roleCount: 0,
        initialProfile: const ProviderCompanyProfile(
          categorySlug: 'transport_logistics',
          companyName: 'Acme Services',
        ),
        companyName: 'Acme Services',
        providerRepository: _LogoRepositoryStub(
          savedProfile: const ProviderCompanyProfile(
            categorySlug: 'transport_logistics',
            companyName: 'Acme Services',
            logoPath: 'evidence/u1/transport_logistics/company/logo/logo.png',
          ),
          logoBytes: transparentPng,
        ),
        onDraftChanged: (_) {},
        onSave: ({required profile}) async {},
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.text('Your saved logo · tap to change'), findsOneWidget);
    expect(find.text('Add logo'), findsNothing);
    expect(find.text('Remove'), findsOneWidget);
  });
}

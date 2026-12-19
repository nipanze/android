import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nipanze/core/theme/app_theme.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/pages/add_service_sheet.dart';
import 'package:nipanze/features/provider/presentation/widgets/company_details_step.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_flow_progress.dart';
import 'package:nipanze/features/provider/presentation/widgets/provider_type_sheet.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _TestProviderRepository implements IProviderRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('switch confirmation returns to current setup without switching',
      (tester) async {
    var reviewCount = 0;
    var keepCurrentCount = 0;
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
            onContinue: () => reviewCount++,
            onCancel: () {},
            onKeepCurrent: () => keepCurrentCount++,
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(
      tester.element(find.byType(IdentitySwitchConfirmStep)),
    )!;
    final keepCurrentLabel =
        l10n.providerTypeKeepAndReturn(l10n.providerBusinessOrganization);
    expect(find.text(l10n.providerIdentityReviewTitle), findsOneWidget);
    expect(find.text(keepCurrentLabel), findsOneWidget);

    await tester.tap(find.text(keepCurrentLabel));
    expect(keepCurrentCount, 1);
    expect(reviewCount, 0);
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
    expect(find.text(l10n.providerTypeReviewPrompt), findsOneWidget);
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

      final segments = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(ProviderFlowProgress),
          matching: find.byType(Container),
        ),
      );
      final colors = segments
          .map((segment) => (segment.decoration! as BoxDecoration).color)
          .toList();

      expect(colors, [expectedAccent, expectedAccent, isNot(expectedAccent)]);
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

    expect(find.text('STEP 2 OF 3'), findsOneWidget);
    await tester.tap(find.text('Next: review and verify'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 3 OF 3'), findsOneWidget);
    expect(find.text('Back to details'), findsOneWidget);

    final saveLabel =
        AppLocalizations.of(tester.element(find.byType(CompanyDetailsStep)))!
            .companySave;
    await tester.tap(find.text(saveLabel));
    await tester.pump();
    expect(saveCount, 1);
  });
}

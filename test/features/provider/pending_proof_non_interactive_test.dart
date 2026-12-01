import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/entities/provider_capability.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:nipanze/features/provider/presentation/pages/capability_detail_sheet.dart';
import 'package:nipanze/features/provider/presentation/widgets/capability_badge.dart';
import 'package:nipanze/l10n/app_localizations.dart';

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

ProviderCapability _sampleCapability({
  ProviderCapabilityStatus status = ProviderCapabilityStatus.active,
  String capabilityType = 'service',
  List<Map<String, dynamic>> roleQualificationClaims = const [],
}) {
  return ProviderCapability(
    id: 'cap-1',
    userId: 'user-1',
    capabilitySlug: 'angel_investor_networks',
    capabilityName: 'Angel Investor Networks',
    categorySlug: 'investment_opportunities',
    categoryName: 'Investment Opportunities',
    capabilityType: capabilityType,
    identityType: 'company',
    verificationLevel: ProviderVerificationLevel.selfDeclared,
    verificationPolicy: ProviderVerificationPolicy.requiredProof,
    status: status,
    createdAt: DateTime(2026, 1, 1),
    roleQualificationClaims: roleQualificationClaims,
  );
}

void main() {
  testWidgets(
      'CapabilityBadge is non-interactive when pendingReviewOverride is true',
      (tester) async {
    var tapped = false;
    var addProofTapped = false;

    await tester.pumpWidget(
      _wrapWithApp(
        CapabilityBadge(
          capability: _sampleCapability(),
          pendingReviewOverride: true,
          onTap: () => tapped = true,
          onAddProof: () => addProofTapped = true,
          onEdit: () {},
          onTogglePause: (_) {},
          onRemove: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(find.text('Add proof'), findsNothing);

    await tester.tap(find.text('Angel Investor Networks'));
    await tester.pump();
    expect(tapped, isFalse);
    expect(addProofTapped, isFalse);
  });

  testWidgets(
      'GroupedWorkCapabilityCard shows one Pending review chip for company card with multiple services',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      _wrapWithApp(
        GroupedWorkCapabilityCard(
          capabilities: [
            _sampleCapability(),
            ProviderCapability(
              id: 'cap-2',
              userId: 'user-1',
              capabilitySlug: 'startup_advisory',
              capabilityName: 'Startup Advisory',
              categorySlug: 'investment_opportunities',
              categoryName: 'Investment Opportunities',
              capabilityType: 'service',
              identityType: 'company',
              verificationLevel: ProviderVerificationLevel.selfDeclared,
              verificationPolicy: ProviderVerificationPolicy.requiredProof,
              status: ProviderCapabilityStatus.active,
              createdAt: DateTime(2026, 1, 1),
            ),
          ],
          providerType: ProviderCategoryType.company,
          pendingReviewOverride: true,
          opportunityCount: 0,
          onTap: (_) => tapped = true,
          onEdit: (_) {},
          onTogglePause: (_, __) {},
          onRemove: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(find.text('Pending review'), findsOneWidget);

    await tester.tap(find.text('Angel Investor Networks'));
    await tester.pump();
    expect(tapped, isFalse);
  });

  testWidgets(
      'CapabilityDetailSheet hides edit and withdraw actions for pending_review claim',
      (tester) async {
    final capability = _sampleCapability(
      capabilityType: 'work',
      roleQualificationClaims: [
        {
          'role_slug': 'it_technician',
          'qualification_slug': 'comptia_a_plus',
          'qualification_name': 'CompTIA A+',
          'status': 'pending_review',
          'has_evidence': true,
          'is_evidence': true,
        },
      ],
    );

    await tester.pumpWidget(
      _wrapWithApp(
        CapabilityDetailSheet(
          capability: capability,
          onEdit: () {},
          onTogglePause: (_) {},
          onRemove: () {},
          onAddRoleProof: (_, __) {},
          onRemoveRoleProof: (_, __) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CompTIA A+'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);
    expect(find.text('Replace'), findsNothing);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
  });
}

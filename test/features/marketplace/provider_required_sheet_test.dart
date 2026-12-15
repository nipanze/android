// test/features/marketplace/provider_required_sheet_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/marketplace/presentation/widgets/provider_required_sheet.dart';
import 'package:nipanze/l10n/app_localizations.dart';

void main() {
  testWidgets('ProviderRequiredSheet renders title, pricing, and action button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => showProviderRequiredSheet(context),
                child: const Text('Open Sheet'),
              );
            },
          ),
        ),
      ),
    );

    // Open the sheet
    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    // Verify Provider Required Sheet content
    expect(find.text('Provider plan required'), findsOneWidget);
    expect(find.text('UGX 19,900'), findsOneWidget);
    expect(find.text('Subscribe to Provider'), findsOneWidget);
    expect(find.text('Not now'), findsNothing);
    expect(
      find.text('Everything in Free'),
      findsOneWidget,
    );
    expect(
      find.text('Make offers with full terms (rate, fee, schedule)'),
      findsOneWidget,
    );
  });
}

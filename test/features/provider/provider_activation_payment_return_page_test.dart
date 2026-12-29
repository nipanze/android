import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/features/provider/presentation/pages/provider_activation_payment_return_page.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _PaymentReturnRepository implements IProviderRepository {
  _PaymentReturnRepository(this.result);

  final Map<String, dynamic> result;
  String? verifiedReference;

  @override
  Future<Map<String, dynamic>> verifyCategoryActivationPayment({
    required String paymentReference,
  }) async {
    verifiedReference = paymentReference;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  testWidgets('payment return verifies reference before showing activation',
      (tester) async {
    final repository = _PaymentReturnRepository({
      'verified': true,
      'status': 'confirmed',
    });
    await tester.pumpWidget(
      _wrap(
        ProviderActivationPaymentReturnPage(
          paymentReference: 'NIPA-CAT-TEST-0001',
          providerRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.verifiedReference, 'NIPA-CAT-TEST-0001');
    expect(find.text('Category Successfully Activated!'), findsOneWidget);
    expect(find.text('Return to Provider Services'), findsOneWidget);
  });

  testWidgets('pending payment return does not show activation success',
      (tester) async {
    final repository = _PaymentReturnRepository({
      'verified': false,
      'status': 'pending',
    });
    await tester.pumpWidget(
      _wrap(
        ProviderActivationPaymentReturnPage(
          paymentReference: 'NIPA-CAT-TEST-0002',
          providerRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Payment pending confirmation'), findsWidgets);
    expect(find.text('Category Successfully Activated!'), findsNothing);
    expect(find.text('Check payment status'), findsOneWidget);
  });

  testWidgets('failed payment return never shows activation success',
      (tester) async {
    final repository = _PaymentReturnRepository({
      'verified': false,
      'status': 'cancelled',
    });
    await tester.pumpWidget(
      _wrap(
        ProviderActivationPaymentReturnPage(
          paymentReference: 'NIPA-CAT-TEST-0003',
          providerRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Category Successfully Activated!'), findsNothing);
    expect(
      find.text(
        'Payment failed or cancelled. Your verification remains approved — you can retry payment anytime.',
      ),
      findsOneWidget,
    );
    expect(find.text('Check payment status'), findsNothing);
    expect(find.text('Return to Provider Services'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/core/constants/country_constants.dart';
import 'package:nipanze/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nipanze/features/pricing/presentation/widgets/mobile_money_checkout_sheet.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _UnauthBloc extends Cubit<AuthState> implements AuthBloc {
  _UnauthBloc() : super(AuthUnauthenticated());

  @override
  void add(AuthEvent event) {}

  @override
  void onEvent(AuthEvent event) {}

  @override
  void onTransition(Transition<AuthEvent, AuthState> transition) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrap(Widget child) {
  return BlocProvider<AuthBloc>(
    create: (_) => _UnauthBloc(),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  final ug = CountryConstants.byCode('UG')!;

  Future<void> startPayment(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).first, '779596001');
    await tester.pump();
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('shows Waiting for PIN when PesaJet returns pending',
      (tester) async {
    await tester.pumpWidget(_wrap(MobileMoneyCheckoutSheet(
      plan: 'Financial Services',
      priceFormatted: 'UGX 20,000',
      country: ug,
      currencyCode: 'UGX',
      product: 'category_activation',
      onInitializePayment: ({
        required reference,
        required provider,
        required phoneNumber,
      }) async =>
          {'status': 'pending', 'reference': 'REF-1'},
      onVerifyPayment: (_) async => {'verified': false, 'status': 'pending'},
    )));
    await startPayment(tester);
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Waiting for PIN'), findsOneWidget);
    expect(find.text('Check payment status'), findsOneWidget);
    expect(find.text('Try Again'), findsNothing);
  });

  testWidgets('shows Failed with plain reason when PesaJet confirms FAILED',
      (tester) async {
    await tester.pumpWidget(_wrap(MobileMoneyCheckoutSheet(
      plan: 'Financial Services',
      priceFormatted: 'UGX 20,000',
      country: ug,
      currencyCode: 'UGX',
      product: 'category_activation',
      onInitializePayment: ({
        required reference,
        required provider,
        required phoneNumber,
      }) async =>
          {'status': 'pending', 'reference': 'REF-2'},
      onVerifyPayment: (_) async => {
        'verified': false,
        'status': 'failed',
        'failureReason':
            'Your mobile money wallet does not have enough funds.',
      },
    )));
    await startPayment(tester);
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Failed'), findsOneWidget);
    expect(
      find.text('Your mobile money wallet does not have enough funds.'),
      findsOneWidget,
    );
    expect(find.text('Try Again'), findsOneWidget);
  });

  testWidgets('shows Cancelled or Timed out on terminal statuses',
      (tester) async {
    await tester.pumpWidget(_wrap(MobileMoneyCheckoutSheet(
      plan: 'Financial Services',
      priceFormatted: 'UGX 20,000',
      country: ug,
      currencyCode: 'UGX',
      product: 'category_activation',
      onInitializePayment: ({
        required reference,
        required provider,
        required phoneNumber,
      }) async =>
          {'status': 'pending', 'reference': 'REF-3'},
      onVerifyPayment: (_) async => {'verified': false, 'status': 'expired'},
    )));
    await startPayment(tester);
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Timed out'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
  });

  testWidgets(
      'shows Unable to confirm with Check status and no Try Again on verify error',
      (tester) async {
    await tester.pumpWidget(_wrap(MobileMoneyCheckoutSheet(
      plan: 'Financial Services',
      priceFormatted: 'UGX 20,000',
      country: ug,
      currencyCode: 'UGX',
      product: 'category_activation',
      onInitializePayment: ({
        required reference,
        required provider,
        required phoneNumber,
      }) async =>
          {'status': 'pending', 'reference': 'REF-4'},
      onVerifyPayment: (_) async => throw Exception('HTTP 500 internal error'),
    )));
    await startPayment(tester);
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Unable to confirm'), findsOneWidget);
    expect(find.text('Check payment status'), findsOneWidget);
    expect(find.text('Try Again'), findsNothing);
    expect(find.text('Waiting for PIN'), findsNothing);
    expect(find.textContaining('HTTP 500'), findsNothing);
  });

  testWidgets('shows Paid and activated when verified true', (tester) async {
    await tester.pumpWidget(_wrap(MobileMoneyCheckoutSheet(
      plan: 'Financial Services',
      priceFormatted: 'UGX 20,000',
      country: ug,
      currencyCode: 'UGX',
      product: 'category_activation',
      onInitializePayment: ({
        required reference,
        required provider,
        required phoneNumber,
      }) async =>
          {'status': 'pending', 'reference': 'REF-5'},
      onVerifyPayment: (_) async => {'verified': true, 'status': 'confirmed'},
    )));
    await startPayment(tester);
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Paid and activated'), findsOneWidget);
    expect(find.text('Payment confirmed'), findsOneWidget);
    expect(find.textContaining('Supabase'), findsNothing);
  });
}

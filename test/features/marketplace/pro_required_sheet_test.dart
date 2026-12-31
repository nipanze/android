import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/di/injection.dart';
import 'package:nipanze/features/marketplace/presentation/widgets/pro_required_sheet.dart';
import 'package:nipanze/features/pricing/data/subscription_price_repository.dart';
import 'package:nipanze/l10n/app_localizations.dart';

class _MockSubscriptionPriceRepository extends Mock
    implements SubscriptionPriceRepository {}

const _prices = SubscriptionPriceData(
  countryCode: 'UG',
  currencyCode: 'UGX',
  providerAmount: 1,
  proAmount: 123456,
  providerMinorUnits: 1,
  proMinorUnits: 123456,
  providerEnabled: true,
  proEnabled: true,
  dailyProviderAmount: 1,
  weeklyProviderAmount: 2,
  monthlyProviderAmount: 3,
  dailyProviderEnabled: true,
  weeklyProviderEnabled: true,
  monthlyProviderEnabled: true,
);

void main() {
  late _MockSubscriptionPriceRepository pricesRepository;

  setUp(() async {
    await getIt.reset();
    pricesRepository = _MockSubscriptionPriceRepository();
    getIt.registerSingleton<SubscriptionPriceRepository>(pricesRepository);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> openSheet(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showProRequiredSheet(context),
            child: const Text('Open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the Pro price returned by the backend', (tester) async {
    when(() => pricesRepository.getPricesForCountry('UG', forceRefresh: true))
        .thenAnswer((_) async => _prices);

    await openSheet(tester);

    expect(
      find.text('UGX 123,456 / month', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('49,900'), findsNothing);
  });

  testWidgets('does not show a price when the backend disables Pro',
      (tester) async {
    when(() => pricesRepository.getPricesForCountry('UG', forceRefresh: true))
        .thenAnswer(
      (_) async => SubscriptionPriceData.unavailable('UG'),
    );

    await openSheet(tester);

    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.textContaining('49,900'), findsNothing);
  });
}

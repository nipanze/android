import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nipanze/core/di/injection.dart';
import 'package:nipanze/core/router/app_router.dart';
import 'package:nipanze/core/theme/app_theme.dart';
import 'package:nipanze/features/auth/data/auth_repository.dart';
import 'package:nipanze/features/auth/domain/models/nipanze_user.dart';
import 'package:nipanze/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nipanze/features/needs/data/need_draft_store.dart';
import 'package:nipanze/features/needs/data/needs_repository.dart';
import 'package:nipanze/features/needs/domain/models/need_category.dart';
import 'package:nipanze/features/needs/presentation/pages/posting_system_page.dart';
import 'package:nipanze/features/provider/domain/repositories/provider_repository_interface.dart';
import 'package:nipanze/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockNeedsRepository extends Mock implements NeedsRepository {}

class MockProviderRepository extends Mock implements IProviderRepository {}

void main() {
  late MockAuthRepository authRepository;
  late MockNeedsRepository needsRepository;
  late MockProviderRepository providerRepository;
  late AuthBloc authBloc;
  late List<String> navigatedRoutes;

  const testUser = NipanzeUser(
    id: 'user-1',
    email: 'test@example.com',
    country: 'UG',
    incomeCurrency: 'UGX',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('need_request_drafts_${testUser.id}');
    await getIt.reset();
    navigatedRoutes = [];

    authRepository = MockAuthRepository();
    needsRepository = MockNeedsRepository();
    providerRepository = MockProviderRepository();

    when(() => authRepository.authStateChanges)
        .thenAnswer((_) => const Stream.empty());
    when(() => authRepository.currentUser).thenReturn(null);
    when(() => authRepository.isEmailVerified).thenReturn(true);

    when(() => needsRepository.getCategories())
        .thenAnswer((_) async => NeedCategory.defaultCategories);
    when(() => providerRepository.capabilityProfilesEnabled())
        .thenAnswer((_) async => false);

    getIt.registerSingleton<NeedsRepository>(needsRepository);
    getIt.registerSingleton<IProviderRepository>(providerRepository);

    authBloc = AuthBloc(authRepository)
      ..emit(const AuthAuthenticated(user: testUser));
  });

  tearDown(() async {
    await authBloc.close();
    await getIt.reset();
  });

  Widget buildApp({
    String? draftId,
    ThemeMode themeMode = ThemeMode.light,
  }) {
    final router = GoRouter(
      initialLocation: AppRoutes.needsCreate,
      routes: [
        GoRoute(
          path: AppRoutes.needsCreate,
          builder: (context, state) => PostingSystemPage(
            draftId: draftId ?? state.uri.queryParameters['draft'],
          ),
        ),
        GoRoute(
          path: AppRoutes.needsCreateFull,
          builder: (context, state) {
            navigatedRoutes.add(state.uri.toString());
            return Scaffold(
              body: Text('FullForm:${state.uri}'),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.listingCreate,
          builder: (context, state) {
            navigatedRoutes.add(state.uri.toString());
            return const Scaffold(body: Text('ListingCreate'));
          },
        ),
        GoRoute(
          path: AppRoutes.forexCreate,
          builder: (context, state) {
            navigatedRoutes.add(state.uri.toString());
            return const Scaffold(body: Text('ForexCreate'));
          },
        ),
        GoRoute(
          path: AppRoutes.marketplace,
          builder: (context, state) {
            navigatedRoutes.add(state.uri.toString());
            return const Scaffold(body: Text('Marketplace'));
          },
        ),
        GoRoute(
          path: '/marketplace/needs/:id',
          builder: (context, state) {
            navigatedRoutes.add(state.uri.toString());
            return Scaffold(
              body: Text('NeedDetail:${state.pathParameters['id']}'),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.accountServices,
          builder: (context, state) {
            navigatedRoutes.add(state.uri.toString());
            return const Scaffold(body: Text('AccountServices'));
          },
        ),
      ],
    );

    return BlocProvider<AuthBloc>.value(
      value: authBloc,
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  group('PostingSystemPage picker & theme', () {
    testWidgets(
        'renders picker header, search, popular prompts, and fallback card in light and dark mode',
        (tester) async {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(buildApp(themeMode: mode));
        await tester.pumpAndSettle();

        expect(find.text('What do you need?'), findsOneWidget);
        expect(
          find.text("Pick one and we'll open the right form."),
          findsOneWidget,
        );
        expect(find.text('POPULAR'), findsOneWidget);
        expect(find.text('Driving permit'), findsOneWidget);
        expect(find.text('Loan'), findsOneWidget);
        expect(find.text('Currency'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Something else'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Something else'), findsOneWidget);
        expect(
          find.text('More categories, or describe it yourself'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('PostingSystemPage search & navigation', () {
    testWidgets('filters prompts and presets on search and clears search',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'pest');
      await tester.pumpAndSettle();

      expect(find.text('RESULTS'), findsOneWidget);
      expect(find.text('POPULAR'), findsNothing);
      expect(find.textContaining('Pest'), findsWidgets);

      await tester.enterText(
          find.byType(TextField).first, 'nonexistent_xyz_query');
      await tester.pumpAndSettle();

      expect(
        find.text('No matching requests. Try another search.'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      expect(find.text('POPULAR'), findsOneWidget);
    });

    testWidgets(
        'navigates to full form with category and preset when tapping a search preset',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Accounting');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Accounting').last);
      await tester.pumpAndSettle();

      expect(navigatedRoutes, isNotEmpty);
      expect(
        navigatedRoutes.last,
        '/needs/create/full?category=business_professional_services&preset=Accounting',
      );
    });

    testWidgets('navigates to Loan, Currency, Visa, and Something else routes',
        (tester) async {
      Future<void> resetToPicker() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(buildApp());
        await tester.pumpAndSettle();
        navigatedRoutes.clear();
      }

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Loan'));
      await tester.pumpAndSettle();
      expect(navigatedRoutes.last, AppRoutes.listingCreate);

      await resetToPicker();
      await tester.tap(find.text('Currency'));
      await tester.pumpAndSettle();
      expect(navigatedRoutes.last, AppRoutes.forexCreate);

      await resetToPicker();
      await tester.scrollUntilVisible(
        find.text('Visa'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Visa'));
      await tester.pumpAndSettle();
      expect(
        navigatedRoutes.last,
        '/needs/create/full?category=travel_international',
      );

      await resetToPicker();
      await tester.scrollUntilVisible(
        find.text('Something else'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Something else'));
      await tester.pumpAndSettle();
      expect(navigatedRoutes.last, AppRoutes.needsCreateFull);
    });
  });

  group('PostingSystemPage Driving permit flow', () {
    testWidgets(
        'validates form fields, supports Other location, and submits request',
        (tester) async {
      when(
        () => needsRepository.createRequest(
          title: any(named: 'title'),
          specification: any(named: 'specification'),
          categorySlug: any(named: 'categorySlug'),
          categoryName: any(named: 'categoryName'),
          details: any(named: 'details'),
          budget: any(named: 'budget'),
          currency: any(named: 'currency'),
          location: any(named: 'location'),
          urgency: any(named: 'urgency'),
          country: any(named: 'country'),
        ),
      ).thenAnswer((_) async => 'req-123');

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Driving permit'));
      await tester.pumpAndSettle();

      expect(find.text('Post a request'), findsOneWidget);
      expect(find.text('Budget (UGX)'), findsOneWidget);

      final nextButtonFinder =
          find.widgetWithText(FilledButton, 'Next: who can see it');
      expect(
        tester.widget<FilledButton>(nextButtonFinder).onPressed,
        isNull,
      );

      await tester.tap(find.text('New licence'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(nextButtonFinder).onPressed,
        isNull,
      );

      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      final customLocationField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'Town or area',
      );
      await tester.scrollUntilVisible(
        customLocationField,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(customLocationField, findsOneWidget);
      await tester.enterText(customLocationField, 'Entebbe');

      await tester.scrollUntilVisible(
        find.text('Urgent'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Urgent'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(nextButtonFinder).onPressed,
        isNull,
      );

      final budgetField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'e.g. 15,000',
      );
      await tester.scrollUntilVisible(
        budgetField,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(budgetField, '150000');
      await tester.pumpAndSettle();

      expect(
        tester.widget<FilledButton>(nextButtonFinder).onPressed,
        isNotNull,
      );

      await tester.tap(nextButtonFinder);
      await tester.pumpAndSettle();

      expect(find.text('Who can see it?'), findsOneWidget);
      expect(find.text('Matching people'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Post request'));
      await tester.pumpAndSettle();

      verify(
        () => needsRepository.createRequest(
          title: 'Driving permit: New licence',
          specification: 'I need help with a driving licence or permit.',
          categorySlug: 'business_professional_services',
          categoryName: any(named: 'categoryName'),
          details: {
            'service_type': 'Driving School & Driver Training',
            'permit_request_type': 'New licence',
            'requested_location': 'Other',
            'audience': 'matching_people',
            'posting_prompt': 'driving_permit',
          },
          budget: 150000,
          currency: 'UGX',
          location: 'Entebbe',
          urgency: 'Urgent',
          country: 'UG',
        ),
      ).called(1);

      expect(find.text('Your request is live'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'View my request'));
      await tester.pumpAndSettle();
      expect(navigatedRoutes.last, '/marketplace/needs/req-123');
    });

    testWidgets('shows error snackbar if createRequest fails', (tester) async {
      when(
        () => needsRepository.createRequest(
          title: any(named: 'title'),
          specification: any(named: 'specification'),
          categorySlug: any(named: 'categorySlug'),
          categoryName: any(named: 'categoryName'),
          details: any(named: 'details'),
          budget: any(named: 'budget'),
          currency: any(named: 'currency'),
          location: any(named: 'location'),
          urgency: any(named: 'urgency'),
          country: any(named: 'country'),
        ),
      ).thenThrow(Exception('network error'));

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Driving permit'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Renew'));
      await tester.scrollUntilVisible(
        find.text('This week'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('This week'));
      final budgetField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'e.g. 15,000',
      );
      await tester.scrollUntilVisible(
        budgetField,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(budgetField, '50000');
      await tester.pumpAndSettle();

      await tester
          .tap(find.widgetWithText(FilledButton, 'Next: who can see it'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Post request'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Could not post request:'), findsOneWidget);
      expect(find.text('Who can see it?'), findsOneWidget);
    });
  });

  group('PostingSystemPage drafts', () {
    testWidgets('displays saved drafts and deletes a draft after confirmation',
        (tester) async {
      await NeedDraftStore.save(
        testUser.id,
        {
          'kind': 'driving_permit',
          'title': 'Driving permit: Renew',
          'category_slug': 'business_professional_services',
          'location': 'Kampala',
        },
        id: 'draft-1',
      );

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('YOUR DRAFTS'), findsOneWidget);
      expect(find.text('Driving permit: Renew'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete draft'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this draft?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Driving permit: Renew'), findsNothing);
      final remaining = await NeedDraftStore.load(testUser.id);
      expect(remaining, isEmpty);
    });

    testWidgets('loads driving_permit draftId directly into step 1',
        (tester) async {
      await NeedDraftStore.save(
        testUser.id,
        {
          'kind': 'driving_permit',
          'title': 'Driving permit: Upgrade class',
          'category_slug': 'business_professional_services',
          'need': 'Upgrade class',
          'where': 'Kampala',
          'when': 'Flexible',
          'budget': '200000',
          'details': 'Class B to C',
        },
        id: 'draft-permit',
      );

      await tester.pumpWidget(buildApp(draftId: 'draft-permit'));
      await tester.pumpAndSettle();

      expect(find.text('Post a request'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('200000'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('200000'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Class B to C'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Class B to C'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Next: who can see it'),
            )
            .onPressed,
        isNotNull,
      );
    });
  });
}

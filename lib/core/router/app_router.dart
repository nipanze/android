import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_route_observers.dart';
import '../di/injection.dart';
import '../../features/account/presentation/pages/account_page.dart';
import '../../features/account/presentation/pages/blocked_users_page.dart';
import '../../features/account/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/discovery/presentation/pages/saved_plans_page.dart';
import '../../features/forex/presentation/pages/forex_create_page.dart';
import '../../features/forex/presentation/pages/forex_detail_page.dart';
import '../../features/forex/presentation/pages/my_forex_requests_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/kyc/presentation/pages/kyc_page.dart';
import '../../features/listings/presentation/pages/listing_create_page.dart';
import '../../features/listings/presentation/pages/my_listings_page.dart';
import '../../features/loan_products/presentation/pages/loan_products_page.dart';
import '../../features/marketplace/domain/models/marketplace_item.dart';
import '../../features/marketplace/presentation/pages/agreement_review_page.dart';
import '../../features/marketplace/presentation/pages/contact_details_page.dart';
import '../../features/marketplace/presentation/pages/loan_detail_page.dart';
import '../../features/marketplace/presentation/pages/marketplace_page.dart';
import '../../features/marketplace/presentation/pages/needs_detail_page.dart';
import '../../features/marketplace/presentation/pages/proposed_deal_page.dart';
import '../../features/needs/domain/models/need_category.dart';
import '../../features/needs/presentation/pages/needs_create_page.dart';
import '../../features/needs/presentation/pages/posting_system_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/positions/presentation/pages/positions_page.dart';
import '../../features/pricing/presentation/pages/pricing_page.dart';
import '../../features/provider/presentation/pages/provider_services_page.dart';
import '../../features/provider/presentation/pages/provider_registration_confirmation_page.dart';
import '../../features/provider/domain/repositories/provider_repository_interface.dart';
import '../../features/referrals/presentation/pages/referrals_page.dart';
import '../../features/watchlist/presentation/pages/watchlist_page.dart';
import '../../shared/widgets/main_scaffold.dart';

// Deleted: import '../../features/contracts/presentation/pages/contract_detail_page.dart';

class AppRoutes {
  static const String welcome = '/auth/welcome';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyEmail = '/auth/verify-email';
  static const String resetPassword = '/auth/reset-password';

  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String marketplace = '/marketplace';
  static const String marketplaceDetail = '/marketplace/:requestId';
  static const String agreement = '/marketplace/agreement/:agreementId';
  static const String proposedDeal = '/marketplace/proposed-deal/:agreementId';
  static const String contactDetails =
      '/marketplace/contact-details/:agreementId';
  static const String dealUnlock = '/marketplace/deal-unlock/:agreementId';
  static const String watchlist = '/watchlist';
  static const String activity = '/activity';
  static const String positions = '/positions';
  static const String myListings = '/listings/my-listings';
  static const String listingCreate =
      '/listings/create'; // ← top-level, not nested
  static const String loanProducts = '/provider/loan-products';
  static const String loanProductCreate = '/provider/loan-products/new';
  static const String loanProductEdit =
      '/provider/loan-products/:productId/edit';
  static const String forexCreate = '/forex/create';
  static const String needsCreate = '/needs/create';
  static const String needsCreateFull = '/needs/create/full';
  static const String forexDetail = '/forex/:requestId';
  static const String myForexRequests = '/forex/my-forex';
  static const String notifications = '/notifications';
  static const String kyc = '/kyc';
  static const String profile = '/profile';
  static const String account = '/account';
  static const String accountServices = '/account/services';
  static const String categoryActivation =
      '/account/services/category-activation';
  static const String accountPlans = '/account/plans';
  static const String blockedUsers = '/account/blocked-users';
  static const String pricing = '/pricing';
  static const String referrals = '/referrals';
}

class AppRouter {
  AppRouter({required this.authBloc});

  final AuthBloc authBloc;
  final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>();

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    redirect: _redirect,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, __) => AppRoutes.home,
      ),
      // ── Auth routes (no shell) ──────────────────────────────────────
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        pageBuilder: (_, state) => _fade(state, const WelcomePage()),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (_, state) => _fade(state, const LoginPage()),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        pageBuilder: (_, state) => _fade(state, const RegisterPage()),
      ),
      GoRoute(
        path: '/r/:referralCode',
        name: 'referralRegister',
        pageBuilder: (_, state) => _fade(
          state,
          RegisterPage(referralCode: state.pathParameters['referralCode']),
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        name: 'verifyEmail',
        pageBuilder: (_, state) => _fade(state, const VerifyEmailPage()),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: 'resetPassword',
        pageBuilder: (_, state) => _fade(state, const ResetPasswordPage()),
      ),

      // ── Shell routes (bottom nav) ───────────────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        observers: [appShellRouteObserver],
        builder: (context, state, child) => MainScaffold(
          shellNavigatorKey: _shellNavigatorKey,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            pageBuilder: (_, state) => _fade(state, const HomePage()),
          ),
          GoRoute(
            path: AppRoutes.dashboard,
            name: 'dashboard',
            redirect: (_, __) => AppRoutes.home,
          ),
          GoRoute(
            path: AppRoutes.marketplace,
            name: 'marketplace',
            pageBuilder: (context, state) {
              final initialModule =
                  switch (state.uri.queryParameters['module']) {
                'loan' => MarketplaceModule.loan,
                'forex' => MarketplaceModule.forex,
                'needs' => MarketplaceModule.needs,
                _ => null,
              };
              final interests = (state.uri.queryParameters['interests'] ?? '')
                  .split(',')
                  .map((slug) => slug.trim())
                  .where((slug) => slug.isNotEmpty)
                  .toSet();
              final browseCategory =
                  state.uri.queryParameters['browse_category'];
              return _fade(
                state,
                MarketplacePage(
                  initialModule: initialModule,
                  interestCategorySlugs: interests,
                  temporaryCategorySlugs:
                      browseCategory == null ? const {} : {browseCategory},
                  temporaryTabLabel: browseCategory == null
                      ? null
                      : NeedCategory.findBySlug(browseCategory).localizedName(
                          Localizations.localeOf(context).languageCode,
                        ),
                ),
              );
            },
            routes: [
              GoRoute(
                path: ':requestId',
                name: 'marketplaceDetail',
                pageBuilder: (_, state) => _slide(
                  state,
                  LoanDetailPage(
                    requestId: state.pathParameters['requestId']!,
                  ),
                ),
              ),
              GoRoute(
                path: 'needs/:requestId',
                name: 'needsDetail',
                pageBuilder: (_, state) => _slide(
                  state,
                  NeedsDetailPage(
                    requestId: state.pathParameters['requestId']!,
                    isInterestRecommendation:
                        state.uri.queryParameters['interestMatch'] == 'true',
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.watchlist,
            name: 'watchlist',
            pageBuilder: (_, state) => _fade(state, const WatchlistPage()),
          ),
          // ── Request creation routes (bottom nav visible) ──────────
          GoRoute(
            path: AppRoutes.listingCreate,
            name: 'listingCreate',
            pageBuilder: (_, state) => _fade(
              state,
              ListingCreatePage(draftId: state.uri.queryParameters['draft']),
            ),
          ),
          GoRoute(
            path: AppRoutes.forexCreate,
            name: 'forexCreate',
            pageBuilder: (_, state) => _fade(
              state,
              ForexCreatePage(draftId: state.uri.queryParameters['draft']),
            ),
          ),
          GoRoute(
            path: AppRoutes.needsCreate,
            name: 'needsCreate',
            pageBuilder: (_, state) => _fade(
              state,
              PostingSystemPage(draftId: state.uri.queryParameters['draft']),
            ),
          ),
          GoRoute(
            path: AppRoutes.needsCreateFull,
            name: 'needsCreateFull',
            pageBuilder: (_, state) => _fade(
              state,
              NeedsCreatePage(
                initialCategorySlug: state.uri.queryParameters['category'],
                initialPresetLabel: state.uri.queryParameters['preset'],
                draftId: state.uri.queryParameters['draft'],
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.forexDetail,
            name: 'forexDetail',
            pageBuilder: (_, state) => _slide(
              state,
              ForexDetailPage(requestId: state.pathParameters['requestId']!),
            ),
          ),
          // ── My listings — accessible via profile/account, not the tab ──
          GoRoute(
            path: AppRoutes.myListings,
            name: 'myListings',
            pageBuilder: (_, state) => _fade(state, const MyListingsPage()),
          ),
          GoRoute(
            path: AppRoutes.loanProducts,
            name: 'loanProducts',
            pageBuilder: (_, state) => _fade(state, const LoanProductsPage()),
          ),
          GoRoute(
            path: AppRoutes.loanProductCreate,
            name: 'loanProductCreate',
            pageBuilder: (_, state) =>
                _fade(state, const LoanProductFormPage()),
          ),
          GoRoute(
            path: AppRoutes.loanProductEdit,
            name: 'loanProductEdit',
            pageBuilder: (_, state) => _fade(
              state,
              LoanProductFormPage(
                productId: state.pathParameters['productId'],
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.positions,
            name: 'positions',
            pageBuilder: (_, state) => _fade(state, const PositionsPage()),
          ),
          GoRoute(
            path: AppRoutes.activity,
            name: 'activity',
            redirect: (_, __) => AppRoutes.positions,
          ),
          GoRoute(
            path: AppRoutes.account,
            name: 'account',
            pageBuilder: (_, state) => _fade(state, const AccountPage()),
          ),
        ],
      ),

      // ── Non-shell authenticated routes ─────────────────────────────
      GoRoute(
        path: AppRoutes.myForexRequests,
        name: 'myForexRequests',
        pageBuilder: (_, state) => _slide(state, const MyForexRequestsPage()),
      ),
      GoRoute(
        path: AppRoutes.agreement,
        name: 'agreement',
        pageBuilder: (_, state) => _slide(
          state,
          AgreementReviewPage(
            agreementId: state.pathParameters['agreementId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.proposedDeal,
        name: 'proposedDeal',
        pageBuilder: (_, state) => _slide(
          state,
          ProposedDealPage(
            agreementId: state.pathParameters['agreementId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.contactDetails,
        name: 'contactDetails',
        pageBuilder: (_, state) => _slide(
          state,
          ContactDetailsPage(
            agreementId: state.pathParameters['agreementId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.dealUnlock,
        name: 'dealUnlock',
        redirect: (context, state) =>
            '/marketplace/contact-details/${state.pathParameters['agreementId']}',
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        pageBuilder: (_, state) => _slide(state, const NotificationsPage()),
      ),
      GoRoute(
        path: AppRoutes.kyc,
        name: 'kyc',
        redirect: (_, __) => AppRoutes.profile,
        pageBuilder: (_, state) => _slide(state, const KycPage()),
      ),
      GoRoute(
        path: AppRoutes.accountServices,
        name: 'accountServices',
        pageBuilder: (_, state) => _slide(
          state,
          ProviderServicesPage(
            openAddServiceOnLoad:
                (state.extra as Map?)?['openAddService'] == true,
            serviceOnlyForOffer:
                (state.extra as Map?)?['serviceOnlyForOffer'] == true,
            preselectedCategorySlug: state.uri.queryParameters['category'],
            requiredCapabilitySlug: state.uri.queryParameters['capability'],
            originRequestId: state.uri.queryParameters['requestId'],
            intendedAction: state.uri.queryParameters['intendedAction'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.categoryActivation,
        name: 'categoryActivation',
        pageBuilder: (_, state) {
          final extra = state.extra is Map
              ? (state.extra as Map).cast<String, dynamic>()
              : const <String, dynamic>{};
          return _slide(
            state,
            ProviderRegistrationConfirmationPage(
              repository: getIt<IProviderRepository>(),
              categorySlug: extra['categorySlug']?.toString() ?? '',
              identityType:
                  extra['identityType']?.toString() ?? 'individual',
              categoryName: extra['categoryName']?.toString(),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.accountPlans,
        name: 'accountPlans',
        pageBuilder: (_, state) => _slide(state, const SavedPlansPage()),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        pageBuilder: (_, state) =>
            _slide(state, ProfilePage()), // ignore: prefer_const_constructors
      ),
      GoRoute(
        path: AppRoutes.blockedUsers,
        name: 'blockedUsers',
        pageBuilder: (_, state) => _slide(state, const BlockedUsersPage()),
      ),
      GoRoute(
        path: AppRoutes.pricing,
        name: 'pricing',
        pageBuilder: (_, state) => _slide(state, const PricingPage()),
      ),
      GoRoute(
        path: AppRoutes.referrals,
        name: 'referrals',
        pageBuilder: (_, state) => _slide(state, const ReferralsPage()),
      ),
    ],
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    final authState = authBloc.state;
    final onAuth = state.matchedLocation.startsWith('/auth');
    final onReferralSignup = state.matchedLocation.startsWith('/r/');

    if (authState is AuthLoading) return null;

    if (authState is AuthUnauthenticated) {
      return onAuth || onReferralSignup ? null : AppRoutes.welcome;
    }

    if (authState is AuthAuthenticated) {
      if (onAuth || onReferralSignup) return AppRoutes.home;
      if (authState.needsEmailVerification) return AppRoutes.verifyEmail;
    }

    return null;
  }

  static CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: ValueKey('fade-${state.uri}'),
      child: child,
      transitionsBuilder: (_, animation, __, widget) =>
          FadeTransition(opacity: animation, child: widget),
    );
  }

  static CustomTransitionPage<void> _slide(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: ValueKey('slide-${state.uri}'),
      child: child,
      transitionsBuilder: (_, animation, __, widget) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: widget,
      ),
    );
  }
}

// Makes GoRouter listen to BLoC stream for redirects
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// lib/features/marketplace/presentation/pages/loan_detail_page.dart
// ignore_for_file: unused_import, unused_element, unused_element_parameter

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/safety_toolkit_sheet.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../settings/data/system_settings_repository.dart';
import '../../../loan_products/data/loan_product_repository.dart';
import '../../data/marketplace_repository.dart';
import '../../domain/models/loan_listing.dart';
import '../../domain/models/marketplace_item.dart';
import '../widgets/provider_required_sheet.dart';
import '../widgets/loan_detail/make_offer_sheet.dart';
import '../widgets/loan_detail/offer_card.dart';
import '../widgets/pro_required_sheet.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';

class LoanDetailPage extends StatefulWidget {
  const LoanDetailPage({super.key, required this.requestId});
  final String requestId;

  @override
  State<LoanDetailPage> createState() => _LoanDetailPageState();
}

class _LoanDetailPageState extends State<LoanDetailPage> {
  LoanListing? _listing;
  List<LoanOffer> _offers = [];
  List<Map<String, dynamic>> _matchedProducts = const [];
  bool _loading = true;
  String? _error;
  bool _showOfferSheet = false;
  bool _newOfferFlash = false;
  bool _isOwnerValue = false;
  bool _isParticipant = false;

  final _repo = getIt<MarketplaceRepository>();
  final _loanProductRepo = getIt<LoanProductRepository>();
  final _settingsRepo = getIt<SystemSettingsRepository>();
  late final WatchlistCubit _watchlistCubit = getIt<WatchlistCubit>();
  double _marketBaselinePct = 10.0;
  StreamSubscription<List<LoanOffer>>? _offersSub;
  StreamSubscription<List<MarketplaceItem>>? _listingSub;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    unawaited(_watchlistCubit.load());
    _loadOnce();
  }

  Future<void> _loadSettings() async {
    final limits = await _settingsRepo.getLimits();
    if (!mounted) return;
    setState(() => _marketBaselinePct = limits.marketRateBaselinePct);
  }

  @override
  void dispose() {
    _offersSub?.cancel();
    _listingSub?.cancel();
    _watchlistCubit.close();
    super.dispose();
  }

  Future<void> _loadOnce() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    // Force-refresh subscription plan in case it changed since login
    context.read<AuthBloc>().add(const AuthProfileRefreshRequested());

    try {
      final listing = await _repo.getListingDetail(widget.requestId);
      if (!mounted) return;

      bool isOwner = false;
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        isOwner = await _repo.isListingOwner(
          requestId: widget.requestId,
          userId: authState.user.id,
        );
      }

      final offers = await _repo.getOffers(
        widget.requestId,
        includePrivate: isOwner,
      );
      List<Map<String, dynamic>> matchedProducts = const [];
      if (isOwner) {
        try {
          matchedProducts =
              await _loanProductRepo.getProductsForRequest(widget.requestId);
        } catch (_) {
          // Product matching is an optional, flag-gated addition.
        }
      }

      if (!mounted) return;
      setState(() {
        _listing = listing;
        _offers = offers;
        _matchedProducts = matchedProducts;
        _isOwnerValue = isOwner;
        // The RPC only returns rows after it has confirmed participation. Its
        // lender labels are deliberately anonymised, so never compare them to
        // the authenticated user's ID in the client.
        _isParticipant = !isOwner && offers.isNotEmpty;
        _loading = false;
      });
      _subscribeRealtime();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = userFacingErrorMessage(e);
        _loading = false;
      });
    }
  }

  void _subscribeRealtime() {
    _offersSub = _repo
        .watchOffers(
      widget.requestId,
      includePrivate: _isOwnerValue,
    )
        .listen(
      (offers) {
        if (!mounted) return;
        final hadOffers = _offers.length;
        setState(() => _offers = offers);
        if (offers.length > hadOffers) _flashOrderBook();
      },
      onError: (_) {},
    );

    _listingSub = _repo.watchListings(module: MarketplaceModule.loan).listen(
      (listings) {
        if (!mounted) return;
        final updated = listings.where((l) => l.requestId == widget.requestId);
        if (updated.isNotEmpty) setState(() => _listing = updated.first.loan);
      },
      onError: (_) {},
    );
  }

  void _flashOrderBook() async {
    setState(() => _newOfferFlash = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _newOfferFlash = false);
  }

  Future<void> _acceptOffer(LoanOffer offer) async {
    if (!await ensureOnlineForAction(context)) return;
    try {
      final agreementId = await _repo.acceptOffer(
        requestId: widget.requestId,
        offerId: offer.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Offer accepted — contract generated.')));
      // Navigate to agreement review page
      context.go('/marketplace/agreement/$agreementId');
    } catch (e) {
      if (!mounted) return;
      final message = userFacingErrorMessage(e);
      if (isNetworkErrorMessage(message)) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: AppColors.danger,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _listing == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(
            message: _error ?? 'Listing not found', onRetry: _loadOnce),
      );
    }

    final listing = _listing!;
    final installmentAmount =
        listing.suggestedInstallmentAmount ?? listing.repaymentAmountPerPeriod;
    final repaymentFrequency =
        (listing.suggestedRepaymentFrequency ?? listing.preferredRepaymentPlan)
            .toLowerCase();
    final installmentCount = repaymentFrequency.contains('week')
        ? listing.durationMonths * 4
        : repaymentFrequency.contains('year')
            ? listing.durationMonths ~/ 12
            : repaymentFrequency.contains('one_time') ||
                    repaymentFrequency.contains('one time')
                ? 1
                : listing.durationMonths;
    final totalPayable = installmentAmount * installmentCount;
    final authState = context.watch<AuthBloc>().state;
    final l10n = AppLocalizations.of(context);
    final user = authState is AuthAuthenticated ? authState.user : null;
    final isOwner = _isOwnerValue;
    final hasMadeOffer = _isParticipant;
    // Pro borrowers see term-comparison arrows on each offer card
    final isProBorrower = isOwner &&
        authState is AuthAuthenticated &&
        authState.user.canSuggestBorrowerTerms;
    final canViewCollateral = isOwner ||
        (authState is AuthAuthenticated &&
            authState.user.subscriptionPlan == SubscriptionPlan.pro);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final detailSurface =
        isDark ? AppColors.bg2Dark : Theme.of(context).colorScheme.surface;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 48,
        leading: IconButton(
          padding: const EdgeInsets.all(8),
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
          ),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.marketplace),
        ),
        title: Text(
            AppLocalizations.of(context)?.listingDetailTitle ?? 'Loan details'),
        actions: [
          IconButton(
            tooltip: 'Safety Toolkit',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            icon: const Icon(Icons.shield_outlined, size: 18),
            onPressed: () => showSafetyToolkitSheet(
              context,
              kycStatus: listing.kycStatus,
              phoneVerified: listing.trustPhoneVerified,
              ratingAvg: listing.trustRatingAvg,
              reviewCount: listing.trustReviewCount,
              completedDealsCount: listing.trustCompletedDealsCount,
              hasCollateral: listing.hasCollateral,
              dealStatus: listing.status,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadOnce,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 32),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Main listing card ────────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: detailSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : AppColors.borderLight,
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color:
                              const Color(0xFF18243A).withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + time badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (listing.isSponsored) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.purple.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: AppColors.purple
                                          .withValues(alpha: 0.4)),
                                ),
                                child: Text(
                                  l10n?.sponsoredLabel ?? 'Sponsored',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.purple,
                                  ),
                                ),
                              ),
                            ],
                            Expanded(
                              child: Text(
                                listing.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (listing.expiresAt != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: (listing.isExpired || listing.isClosingSoon6h
                                    ? AppColors.danger
                                    : listing.isClosingSoon24h
                                        ? AppColors.warning
                                        : AppColors.accent)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 11,
                                color:
                                    listing.isExpired || listing.isClosingSoon6h
                                        ? AppColors.danger
                                        : listing.isClosingSoon24h
                                            ? AppColors.warning
                                            : AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                listing.isExpired
                                    ? (l10n?.expiredLabel ?? 'Expired')
                                    : listing.timeRemainingLabel ?? '',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: listing.isExpired ||
                                          listing.isClosingSoon6h
                                      ? AppColors.danger
                                      : listing.isClosingSoon24h
                                          ? AppColors.warning
                                          : AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Amount — hero number, rendered in Sora via CurrencyAmount
                  CurrencyAmount(
                    listing.requestedAmount,
                    currency: listing.currency,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) {
                      final badgeColor = listing.hasCollateral
                          ? AppColors.success
                          : (isDark
                              ? AppColors.text2Dark
                              : AppColors.text2Light);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              listing.hasCollateral
                                  ? Icons.verified_user_rounded
                                  : Icons.shield_outlined,
                              size: 12,
                              color: badgeColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              listing.hasCollateral
                                  ? (l10n?.securedCollateralLabel ?? 'Secured')
                                  : (l10n?.noCollateralLabel ??
                                      'No collateral'),
                              style: TextStyle(
                                color: badgeColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Loan facts ───────────────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _LoanFact(
                          icon: Icons.business_outlined,
                          label: 'Employer',
                          value: l10n?.notSpecified ?? 'Not specified',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LoanFact(
                          icon: Icons.work_outline_rounded,
                          label: 'Working as',
                          value: listing.incomeSource.trim().isEmpty
                              ? (l10n?.notSpecified ?? 'Not specified')
                              : listing.incomeSource.trim(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _LoanFact(
                          icon: Icons.calendar_month_rounded,
                          label: l10n?.termLabel ?? 'Term',
                          value:
                              '${listing.durationMonths} ${l10n?.months ?? 'months'}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LoanFact(
                          icon: null,
                          emoji: '📍',
                          label: l10n?.locationLabel ?? 'Location',
                          value: listing.district,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _LoanFact(
                          icon: Icons.credit_card_rounded,
                          label: 'Total payable',
                          value:
                              '${listing.currency} ${_formatLoanAmount(totalPayable)}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LoanFact(
                          icon: Icons.percent_rounded,
                          label: l10n?.loanInterestLabel ?? 'Interest',
                          value: listing.suggestedInterestRatePct == null
                              ? (l10n?.notSpecified ?? 'Not specified')
                              : '${listing.suggestedInterestRatePct!.toStringAsFixed(1)}%',
                        ),
                      ),
                    ],
                  ),
                  if (listing.purpose.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Divider(
                      height: 1,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : const Color(0xFFE9EDF4),
                    ),
                    const SizedBox(height: 14),
                    _DescriptionSection(
                      title: l10n?.aboutRequest ?? 'Why they need it',
                      body: listing.purpose,
                    ),
                  ],
                  if (listing.description?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    _DescriptionSection(
                      title: 'How the funds will be used',
                      body: listing.description!.trim(),
                    ),
                  ],

                  if (listing.suggestedInterestRatePct != null ||
                      listing.suggestedLateFeePct != null ||
                      listing.suggestedInstallmentAmount != null) ...[
                    const SizedBox(height: 16),
                    _ProposedRepaymentPlan(listing: listing),
                  ],

                  const SizedBox(height: 12),

                  if (canViewCollateral && listing.hasCollateral) ...[
                    const SizedBox(height: 16),
                    _CollateralDetailsSection(
                      listing: listing,
                      currency: (authState is AuthAuthenticated &&
                              authState.user.incomeCurrency.isNotEmpty)
                          ? authState.user.incomeCurrency
                          : listing.currency,
                      embedded: true,
                    ),
                  ],
                ],
              ),
            ),

            if (isOwner && _matchedProducts.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: detailSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Loan products matching your request',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final product in _matchedProducts)
                      Card(
                        child: ListTile(
                          leading: Icon(product['identity_type'] == 'company'
                              ? Icons.business_outlined
                              : Icons.person_outline),
                          title:
                              Text(product['product_title']?.toString() ?? ''),
                          subtitle: Text(
                            '${product['provider_name']} · ${product['identity_type']} · ${product['category_name']} / ${product['purpose_name']}\n${product['currency_code']} ${product['minimum_amount']} – ${product['maximum_amount']}',
                          ),
                          isThreeLine: true,
                        ),
                      ),
                  ],
                ),
              ),
            ],

            if (isOwner || hasMadeOffer || _offers.isNotEmpty) ...[
              const SizedBox(height: 16),

              // ── Standalone Offers card ───────────────────────────────────────
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: detailSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Offers header ────────────────────────────────────────
                    Row(
                      children: [
                        Text(
                          l10n?.offersLabel ?? 'OFFERS',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.45),
                                  ),
                        ),
                        if (isOwner) ...[
                          const SizedBox(width: 6),
                          Text(
                            '${_offers.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(width: 6),
                        const LiveDot(),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // If the current user is a participant (made an offer) but
                    // isn't the listing owner, show a short note explaining
                    // that only their own offer is visible.
                    if (_isParticipant && !_isOwnerValue)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                size: 16, color: AppColors.accent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n?.onlyYourOfferVisible ??
                                    'Only your offer is visible here. The full bid book is visible to the borrower.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // ── Offer tiles ──────────────────────────────────────────
                    if (_offers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            l10n?.noOffersYet ?? 'No offers yet',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      )
                    else
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _newOfferFlash
                              ? [
                                  BoxShadow(
                                      color: AppColors.success
                                          .withValues(alpha: 0.2),
                                      blurRadius: 8)
                                ]
                              : [],
                        ),
                        child: OfferList(
                          offers: _offers,
                          requestedAmount: listing.requestedAmount,
                          isOwner: isOwner,
                          isParticipant: _isParticipant,
                          onAccept: _acceptOffer,
                          durationMonths: listing.durationMonths,
                          isProBorrower: isProBorrower,
                          marketBaselinePct: _marketBaselinePct,
                          suggestedInterestRatePct:
                              listing.suggestedInterestRatePct,
                          suggestedLateFeePct: listing.suggestedLateFeePct,
                          suggestedRepaymentFrequency:
                              listing.suggestedRepaymentFrequency,
                          suggestedInstallmentAmount:
                              listing.suggestedInstallmentAmount,
                          onUpgrade: () => showProRequiredSheet(context),
                        ),
                      ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            if (hasMadeOffer) _OfferPlacedNotice(),
          ]),
        ),
      ),
      bottomSheet: _showOfferSheet
          ? MakeOfferSheet(
              listing: listing,
              onClose: () => setState(() => _showOfferSheet = false),
              onOfferPlaced: () {
                setState(() => _showOfferSheet = false);
                _loadOnce();
              },
            )
          : null,
      bottomNavigationBar: !isOwner
          ? BlocBuilder<WatchlistCubit, WatchlistState>(
              bloc: _watchlistCubit,
              builder: (context, watchlistState) {
                final isSaved = _watchlistCubit.isWatched(listing.requestId);
                return SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(
                        top: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 152,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(152, 48),
                            ),
                            onPressed: () async {
                              if (user == null) {
                                context.go('/auth/login');
                                return;
                              }
                              final result = isSaved
                                  ? await _watchlistCubit
                                      .remove(MarketplaceItem.loan(listing))
                                  : await _watchlistCubit
                                      .add(MarketplaceItem.loan(listing));
                              if (!context.mounted ||
                                  result == WatchlistActionResult.success) {
                                return;
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(result ==
                                          WatchlistActionResult.offline
                                      ? 'Watchlist changes will sync when you are online.'
                                      : 'Could not update your watchlist. Please try again.'),
                                ),
                              );
                            },
                            icon: Icon(isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded),
                            label: Text(isSaved ? 'Saved' : 'Watchlist'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: hasMadeOffer
                                ? null
                                : () {
                                    if (user == null) {
                                      context.go('/auth/login');
                                      return;
                                    }
                                    if (!user.canLend) {
                                      showProviderRequiredSheet(context);
                                      return;
                                    }
                                    showModalBottomSheet<void>(
                                      context: context,
                                      isScrollControlled: true,
                                      useSafeArea: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (sheetCtx) => Padding(
                                        padding: EdgeInsets.only(
                                          bottom: MediaQuery.of(sheetCtx)
                                              .viewInsets
                                              .bottom,
                                        ),
                                        child: MakeOfferSheet(
                                          listing: listing,
                                          onClose: () =>
                                              Navigator.of(sheetCtx).pop(),
                                          onOfferPlaced: () {
                                            Navigator.of(sheetCtx).pop();
                                            _loadOnce();
                                          },
                                        ),
                                      ),
                                    );
                                  },
                            icon: Icon(hasMadeOffer
                                ? Icons.check_rounded
                                : Icons.handshake_rounded),
                            label: Text(hasMadeOffer
                                ? 'Offer placed'
                                : l10n?.makeAnOffer ?? 'Make an offer'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : null,
    );
  }
}

class _DescriptionSection extends StatelessWidget {
  const _DescriptionSection({required this.title, required this.body});
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.accent, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.4,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
        ],
      );
}

class _LoanFact extends StatelessWidget {
  const _LoanFact({
    required this.icon,
    required this.label,
    required this.value,
    this.emoji,
    this.subtitle,
  });

  final IconData? icon;
  final String? emoji;
  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (emoji != null)
            Text(emoji!, style: const TextStyle(fontSize: 16, height: 1.1))
          else if (icon != null)
            Icon(icon, color: AppColors.accent, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _repaymentFrequencyLabel(String frequency, AppLocalizations? l10n) {
  return switch (frequency.toLowerCase()) {
    'monthly' => l10n?.loanMonthlyFrequency ?? 'every month',
    'weekly' => l10n?.loanWeeklyFrequency ?? 'every week',
    'one_time' => l10n?.loanOneTimeFrequency ?? 'one time',
    _ => frequency,
  };
}

String _formatLoanAmount(int amount) {
  final value = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < value.length; i++) {
    if (i > 0 && (value.length - i) % 3 == 0) buffer.write(',');
    buffer.write(value[i]);
  }
  return buffer.toString();
}

class _ProposedRepaymentPlan extends StatefulWidget {
  const _ProposedRepaymentPlan({required this.listing});
  final LoanListing listing;

  @override
  State<_ProposedRepaymentPlan> createState() => _ProposedRepaymentPlanState();
}

class _ProposedRepaymentPlanState extends State<_ProposedRepaymentPlan> {
  bool _expanded = true;

  String fmtAmount(int? n) {
    if (n == null) return '—';
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  int? _installmentCount(LoanListing listing, String? freq) {
    // Try to determine number of instalments from suggested frequency and listing
    // Fall back to parsing the repaymentTimeline for a number, then durationMonths.
    try {
      if (freq != null) {
        final f = freq.toLowerCase();
        if (f.contains('month')) {
          return listing.durationMonths > 0 ? listing.durationMonths : null;
        }
        if (f.contains('week')) {
          return listing.durationMonths > 0
              ? (listing.durationMonths * 4)
              : null;
        }
        if (f.contains('year')) {
          return listing.durationMonths > 0
              ? (listing.durationMonths ~/ 12)
              : null;
        }
      }

      // Try to extract a leading number from the repaymentTimeline (e.g. "4 monthly instalments")
      final m = RegExp(r'(\d+)').firstMatch(listing.repaymentTimeline);
      if (m != null) return int.tryParse(m.group(1)!);

      if (listing.durationMonths > 0) return listing.durationMonths;
    } catch (_) {}
    return null;
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      )),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
      );

  Widget _totalPayableRow(String value) => Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Total payable',
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ],
        ),
      );

  Widget _summaryAmount(
    String label,
    String currency,
    int? amount,
    Color labelColor,
    Color valueColor,
    bool alignRight,
  ) =>
      Column(
        crossAxisAlignment:
            alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text('$label $currency',
              style: TextStyle(
                  color: labelColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          Text(fmtAmount(amount),
              style: TextStyle(
                  color: valueColor,
                  fontSize: 13,
                  height: 1.25,
                  fontWeight: FontWeight.w700)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listing = widget.listing;
    final currency = listing.currency;
    final installment = listing.suggestedInstallmentAmount;
    final freq =
        listing.suggestedRepaymentFrequency ?? listing.preferredRepaymentPlan;
    final headerTimeline = listing.repaymentTimeline
        .replaceFirst(
          RegExp(r'^\s*paid\s+by\s+', caseSensitive: false),
          '',
        )
        .replaceFirst(
          RegExp(r'\s+for\s+\d+\s+months?\s*$', caseSensitive: false),
          '',
        )
        .trim();
    final count =
        _installmentCount(listing, listing.suggestedRepaymentFrequency ?? freq);
    final total =
        installment != null && count != null ? installment * count : null;
    final interest = total == null ? null : total - listing.requestedAmount;
    final principalShare = total == null || total <= 0
        ? 1.0
        : (listing.requestedAmount / total).clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground =
        isDark ? const Color(0xFFF5F7FC) : const Color(0xFF172033);
    final muted = isDark ? const Color(0xFFB7C2D5) : const Color(0xFF657187);
    final panel = isDark ? const Color(0xFF101827) : Colors.white;
    final outline = isDark ? const Color(0xFF2B3A55) : const Color(0xFFE0E6EF);
    final toggleBackground =
        isDark ? const Color(0xFF1D3156) : const Color(0xFFE8F1FF);
    final toggleForeground =
        isDark ? const Color(0xFF77AEFF) : const Color(0xFF2468C8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (l10n?.proposedRepaymentPlanLabel ?? 'Proposed repayment plan')
              .toUpperCase(),
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: AppColors.accent, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Instalments',
                              style: TextStyle(
                                  color: muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(
                              installment == null
                                  ? '—'
                                  : '$currency ${fmtAmount(installment)}',
                              style: TextStyle(
                                  color: foreground,
                                  fontSize: 23,
                                  height: 1.05,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 5),
                          Text('Due $headerTimeline',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: muted,
                                  fontSize: 14,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 40,
                      height: 40,
                      margin: const EdgeInsets.only(top: 14),
                      decoration: BoxDecoration(
                        color: toggleBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: toggleForeground,
                        size: 24,
                      ),
                    ),
                  ],
                ),
                if (total != null) ...[
                  const SizedBox(height: 12),
                  Divider(height: 1, thickness: 1, color: outline),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: principalShare,
                      minHeight: 8,
                      color: const Color(0xFF3984F5),
                      backgroundColor: const Color(0xFFFFB43B),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _summaryAmount(
                          'Borrowed',
                          currency,
                          listing.requestedAmount,
                          muted,
                          foreground,
                          false,
                        ),
                      ),
                      Expanded(
                        child: _summaryAmount(
                          'Interest',
                          currency,
                          interest?.abs(),
                          muted,
                          foreground,
                          true,
                        ),
                      ),
                    ],
                  ),
                ],
                if (_expanded) ...[
                  const SizedBox(height: 8),
                  Divider(
                    height: 1,
                    color: outline,
                  ),
                  const SizedBox(height: 6),
                  if (listing.suggestedLateFeePct != null)
                    _row('Suggested late fee',
                        '${listing.suggestedLateFeePct!.toStringAsFixed(1)}%'),
                  if (listing.suggestedInterestRatePct != null)
                    _row('Interest rate',
                        '${listing.suggestedInterestRatePct!.toStringAsFixed(1)}%'),
                  _row(
                      'Suggested Timeline', '${listing.durationMonths} months'),
                  if (installment != null)
                    _row('Suggested installment amount',
                        '$currency ${fmtAmount(installment)}'),
                  if (total != null) ...[
                    _totalPayableRow('$currency ${fmtAmount(total)}'),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CollateralDetailsSection extends StatelessWidget {
  const _CollateralDetailsSection({
    required this.listing,
    required this.currency,
    this.embedded = false,
  });

  final LoanListing listing;
  final String currency;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = listing.collateralDetails?.trim();
    final location = listing.collateralLocation?.trim();
    final value = listing.collateralEstimatedValue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.security_rounded,
                  size: 17,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  (l10n?.collateralLabel ?? 'Collateral').toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        size: 11, color: AppColors.success),
                    const SizedBox(width: 4),
                    Text(
                      l10n?.securedCollateralLabel ?? 'Secured',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (details?.isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Text(
              details!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (value != null)
                _CollateralFact(
                  icon: Icons.payments_outlined,
                  label: l10n?.estimatedValueLabel ?? 'Estimated value',
                  value: '$currency ${fmtAmount(value)}',
                ),
              if (location?.isNotEmpty == true)
                _CollateralFact(
                  icon: Icons.location_on_outlined,
                  label: l10n?.locationLabel ?? 'Location',
                  value: location!,
                ),
            ],
          ),
        ],
      ),
    );
  }

  String fmtAmount(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _CollateralFact extends StatelessWidget {
  const _CollateralFact({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 135),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.success),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferPlacedNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n?.offerSubmittedReviewNotice ??
                  'Offer submitted. You can review your offer above.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Funded Progress Bar ─────────────────────────────────────────────────────

class _FundedProgressBar extends StatelessWidget {
  const _FundedProgressBar({
    required this.offers,
    required this.requestedAmount,
    this.isOwner = false,
  });

  final List<LoanOffer> offers;
  final int requestedAmount;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final totalFunded = offers.fold<int>(0, (s, o) => s + o.offerAmount);
    final pct = requestedAmount > 0
        ? (totalFunded / requestedAmount).clamp(0.0, 1.0)
        : 0.0;
    final pctInt = (pct * 100).round();
    // Offer count is only ever shown to the listing owner.
    // Lenders and participants see a generic "Active listing" label so they
    // cannot discover how many competing bids are in the book.
    final bidsLabel = isOwner
        ? (offers.isEmpty
            ? 'No offers yet'
            : '${offers.length} offer${offers.length > 1 ? 's' : ''}')
        : 'Active listing';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Funded',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                  ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$pctInt%  · $bidsLabel',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 7,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (offers.isEmpty) {
                  return Container(
                    color: Theme.of(context).dividerColor,
                  );
                }

                // ── Non-owners (lenders / bidders): flat single-colour bar ──
                // A segmented bar reveals exactly how many competing bids
                // exist (one segment = one offer). Lenders must not see
                // that count, so we render a plain filled bar instead.
                if (!isOwner) {
                  return Row(
                    children: [
                      Flexible(
                        flex: (pct * 1000).round().clamp(1, 1000),
                        child: Container(color: AppColors.accent),
                      ),
                      if (pct < 1.0)
                        Flexible(
                          flex: ((1 - pct) * 1000).round().clamp(1, 1000),
                          child:
                              Container(color: Theme.of(context).dividerColor),
                        ),
                    ],
                  );
                }

                // ── Owner: full segmented bar (one colour per offer) ────────
                final total = offers.fold<int>(0, (s, o) => s + o.offerAmount);
                return Row(
                  children: [
                    for (int i = 0; i < offers.length; i++) ...[
                      Flexible(
                        flex: requestedAmount > 0
                            ? (offers[i].offerAmount / requestedAmount * 1000)
                                .round()
                            : 1,
                        child: Container(
                          color: kBidColors[i % kBidColors.length],
                        ),
                      ),
                      if (i < offers.length - 1) const SizedBox(width: 2),
                    ],
                    if (total < requestedAmount)
                      Flexible(
                        flex: ((1 - total / requestedAmount) * 1000).round(),
                        child: Container(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Term Badge ───────────────────────────────────────────────────────────────
// Theme fix: previously branched on Theme.of(context).colorScheme.brightness
// to pick between two hardcoded hex values that happened to (almost)
// duplicate bg3Dark/bg3Light from AppColors. Using surfaceContainerHighest
// directly removes the duplicated logic and stays correct if the theme's
// surface tokens ever change.

class _TermBadge extends StatelessWidget {
  const _TermBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

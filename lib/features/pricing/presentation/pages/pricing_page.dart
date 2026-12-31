// lib/features/pricing/presentation/pages/pricing_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../settings/data/system_settings_repository.dart';

import '../../data/provider_plan_payment_repository.dart';
import '../../data/subscription_price_repository.dart';
import '../cubit/subscription_price_cubit.dart';
import '../widgets/mobile_money_checkout_sheet.dart';

/// The single place where marketplace capability and subscription prices are explained.
class PricingPage extends StatefulWidget {
  const PricingPage({super.key});

  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends State<PricingPage> {
  late final Future<PlatformLimits> _limitsFuture;

  @override
  void initState() {
    super.initState();
    _limitsFuture = getIt<SystemSettingsRepository>().getLimits();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final current = state is AuthAuthenticated
        ? state.user.subscriptionPlan
        : SubscriptionPlan.free;

    final countryCode = state is AuthAuthenticated ? state.user.country : null;
    final country = EastAfricaCountries.findByCode(countryCode);

    return FutureBuilder<PlatformLimits>(
      future: _limitsFuture,
      builder: (context, snapshot) => BlocProvider<SubscriptionPriceCubit>(
        create: (_) => getIt<SubscriptionPriceCubit>()
          ..load(country.code, forceRefresh: true),
        child: _PricingPageBody(
          country: country,
          current: current,
          limits: snapshot.data ?? PlatformLimits.defaults,
        ),
      ),
    );
  }
}

class _PricingPageBody extends StatefulWidget {
  const _PricingPageBody({
    required this.country,
    required this.current,
    required this.limits,
  });

  final EastAfricaCountry country;
  final SubscriptionPlan current;
  final PlatformLimits limits;

  static bool _isUpgrade(SubscriptionPlan from, SubscriptionPlan to) =>
      to.index > from.index;

  static String _label(SubscriptionPlan plan) => switch (plan) {
        SubscriptionPlan.free => 'Free',
        SubscriptionPlan.provider => 'Provider',
        SubscriptionPlan.pro => 'Pro',
      };

  @override
  State<_PricingPageBody> createState() => _PricingPageBodyState();
}

class _PricingPageBodyState extends State<_PricingPageBody>
    with WidgetsBindingObserver {
  EastAfricaCountry get country => widget.country;
  SubscriptionPlan get current => widget.current;
  PlatformLimits get limits => widget.limits;
  bool _reconcilingPayment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reconcilePendingPayment();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reconcilePendingPayment();
    }
  }

  Future<void> _reconcilePendingPayment() async {
    if (_reconcilingPayment || !mounted) return;
    _reconcilingPayment = true;
    try {
      final result = await ProviderPlanPaymentRepository(
        Supabase.instance.client,
      ).verifyLatestPendingPayment();
      if (result['verified'] == true && mounted) {
        context.read<AuthBloc>().add(const AuthProfileRefreshRequested());
      }
    } catch (error) {
      debugPrint('Provider Plan payment reconciliation failed: $error');
    } finally {
      _reconcilingPayment = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.plansAndPricing ?? 'Plans & pricing'),
      ),
      body: BlocBuilder<SubscriptionPriceCubit, SubscriptionPriceState>(
        builder: (context, priceState) {
          // Never render a locally configured price. Until the backend
          // responds, every paid option remains unavailable.
          final SubscriptionPriceData prices = switch (priceState) {
            SubscriptionPriceLoaded(:final data) => data,
            _ => SubscriptionPriceData.unavailable(country.code),
          };
          final isLoading = priceState is SubscriptionPriceLoading ||
              priceState is SubscriptionPriceInitial;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.chooseAccessTitle ??
                              'Choose the access you need',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n?.chooseAccessSubtitle(
                                  country.flag, country.name) ??
                              'Prices match your account region (${country.flag} ${country.name}).',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Builder(builder: (context) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.bg2Dark : AppColors.bg2Light,
                        border: Border.all(
                            color: isDark
                                ? AppColors.borderDark.withValues(alpha: 0.5)
                                : AppColors.borderLight),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(country.flag,
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            priceState is SubscriptionPriceLoaded
                                ? prices.currencyCode
                                : country.currency,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 20),

              // ── Free plan ──────────────────────────────────────────────────
              _PlanCard(
                plan: SubscriptionPlan.free,
                price: l10n?.useFree ?? 'Free',
                subtitle: l10n?.freePlanSubtitle ??
                    'Browse, watch listings, post basic requests, and accept offers.',
                features: [
                  l10n?.pricingBrowse ?? 'Browse Loans, Forex and Needs',
                  l10n?.pricingRequestLimit(limits.maxActiveRequestsFree) ??
                      'Post up to ${limits.maxActiveRequestsFree} active requests',
                  l10n?.freeFeature3 ?? 'Accept offers received',
                ],
                current: current,
                onChoose: () => _choosePlan(
                    context, SubscriptionPlan.free, country, prices),
              ),
              const SizedBox(height: 12),

              // ── Provider Plan: one permission, three durations ─────────────
              if (isLoading ||
                  prices.dailyProviderEnabled ||
                  prices.weeklyProviderEnabled ||
                  prices.monthlyProviderEnabled)
                _ProviderPlanCard(
                  prices: prices,
                  limits: limits,
                  current: current,
                  isLoading: isLoading,
                  onChooseDuration: (duration, amount) =>
                      _chooseProviderDuration(
                    context,
                    duration,
                    amount,
                    prices,
                    country,
                  ),
                ),
              const SizedBox(height: 12),

              // ── Pro plan ───────────────────────────────────────────────────
              if (isLoading || prices.proEnabled)
                _PlanCard(
                  plan: SubscriptionPlan.pro,
                  price: isLoading
                      ? (l10n?.pricingLoading ?? 'Loading…')
                      : '${prices.proAmountFormatted} / ${l10n?.perMonth ?? 'month'}',
                  subtitle: l10n?.proTierDesc ??
                      'Priority visibility, improved matching and stronger marketplace performance.',
                  features: [
                    l10n?.everythingInLender ?? 'Everything in Provider',
                    l10n?.pricingRequestLimit(limits.maxActiveRequestsPro) ??
                        'Post up to ${limits.maxActiveRequestsPro} active requests',
                    l10n?.pricingUnlimitedResponses ??
                        'Unlimited active responses',
                    l10n?.proFeature2 ??
                        'Priority visibility and improved matching',
                    l10n?.pricingAdvancedFilters ??
                        'Full access to Advanced filters',
                    l10n?.pricingResponseInsights ??
                        'Response insights: seen, shortlisted, won',
                    l10n?.pricingTrustInsights ?? 'Advanced trust insights',
                    l10n?.pricingNeedAlerts ??
                        'Alerts for new Needs in your categories',
                    l10n?.lenderFeature2 ??
                        'See offer detail where you participate',
                  ],
                  current: current,
                  onChoose: () => _choosePlan(
                      context, SubscriptionPlan.pro, country, prices),
                  highlighted: true,
                ),
              const SizedBox(height: 16),

              Text(
                l10n?.paymentSecurityDisclaimer ??
                    'Nipanze does not hold or move funds. Subscription changes are confirmed through a secure payment flow.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.text3Dark
                        : AppColors.text3Light),
              ),
            ],
          );
        },
      ),
    );
  }

  void _choosePlan(
    BuildContext context,
    SubscriptionPlan plan,
    EastAfricaCountry country,
    SubscriptionPriceData prices,
  ) {
    if (plan == SubscriptionPlan.free) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          l10n?.planSelectedMessage(_PricingPageBody._label(plan)) ??
              'Selected: ${_PricingPageBody._label(plan)}',
        ),
      ));
      return;
    }

    if (plan == SubscriptionPlan.pro) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pro Membership is separate from the Provider Plan and is managed by the administrator.',
          ),
        ),
      );
      return;
    }

    final priceFormatted = plan == SubscriptionPlan.provider
        ? '${prices.providerAmountFormatted} / month'
        : '${prices.proAmountFormatted} / month';

    final priceMinorUnits = plan == SubscriptionPlan.provider
        ? prices.providerMinorUnits
        : prices.proMinorUnits;

    _showProviderPlanCheckout(
      context,
      priceFormatted: priceFormatted,
      country: country,
      currencyCode: prices.currencyCode,
      priceMinorUnits: priceMinorUnits,
      durationType: 'monthly',
    );
  }

  void _chooseProviderDuration(
    BuildContext context,
    String duration,
    double amount,
    SubscriptionPriceData prices,
    EastAfricaCountry country,
  ) {
    _showProviderPlanCheckout(
      context,
      priceFormatted: '${prices.formatProviderAmount(amount)} / $duration',
      country: country,
      currencyCode: prices.currencyCode,
      priceMinorUnits: amount.round(),
      durationType: duration,
    );
  }

  Future<void> _showProviderPlanCheckout(
    BuildContext context, {
    required String priceFormatted,
    required EastAfricaCountry country,
    required String currencyCode,
    required int priceMinorUnits,
    required String durationType,
  }) async {
    final repository = ProviderPlanPaymentRepository(
      Supabase.instance.client,
    );
    final paid = await MobileMoneyCheckoutSheet.show(
      context,
      plan: SubscriptionPlan.provider,
      product: 'provider_plan',
      priceFormatted: priceFormatted,
      country: country,
      currencyCode: currencyCode,
      priceMinorUnits: priceMinorUnits,
      providerDurationType: durationType,
      onInitializePayment: ({
        required reference,
        required provider,
        required phoneNumber,
      }) =>
          repository.initializePayment(
        durationType: durationType,
        reference: reference,
        provider: provider,
        phoneNumber: phoneNumber,
        expectedAmountMinorUnits: priceMinorUnits,
        expectedCurrencyCode: currencyCode,
      ),
      onVerifyPayment: repository.verifyPayment,
    );
    if (paid == true && context.mounted) {
      context.read<AuthBloc>().add(const AuthProfileRefreshRequested());
    }
  }
}

class _ProviderPlanOption {
  const _ProviderPlanOption({
    required this.duration,
    required this.label,
    required this.amount,
    required this.days,
    required this.enabled,
    this.badge,
    this.isBestValue = false,
  });

  final String duration;
  final String label;
  final double amount;
  final int days;
  final bool enabled;
  final String? badge;
  final bool isBestValue;
}

class _ProviderPlanCard extends StatefulWidget {
  const _ProviderPlanCard({
    required this.prices,
    required this.limits,
    required this.current,
    required this.isLoading,
    required this.onChooseDuration,
  });

  final SubscriptionPriceData prices;
  final PlatformLimits limits;
  final SubscriptionPlan current;
  final bool isLoading;
  final void Function(String duration, double amount) onChooseDuration;

  @override
  State<_ProviderPlanCard> createState() => _ProviderPlanCardState();
}

class _ProviderPlanCardState extends State<_ProviderPlanCard> {
  String _selectedDuration = 'monthly';

  List<_ProviderPlanOption> _buildOptions(AppLocalizations? l10n) => [
        _ProviderPlanOption(
          duration: 'daily',
          label: l10n?.daily ?? 'Daily',
          amount: widget.prices.dailyProviderAmount,
          days: 1,
          enabled: widget.prices.dailyProviderEnabled,
        ),
        _ProviderPlanOption(
          duration: 'weekly',
          label: l10n?.weekly ?? 'Weekly',
          amount: widget.prices.weeklyProviderAmount,
          days: 7,
          enabled: widget.prices.weeklyProviderEnabled,
          badge: l10n?.pricingPopularBadge ?? 'Popular',
        ),
        _ProviderPlanOption(
          duration: 'monthly',
          label: l10n?.monthly ?? 'Monthly',
          amount: widget.prices.monthlyProviderAmount,
          days: 30,
          enabled: widget.prices.monthlyProviderEnabled,
          badge: l10n?.pricingBestValueBadge ?? 'Best value',
          isBestValue: true,
        ),
      ];

  _ProviderPlanOption _effectiveSelection(List<_ProviderPlanOption> options) {
    final current = options.firstWhere(
      (o) => o.duration == _selectedDuration,
      orElse: () => options.last,
    );
    if (current.enabled || widget.isLoading) return current;
    return options.firstWhere(
      (o) => o.enabled,
      orElse: () => current,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final isCurrent = widget.current == SubscriptionPlan.provider;
    const color = AppColors.accent;
    final mutedText = isDark ? AppColors.text3Dark : AppColors.text2Light;
    final saveColor = isDark ? const Color(0xFF4ADE80) : AppColors.success;

    final options = _buildOptions(l10n)
        .where((option) => widget.isLoading || option.enabled)
        .toList(growable: false);
    final selected = _effectiveSelection(options);
    final dailyAmount = widget.prices.dailyProviderAmount;
    final hasDailyBaseline =
        widget.prices.dailyProviderEnabled && dailyAmount > 0;

    final features = [
      l10n?.pricingProviderFeatureOffers ??
          'Make offers in your activated categories',
      l10n?.pricingProviderFeatureRequests(
              widget.limits.maxActiveRequestsProvider) ??
          'Up to ${widget.limits.maxActiveRequestsProvider} active requests',
      l10n?.pricingProviderFeatureResponses(
              widget.limits.maxActiveResponsesProvider) ??
          'Up to ${widget.limits.maxActiveResponsesProvider} active responses',
    ];

    final canSubmit = !widget.isLoading && selected.enabled;

    return Card(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: .8), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _PricingPageBody._label(SubscriptionPlan.provider),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (isCurrent)
                  Chip(label: Text(l10n?.currentPlan ?? 'Current plan')),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              l10n?.pricingProviderSubtitle ??
                  'Make offers to people who need your services',
            ),
            const SizedBox(height: 12),
            for (final feature in features)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 16, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        feature,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            for (final option in options) ...[
              _buildDurationOptionTile(
                context: context,
                option: option,
                isSelected: selected.duration == option.duration,
                dailyAmount: dailyAmount,
                hasDailyBaseline: hasDailyBaseline,
                isDark: isDark,
                mutedText: mutedText,
                saveColor: saveColor,
                l10n: l10n,
              ),
              if (option != options.last) const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: color.withValues(alpha: 0.4),
                  disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                ),
                onPressed: canSubmit
                    ? () => widget.onChooseDuration(
                          selected.duration,
                          selected.amount,
                        )
                    : null,
                child: widget.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n?.choosePlan(selected.label) ??
                            'Choose ${selected.label}',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationOptionTile({
    required BuildContext context,
    required _ProviderPlanOption option,
    required bool isSelected,
    required double dailyAmount,
    required bool hasDailyBaseline,
    required bool isDark,
    required Color mutedText,
    required Color saveColor,
    required AppLocalizations? l10n,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    const color = AppColors.accent;

    final int? savingsPercent = hasDailyBaseline &&
            option.enabled &&
            option.days > 1 &&
            option.amount > 0
        ? (((1 - (option.amount / (dailyAmount * option.days))) * 100).round())
        : null;

    final borderColor = isSelected
        ? color
        : (isDark
            ? AppColors.borderDark.withValues(alpha: 0.95)
            : colorScheme.outlineVariant);

    final backgroundColor = isSelected
        ? color.withValues(alpha: isDark ? 0.14 : 0.08)
        : (isDark
            ? AppColors.bg3Dark.withValues(alpha: 0.42)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.45));

    final radioColor = option.enabled || widget.isLoading
        ? color
        : mutedText.withValues(alpha: 0.5);

    final tileOpacity = !widget.isLoading && !option.enabled ? 0.55 : 1.0;

    return Opacity(
      opacity: tileOpacity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: !widget.isLoading && option.enabled
                  ? () => setState(() => _selectedDuration = option.duration)
                  : null,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Radio indicator
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: radioColor, width: 1.6),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: radioColor,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    // Duration title + savings underneath
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          if (!widget.isLoading &&
                              savingsPercent != null &&
                              savingsPercent > 0) ...[
                            const SizedBox(height: 1),
                            Text(
                              l10n?.pricingSavePercent(savingsPercent) ??
                                  'Save $savingsPercent%',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: saveColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Price
                    Text(
                      widget.isLoading
                          ? (l10n?.pricingLoading ?? 'Loading…')
                          : option.enabled
                              ? widget.prices
                                  .formatProviderAmount(option.amount)
                              : (l10n?.pricingUnavailable ?? 'Unavailable'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (option.badge != null && (widget.isLoading || option.enabled))
            PositionedDirectional(
              top: -8,
              end: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: option.isBestValue
                      ? const Color(0xFF5EE08D)
                      : const Color(0xFFFCD34D),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (option.isBestValue) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 10,
                        color: Color(0xFF0F172A),
                      ),
                      const SizedBox(width: 2),
                    ],
                    Text(
                      option.badge!,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.price,
    required this.subtitle,
    required this.features,
    required this.current,
    this.onChoose,
    this.highlighted = false,
  });

  final SubscriptionPlan plan;
  final SubscriptionPlan current;
  final String price;
  final String subtitle;
  final List<String> features;
  final VoidCallback? onChoose;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCurrent = plan == current;
    final color = plan == SubscriptionPlan.pro
        ? AppColors.proPurple
        : plan == SubscriptionPlan.provider
            ? AppColors.accent
            : AppColors.success;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: color.withValues(alpha: highlighted ? .8 : .25),
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _PricingPageBody._label(plan),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                if (isCurrent)
                  Chip(label: Text(l10n?.currentPlan ?? 'Current plan')),
              ],
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: price.split(' / ').first,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (price.contains(' / '))
                    TextSpan(
                      text: ' / ${price.split(' / ').skip(1).join(' / ')}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(subtitle),
            const SizedBox(height: 12),
            ...features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 16, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          feature,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                )),
            if (_PricingPageBody._isUpgrade(current, plan)) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: onChoose,
                  child: Text(
                    plan == SubscriptionPlan.free
                        ? (l10n?.useFree ?? 'Use Free')
                        : (l10n?.choosePlan(_PricingPageBody._label(plan)) ??
                            'Choose ${_PricingPageBody._label(plan)}'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

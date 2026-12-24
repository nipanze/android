// lib/features/pricing/presentation/pages/pricing_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../provider/domain/repositories/provider_repository_interface.dart';
import '../../../provider/domain/services/provider_activation_policy.dart';
import '../../../settings/data/system_settings_repository.dart';

import '../../data/subscription_price_repository.dart';
import '../cubit/subscription_price_cubit.dart';
import '../widgets/flutterwave_checkout_sheet.dart';

/// The single place where marketplace capability and subscription prices are explained.
class PricingPage extends StatefulWidget {
  const PricingPage({super.key});

  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends State<PricingPage> {
  late final Future<PlatformLimits> _limitsFuture;
  late final Future<ProviderActivationPolicy> _policyFuture;

  @override
  void initState() {
    super.initState();
    _limitsFuture = getIt<SystemSettingsRepository>().getLimits();
    _policyFuture = _loadPolicy();
  }

  Future<ProviderActivationPolicy> _loadPolicy() async {
    try {
      final raw = await getIt<IProviderRepository>().getActivationPolicy();
      if (raw.isEmpty) return const ProviderActivationPolicy();
      return ProviderActivationPolicy.fromMap(raw);
    } catch (_) {
      return const ProviderActivationPolicy();
    }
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
      builder: (context, snapshot) => FutureBuilder<ProviderActivationPolicy>(
        future: _policyFuture,
        builder: (context, policySnapshot) =>
            BlocProvider<SubscriptionPriceCubit>(
          create: (_) => getIt<SubscriptionPriceCubit>()..load(country.code),
          child: _PricingPageBody(
            country: country,
            current: current,
            limits: snapshot.data ?? PlatformLimits.defaults,
            policy: policySnapshot.data ?? const ProviderActivationPolicy(),
          ),
        ),
      ),
    );
  }
}

class _PricingPageBody extends StatelessWidget {
  const _PricingPageBody({
    required this.country,
    required this.current,
    required this.limits,
    required this.policy,
  });

  final EastAfricaCountry country;
  final SubscriptionPlan current;
  final PlatformLimits limits;
  final ProviderActivationPolicy policy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.plansAndPricing ?? 'Plans & pricing'),
      ),
      body: BlocBuilder<SubscriptionPriceCubit, SubscriptionPriceState>(
        builder: (context, priceState) {
          // Resolve effective prices: DB > fallback
          final SubscriptionPriceData prices = switch (priceState) {
            SubscriptionPriceLoaded(:final data) => data,
            SubscriptionPriceError(:final fallback) => fallback,
            _ => SubscriptionPriceData.fromCountryInfo(country),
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
                            country.currency,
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
                  l10n?.pricingFreeActivationPoints ??
                      '0 service activation points (upgrade to activate services)',
                ],
                current: current,
                onChoose: () => _choosePlan(
                    context, SubscriptionPlan.free, country, prices),
              ),
              const SizedBox(height: 12),

              // ── Provider Plan: one permission, three durations ─────────────
              Text(
                'Provider Plan',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Daily, weekly and monthly options provide the same permission to make offers. Category ownership remains permanent and separate.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              _PlanCard(
                plan: SubscriptionPlan.provider,
                price: 'Daily · Weekly · Monthly',
                subtitle: 'Choose the duration for your Provider Plan access.',
                features: const [
                  'Make offers only in activated categories',
                  'Requires approved identity verification',
                  'Requires capability-specific evidence where regulated',
                  'Renew before expiry to continue making new offers',
                ],
                current: current,
                highlighted: true,
                actionContent: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (final option in [
                      (
                        duration: 'daily',
                        label: 'Daily',
                        amount: prices.dailyProviderAmount,
                        enabled: prices.dailyProviderEnabled,
                      ),
                      (
                        duration: 'weekly',
                        label: 'Weekly',
                        amount: prices.weeklyProviderAmount,
                        enabled: prices.weeklyProviderEnabled,
                      ),
                      (
                        duration: 'monthly',
                        label: 'Monthly',
                        amount: prices.monthlyProviderAmount,
                        enabled: prices.monthlyProviderEnabled,
                      ),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: OutlinedButton(
                            onPressed: !isLoading && option.enabled
                                ? () => _chooseProviderDuration(
                                      context,
                                      option.duration,
                                      option.amount,
                                      prices,
                                      country,
                                    )
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(option.label,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(
                                    isLoading
                                        ? 'Loading…'
                                        : option.enabled
                                            ? prices.formatProviderAmount(
                                                option.amount)
                                            : 'Unavailable',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Pro plan ───────────────────────────────────────────────────
              _PlanCard(
                plan: SubscriptionPlan.pro,
                price: isLoading
                    ? '…'
                    : '${prices.proAmountFormatted} / ${l10n?.perMonth ?? 'month'}',
                subtitle: l10n?.proTierDesc ??
                    'Priority visibility, improved matching and stronger marketplace performance.',
                features: [
                  l10n?.everythingInLender ?? 'Everything in Provider',
                  l10n?.pricingRequestLimit(limits.maxActiveRequestsPro) ??
                      'Post up to ${limits.maxActiveRequestsPro} active requests',
                  l10n?.pricingProActivationPoints(policy.companyAllowance) ??
                      '${policy.companyAllowance} service activation points (Company & Individual)',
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
                onChoose: () =>
                    _choosePlan(context, SubscriptionPlan.pro, country, prices),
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
          l10n?.planSelectedMessage(_label(plan)) ??
              'Selected: ${_label(plan)}',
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

    FlutterwaveCheckoutSheet.show(
      context,
      plan: plan,
      priceFormatted: priceFormatted,
      country: country,
      priceMinorUnits: priceMinorUnits,
    );
  }

  void _chooseProviderDuration(
    BuildContext context,
    String duration,
    double amount,
    SubscriptionPriceData prices,
    EastAfricaCountry country,
  ) {
    FlutterwaveCheckoutSheet.show(
      context,
      plan: SubscriptionPlan.provider,
      priceFormatted: '${prices.formatProviderAmount(amount)} / $duration',
      country: country,
      priceMinorUnits: amount.round(),
      providerDurationType: duration,
    );
  }

  static bool _isUpgrade(SubscriptionPlan from, SubscriptionPlan to) =>
      to.index > from.index;

  static String _label(SubscriptionPlan plan) => switch (plan) {
        SubscriptionPlan.free => 'Free',
        SubscriptionPlan.provider => 'Provider',
        SubscriptionPlan.pro => 'Pro',
      };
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
    this.actionContent,
  });

  final SubscriptionPlan plan;
  final SubscriptionPlan current;
  final String price;
  final String subtitle;
  final List<String> features;
  final VoidCallback? onChoose;
  final bool highlighted;
  final Widget? actionContent;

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
            Text(
              price,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
            if (actionContent != null) ...[
              const SizedBox(height: 8),
              actionContent!,
            ] else if (_PricingPageBody._isUpgrade(current, plan)) ...[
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

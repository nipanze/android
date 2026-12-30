// lib/features/marketplace/presentation/widgets/provider_required_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

import '../../../auth/domain/models/nipanze_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../pricing/data/provider_plan_payment_repository.dart';
import '../../../pricing/data/subscription_price_repository.dart';
import '../../../pricing/presentation/widgets/mobile_money_checkout_sheet.dart';
import '../../../settings/data/system_settings_repository.dart';

/// Show the Provider plan required bottom sheet matching the Nipanze paywall design.
Future<void> showProviderRequiredSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _ProviderRequiredSheet(),
  );
}

class _ProviderRequiredSheet extends StatefulWidget {
  const _ProviderRequiredSheet();

  @override
  State<_ProviderRequiredSheet> createState() => _ProviderRequiredSheetState();
}

class _ProviderRequiredSheetState extends State<_ProviderRequiredSheet> {
  Future<_ProviderPlanDetails>? _planDetailsFuture;
  String? _loadedCountryCode;
  String _selectedDuration = 'monthly';

  Future<_ProviderPlanDetails> _loadPlanDetails(EastAfricaCountry country) async {
    final results = await Future.wait([
      getIt<SystemSettingsRepository>().getLimits(),
      getIt<SubscriptionPriceRepository>().getPricesForCountry(country.code),
    ]);
    return _ProviderPlanDetails(
      limits: results[0] as PlatformLimits,
      prices: results[1] as SubscriptionPriceData,
    );
  }

  EastAfricaCountry _resolveCountry(BuildContext context) {
    String? countryCode;
    try {
      final authState = context.watch<AuthBloc?>()?.state;
      if (authState is AuthAuthenticated) countryCode = authState.user.country;
    } catch (_) {}
    return EastAfricaCountries.findByCode(countryCode);
  }

  List<_ProviderDurationOption> _buildOptions(
    AppLocalizations? l10n,
    SubscriptionPriceData prices,
  ) =>
      [
        _ProviderDurationOption(
          duration: 'daily',
          label: l10n?.daily ?? 'Daily',
          amount: prices.dailyProviderAmount,
          days: 1,
          enabled: prices.dailyProviderEnabled,
        ),
        _ProviderDurationOption(
          duration: 'weekly',
          label: l10n?.weekly ?? 'Weekly',
          amount: prices.weeklyProviderAmount,
          days: 7,
          enabled: prices.weeklyProviderEnabled,
          badge: l10n?.pricingPopularBadge ?? 'Popular',
        ),
        _ProviderDurationOption(
          duration: 'monthly',
          label: l10n?.monthly ?? 'Monthly',
          amount: prices.monthlyProviderAmount,
          days: 30,
          enabled: prices.monthlyProviderEnabled,
          badge: l10n?.pricingBestValueBadge ?? 'Best value',
          isBestValue: true,
        ),
      ];

  _ProviderDurationOption _effectiveSelection(
    List<_ProviderDurationOption> options,
    bool isLoading,
  ) {
    final current = options.firstWhere(
      (o) => o.duration == _selectedDuration,
      orElse: () => options.last,
    );
    if (current.enabled || isLoading) return current;
    return options.firstWhere(
      (o) => o.enabled,
      orElse: () => current,
    );
  }

  @override
  Widget build(BuildContext context) {
    final country = _resolveCountry(context);
    if (_planDetailsFuture == null || _loadedCountryCode != country.code) {
      _loadedCountryCode = country.code;
      _planDetailsFuture = _loadPlanDetails(country);
    }

    return FutureBuilder<_ProviderPlanDetails>(
      future: _planDetailsFuture,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        final details = snapshot.data ??
            _ProviderPlanDetails(
              limits: PlatformLimits.defaults,
              prices: SubscriptionPriceData.fromCountryInfo(country),
            );
        return _buildSheet(context, country, details, isLoading);
      },
    );
  }

  Widget _buildSheet(
    BuildContext context,
    EastAfricaCountry country,
    _ProviderPlanDetails planDetails,
    bool isLoading,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    final bg = isDark ? AppColors.bg2Dark : AppColors.bg2Light;
    final textPrimary = isDark ? AppColors.textDark : AppColors.textLight;
    final textSecondary = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final textMuted = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final handleColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final saveColor = isDark ? const Color(0xFF4ADE80) : AppColors.success;
    const accent = AppColors.accent;

    final prices = planDetails.prices;
    final options = _buildOptions(l10n, prices);
    final selected = _effectiveSelection(options, isLoading);
    final dailyAmount = prices.dailyProviderAmount;
    final hasDailyBaseline = prices.dailyProviderEnabled && dailyAmount > 0;
    final canSubmit = !isLoading && selected.enabled;

    final features = [
      l10n?.pricingProviderFeatureOffers ??
          'Make offers in your activated categories',
      l10n?.pricingProviderFeatureRequests(
              planDetails.limits.maxActiveRequestsProvider) ??
          'Up to ${planDetails.limits.maxActiveRequestsProvider} active requests',
      l10n?.pricingProviderFeatureResponses(
              planDetails.limits.maxActiveResponsesProvider) ??
          'Up to ${planDetails.limits.maxActiveResponsesProvider} active responses',
    ];

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Handle bar ──────────────────────────────────────────────
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: handleColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // ── Provider Header ────────────────────────────────────────
              Row(
                children: [
                  const Icon(
                    Icons.handshake_outlined,
                    size: 22,
                    color: accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n?.lenderRequired ?? 'Provider plan required',
                      style: TextStyle(
                        fontFamily: AppFonts.heading,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: textSecondary, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ── Subtitle ────────────────────────────────────────────────
              Text(
                l10n?.lenderRequiredSubtitle ??
                    'Making offers is part of the Provider plan (also included in Pro). Upgrade to unlock offer placement across Loans, Forex and Needs.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: textSecondary,
                ),
              ),

              const SizedBox(height: 16),

              // ── Feature Checkmark List ──────────────────────────────────
              for (int i = 0; i < features.length; i++) ...[
                _buildFeatureItem(accent, textPrimary, features[i]),
                if (i < features.length - 1) const SizedBox(height: 8),
              ],

              const SizedBox(height: 20),

              // ── Duration Options (Daily / Weekly / Monthly) ─────────────
              for (final option in options) ...[
                _buildDurationOptionTile(
                  context: context,
                  option: option,
                  prices: prices,
                  isSelected: selected.duration == option.duration,
                  isLoading: isLoading,
                  dailyAmount: dailyAmount,
                  hasDailyBaseline: hasDailyBaseline,
                  isDark: isDark,
                  mutedText: textMuted,
                  saveColor: saveColor,
                  l10n: l10n,
                ),
                if (option != options.last) const SizedBox(height: 12),
              ],

              const SizedBox(height: 16),

              // ── CTA Button ──────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: accent.withValues(alpha: 0.4),
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.7),
                  ),
                  onPressed: canSubmit
                      ? () async {
                          final rootContext = Navigator.of(
                            context,
                            rootNavigator: true,
                          ).context;
                          Navigator.of(context).pop();
                          final paymentRepository =
                              ProviderPlanPaymentRepository(
                            Supabase.instance.client,
                          );
                          final paid = await MobileMoneyCheckoutSheet.show(
                            rootContext,
                            plan: SubscriptionPlan.provider,
                            product: 'provider_plan',
                            priceFormatted:
                                '${prices.formatProviderAmount(selected.amount)} / ${selected.duration}',
                            country: country,
                            priceMinorUnits: selected.amount.round(),
                            providerDurationType: selected.duration,
                            onInitializePayment: ({
                              required reference,
                              required provider,
                              required phoneNumber,
                            }) =>
                                paymentRepository.initializePayment(
                              durationType: selected.duration,
                              reference: reference,
                              provider: provider,
                              phoneNumber: phoneNumber,
                              expectedAmountMinorUnits:
                                  selected.amount.round(),
                              expectedCurrencyCode: country.currency,
                            ),
                            onVerifyPayment:
                                paymentRepository.verifyPayment,
                          );
                          if (paid == true && rootContext.mounted) {
                            rootContext
                                .read<AuthBloc>()
                                .add(const AuthProfileRefreshRequested());
                          }
                        }
                      : null,
                  child: isLoading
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

              const SizedBox(height: 14),

              // ── Legal / Security Caption ────────────────────────────────
              Text(
                l10n?.paymentSecurityDisclaimer ??
                    'Nipanze does not hold or move funds. Subscription changes are confirmed through a secure payment flow.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDurationOptionTile({
    required BuildContext context,
    required _ProviderDurationOption option,
    required SubscriptionPriceData prices,
    required bool isSelected,
    required bool isLoading,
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

    final radioColor =
        option.enabled || isLoading ? color : mutedText.withValues(alpha: 0.5);

    final tileOpacity = !isLoading && !option.enabled ? 0.55 : 1.0;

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
              onTap: !isLoading && option.enabled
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
                          if (!isLoading &&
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
                      isLoading
                          ? (l10n?.pricingLoading ?? 'Loading…')
                          : option.enabled
                              ? prices.formatProviderAmount(option.amount)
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
          if (option.badge != null && (isLoading || option.enabled))
            PositionedDirectional(
              top: -8,
              end: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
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

  Widget _buildFeatureItem(Color checkColor, Color textColor, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 16,
          color: checkColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProviderDurationOption {
  const _ProviderDurationOption({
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

class _ProviderPlanDetails {
  const _ProviderPlanDetails({
    required this.limits,
    required this.prices,
  });

  final PlatformLimits limits;
  final SubscriptionPriceData prices;
}

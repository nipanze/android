// lib/features/marketplace/presentation/widgets/provider_required_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../provider/domain/repositories/provider_repository_interface.dart';
import '../../../provider/domain/services/provider_activation_policy.dart';
import '../../../settings/data/system_settings_repository.dart';

/// Show the Provider plan required bottom sheet matching the Nipanze paywall design.
Future<void> showProviderRequiredSheet(
  BuildContext context, {
  String? actionLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ProviderRequiredSheet(actionLabel: actionLabel),
  );
}

class _ProviderRequiredSheet extends StatefulWidget {
  const _ProviderRequiredSheet({this.actionLabel});

  final String? actionLabel;

  @override
  State<_ProviderRequiredSheet> createState() => _ProviderRequiredSheetState();
}

class _ProviderRequiredSheetState extends State<_ProviderRequiredSheet> {
  late final Future<_ProviderPlanDetails> _planDetails = _loadPlanDetails();

  Future<_ProviderPlanDetails> _loadPlanDetails() async {
    final limits = await getIt<SystemSettingsRepository>().getLimits();
    var policy = const ProviderActivationPolicy();
    try {
      final raw = await getIt<IProviderRepository>().getActivationPolicy();
      if (raw.isNotEmpty) policy = ProviderActivationPolicy.fromMap(raw);
    } catch (_) {
      // Use the same defaults as the pricing page when policy is unavailable.
    }
    return _ProviderPlanDetails(limits: limits, policy: policy);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_ProviderPlanDetails>(
      future: _planDetails,
      builder: (context, snapshot) => _buildSheet(
        context,
        snapshot.data ?? _ProviderPlanDetails.defaults,
      ),
    );
  }

  Widget _buildSheet(BuildContext context, _ProviderPlanDetails planDetails) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    String? countryCode;
    try {
      final authState = context.watch<AuthBloc?>()?.state;
      if (authState is AuthAuthenticated) countryCode = authState.user.country;
    } catch (_) {}
    final country = EastAfricaCountries.findByCode(countryCode);

    final bg = isDark ? AppColors.bg2Dark : AppColors.bg2Light;
    final cardBg = isDark ? AppColors.bg2Dark : AppColors.bg3Light;
    final cardBorder = isDark ? AppColors.accent : AppColors.accentLight;
    final textPrimary = isDark ? AppColors.textDark : AppColors.textLight;
    final textSecondary = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final textMuted = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final checkColor =
        isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
    final handleColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    const buttonBg = AppColors.accent;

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
                  Icon(
                    Icons.handshake_outlined,
                    size: 22,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n?.lenderRequired ?? 'Provider plan required',
                    style: TextStyle(
                      fontFamily: AppFonts.heading,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: textSecondary, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),

              const SizedBox(height: 8),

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

              const SizedBox(height: 20),

              // ── Provider Plan Card ─────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder, width: 1.5),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pricing: [Country Currency Price] / month
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          country.lenderPriceFormatted,
                          style: TextStyle(
                            fontFamily: AppFonts.heading,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          l10n?.perMonth ?? ' / month',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Short Card Description
                    Text(
                      l10n?.lenderTierDesc ??
                          'For anyone ready to make structured offers across Loans, Forex and Needs.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: textSecondary,
                      ),
                    ),

                    const SizedBox(height: 16),
                    Divider(
                        color: isDark
                            ? const Color(0xFF2D323E)
                            : AppColors.borderLight,
                        height: 1),
                    const SizedBox(height: 16),

                    // Feature Checkmark List
                    _buildFeatureItem(checkColor, textPrimary,
                        l10n?.everythingInFree ?? 'Everything in Free'),
                    const SizedBox(height: 10),
                    _buildFeatureItem(
                      checkColor,
                      textPrimary,
                      l10n?.pricingRequestLimit(
                              planDetails.limits.maxActiveRequestsLender) ??
                          'Post up to ${planDetails.limits.maxActiveRequestsLender} active requests',
                    ),
                    const SizedBox(height: 10),
                    _buildFeatureItem(
                      checkColor,
                      textPrimary,
                      l10n?.pricingProviderActivationPoints(
                              planDetails.policy.individualAllowance) ??
                          '${planDetails.policy.individualAllowance} service activation points (Individual)',
                    ),
                    const SizedBox(height: 10),
                    _buildFeatureItem(
                      checkColor,
                      textPrimary,
                      l10n?.pricingRespondNeeds ??
                          'Respond to Needs with full terms',
                    ),
                    const SizedBox(height: 10),
                    _buildFeatureItem(
                      checkColor,
                      textPrimary,
                      l10n?.pricingNeedAlerts ??
                          'Alerts for new Needs in your categories',
                    ),
                    const SizedBox(height: 10),
                    _buildFeatureItem(
                      checkColor,
                      textPrimary,
                      l10n?.pricingResponseLimit(
                              planDetails.limits.maxActiveResponsesLender) ??
                          'Up to ${planDetails.limits.maxActiveResponsesLender} active responses at once',
                    ),
                    const SizedBox(height: 10),
                    _buildFeatureItem(
                        checkColor,
                        textPrimary,
                        l10n?.lenderFeature1 ??
                            'Make offers with full terms (rate, fee, schedule)'),
                    const SizedBox(height: 10),
                    _buildFeatureItem(
                        checkColor,
                        textPrimary,
                        l10n?.lenderFeature2 ??
                            'See offer detail where you participate'),

                    const SizedBox(height: 22),

                    // "Choose Provider" Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonBg,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.push(AppRoutes.pricing);
                        },
                        child: Text(
                          widget.actionLabel ??
                              l10n?.chooseLender ??
                              'Choose Provider',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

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

  Widget _buildFeatureItem(Color checkColor, Color textColor, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 16,
          color: checkColor,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProviderPlanDetails {
  const _ProviderPlanDetails({required this.limits, required this.policy});

  final PlatformLimits limits;
  final ProviderActivationPolicy policy;

  static const defaults = _ProviderPlanDetails(
    limits: PlatformLimits.defaults,
    policy: ProviderActivationPolicy(),
  );
}

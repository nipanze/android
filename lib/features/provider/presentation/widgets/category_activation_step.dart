import 'package:flutter/material.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../pricing/presentation/widgets/flutterwave_checkout_sheet.dart';
import '../../domain/entities/provider_category_registration.dart';
import '../../domain/entities/provider_category_type.dart';
import '../../domain/repositories/provider_repository_interface.dart';
import 'provider_flow_progress.dart';

/// Shared Step 4 ("Activate this category") screen for both Company and
/// Individual provider onboarding flows. Tapping pay opens
/// [FlutterwaveCheckoutSheet].
class CategoryActivationStep extends StatefulWidget {
  const CategoryActivationStep({
    super.key,
    required this.categorySlug,
    required this.providerType,
    required this.providerRepository,
    this.categoryName = '',
    this.serviceNames = const [],
    this.countryCode,
    this.isVerified = false,
    this.step = 4,
    this.totalSteps = 4,
    this.scrollController,
    this.onActivationCompleted,
  });

  final String categorySlug;
  final ProviderCategoryType providerType;
  final IProviderRepository providerRepository;
  final String categoryName;
  final List<String> serviceNames;
  final String? countryCode;
  final bool isVerified;
  final int step;
  final int totalSteps;
  final ScrollController? scrollController;
  final VoidCallback? onActivationCompleted;

  @override
  State<CategoryActivationStep> createState() => _CategoryActivationStepState();
}

class _CategoryActivationStepState extends State<CategoryActivationStep> {
  ProviderCategoryRegistration? _registration;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRegistration();
  }

  Future<void> _loadRegistration() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final registrations =
          await widget.providerRepository.getMyCategoryRegistrations();
      final match = registrations
          .where((item) =>
              item.categorySlug == widget.categorySlug &&
              item.identityType == widget.providerType.name)
          .firstOrNull;
      if (!mounted) return;
      setState(() {
        _registration = match;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = userFacingErrorMessage(error);
      });
    }
  }

  String _formatAmount(int amountMinorUnits, String currencyCode) {
    final code = currencyCode.toUpperCase();
    final exponent = const {
      'BIF',
      'CLP',
      'DJF',
      'GNF',
      'ISK',
      'JPY',
      'KMF',
      'KRW',
      'PYG',
      'RWF',
      'UGX',
      'VND',
      'VUV',
      'XAF',
      'XOF',
      'XPF',
    }.contains(code)
        ? 0
        : 2;
    final divisor = exponent == 0 ? 1 : 100;
    final whole = amountMinorUnits ~/ divisor;
    final fraction = exponent == 0
        ? ''
        : '.${(amountMinorUnits % divisor).toString().padLeft(exponent, '0')}';
    final value = whole.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    return '$code $value$fraction';
  }

  CountryInfo _resolveCountryForCurrency(String? currencyCode) {
    final code = currencyCode?.toUpperCase();
    if (code != null && code.isNotEmpty) {
      for (final c in EastAfricaCountries.all) {
        if (c.currency.toUpperCase() == code) return c;
      }
    }
    return EastAfricaCountries.findByCode(widget.countryCode);
  }

  String _displayCategoryName() {
    final label = widget.categoryName.trim();
    if (label.isNotEmpty) return label;
    return widget.categorySlug
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Future<void> _openFlutterwavePaymentDrawer() async {
    final registration = _registration;
    final amountMinor = registration?.activationPriceMinorUnits;
    if (registration == null || amountMinor == null || amountMinor <= 0) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = registration.currencyCode ?? 'UGX';
    final priceFormatted = _formatAmount(amountMinor, currencyCode);
    final categoryLabel = _displayCategoryName();
    final country = _resolveCountryForCurrency(currencyCode);

    final paid = await FlutterwaveCheckoutSheet.show(
      context,
      plan: SubscriptionPlan.provider,
      priceFormatted: priceFormatted,
      priceMinorUnits: amountMinor,
      country: country,
      orderTitle: l10n.categoryActivationFeeTitle,
      orderSubtitle: categoryLabel,
      processingFinalStepLabel: l10n.categoryActivationProcessingStep,
      successMessage: l10n.categoryActivationSuccessMessage(categoryLabel),
      onExecutePayment: () async {
        final payment =
            await widget.providerRepository.createCategoryActivationPayment(
          categorySlug: widget.categorySlug,
          identityType: widget.providerType.name,
        );
        final status = payment['status']?.toString();
        if (status == 'already_activated' || status == 'payment_confirmed') {
          return payment['provider_tx_ref']?.toString() ?? 'ACTIVATED';
        }
        return payment['provider_tx_ref']?.toString();
      },
    );

    if (paid == true && mounted) {
      widget.onActivationCompleted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final text2 = colorScheme.onSurfaceVariant;
    final cardColor = colorScheme.surface;
    final cardBorder = colorScheme.outlineVariant;
    final isCompany = widget.providerType == ProviderCategoryType.company;
    final accent = isCompany ? AppColors.proPurple : AppColors.accent;

    final categoryLabel = _displayCategoryName();
    final registration = _registration;
    final isAlreadyActive = registration?.activationActive == true;
    final amountMinor = registration?.activationPriceMinorUnits;
    final currencyCode = registration?.currencyCode ?? 'UGX';
    final hasPrice = amountMinor != null && amountMinor > 0;
    final servicesLabel = widget.serviceNames.isNotEmpty
        ? widget.serviceNames.join(', ')
        : categoryLabel;
    final verified =
        widget.isVerified || registration?.verificationStatus == 'approved';

    final subtitle = isCompany
        ? l10n.categoryActivationSubtitle
        : l10n.categoryActivationIndividualSubtitle;
    final verificationCheckText = isCompany
        ? (verified
            ? l10n.categoryActivationCheckApproved
            : l10n.categoryActivationCheckSubmitted)
        : (verified
            ? l10n.categoryActivationIndividualCheckApproved
            : l10n.categoryActivationIndividualCheckSubmitted);

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              ProviderFlowProgress(
                step: widget.step,
                totalSteps: widget.totalSteps,
                providerType: widget.providerType,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.categoryActivationStepLabel(
                  widget.step,
                  widget.totalSteps,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                l10n.categoryActivationTitle,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: text2,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: cardBorder),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isCompany
                                ? Icons.business_center_rounded
                                : Icons.work_outline_rounded,
                            color: accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.categoryActivationFeeTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                categoryLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: text2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1, color: cardBorder),
                    ),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    else if (isAlreadyActive)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          l10n.categoryActivationAlreadyActive,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else if (hasPrice) ...[
                      Text(
                        _formatAmount(amountMinor, currencyCode),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: accent.withValues(alpha: 0.7),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.credit_card_rounded,
                              size: 16,
                              color: colorScheme.onSurface,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.categoryActivationOneTimePayment,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Text(
                        _error ?? l10n.categoryActivationPriceUnavailable,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _error != null ? colorScheme.error : text2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _loadRegistration,
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(l10n.categoryActivationRetry),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _ActivationCheckItem(text: verificationCheckText),
              const SizedBox(height: 12),
              _ActivationCheckItem(
                text: l10n.categoryActivationCheckServices(servicesLabel),
              ),
              const SizedBox(height: 12),
              _ActivationCheckItem(
                text: l10n.categoryActivationCheckConfirmation,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border(top: BorderSide(color: cardBorder)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isAlreadyActive
                    ? widget.onActivationCompleted
                    : (_loading || !hasPrice)
                        ? null
                        : _openFlutterwavePaymentDrawer,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isAlreadyActive
                            ? l10n.categoryActivationDoneButton
                            : l10n.categoryActivationPayButton,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivationCheckItem extends StatelessWidget {
  const _ActivationCheckItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.check_rounded,
            size: 18,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

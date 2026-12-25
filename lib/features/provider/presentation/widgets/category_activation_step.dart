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

/// Unified Step 4 ("Your verification is complete") screen shared by BOTH
/// Individual and Company / Organisation registration flows.
///
/// Design invariants:
/// - Identical layout, neutral copy, pricing presentation, payment behaviour,
///   and button labels for both account types.
/// - Blue (`AppColors.accent`) verification indicators.
/// - Purple (`AppColors.proPurple`) activation and payment accents.
/// - Enforces account-level one-time activation across all identities: if the
///   account has already activated [categorySlug] under either identity, payment
///   is never requested again.
/// - Enforces Step 3 approval before payment can be initiated.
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
    this.onNotNow,
    this.previewMode = false,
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
  final VoidCallback? onNotNow;
  final bool previewMode;

  @override
  State<CategoryActivationStep> createState() => _CategoryActivationStepState();
}

class _CategoryActivationStepState extends State<CategoryActivationStep> {
  static const _verificationAccent = AppColors.accent;
  static const _activationAccent = AppColors.proPurple;

  ProviderCategoryRegistration? _registration;
  bool _accountAlreadyActivated = false;
  bool _loading = true;
  bool _checkingPayment = false;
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

      // Account-level entitlement check: if ANY registration for this category
      // is already activated under ANY identity, do not charge again.
      final categoryRegistrations = registrations
          .where((item) => item.categorySlug == widget.categorySlug)
          .toList();
      final activatedOnAccount = categoryRegistrations.any(
        (item) => item.activationActive,
      );
      final match = categoryRegistrations
              .where((item) => item.identityType == widget.providerType.name)
              .firstOrNull ??
          categoryRegistrations.firstOrNull;

      if (!mounted) return;
      setState(() {
        _registration = match;
        _accountAlreadyActivated = activatedOnAccount;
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

  Future<void> _verifyPendingPayment() async {
    if (widget.previewMode) return;
    final reference = _registration?.paymentReference;
    if (reference == null || reference.isEmpty || _checkingPayment) return;
    setState(() {
      _checkingPayment = true;
      _error = null;
    });
    try {
      await widget.providerRepository.verifyCategoryActivationPayment(
        paymentReference: reference,
      );
      await _loadRegistration();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = userFacingErrorMessage(error));
    } finally {
      if (mounted) setState(() => _checkingPayment = false);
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
    if (widget.previewMode) return;
    final registration = _registration;
    final amountMinor = registration?.activationPriceMinorUnits;
    if (registration == null ||
        _accountAlreadyActivated ||
        amountMinor == null ||
        amountMinor <= 0) {
      return;
    }
    final isApproved =
        widget.isVerified || registration.verificationStatus == 'approved';
    if (!isApproved) return;

    final l10n = AppLocalizations.of(context)!;
    final currencyCode = registration.currencyCode?.trim().toUpperCase();
    if (currencyCode == null || currencyCode.isEmpty) {
      return;
    }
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
      await _loadRegistration();
      if (_accountAlreadyActivated && mounted) {
        widget.onActivationCompleted?.call();
      }
    }
  }

  void _handleNotNow() {
    if (widget.onNotNow != null) {
      widget.onNotNow!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final text2 = colorScheme.onSurfaceVariant;
    final cardColor = colorScheme.surface;
    final cardBorder = colorScheme.outlineVariant;

    final categoryLabel = _displayCategoryName();
    final registration = _registration;
    final isAlreadyActive = _accountAlreadyActivated;
    final isVerified =
        widget.isVerified || registration?.verificationStatus == 'approved';
    final amountMinor = registration?.activationPriceMinorUnits;
    final currencyCode = registration?.currencyCode?.trim().toUpperCase();
    final hasCurrency = currencyCode != null && currencyCode.isNotEmpty;
    final hasPrice = amountMinor != null && amountMinor > 0 && hasCurrency;
    final hasPendingPayment = !isAlreadyActive &&
        registration?.paymentStatus == 'pending' &&
        (registration?.paymentReference?.isNotEmpty ?? false);
    final servicesLabel = widget.serviceNames.isNotEmpty
        ? widget.serviceNames.join(', ')
        : categoryLabel;

    final canPay = !widget.previewMode &&
        !_loading &&
        !isAlreadyActive &&
        isVerified &&
        hasPrice;

    final heading = isVerified || isAlreadyActive
        ? l10n.categoryActivationTitle
        : l10n.categoryActivationPendingTitle;
    final subtitle = isVerified || isAlreadyActive
        ? l10n.categoryActivationSubtitle
        : l10n.categoryActivationPendingSubtitle;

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
                providerType: ProviderCategoryType.company,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.categoryActivationStepLabel(
                  widget.step,
                  widget.totalSteps,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: _activationAccent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                heading,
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
                            color: _activationAccent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.category_rounded,
                            color: _activationAccent,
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: _verificationAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.categoryActivationAlreadyActive,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: _verificationAccent,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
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
                            color: _activationAccent.withValues(alpha: 0.7),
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
                            Flexible(
                              child: Text(
                                l10n.categoryActivationOneTimePayment,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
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
                    if (!isAlreadyActive && hasPendingPayment) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: widget.previewMode || _checkingPayment
                            ? null
                            : _verifyPendingPayment,
                        icon: _checkingPayment
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.sync_rounded, size: 16),
                        label: Text(l10n.categoryActivationCheckPaymentStatus),
                      ),
                    ],
                    if (!isAlreadyActive) ...[
                      const SizedBox(height: 14),
                      Text(
                        l10n.categoryActivationSeparateFromPlans,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: text2,
                          height: 1.35,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _ActivationCheckItem(
                iconColor:
                    isVerified || isAlreadyActive ? _verificationAccent : text2,
                text: isVerified || isAlreadyActive
                    ? l10n.categoryActivationCheckApproved
                    : l10n.categoryActivationCheckSubmitted,
              ),
              const SizedBox(height: 12),
              _ActivationCheckItem(
                iconColor: _verificationAccent,
                text: l10n.categoryActivationCheckServices(servicesLabel),
              ),
              const SizedBox(height: 12),
              _ActivationCheckItem(
                iconColor: _verificationAccent,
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _activationAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isAlreadyActive
                        ? widget.onActivationCompleted
                        : canPay
                            ? _openFlutterwavePaymentDrawer
                            : null,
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
                if (!isAlreadyActive) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _handleNotNow,
                      child: Text(l10n.categoryActivationNotNow),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivationCheckItem extends StatelessWidget {
  const _ActivationCheckItem({
    required this.text,
    required this.iconColor,
  });

  final String text;
  final Color iconColor;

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
            color: iconColor,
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

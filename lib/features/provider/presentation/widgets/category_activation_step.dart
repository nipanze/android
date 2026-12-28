import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/constants/app_constants.dart';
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

/// Unified Step 4 (final step) screen shared by BOTH Business / Organization
/// (purple) and Individual / Job (blue) provider-service wizards.
///
/// Renders ONE primary dynamic card driven strictly by backend registration,
/// verification, and payment statuses:
/// - State A (`submitted` / `underReview`): Pending Verification (no payment).
/// - State B (`approved`): Provider Verification Approved + activation price
///   and payment action.
/// - State C (`activated`): Category Successfully Activated! (`PAID & ACTIVATED`)
///   once backend confirms `activationActive == true`.
/// - `rejected`: Rejection status with reason and resubmission action.
///
/// Reuses existing configured pricing and Flutterwave checkout verification.
class CategoryActivationStep extends StatefulWidget {
  const CategoryActivationStep({
    super.key,
    required this.categorySlug,
    required this.providerType,
    required this.providerRepository,
    this.categoryName = '',
    this.serviceNames = const [],
    this.countryCode,
    this.step = 4,
    this.totalSteps = ProviderFlowProgress.defaultTotalSteps,
    this.scrollController,
    this.onActivationCompleted,
    this.onNotNow,
    this.onResubmit,
    this.allowActivationWithoutRoleApproval = false,
    this.previewMode = false,
    this.pollInterval = const Duration(seconds: 30),
  });

  final String categorySlug;
  final ProviderCategoryType providerType;
  final IProviderRepository providerRepository;
  final String categoryName;
  final List<String> serviceNames;
  final String? countryCode;
  final int step;
  final int totalSteps;
  final ScrollController? scrollController;
  final VoidCallback? onActivationCompleted;
  final VoidCallback? onNotNow;
  final VoidCallback? onResubmit;
  final bool allowActivationWithoutRoleApproval;
  final bool previewMode;
  final Duration pollInterval;

  @override
  State<CategoryActivationStep> createState() => _CategoryActivationStepState();
}

enum _LifecycleState {
  pending,
  underReview,
  approved,
  activated,
  rejected,
}

/// Shared semantic palette for the provider activation experience in Step 4.
class _CategoryActivationColors {
  static const teal = Color(0xFF0F766E);
  static const tealOnDark = Color(0xFF2DD4BF);
  static const approved = AppColors.success;
  static const paid = AppColors.success;
  static const activated = AppColors.success;
  static const paymentRequired = AppColors.warning;

  static Color tealForeground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? tealOnDark : teal;
}

class _CategoryActivationStepState extends State<CategoryActivationStep> {
  ProviderCategoryRegistration? _registration;
  bool _accountAlreadyActivated = false;
  bool _companyVerificationChecked = false;
  bool _companyDocsVerified = false;
  bool _companyDocsPending = false;
  bool _companyDocsRejected = false;
  String? _companyRejectReason;
  bool _loading = true;
  bool _checkingPayment = false;
  bool _paymentAttemptFailed = false;
  String? _error;
  Timer? _statusPollTimer;
  supabase.RealtimeChannel? _statusChannel;

  @override
  void initState() {
    super.initState();
    _loadRegistration();
    _subscribeToStatusChanges();
  }

  @override
  void dispose() {
    _statusPollTimer?.cancel();
    final channel = _statusChannel;
    if (channel != null) {
      unawaited(
        supabase.Supabase.instance.client
            .removeChannel(channel)
            .then<void>((_) {}),
      );
    }
    super.dispose();
  }

  void _subscribeToStatusChanges() {
    if (widget.previewMode) return;
    try {
      final client = supabase.Supabase.instance.client;
      final userId = client.auth.currentUser?.id;
      if (userId == null) return;
      _statusChannel = client
          .channel('category-activation:${widget.categorySlug}:$userId')
          .onPostgresChanges(
            event: supabase.PostgresChangeEvent.all,
            schema: 'public',
            table: 'provider_category_registrations',
            filter: supabase.PostgresChangeFilter(
              type: supabase.PostgresChangeFilterType.eq,
              column: 'user_id',
              value: userId,
            ),
            callback: (_) => unawaited(_loadRegistration(silent: true)),
          )
          .onPostgresChanges(
            event: supabase.PostgresChangeEvent.all,
            schema: 'public',
            table: TableNames.providerCompanyVerificationSubmissions,
            filter: supabase.PostgresChangeFilter(
              type: supabase.PostgresChangeFilterType.eq,
              column: 'user_id',
              value: userId,
            ),
            callback: (_) => unawaited(_loadRegistration(silent: true)),
          )
          .subscribe();
    } catch (_) {
      // Ignore when Supabase is not initialized (e.g. unit/widget tests).
    }
  }

  void _syncPolling(_LifecycleState state) {
    final shouldPoll = !widget.previewMode &&
        (state == _LifecycleState.pending ||
            state == _LifecycleState.underReview ||
            (state == _LifecycleState.approved &&
                _registration?.paymentStatus == 'pending'));
    if (shouldPoll && _statusPollTimer == null) {
      _statusPollTimer = Timer.periodic(widget.pollInterval, (_) {
        if (mounted && !_loading && !_checkingPayment) {
          unawaited(_loadRegistration(silent: true));
        }
      });
    } else if (!shouldPoll && _statusPollTimer != null) {
      _statusPollTimer?.cancel();
      _statusPollTimer = null;
    }
  }

  Future<void> _loadRegistration({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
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

      var companyVerificationChecked = false;
      var companyDocsVerified = false;
      var companyDocsPending = false;
      var companyDocsRejected = false;
      String? companyRejectReason;
      if (widget.providerType == ProviderCategoryType.company &&
          !widget.previewMode) {
        try {
          final client = supabase.Supabase.instance.client;
          final userId = client.auth.currentUser?.id;
          if (userId != null) {
            final rows = await client
                .from(TableNames.providerCompanyVerificationSubmissions)
                .select('document_type, status, reject_reason')
                .eq('user_id', userId)
                .eq('category_slug', widget.categorySlug);
            final docs = (rows as List).whereType<Map>().toList();
            final statuses = docs.map((row) => row['status']).toSet();
            final hasApprovedRegistration = docs.any((row) =>
                row['document_type'] == 'business_registration' &&
                row['status'] == 'approved');
            final hasApprovedLicence = docs.any((row) =>
                row['document_type'] == 'business_licence' &&
                row['status'] == 'approved');
            companyVerificationChecked = true;
            companyDocsPending = statuses.contains('pending');
            companyDocsRejected = statuses.contains('rejected');
            companyDocsVerified = !companyDocsPending &&
                !companyDocsRejected &&
                hasApprovedRegistration &&
                hasApprovedLicence;
            companyRejectReason = docs
                .where((row) => row['status'] == 'rejected')
                .map((row) => row['reject_reason']?.toString())
                .whereType<String>()
                .firstOrNull;
          }
        } catch (_) {
          // Ignore when Supabase is unavailable (e.g. widget tests).
        }
      }

      if (!mounted) return;
      setState(() {
        _registration = match;
        _accountAlreadyActivated = activatedOnAccount;
        _companyVerificationChecked = companyVerificationChecked;
        _companyDocsVerified = companyDocsVerified;
        _companyDocsPending = companyDocsPending;
        _companyDocsRejected = companyDocsRejected;
        _companyRejectReason = companyRejectReason;
        _loading = false;
        _error = null;
        if (activatedOnAccount) {
          _paymentAttemptFailed = false;
        }
      });
      _syncPolling(_resolveLifecycleState());
    } catch (error) {
      if (!mounted) return;
      if (!silent) {
        setState(() {
          _loading = false;
          _error = userFacingErrorMessage(error);
        });
      }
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

  _LifecycleState _resolveLifecycleState() {
    if (_accountAlreadyActivated) {
      return _LifecycleState.activated;
    }
    if (widget.providerType == ProviderCategoryType.company &&
        _companyVerificationChecked) {
      if (_companyDocsRejected) {
        return _LifecycleState.rejected;
      }
      if (_companyDocsPending || !_companyDocsVerified) {
        return _LifecycleState.pending;
      }
    }
    final status = _registration?.verificationStatus;
    if (status == 'approved') {
      return _LifecycleState.approved;
    }
    if (status == 'rejected' || status == 'changes_required') {
      return _LifecycleState.rejected;
    }
    if (widget.allowActivationWithoutRoleApproval) {
      return _LifecycleState.approved;
    }
    return switch (status) {
      'under_review' || 'in_review' => _LifecycleState.underReview,
      _ => _LifecycleState.pending,
    };
  }

  String _formatAmount(
    int amountMinorUnits,
    String currencyCode, {
    String? currencySymbol,
  }) {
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
    final symbol = currencySymbol?.trim();
    final symbolSuffix = symbol != null && symbol.isNotEmpty && symbol != code
        ? ' ($symbol)'
        : '';
    return '$code $value$fraction$symbolSuffix';
  }

  CountryInfo _resolveCountryForCurrency(String? currencyCode) {
    final marketCode = _registration?.countryCode ?? widget.countryCode;
    if (marketCode != null && marketCode.isNotEmpty) {
      return EastAfricaCountries.findByCode(marketCode);
    }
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
    if (_resolveLifecycleState() != _LifecycleState.approved) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final currencyCode = registration.currencyCode?.trim().toUpperCase();
    if (currencyCode == null || currencyCode.isEmpty) {
      return;
    }
    final priceFormatted = _formatAmount(
      amountMinor,
      currencyCode,
      currencySymbol: registration.currencySymbol,
    );
    final categoryLabel = _displayCategoryName();
    final country = _resolveCountryForCurrency(currencyCode);

    setState(() {
      _paymentAttemptFailed = false;
      _error = null;
    });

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

    if (!mounted) return;
    if (paid == true) {
      final reference = _registration?.paymentReference;
      if (reference != null && reference.isNotEmpty) {
        try {
          await widget.providerRepository.verifyCategoryActivationPayment(
            paymentReference: reference,
          );
        } catch (_) {
          // Reload below reflects authoritative backend status.
        }
      }
      await _loadRegistration();
    } else {
      // Payment failed or was cancelled: keep approved state and allow retry.
      setState(() => _paymentAttemptFailed = true);
      await _loadRegistration(silent: true);
    }
  }

  void _handleReturnToServices() {
    if (widget.onActivationCompleted != null) {
      widget.onActivationCompleted!();
      return;
    }
    if (widget.onNotNow != null) {
      widget.onNotNow!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleNotNow() {
    if (widget.onNotNow != null) {
      widget.onNotNow!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleResubmit() {
    if (widget.onResubmit != null) {
      widget.onResubmit!();
      return;
    }
    _handleNotNow();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final cardColor = colorScheme.surface;
    final cardBorder = colorScheme.outlineVariant;
    const activationAccent = _CategoryActivationColors.teal;

    final categoryLabel = _displayCategoryName();
    final registration = _registration;
    final state = _resolveLifecycleState();
    final isActivated = state == _LifecycleState.activated;
    final isApproved = state == _LifecycleState.approved;
    final isRejected = state == _LifecycleState.rejected;
    final isPending = state == _LifecycleState.pending ||
        state == _LifecycleState.underReview;

    final amountMinor = registration?.activationPriceMinorUnits;
    final currencyCode = registration?.currencyCode?.trim().toUpperCase();
    final hasCurrency = currencyCode != null && currencyCode.isNotEmpty;
    final hasPrice = amountMinor != null && amountMinor > 0 && hasCurrency;
    final hasPendingPayment = !isActivated &&
        registration?.paymentStatus == 'pending' &&
        (registration?.paymentReference?.isNotEmpty ?? false);

    final canPay = !widget.previewMode &&
        !_loading &&
        !isActivated &&
        isApproved &&
        hasPrice;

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
              const SizedBox(height: 18),
              // ── One Dynamic Final-Step Lifecycle Card ────────────────────
              _DynamicLifecycleCard(
                state: state,
                loading: _loading,
                checkingPayment: _checkingPayment,
                paymentAttemptFailed: _paymentAttemptFailed,
                hasPrice: hasPrice,
                hasPendingPayment: hasPendingPayment,
                formattedPrice: hasPrice
                    ? _formatAmount(
                        amountMinor,
                        currencyCode,
                        currencySymbol: registration?.currencySymbol,
                      )
                    : null,
                categoryLabel: categoryLabel,
                accentColor: activationAccent,
                rejectionReason: _companyDocsRejected &&
                        (_companyRejectReason?.trim().isNotEmpty ?? false)
                    ? _companyRejectReason
                    : registration?.verificationReason,
                errorMessage: _error,
                onRefreshStatus: _loadRegistration,
                onVerifyPendingPayment:
                    widget.previewMode ? null : _verifyPendingPayment,
                onResubmit: isRejected ? _handleResubmit : null,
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
                if (isActivated)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: activationAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handleReturnToServices,
                      child: Text(l10n.providerActionManageServices),
                    ),
                  )
                else if (isApproved) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: activationAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: canPay ? _openFlutterwavePaymentDrawer : null,
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l10n.categoryActivationPayButton),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _handleNotNow,
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.onSurfaceVariant,
                      ),
                      child: Text(l10n.categoryActivationNotNow),
                    ),
                  ),
                ] else if (isRejected) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: activationAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handleResubmit,
                      child: Text(l10n.kycGateResubmitCta),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _handleNotNow,
                      child: Text(l10n.providerFinalReturnToServices),
                    ),
                  ),
                ] else if (isPending) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.onSurface,
                        side: BorderSide(color: cardBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handleNotNow,
                      child: Text(
                        l10n.providerFinalBackToServices,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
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

class _DynamicLifecycleCard extends StatelessWidget {
  const _DynamicLifecycleCard({
    required this.state,
    required this.loading,
    required this.checkingPayment,
    required this.paymentAttemptFailed,
    required this.hasPrice,
    required this.hasPendingPayment,
    required this.formattedPrice,
    required this.categoryLabel,
    required this.accentColor,
    required this.onRefreshStatus,
    this.rejectionReason,
    this.errorMessage,
    this.onVerifyPendingPayment,
    this.onResubmit,
  });

  final _LifecycleState state;
  final bool loading;
  final bool checkingPayment;
  final bool paymentAttemptFailed;
  final bool hasPrice;
  final bool hasPendingPayment;
  final String? formattedPrice;
  final String categoryLabel;
  final Color accentColor;
  final VoidCallback onRefreshStatus;
  final String? rejectionReason;
  final String? errorMessage;
  final VoidCallback? onVerifyPendingPayment;
  final VoidCallback? onResubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final cardColor = colorScheme.surface;
    final cardBorder = colorScheme.outlineVariant;
    final text2 = colorScheme.onSurfaceVariant;

    final tealFg = _CategoryActivationColors.tealForeground(context);
    final (statusColor, icon, badgeIcon, badgeText, title, message) =
        switch (state) {
      _LifecycleState.activated => (
          _CategoryActivationColors.approved,
          Icons.verified_user_rounded,
          Icons.check_rounded,
          l10n.companyEvidenceApproved,
          l10n.providerFinalApprovedTitle,
          l10n.providerFinalActivatedMessage,
        ),
      _LifecycleState.approved => (
          _CategoryActivationColors.approved,
          Icons.verified_user_rounded,
          Icons.check_rounded,
          l10n.companyEvidenceApproved,
          l10n.providerFinalApprovedTitle,
          l10n.providerFinalApprovedMessage,
        ),
      _LifecycleState.underReview => (
          AppColors.warning,
          Icons.schedule_rounded,
          null,
          l10n.providerCapabilityPendingReview,
          l10n.providerFinalPendingTitle,
          l10n.providerFinalPendingMessage,
        ),
      _LifecycleState.rejected => (
          AppColors.danger,
          Icons.cancel_rounded,
          Icons.close_rounded,
          l10n.companyEvidenceRejected,
          l10n.kycGateRejectedTitle,
          rejectionReason != null && rejectionReason!.trim().isNotEmpty
              ? rejectionReason!.trim()
              : l10n.kycGateRejectedBody,
        ),
      _LifecycleState.pending => (
          AppColors.warning,
          Icons.schedule_rounded,
          null,
          l10n.providerCapabilityPendingReview,
          l10n.providerFinalPendingTitle,
          l10n.providerFinalPendingMessage,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: cardBorder),
        borderRadius: BorderRadius.circular(18),
      ),
      child: loading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: statusColor, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (badgeIcon != null) ...[
                              Icon(badgeIcon, size: 13, color: statusColor),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                badgeText,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                if (state == _LifecycleState.activated) ...[
                  const SizedBox(height: 10),
                  _StatusChip(
                    icon: Icons.check_rounded,
                    label: l10n.providerFinalActivatedLabel,
                    color: _CategoryActivationColors.activated,
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: text2,
                    height: 1.45,
                  ),
                ),

                // ── STATE A: Pending / Under review next steps ───────────
                if (state == _LifecycleState.pending ||
                    state == _LifecycleState.underReview) ...[
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.35),
                      border: Border.all(color: cardBorder),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.whatHappensNext,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final stepText in [
                          l10n.providerFinalNextStep1,
                          l10n.providerFinalNextStep2,
                          l10n.providerFinalNextStep3,
                        ]) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              stepText,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: text2,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                // ── STATE B & C: Approved / Activated fee card ─────────────
                if (state == _LifecycleState.approved ||
                    state == _LifecycleState.activated) ...[
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _CategoryActivationColors.teal
                          .withValues(alpha: 0.06),
                      border: Border.all(
                        color: _CategoryActivationColors.teal,
                        width: 1.2,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.categoryActivationFeeTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: tealFg,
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
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: (state == _LifecycleState.activated
                                        ? _CategoryActivationColors.paid
                                        : _CategoryActivationColors
                                            .paymentRequired)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    state == _LifecycleState.activated
                                        ? Icons.check_rounded
                                        : hasPendingPayment
                                            ? Icons.schedule_rounded
                                            : Icons.priority_high_rounded,
                                    size: 13,
                                    color: state == _LifecycleState.activated
                                        ? _CategoryActivationColors.paid
                                        : _CategoryActivationColors
                                            .paymentRequired,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    state == _LifecycleState.activated
                                        ? l10n.providerFinalPaidLabel
                                        : hasPendingPayment
                                            ? l10n.providerFinalPaymentPending
                                            : l10n.providerFinalPaymentRequired,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: state == _LifecycleState.activated
                                          ? _CategoryActivationColors.paid
                                          : _CategoryActivationColors
                                              .paymentRequired,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (hasPrice && formattedPrice != null)
                          Text(
                            formattedPrice!,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          )
                        else if (state == _LifecycleState.approved) ...[
                          Text(
                            errorMessage ??
                                l10n.categoryActivationPriceUnavailable,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: errorMessage != null
                                  ? colorScheme.error
                                  : text2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: onRefreshStatus,
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: Text(l10n.categoryActivationRetry),
                          ),
                        ],
                        if (state == _LifecycleState.approved &&
                            paymentAttemptFailed) ...[
                          const SizedBox(height: 12),
                          Text(
                            l10n.providerFinalPaymentFailed,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.warning,
                              height: 1.35,
                            ),
                          ),
                        ],
                        if (state == _LifecycleState.approved &&
                            hasPendingPayment &&
                            onVerifyPendingPayment != null) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed:
                                checkingPayment ? null : onVerifyPendingPayment,
                            icon: checkingPayment
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.sync_rounded, size: 16),
                            label: Text(
                              l10n.categoryActivationCheckPaymentStatus,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          l10n.categoryActivationSeparateFromPlans,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: text2,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // ── Rejected state retry/resubmit action ───────────────────
                if (state == _LifecycleState.rejected &&
                    onResubmit != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: onResubmit,
                    icon: const Icon(Icons.upload_file_rounded, size: 16),
                    label: Text(l10n.kycGateResubmitCta),
                  ),
                ],
              ],
            ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

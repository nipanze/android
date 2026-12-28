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
      if (_companyDocsVerified) {
        return _LifecycleState.approved;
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
    final barBackground = theme.scaffoldBackgroundColor;
    final barBorder = colorScheme.outlineVariant;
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
    final formattedPrice = hasPrice
        ? _formatAmount(
            amountMinor,
            currencyCode,
            currencySymbol: registration?.currencySymbol,
          )
        : null;
    final hasPendingPayment = !isActivated &&
        registration?.paymentStatus == 'pending' &&
        (registration?.paymentReference?.isNotEmpty ?? false);

    final canPay = !widget.previewMode &&
        !_loading &&
        !_checkingPayment &&
        !isActivated &&
        isApproved &&
        hasPrice;

    final segmentColor = isActivated
        ? null
        : isApproved
            ? activationAccent
            : isRejected
                ? AppColors.danger
                : AppColors.warning;

    final rejectionReason = _companyDocsRejected &&
            (_companyRejectReason?.trim().isNotEmpty ?? false)
        ? _companyRejectReason!.trim()
        : (registration?.verificationReason?.trim().isNotEmpty ?? false)
            ? registration!.verificationReason!.trim()
            : l10n.kycGateRejectedBody;

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              ProviderFlowProgress(
                step: widget.step,
                totalSteps: widget.totalSteps,
                providerType: widget.providerType,
                activeSegmentColor: segmentColor,
              ),
              const SizedBox(height: 22),
              _Step4TimelineBody(
                state: state,
                loading: _loading,
                checkingPayment: _checkingPayment,
                paymentAttemptFailed: _paymentAttemptFailed,
                hasPrice: hasPrice,
                hasPendingPayment: hasPendingPayment,
                formattedPrice: formattedPrice,
                categoryLabel: categoryLabel,
                rejectionReason: rejectionReason,
                errorMessage: _error,
                onRefreshStatus: _loadRegistration,
                onVerifyPendingPayment:
                    widget.previewMode ? null : _verifyPendingPayment,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: barBackground,
              border: Border(top: BorderSide(color: barBorder)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: isActivated
                  ? FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: activationAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handleReturnToServices,
                      child: Text(
                        l10n.providerActionManageServices,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    )
                  : isApproved
                      ? FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: activationAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed:
                              canPay ? _openFlutterwavePaymentDrawer : null,
                          child: _loading || _checkingPayment
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  l10n.providerStep4PayToActivate,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        )
                      : isRejected
                          ? OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colorScheme.onSurface,
                                side: BorderSide(color: barBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _handleResubmit,
                              child: Text(
                                l10n.providerStep4UpdateDocuments,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : isPending
                              ? OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: colorScheme.onSurface,
                                    side: BorderSide(color: barBorder),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _handleNotNow,
                                  child: Text(
                                    l10n.providerFinalBackToServices,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class _Step4TimelineBody extends StatelessWidget {
  const _Step4TimelineBody({
    required this.state,
    required this.loading,
    required this.checkingPayment,
    required this.paymentAttemptFailed,
    required this.hasPrice,
    required this.hasPendingPayment,
    required this.formattedPrice,
    required this.categoryLabel,
    required this.rejectionReason,
    required this.onRefreshStatus,
    this.errorMessage,
    this.onVerifyPendingPayment,
  });

  final _LifecycleState state;
  final bool loading;
  final bool checkingPayment;
  final bool paymentAttemptFailed;
  final bool hasPrice;
  final bool hasPendingPayment;
  final String? formattedPrice;
  final String categoryLabel;
  final String rejectionReason;
  final String? errorMessage;
  final VoidCallback onRefreshStatus;
  final VoidCallback? onVerifyPendingPayment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    }

    final isActivated = state == _LifecycleState.activated;
    final isApproved = state == _LifecycleState.approved;
    final isRejected = state == _LifecycleState.rejected;

    final String heading;
    final String subtitle;
    if (isActivated) {
      heading = l10n.providerStep4ActivatedTitle;
      subtitle = l10n.providerStep4ActivatedSubtitle(categoryLabel);
    } else if (isApproved) {
      heading = l10n.providerStep4ApprovedTitle;
      subtitle = l10n.providerStep4ApprovedSubtitle;
    } else if (isRejected) {
      heading = l10n.providerStep4RejectedTitle;
      subtitle = l10n.providerStep4RejectedSubtitle(rejectionReason);
    } else {
      heading = l10n.providerStep4UnderReviewTitle;
      subtitle = l10n.providerStep4UnderReviewSubtitle;
    }

    final mutedColor = colorScheme.onSurfaceVariant;
    final lineMuted = colorScheme.outlineVariant;
    final tealFg = _CategoryActivationColors.tealForeground(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: mutedColor,
            height: 1.4,
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.error.withValues(alpha: 0.1),
              border: Border.all(
                color: colorScheme.error.withValues(alpha: 0.35),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded,
                    size: 18, color: colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRefreshStatus,
                  child: Text(l10n.categoryActivationRetry),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 28),
        // Node 1: Verification
        _TimelineStepRow(
          icon: isActivated || isApproved
              ? Icons.check_rounded
              : isRejected
                  ? Icons.close_rounded
                  : Icons.schedule_rounded,
          iconColor: isActivated || isApproved
              ? _CategoryActivationColors.approved
              : isRejected
                  ? AppColors.danger
                  : AppColors.warning,
          title: l10n.providerStep4VerificationLabel,
          description: isActivated || isApproved
              ? l10n.companyEvidenceApproved
              : isRejected
                  ? l10n.providerStep4NotApproved
                  : l10n.providerCapabilityPendingReview,
          lineColor: isActivated || isApproved
              ? _CategoryActivationColors.approved.withValues(alpha: 0.55)
              : lineMuted,
          isLast: false,
        ),
        // Node 2: Payment
        _TimelineStepRow(
          icon: isActivated
              ? Icons.check_rounded
              : isApproved
                  ? Icons.credit_card_rounded
                  : Icons.lock_outline_rounded,
          iconColor: isActivated
              ? _CategoryActivationColors.paid
              : isApproved
                  ? tealFg
                  : mutedColor,
          title: l10n.providerStep4PaymentLabel,
          description: isActivated
              ? (formattedPrice != null
                  ? l10n.providerStep4PaidAmount(formattedPrice!)
                  : l10n.providerStep4Paid)
              : isApproved
                  ? (hasPendingPayment
                      ? l10n.providerFinalPaymentPending
                      : l10n.providerFinalPaymentRequired)
                  : isRejected
                      ? l10n.providerStep4AvailableAfterApproval
                      : l10n.providerStep4PriceAfterApproval,
          lineColor: isActivated
              ? _CategoryActivationColors.paid.withValues(alpha: 0.55)
              : lineMuted,
          isLast: false,
          dimmed: !isActivated && !isApproved,
          extra: isApproved
              ? _PaymentPriceCard(
                  hasPrice: hasPrice,
                  formattedPrice: formattedPrice,
                  hasPendingPayment: hasPendingPayment,
                  checkingPayment: checkingPayment,
                  paymentAttemptFailed: paymentAttemptFailed,
                  onRefreshStatus: onRefreshStatus,
                  onVerifyPendingPayment: onVerifyPendingPayment,
                )
              : null,
        ),
        // Node 3: Activation
        _TimelineStepRow(
          icon: isActivated
              ? Icons.check_rounded
              : Icons.lock_outline_rounded,
          iconColor: isActivated
              ? _CategoryActivationColors.activated
              : mutedColor,
          title: l10n.providerStep4ActivationLabel,
          description: isActivated
              ? l10n.providerStep4Activated
              : isApproved
                  ? l10n.providerStep4StartsAfterPayment
                  : categoryLabel,
          lineColor: lineMuted,
          isLast: true,
          dimmed: !isActivated,
        ),
      ],
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.lineColor,
    required this.isLast,
    this.dimmed = false,
    this.extra,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final Color lineColor;
  final bool isLast;
  final bool dimmed;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final titleColor =
        dimmed ? colorScheme.onSurface.withValues(alpha: 0.55) : colorScheme.onSurface;
    final descColor = dimmed
        ? colorScheme.onSurfaceVariant.withValues(alpha: 0.65)
        : colorScheme.onSurfaceVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: dimmed ? 0.12 : 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 17, color: iconColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: lineColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: descColor,
                      height: 1.35,
                    ),
                  ),
                  if (extra != null) ...[
                    const SizedBox(height: 12),
                    extra!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentPriceCard extends StatelessWidget {
  const _PaymentPriceCard({
    required this.hasPrice,
    required this.formattedPrice,
    required this.hasPendingPayment,
    required this.checkingPayment,
    required this.paymentAttemptFailed,
    required this.onRefreshStatus,
    this.onVerifyPendingPayment,
  });

  final bool hasPrice;
  final String? formattedPrice;
  final bool hasPendingPayment;
  final bool checkingPayment;
  final bool paymentAttemptFailed;
  final VoidCallback onRefreshStatus;
  final VoidCallback? onVerifyPendingPayment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    const teal = _CategoryActivationColors.teal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.1),
        border: Border.all(color: teal, width: 1.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasPrice && formattedPrice != null) ...[
            Text(
              formattedPrice!,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.providerStep4OneTimeSeparate,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ] else ...[
            Text(
              l10n.categoryActivationPriceUnavailable,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onRefreshStatus,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(l10n.categoryActivationRetry),
            ),
          ],
          if (hasPendingPayment && onVerifyPendingPayment != null) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: checkingPayment ? null : onVerifyPendingPayment,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor:
                    _CategoryActivationColors.tealForeground(context),
              ),
              icon: checkingPayment
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded, size: 16),
              label: Text(l10n.categoryActivationCheckPaymentStatus),
            ),
          ],
          if (paymentAttemptFailed) ...[
            const SizedBox(height: 10),
            Text(
              l10n.providerFinalPaymentFailed,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.warning,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

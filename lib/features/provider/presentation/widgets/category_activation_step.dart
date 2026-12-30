import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/country_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/platform/hosted_checkout_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../pricing/presentation/widgets/flutterwave_checkout_sheet.dart';
import '../../domain/entities/provider_capability.dart';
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
/// Reuses existing configured pricing and payment checkout verification.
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
    this.launchCheckout,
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
  final Future<bool> Function(Uri uri)? launchCheckout;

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

class _CategoryActivationStepState extends State<CategoryActivationStep>
    with WidgetsBindingObserver {
  ProviderCategoryRegistration? _registration;
  bool _accountAlreadyActivated = false;
  bool _companyVerificationChecked = false;
  bool _companyDocsVerified = false;
  bool _companyDocsPending = false;
  bool _companyDocsRejected = false;
  String? _companyRejectReason;
  List<Map<String, dynamic>> _companyProofRows = const [];
  List<ProviderCapability> _proofCapabilities = const [];
  bool _loading = true;
  bool _checkingPayment = false;
  bool _paymentAttemptFailed = false;
  String? _error;
  Timer? _statusPollTimer;
  supabase.RealtimeChannel? _statusChannel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadRegistration();
    _subscribeToStatusChanges();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _registration?.paymentStatus == 'pending') {
      unawaited(_verifyPendingPayment());
    }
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
          .onPostgresChanges(
            event: supabase.PostgresChangeEvent.all,
            schema: 'public',
            table: TableNames.providerCapabilities,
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
          if (_registration?.paymentStatus == 'pending' &&
              (_registration?.paymentReference?.isNotEmpty ?? false)) {
            unawaited(_verifyPendingPayment());
          } else {
            unawaited(_loadRegistration(silent: true));
          }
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

      var proofLoadError = '';
      var proofCapabilities = <ProviderCapability>[];
      try {
        final capabilities =
            await widget.providerRepository.getProviderCapabilities();
        proofCapabilities = capabilities.where((capability) {
          if (capability.categorySlug != widget.categorySlug) return false;
          if (capability.isWork) {
            if (widget.providerType != ProviderCategoryType.individual) {
              return false;
            }
            return capability.verificationPolicy ==
                    ProviderVerificationPolicy.requiredProof ||
                capability.roleQualificationClaims.any(
                  (claim) => claim['is_required_proof'] == true,
                );
          }
          return capability.verificationPolicy ==
                  ProviderVerificationPolicy.requiredProof &&
              (capability.identityType == null ||
                  capability.identityType == widget.providerType.name);
        }).toList();
      } catch (error) {
        proofLoadError = userFacingErrorMessage(error);
      }

      var companyVerificationChecked = false;
      var companyDocsVerified = false;
      var companyDocsPending = false;
      var companyDocsRejected = false;
      String? companyRejectReason;
      var companyProofRows = <Map<String, dynamic>>[];
      if (widget.providerType == ProviderCategoryType.company &&
          !widget.previewMode) {
        try {
          final client = supabase.Supabase.instance.client;
          final userId = client.auth.currentUser?.id;
          if (userId != null) {
            final rows = await client
                .from(TableNames.providerCompanyVerificationSubmissions)
                .select('document_type, file_name, status, reject_reason')
                .eq('user_id', userId)
                .eq('category_slug', widget.categorySlug);
            final docs = (rows as List).whereType<Map>().toList();
            companyProofRows = docs.map(Map<String, dynamic>.from).toList();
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
        } catch (error) {
          final message = userFacingErrorMessage(error);
          proofLoadError =
              proofLoadError.isEmpty ? message : '$proofLoadError\n$message';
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
        _companyProofRows = companyProofRows;
        _proofCapabilities = proofCapabilities;
        _loading = false;
        _error = proofLoadError.isEmpty ? null : proofLoadError;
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
      final result =
          await widget.providerRepository.verifyCategoryActivationPayment(
        paymentReference: reference,
      );
      final paymentStatus = result['status']?.toString();
      if (result['verified'] != true &&
          (paymentStatus == 'failed' || paymentStatus == 'cancelled')) {
        _paymentAttemptFailed = true;
      }
      await _loadRegistration(silent: true);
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
    if (_hasRequiredProofPending) {
      return _LifecycleState.underReview;
    }
    if (_hasRequiredProofRejected) {
      return _LifecycleState.rejected;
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

  bool get _hasRequiredProofPending => _proofCapabilities.any((capability) =>
      (capability.verificationPolicy ==
              ProviderVerificationPolicy.requiredProof &&
          (capability.pendingEvidenceCount > 0 ||
              capability.status == ProviderCapabilityStatus.pendingReview)) ||
      capability.roleQualificationClaims.any((claim) =>
          claim['is_required_proof'] == true &&
          claim['status'] == 'pending_review'));

  bool get _hasRequiredProofRejected => _proofCapabilities.any((capability) =>
      (capability.verificationPolicy ==
              ProviderVerificationPolicy.requiredProof &&
          (capability.rejectedEvidenceCount > 0 ||
              capability.status == ProviderCapabilityStatus.rejected)) ||
      capability.roleQualificationClaims.any((claim) =>
          claim['is_required_proof'] == true && claim['status'] == 'rejected'));

  String? get _proofRejectionReason {
    for (final capability in _proofCapabilities) {
      if (capability.verificationPolicy ==
              ProviderVerificationPolicy.requiredProof &&
          capability.rejectedEvidenceCount > 0) {
        final reason = capability.latestRejectReason?.trim();
        if (reason != null && reason.isNotEmpty) return reason;
      }
      for (final claim in capability.roleQualificationClaims) {
        if (claim['is_required_proof'] != true ||
            claim['status'] != 'rejected') {
          continue;
        }
        final reason = claim['reject_reason']?.toString().trim();
        if (reason != null && reason.isNotEmpty) return reason;
      }
    }
    return null;
  }

  String _formatAmount(
    int amountMinorUnits,
    String currencyCode,
  ) {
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

  String _displayCategoryName() {
    final label = widget.categoryName.trim();
    if (label.isNotEmpty) return label;
    return widget.categorySlug
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Future<void> _startCategoryActivationCheckout() async {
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

    final currencyCode = registration.currencyCode?.trim().toUpperCase();
    if (currencyCode == null || currencyCode.isEmpty) {
      return;
    }

    final country = EastAfricaCountries.findByCode(
      registration.countryCode ??
          widget.countryCode ??
          EastAfricaCountries.all
              .where((item) => item.currency.toUpperCase() == currencyCode)
              .firstOrNull
              ?.code,
    );
    final l10n = AppLocalizations.of(context)!;
    final categoryLabel = _displayCategoryName();

    final launchedCheckout = await FlutterwaveCheckoutSheet.show(
      context,
      plan: SubscriptionPlan.provider,
      priceFormatted: _formatAmount(amountMinor, currencyCode),
      priceMinorUnits: amountMinor,
      country: country,
      orderTitle: l10n.providerStep4OneTimeSeparate,
      orderSubtitle: categoryLabel,
      processingFinalStepLabel: l10n.categoryActivationProcessingStep,
      redirectMode: true,
      onExecutePayment: () async {
        if (!mounted) return null;
        setState(() {
          _checkingPayment = true;
          _paymentAttemptFailed = false;
          _error = null;
        });
        try {
          final payment =
              await widget.providerRepository.createCategoryActivationPayment(
            categorySlug: widget.categorySlug,
            identityType: widget.providerType.name,
          );
          final status = payment['status']?.toString();
          final reference = payment['provider_tx_ref']?.toString();

          if (status == 'already_activated' || status == 'payment_confirmed') {
            if (reference != null && reference.isNotEmpty) {
              await widget.providerRepository.verifyCategoryActivationPayment(
                paymentReference: reference,
              );
            }
            return reference;
          }
          if (status != 'pending' || reference == null || reference.isEmpty) {
            throw StateError('Could not create the category activation payment.');
          }

          final checkout = await widget.providerRepository
              .initializeCategoryActivationCheckout(
            paymentReference: reference,
          );
          final checkoutUrl = checkout['payment_link']?.toString();
          if (checkoutUrl != null && checkoutUrl.isNotEmpty) {
            final uri = Uri.tryParse(checkoutUrl);
            if (uri == null ||
                uri.scheme != 'https' ||
                !(uri.host == 'pesajet.com' ||
                    uri.host.endsWith('.pesajet.com') ||
                    uri.host == 'flutterwave.com' ||
                    uri.host.endsWith('.flutterwave.com'))) {
              throw StateError('Payment gateway returned an invalid checkout link.');
            }
            final launched = widget.launchCheckout != null
                ? await widget.launchCheckout!(uri)
                : await launchHostedCheckout(uri);
            if (!launched) {
              throw StateError('Could not open payment checkout.');
            }
          }
          return reference;
        } finally {
          if (mounted) setState(() => _checkingPayment = false);
        }
      },
    );

    if (!mounted) return;
    if (launchedCheckout == true) {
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
        !hasPendingPayment &&
        hasPrice;

    final segmentColor = isActivated
        ? null
        : isApproved
            ? activationAccent
            : isRejected
                ? AppColors.danger
                : AppColors.warning;

    final registrationRejectionReason =
        registration?.verificationReason?.trim();
    final companyRejectionReason = _companyDocsRejected &&
            (_companyRejectReason?.trim().isNotEmpty ?? false)
        ? _companyRejectReason!.trim()
        : null;
    final rejectionReason = companyRejectionReason ??
        _proofRejectionReason ??
        (registrationRejectionReason?.isNotEmpty == true
            ? registrationRejectionReason
            : null) ??
        l10n.kycGateRejectedBody;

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
                proofCapabilities: _proofCapabilities,
                companyProofRows: _companyProofRows,
                errorMessage: _error,
                onRefreshStatus: _loadRegistration,
                onVerifyPendingPayment:
                    widget.previewMode ? null : _verifyPendingPayment,
                onResumePendingPayment:
                    widget.previewMode ? null : _startCategoryActivationCheckout,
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
                          onPressed: hasPendingPayment
                              ? (widget.previewMode
                                  ? null
                                  : () => unawaited(_verifyPendingPayment()))
                              : (canPay
                                  ? _startCategoryActivationCheckout
                                  : null),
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
                                  hasPendingPayment
                                      ? l10n
                                          .categoryActivationCheckPaymentStatus
                                      : formattedPrice == null
                                          ? l10n.providerStep4PayToActivate
                                          : l10n.providerStep4PayAmount(
                                              formattedPrice,
                                            ),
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
    required this.proofCapabilities,
    required this.companyProofRows,
    required this.onRefreshStatus,
    this.errorMessage,
    this.onVerifyPendingPayment,
    this.onResumePendingPayment,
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
  final List<ProviderCapability> proofCapabilities;
  final List<Map<String, dynamic>> companyProofRows;
  final String? errorMessage;
  final VoidCallback onRefreshStatus;
  final VoidCallback? onVerifyPendingPayment;
  final VoidCallback? onResumePendingPayment;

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
          extra: proofCapabilities.isEmpty && companyProofRows.isEmpty
              ? null
              : _ProofReviewDetails(
                  capabilities: proofCapabilities,
                  companyRows: companyProofRows,
                ),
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
                  onResumePendingPayment: onResumePendingPayment,
                )
              : null,
        ),
        // Node 3: Activation
        _TimelineStepRow(
          icon: isActivated ? Icons.check_rounded : Icons.lock_outline_rounded,
          iconColor:
              isActivated ? _CategoryActivationColors.activated : mutedColor,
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

class _ProofReviewDetails extends StatelessWidget {
  const _ProofReviewDetails({
    required this.capabilities,
    required this.companyRows,
  });

  final List<ProviderCapability> capabilities;
  final List<Map<String, dynamic>> companyRows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = <_ProofReviewItem>[];
    final seenKeys = <(String, _ProofReviewStatus, String)>{};

    void addItem(_ProofReviewItem item) {
      final key = (
        item.title.trim().toLowerCase(),
        item.status,
        (item.reason ?? '').trim().toLowerCase(),
      );
      if (seenKeys.add(key)) {
        items.add(item);
      }
    }

    for (final row in companyRows) {
      final documentType = row['document_type']?.toString();
      if (documentType == null || documentType.isEmpty) continue;
      addItem(
        _ProofReviewItem(
          title: [
            _humanizeProofName(documentType),
            row['file_name']?.toString(),
          ]
              .whereType<String>()
              .where((value) => value.trim().isNotEmpty)
              .join(' · '),
          status: _proofStatus(row['status']?.toString(), submitted: true),
          reason: row['reject_reason']?.toString(),
        ),
      );
    }

    for (final capability in capabilities) {
      if (capability.isWork) {
        final workRequiresProof = capability.verificationPolicy ==
                ProviderVerificationPolicy.requiredProof ||
            capability.roleQualificationClaims
                .any((claim) => claim['is_required_proof'] == true);
        if (!workRequiresProof) continue;

        final proofClaims = capability.roleQualificationClaims
            .where(
              (claim) => claim['is_required_proof'] == true,
            )
            .toList();
        if (proofClaims.isNotEmpty) {
          for (final claim in proofClaims) {
            final qualificationName = claim['qualification_name']?.toString() ??
                claim['qualification_slug']?.toString() ??
                l10n.providerPolicyProofRequired;
            final hasEvidence = claim['has_evidence'] == true ||
                claim['evidence_url']?.toString().isNotEmpty == true;
            addItem(
              _ProofReviewItem(
                title:
                    '${capability.capabilityName ?? capability.capabilitySlug} · '
                    '$qualificationName',
                status: _proofStatus(
                  claim['status']?.toString(),
                  submitted: hasEvidence,
                ),
                reason: claim['reject_reason']?.toString(),
              ),
            );
          }
          continue;
        }
        final hasRequiredProof = capability.verificationPolicy ==
            ProviderVerificationPolicy.requiredProof;
        final evidenceCount = capability.pendingEvidenceCount +
            capability.approvedEvidenceCount +
            capability.rejectedEvidenceCount +
            capability.expiredEvidenceCount;
        final submitted = evidenceCount > 0 ||
            (capability.evidenceUrl?.isNotEmpty ?? false) ||
            capability.status == ProviderCapabilityStatus.pendingReview ||
            capability.status == ProviderCapabilityStatus.rejected ||
            capability.isVerified;
        final status = capability.pendingEvidenceCount > 0 ||
                capability.status == ProviderCapabilityStatus.pendingReview
            ? _ProofReviewStatus.pending
            : capability.rejectedEvidenceCount > 0 ||
                    capability.status == ProviderCapabilityStatus.rejected
                ? _ProofReviewStatus.rejected
                : capability.approvedEvidenceCount > 0 ||
                        capability.isVerified ||
                        (!hasRequiredProof && !submitted)
                    ? _ProofReviewStatus.approved
                    : capability.expiredEvidenceCount > 0
                        ? _ProofReviewStatus.expired
                        : submitted
                            ? _ProofReviewStatus.uploaded
                            : _ProofReviewStatus.notSubmitted;
        addItem(
          _ProofReviewItem(
            title: capability.capabilityName ?? capability.capabilitySlug,
            status: status,
            reason: capability.latestRejectReason,
          ),
        );
        continue;
      }

      final hasRequiredProof = capability.verificationPolicy ==
          ProviderVerificationPolicy.requiredProof;
      final evidenceCount = capability.pendingEvidenceCount +
          capability.approvedEvidenceCount +
          capability.rejectedEvidenceCount +
          capability.expiredEvidenceCount;
      if (!hasRequiredProof &&
          evidenceCount == 0 &&
          (capability.evidenceUrl?.isNotEmpty ?? false) == false) {
        continue;
      }
      final submitted = evidenceCount > 0 ||
          (capability.evidenceUrl?.isNotEmpty ?? false) ||
          capability.status == ProviderCapabilityStatus.pendingReview ||
          capability.status == ProviderCapabilityStatus.rejected ||
          capability.isVerified;
      final status = capability.pendingEvidenceCount > 0 ||
              capability.status == ProviderCapabilityStatus.pendingReview
          ? _ProofReviewStatus.pending
          : capability.rejectedEvidenceCount > 0 ||
                  capability.status == ProviderCapabilityStatus.rejected
              ? _ProofReviewStatus.rejected
              : capability.approvedEvidenceCount > 0 || capability.isVerified
                  ? _ProofReviewStatus.approved
                  : capability.expiredEvidenceCount > 0
                      ? _ProofReviewStatus.expired
                      : submitted
                          ? _ProofReviewStatus.uploaded
                          : _ProofReviewStatus.notSubmitted;
      addItem(
        _ProofReviewItem(
          title: capability.capabilityName ?? capability.capabilitySlug,
          status: status,
          reason: capability.latestRejectReason,
        ),
      );
    }

    if (items.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final border = theme.colorScheme.outlineVariant;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.55),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            _ProofReviewRow(item: items[index], l10n: l10n),
          ],
        ],
      ),
    );
  }

  _ProofReviewStatus _proofStatus(
    String? status, {
    required bool submitted,
  }) =>
      switch (status) {
        'pending' ||
        'pending_review' ||
        'under_review' ||
        'in_review' =>
          _ProofReviewStatus.pending,
        'approved' || 'verified' => _ProofReviewStatus.approved,
        'rejected' || 'changes_required' => _ProofReviewStatus.rejected,
        'expired' => _ProofReviewStatus.expired,
        _ => submitted
            ? _ProofReviewStatus.uploaded
            : _ProofReviewStatus.notSubmitted,
      };

  String _humanizeProofName(String value) => value
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

enum _ProofReviewStatus {
  notSubmitted,
  uploaded,
  pending,
  approved,
  rejected,
  expired,
}

class _ProofReviewItem {
  const _ProofReviewItem({
    required this.title,
    required this.status,
    this.reason,
  });

  final String title;
  final _ProofReviewStatus status;
  final String? reason;
}

class _ProofReviewRow extends StatelessWidget {
  const _ProofReviewRow({
    required this.item,
    required this.l10n,
  });

  final _ProofReviewItem item;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusLabel = switch (item.status) {
      _ProofReviewStatus.notSubmitted => l10n.companyEvidenceNotAdded,
      _ProofReviewStatus.uploaded => l10n.companyEvidenceUploaded,
      _ProofReviewStatus.pending => l10n.companyEvidenceUnderReview,
      _ProofReviewStatus.approved => l10n.companyEvidenceApproved,
      _ProofReviewStatus.rejected => l10n.companyEvidenceRejected,
      _ProofReviewStatus.expired => l10n.companyEvidenceExpired,
    };
    final statusColor = switch (item.status) {
      _ProofReviewStatus.pending => AppColors.warning,
      _ProofReviewStatus.approved => AppColors.success,
      _ProofReviewStatus.rejected => AppColors.danger,
      _ => theme.colorScheme.onSurfaceVariant,
    };
    final reason = item.reason?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.title,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              statusLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (reason != null && reason.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            reason,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.danger,
            ),
          ),
        ],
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
    final titleColor = dimmed
        ? colorScheme.onSurface.withValues(alpha: 0.55)
        : colorScheme.onSurface;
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
    this.onResumePendingPayment,
  });

  final bool hasPrice;
  final String? formattedPrice;
  final bool hasPendingPayment;
  final bool checkingPayment;
  final bool paymentAttemptFailed;
  final VoidCallback onRefreshStatus;
  final VoidCallback? onVerifyPendingPayment;
  final VoidCallback? onResumePendingPayment;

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
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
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
                if (hasPrice && onResumePendingPayment != null)
                  TextButton.icon(
                    onPressed: checkingPayment ? null : onResumePendingPayment,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor:
                          _CategoryActivationColors.tealForeground(context),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text(l10n.categoryActivationRetry),
                  ),
              ],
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

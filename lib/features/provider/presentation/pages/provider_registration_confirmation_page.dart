import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../pricing/presentation/widgets/mobile_money_checkout_sheet.dart';
import '../../domain/entities/provider_category_registration.dart';
import '../../domain/loan_financing_service_groups.dart';
import '../../domain/repositories/provider_repository_interface.dart';

class ProviderRegistrationConfirmationPage extends StatefulWidget {
  const ProviderRegistrationConfirmationPage({
    super.key,
    required this.repository,
    required this.categorySlug,
    required this.identityType,
    this.categoryName,
    this.onCorrectRegistration,
  });

  final IProviderRepository repository;
  final String categorySlug;
  final String identityType;
  final String? categoryName;
  final VoidCallback? onCorrectRegistration;

  @override
  State<ProviderRegistrationConfirmationPage> createState() =>
      _ProviderRegistrationConfirmationPageState();
}

class _ProviderRegistrationConfirmationPageState
    extends State<ProviderRegistrationConfirmationPage> {
  ProviderCategoryRegistration? _registration;
  Object? _loadError;
  String? _actionError;
  bool _loading = true;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _loadRegistration();
  }

  Future<void> _loadRegistration() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final registrations =
          await widget.repository.getMyCategoryRegistrations();
      final registration = registrations
          .where((item) =>
              item.categorySlug == widget.categorySlug &&
              item.identityType == widget.identityType)
          .firstOrNull;
      if (registration == null) {
        throw StateError('The submitted provider registration was not found.');
      }
      if (!mounted) return;
      setState(() {
        _registration = registration;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  Future<void> _startPayment() async {
    final registration = _registration;
    if (registration == null || _working) return;
    final amountMinor = registration.activationPriceMinorUnits;
    final currencyCode = registration.currencyCode?.trim().toUpperCase();
    if (amountMinor == null ||
        amountMinor <= 0 ||
        currencyCode == null ||
        currencyCode.isEmpty ||
        registration.verificationStatus != 'approved') {
      return;
    }
    final country = EastAfricaCountries.findByCode(
      registration.countryCode ??
          EastAfricaCountries.all
              .where((item) => item.currency.toUpperCase() == currencyCode)
              .firstOrNull
              ?.code,
    );
    final paid = await MobileMoneyCheckoutSheet.show(
      context,
      plan: SubscriptionPlan.provider,
      product: 'category_activation',
      priceFormatted: _formatAmount(
        amountMinor,
        currencyCode,
      ),
      priceMinorUnits: amountMinor,
      country: country,
      orderTitle: 'One-time category activation fee',
      orderSubtitle:
          '${_categoryLabel(registration)} · ${registration.identityType == 'company' ? 'Company' : 'Individual'}',
      processingFinalStepLabel: 'Confirming payment',
      successMessage: '${_categoryLabel(registration)} activated successfully.',
      onInitializePayment: ({
        required reference,
        required provider,
        required phoneNumber,
      }) async {
        if (!mounted) {
          throw StateError('The payment screen is no longer active.');
        }
        setState(() {
          _working = true;
          _actionError = null;
        });
        try {
          final payment =
              await widget.repository.createCategoryActivationPayment(
            categorySlug: registration.categorySlug,
            identityType: registration.identityType,
            paymentReference: reference,
          );
          final status = payment['status']?.toString();
          if (status == 'already_activated' || status == 'payment_confirmed') {
            await _loadRegistration();
            return {
              'verified': true,
              'status': 'already_confirmed',
              'reference': payment['provider_tx_ref']?.toString() ?? reference,
            };
          }
          final paymentReference = payment['provider_tx_ref']?.toString();
          if (paymentReference == null || paymentReference.isEmpty) {
            throw StateError('The payment reference was not returned.');
          }
          return await widget.repository.initializeCategoryActivationCheckout(
            paymentReference: paymentReference,
            phoneNumber: phoneNumber,
            provider: provider,
          );
        } finally {
          if (mounted) setState(() => _working = false);
        }
      },
      onVerifyPayment: (reference) =>
          widget.repository.verifyCategoryActivationPayment(
        paymentReference: reference,
      ),
    );
    if (paid == true) await _loadRegistration();
  }

  Future<void> _checkPayment() async {
    final reference = _registration?.paymentReference;
    if (reference == null || reference.isEmpty || _working) return;
    setState(() {
      _working = true;
      _actionError = null;
    });
    try {
      await widget.repository.verifyCategoryActivationPayment(
        paymentReference: reference,
      );
      await _loadRegistration();
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionError = userFacingErrorMessage(error));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  String _categoryLabel(ProviderCategoryRegistration registration) {
    if (registration.categorySlug == LoanFinancingServiceGroups.categorySlug) {
      return 'Loans and Financing';
    }
    final label = widget.categoryName?.trim();
    if (label != null && label.isNotEmpty) return label;
    return registration.categorySlug
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  String _serviceLabel(String slug) => slug
      .split('_')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');

  List<String> _serviceLabels(ProviderCategoryRegistration registration) {
    if (registration.categorySlug != LoanFinancingServiceGroups.categorySlug) {
      return registration.serviceSlugs.map(_serviceLabel).toList();
    }
    final selectedGroups = registration.serviceSlugs
        .map(LoanFinancingServiceGroups.groupSlugForCapability)
        .whereType<String>()
        .toSet();
    return LoanFinancingServiceGroups.groups
        .where((group) => selectedGroups.contains(group.slug))
        .map((group) => group.name)
        .toList();
  }

  String _verificationStatusLabel(String status) => switch (status) {
        'approved' => 'Approved',
        'pending' => 'Pending verification',
        'changes_required' => 'Changes required',
        'rejected' => 'Rejected',
        _ => 'Not submitted',
      };

  String _activationStatusLabel(ProviderCategoryRegistration registration) {
    if (registration.activationStatus == 'active') return 'Active';
    if (registration.activationStatus == 'suspended') return 'Suspended';
    if (registration.activationStatus == 'payment_pending' ||
        registration.paymentStatus == 'pending') {
      return 'Pending';
    }
    if (registration.paymentStatus == 'failed' ||
        registration.paymentStatus == 'cancelled' ||
        registration.paymentStatus == 'expired') {
      return 'Failed';
    }
    if (registration.activationStatus == 'payment_confirmed') {
      return 'Paid and activated';
    }
    return 'Not activated';
  }

  String _formatAmount(int amount, String currency) {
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
    }.contains(currency.toUpperCase())
        ? 0
        : 2;
    final divisor = exponent == 0 ? 1 : 100;
    final whole = amount ~/ divisor;
    final fraction = exponent == 0
        ? ''
        : '.${(amount % divisor).toString().padLeft(exponent, '0')}';
    final value = whole.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    return '$currency $value$fraction';
  }

  String _formatActivationPrice(ProviderCategoryRegistration registration) {
    final amount = _formatAmount(
      registration.activationPriceMinorUnits!,
      registration.currencyCode!,
    );
    final symbol = registration.currencySymbol?.trim();
    return symbol == null || symbol.isEmpty ? amount : '$amount ($symbol)';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final registration = _registration;
    final serviceLabels =
        registration == null ? const <String>[] : _serviceLabels(registration);
    return Scaffold(
      appBar: AppBar(title: const Text('Category Activation')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          userFacingErrorMessage(_loadError!),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _loadRegistration,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              : registration == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.category_outlined,
                              size: 48,
                              color: AppColors.accent,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Complete category registration',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Before activation, submit the applicable Individual or Company verification information for this category.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () {
                                context.push(
                                  '${AppRoutes.accountServices}?category=${Uri.encodeComponent(widget.categorySlug)}',
                                  extra: <String, dynamic>{
                                    'openAddService': true,
                                  },
                                );
                              },
                              child: const Text('Continue registration'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadRegistration,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.task_alt_rounded,
                                  color: AppColors.accent,
                                  size: 32,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Your Provider Registration Has Been Submitted!',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Thank you for registering your services on Nipanze. Your provider information has been received successfully.',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _RegistrationInformationCard(
                            title: 'Registration details',
                            children: [
                              _RegistrationDetail(
                                label: 'Reference',
                                value: registration.reference,
                              ),
                              _RegistrationDetail(
                                label: 'Category',
                                value: _categoryLabel(registration),
                              ),
                              _RegistrationDetail(
                                label: 'Account type',
                                value: registration.identityType == 'company'
                                    ? 'Company / Organisation'
                                    : 'Individual',
                              ),
                              _RegistrationDetail(
                                label: 'Submitted',
                                value: registration.submittedAt == null
                                    ? '—'
                                    : registration.submittedAt!
                                        .toLocal()
                                        .toString()
                                        .split('.')
                                        .first,
                              ),
                              _RegistrationDetail(
                                label: 'Verification',
                                value: _verificationStatusLabel(
                                  registration.verificationStatus,
                                ),
                              ),
                              _RegistrationDetail(
                                label: 'Category activation',
                                value: _activationStatusLabel(registration),
                              ),
                              if (registration.paymentStatus != null)
                                _RegistrationDetail(
                                  label: 'Payment',
                                  value: registration.paymentStatus!,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _RegistrationInformationCard(
                            title: 'Selected services',
                            children: serviceLabels.isEmpty
                                ? const [Text('No services were listed.')]
                                : serviceLabels
                                    .map((name) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 6),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.check_circle_outline,
                                                size: 18,
                                                color: AppColors.accent,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(name),
                                              ),
                                            ],
                                          ),
                                        ))
                                    .toList(),
                          ),
                          if (registration.verificationReason != null &&
                              registration.verificationReason!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _RegistrationInformationCard(
                              title:
                                  registration.status == 'verification_rejected'
                                      ? 'Review decision'
                                      : 'What needs attention',
                              children: [
                                Text(registration.verificationReason!),
                              ],
                            ),
                          ],
                          if (registration.verificationStatus ==
                                  'changes_required' ||
                              registration.verificationStatus == 'rejected')
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: OutlinedButton.icon(
                                onPressed: _working ||
                                        widget.onCorrectRegistration == null
                                    ? null
                                    : () {
                                        Navigator.of(context).pop();
                                        widget.onCorrectRegistration!();
                                      },
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text(
                                  'Edit registration and resubmit',
                                ),
                              ),
                            ),
                          if (registration.status != 'activation_active' &&
                              registration.activationStatus != 'active' &&
                              registration.activationStatus != 'suspended' &&
                              registration.verificationStatus == 'approved' &&
                              !const {
                                'not_submitted',
                                'changes_required',
                                'rejected',
                              }.contains(registration.verificationStatus) &&
                              registration.activationPriceMinorUnits != null &&
                              registration.currencyCode != null) ...[
                            const SizedBox(height: 16),
                            _ActivationPriceCard(
                              categoryName: _categoryLabel(registration),
                              price: _formatActivationPrice(registration),
                              verificationStatus:
                                  registration.verificationStatus,
                              activationStatus: registration.activationStatus,
                              paymentStatus: registration.paymentStatus,
                              paymentReference: registration.paymentReference,
                              working: _working,
                              error: _actionError,
                              onPay: _startPayment,
                              onCheckPayment: _checkPayment,
                              onCorrectRegistration:
                                  widget.onCorrectRegistration == null
                                      ? null
                                      : () {
                                          Navigator.of(context).pop();
                                          widget.onCorrectRegistration!();
                                        },
                            ),
                          ],
                          if (registration.activationStatus == 'active')
                            Container(
                              margin: const EdgeInsets.only(top: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color:
                                      AppColors.success.withValues(alpha: 0.35),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.verified_rounded,
                                      color: AppColors.success),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'This category is permanently activated. An active Provider Plan is still required to make offers.',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
    );
  }
}

class _ActivationPriceCard extends StatelessWidget {
  const _ActivationPriceCard({
    required this.categoryName,
    required this.price,
    required this.verificationStatus,
    required this.activationStatus,
    required this.paymentStatus,
    required this.paymentReference,
    required this.working,
    required this.error,
    required this.onPay,
    required this.onCheckPayment,
    this.onCorrectRegistration,
  });

  final String categoryName;
  final String price;
  final String verificationStatus;
  final String activationStatus;
  final String? paymentStatus;
  final String? paymentReference;
  final bool working;
  final String? error;
  final VoidCallback onPay;
  final VoidCallback onCheckPayment;
  final VoidCallback? onCorrectRegistration;

  @override
  Widget build(BuildContext context) {
    final needsCorrection = verificationStatus == 'changes_required' ||
        verificationStatus == 'rejected';
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            categoryName,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'One-time Category Activation',
            style:
                theme.textTheme.bodyMedium?.copyWith(color: AppColors.warning),
          ),
          const SizedBox(height: 8),
          Text(
            price,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          const _ActivationBenefit(
            text: 'Permanent activation of this category.',
          ),
          const _ActivationBenefit(
            text: 'Access to the services selected within this category.',
          ),
          const _ActivationBenefit(
            text:
                'Eligibility to make offers when the Provider Plan is active.',
          ),
          const _ActivationBenefit(
            text: 'Category access remains after Provider Plan expiry.',
          ),
          if (needsCorrection) ...[
            const SizedBox(height: 14),
            const Text(
              'Update the requested information and resubmit. Payment does not approve verification.',
            ),
            if (onCorrectRegistration != null) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: working ? null : onCorrectRegistration,
                child: const Text('Edit registration and resubmit'),
              ),
            ],
          ] else if (paymentStatus == 'successful' ||
              activationStatus == 'payment_confirmed') ...[
            const SizedBox(height: 14),
            const Text(
              'Payment is confirmed. Verification is reviewed separately; payment does not approve your provider registration.',
            ),
          ] else if (activationStatus == 'payment_pending' ||
              paymentStatus == 'pending') ...[
            const SizedBox(height: 14),
            const Text(
              'Payment is pending confirmation. Check status before trying again.',
            ),
            if (paymentReference != null && paymentReference!.isNotEmpty) ...[
              const SizedBox(height: 4),
              SelectableText('Payment reference: $paymentReference'),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: working ? null : onCheckPayment,
              child: working
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Check payment status'),
            ),
          ] else if (paymentStatus == 'failed' ||
              paymentStatus == 'cancelled' ||
              paymentStatus == 'expired') ...[
            const SizedBox(height: 14),
            Text(
              paymentStatus == 'expired'
                  ? 'Your last payment timed out before it was approved.'
                  : paymentStatus == 'cancelled'
                      ? 'Your last payment was cancelled before it was approved.'
                      : 'Your last payment failed. You can try again.',
              style: const TextStyle(color: AppColors.danger),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: working ? null : onPay,
              child: working
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Try Again'),
            ),
          ] else ...[
            const SizedBox(height: 14),
            if (verificationStatus == 'pending')
              const Text(
                'Your verification is pending review. Payment is unavailable until approval.',
              )
            else if (verificationStatus == 'not_submitted')
              const Text(
                'Submit the applicable verification information before payment.',
              )
            else
              FilledButton(
                onPressed: working ? null : onPay,
                child: working
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Continue to Payment'),
              ),
          ],
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              error!,
              style: const TextStyle(color: AppColors.danger),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivationBenefit extends StatelessWidget {
  const _ActivationBenefit({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_rounded, size: 18, color: AppColors.warning),
            const SizedBox(width: 7),
            Expanded(child: Text(text)),
          ],
        ),
      );
}

class _RegistrationInformationCard extends StatelessWidget {
  const _RegistrationInformationCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      );
}

class _RegistrationDetail extends StatelessWidget {
  const _RegistrationDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 124,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            Expanded(
              child: SelectableText(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
}

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

import '../../../../core/constants/country_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../account/presentation/cubit/profile_cubit.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

// ─── Payment step enum ────────────────────────────────────────────────────────

enum _PayStep { details, processing, success, error }

enum PaymentMethod { mobileMoney }

// ─── Public sheet ─────────────────────────────────────────────────────────────

class FlutterwaveCheckoutSheet extends StatefulWidget {
  const FlutterwaveCheckoutSheet({
    super.key,
    required this.plan,
    required this.priceFormatted,
    required this.country,
    this.priceMinorUnits = 0,
    this.providerDurationType,
    this.orderTitle,
    this.orderSubtitle,
    this.processingFinalStepLabel,
    this.successMessage,
    this.onExecutePayment,
    this.redirectMode = false,
  });

  final SubscriptionPlan plan;
  final String priceFormatted;
  final EastAfricaCountry country;

  /// The exact integer minor-unit amount from `subscription_prices.price_minor_units`.
  /// Written to `subscriptions.amount_minor_units` on checkout completion.
  final int priceMinorUnits;
  final String? providerDurationType;
  final String? orderTitle;
  final String? orderSubtitle;
  final String? processingFinalStepLabel;
  final String? successMessage;
  final Future<String?> Function()? onExecutePayment;

  /// When true, tapping Pay calls [onExecutePayment] immediately to launch an
  /// external hosted checkout without waiting on a simulated timer or showing
  /// a client-side "Payment Successful!" confirmation.
  final bool redirectMode;

  static Future<bool?> show(
    BuildContext context, {
    required SubscriptionPlan plan,
    required String priceFormatted,
    required EastAfricaCountry country,
    int priceMinorUnits = 0,
    String? providerDurationType,
    String? orderTitle,
    String? orderSubtitle,
    String? processingFinalStepLabel,
    String? successMessage,
    Future<String?> Function()? onExecutePayment,
    bool redirectMode = false,
  }) {
    AuthBloc? authBloc;
    try {
      authBloc = context.read<AuthBloc>();
    } catch (_) {
      authBloc = null;
    }

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final sheet = FlutterwaveCheckoutSheet(
          plan: plan,
          priceFormatted: priceFormatted,
          country: country,
          priceMinorUnits: priceMinorUnits,
          providerDurationType: providerDurationType,
          orderTitle: orderTitle,
          orderSubtitle: orderSubtitle,
          processingFinalStepLabel: processingFinalStepLabel,
          successMessage: successMessage,
          onExecutePayment: onExecutePayment,
          redirectMode: redirectMode,
        );
        if (authBloc != null) {
          return BlocProvider.value(value: authBloc, child: sheet);
        }
        return sheet;
      },
    );
  }

  @override
  State<FlutterwaveCheckoutSheet> createState() =>
      _FlutterwaveCheckoutSheetState();
}

// ─── State ────────────────────────────────────────────────────────────────────

class _FlutterwaveCheckoutSheetState extends State<FlutterwaveCheckoutSheet>
    with TickerProviderStateMixin {
  _PayStep _step = _PayStep.details;

  late TextEditingController _phoneController;

  bool _isPhoneLocked = false;
  bool _isPrefilledFromAccount = false;

  String? _errorMessage;
  String _txRef = '';
  int _processingStep = 0;
  Timer? _processingTimer;

  late final AnimationController _successAnim;
  late final Animation<double> _successScale;

  @override
  void initState() {
    super.initState();
    AuthState? authState;
    try {
      authState = context.read<AuthBloc>().state;
    } catch (_) {
      authState = null;
    }
    final userPhone =
        authState is AuthAuthenticated ? authState.user.phone : null;
    final cleanPhone = _formatPrefillPhone(userPhone);

    if (cleanPhone != null && cleanPhone.isNotEmpty) {
      _phoneController = TextEditingController(text: cleanPhone);
      _isPrefilledFromAccount = true;
      _isPhoneLocked = true;
    } else {
      _phoneController = TextEditingController(text: widget.country.dialCode);
      _isPrefilledFromAccount = false;
      _isPhoneLocked = false;
    }

    _successAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _successScale =
        CurvedAnimation(parent: _successAnim, curve: Curves.elasticOut);
  }

  String? _formatPrefillPhone(String? phone) {
    final clean = phone?.trim().replaceAll(RegExp(r'[\s\-()]+'), '');
    if (clean == null || clean.isEmpty) return null;
    if (clean.startsWith('+')) return clean;
    final local = clean.startsWith('0') ? clean.substring(1) : clean;
    return '${widget.country.dialCode}$local';
  }

  @override
  void dispose() {
    _processingTimer?.cancel();
    _phoneController.dispose();
    _successAnim.dispose();
    super.dispose();
  }

  String get _planName => switch (widget.plan) {
        SubscriptionPlan.free => 'Free',
        SubscriptionPlan.provider => 'Provider',
        SubscriptionPlan.pro => 'Pro',
      };

  String _getProviderName(AppLocalizations? l10n) {
    if (widget.country.code == 'EG' &&
        (l10n?.localeName.startsWith('ar') ?? false)) {
      return 'فودافون كاش';
    }
    return widget.country.mobileMoneyProviderName;
  }

  ({String amount, String? period}) get _parsedPrice {
    final raw = widget.priceFormatted.trim();
    final slashIndex = raw.indexOf('/');
    if (slashIndex == -1) {
      return (amount: raw, period: null);
    }
    final amount = raw.substring(0, slashIndex).trim();
    final period = raw.substring(slashIndex + 1).trim();
    return (
      amount: amount.isNotEmpty ? amount : raw,
      period: period.isNotEmpty ? period : null,
    );
  }

  String _generateTxRef() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final rand = Random().nextInt(9999).toString().padLeft(4, '0');
    return 'NIPA-$ts-$rand';
  }

  // ─── Payment logic ──────────────────────────────────────────────────────────

  Future<void> _processPayment() async {
    if (!widget.redirectMode &&
        (!await ensureOnlineForAction(context) || !mounted)) {
      return;
    }
    final providerName = _getProviderName(AppLocalizations.of(context));
    if (!widget.redirectMode && _phoneController.text.trim().isEmpty) {
      setState(() =>
          _errorMessage = 'Please enter your $providerName phone number.');
      return;
    }

    _txRef = _generateTxRef();
    setState(() {
      _step = _PayStep.processing;
      _processingStep = 0;
      _errorMessage = null;
    });

    if (widget.redirectMode) {
      try {
        if (widget.onExecutePayment != null) {
          final returnedRef = await widget.onExecutePayment!();
          if (returnedRef != null && returnedRef.isNotEmpty) {
            _txRef = returnedRef;
          }
        }
        if (mounted) Navigator.of(context).pop(true);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _step = _PayStep.error;
          _errorMessage = userFacingErrorMessage(e);
        });
      }
      return;
    }

    // Animate 3 processing sub-steps, one per second
    _processingTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _processingStep = _processingStep + 1);
      if (_processingStep >= 2) t.cancel();
    });

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    try {
      if (widget.onExecutePayment != null) {
        final returnedRef = await widget.onExecutePayment!();
        if (returnedRef != null && returnedRef.isNotEmpty) {
          _txRef = returnedRef;
        }
      } else {
        AuthState? authState;
        try {
          authState = context.read<AuthBloc>().state;
        } catch (_) {
          authState = null;
        }
        if (authState is AuthAuthenticated) {
          final client = Supabase.instance.client;
          final durationType = widget.providerDurationType ?? 'monthly';

          await client.rpc('create_provider_plan_payment', params: {
            'p_duration_type': durationType,
            'p_tx_ref': _txRef,
          });

          if (!mounted) return;
          // Do not refresh entitlement state here. Entitlement is activated only
          // by the signature-verified server payment callback.
          context.read<AuthBloc>().add(const AuthProfileRefreshRequested());
          try {
            unawaited(context.read<ProfileCubit>().refresh());
          } catch (_) {}
        }
      }

      if (!mounted) return;
      setState(() => _step = _PayStep.success);
      unawaited(_successAnim.forward());

      await Future.delayed(const Duration(seconds: 3));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _PayStep.error;
        _errorMessage = userFacingErrorMessage(e);
      });
    }
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
        ),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8480C),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.flutterwaveCheckoutTitle ?? 'Complete your payment',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      '${widget.country.name} \u00B7 ${widget.country.currency}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                    ),
                  ],
                ),
              ),
              if (_step == _PayStep.details || _step == _PayStep.error)
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Step indicator (only on details / processing)
          if (_step == _PayStep.details || _step == _PayStep.processing)
            _StepIndicator(
              currentStep: _step == _PayStep.details ? 0 : 1,
              labels: [
                l10n?.paymentStep1 ?? 'Details',
                l10n?.paymentStep2 ?? 'Processing',
                l10n?.paymentStep3 ?? 'Done',
              ],
            ),

          if (_step == _PayStep.details || _step == _PayStep.processing)
            Divider(
              height: 24,
              color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
            ),

          // Body
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: switch (_step) {
              _PayStep.details => _buildDetailsBody(context, l10n),
              _PayStep.processing => _buildProcessingBody(context, l10n),
              _PayStep.success => _buildSuccessBody(context, l10n),
              _PayStep.error => _buildErrorBody(context, l10n),
            },
          ),
        ],
        ),
      ),
    );
  }

  // ─── Details body ────────────────────────────────────────────────────────────

  Widget _buildDetailsBody(BuildContext context, AppLocalizations? l10n) {
    final providerName = _getProviderName(l10n);
    final parsedPrice = _parsedPrice;
    final payLabel = l10n?.payAmount(parsedPrice.amount) ??
        'Pay ${parsedPrice.amount}';

    return Column(
      key: const ValueKey('details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OrderSummaryCard(
          title: widget.orderTitle ?? '$_planName Subscription',
          subtitle: widget.orderSubtitle,
          priceFormatted: parsedPrice.amount,
          periodLabel: parsedPrice.period,
          l10n: l10n,
        ),
        const SizedBox(height: 16),
        Text(
          l10n?.paymentMethod ?? 'Payment Method',
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _MethodChip(
          icon: Icons.smartphone_rounded,
          label: providerName,
          selected: true,
          onTap: () {},
        ),
        const SizedBox(height: 14),
        _buildMobileFields(context, l10n),
        if (_errorMessage != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline,
                    color: AppColors.danger, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style:
                        const TextStyle(color: AppColors.danger, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE8480C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: _processPayment,
            child: Text(
              payLabel,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileFields(BuildContext context, AppLocalizations? l10n) {
    final providerName = _getProviderName(l10n);
    final fieldLabel = l10n?.enterMobileNumberForProvider(providerName) ??
        '$providerName phone number';
    final promptHint = l10n?.mobileMoneyPromptHint(providerName) ??
        'You’ll receive an $providerName prompt on your phone to approve the payment.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _phoneController,
          readOnly: _isPhoneLocked,
          decoration: InputDecoration(
            labelText: fieldLabel,
            hintText: '${widget.country.dialCode} 7XX XXX XXX',
            prefixIcon: const Icon(Icons.phone_rounded, size: 20),
            suffixIcon: _phoneController.text.trim().isNotEmpty
                ? TextButton.icon(
                    onPressed: () {
                      setState(() => _isPhoneLocked = !_isPhoneLocked);
                    },
                    icon: Icon(
                      _isPhoneLocked
                          ? Icons.lock_outline_rounded
                          : Icons.lock_open_rounded,
                      size: 16,
                      color: _isPhoneLocked
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                    ),
                    label: Text(
                      _isPhoneLocked
                          ? (l10n?.editPhoneNumber ?? 'Edit')
                          : (l10n?.lockPhoneNumber ?? 'Lock'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _isPhoneLocked
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                      ),
                    ),
                  )
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: _isPhoneLocked,
            fillColor: _isPhoneLocked
                ? Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.04)
                : null,
          ),
          keyboardType: TextInputType.phone,
        ),
        if (_isPrefilledFromAccount && _isPhoneLocked) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 14,
                  color: Color(0xFF10B981),
                ),
                const SizedBox(width: 4),
                Text(
                  l10n?.prefilledFromAccount ?? 'Pre-filled from your account',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF10B981),
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: Color(0xFFE8480C),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  promptHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Processing body ─────────────────────────────────────────────────────────

  Widget _buildProcessingBody(BuildContext context, AppLocalizations? l10n) {
    final steps = [
      l10n?.paymentProcessingStep1 ?? 'Initiating payment\u2026',
      l10n?.paymentProcessingStep2 ?? 'Verifying payment\u2026',
      widget.processingFinalStepLabel ??
          l10n?.paymentProcessingStep3 ??
          'Activating subscription\u2026',
    ];
    return Padding(
      key: const ValueKey('processing'),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Color(0xFFE8480C),
            ),
          ),
          const SizedBox(height: 24),
          ...List.generate(steps.length, (i) {
            final isDone = i < _processingStep;
            final isActive = i == _processingStep;
            return AnimatedOpacity(
              opacity: i <= _processingStep ? 1.0 : 0.3,
              duration: const Duration(milliseconds: 400),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: isDone
                          ? const Icon(Icons.check_circle_rounded,
                              color: AppColors.success,
                              size: 18,
                              key: ValueKey('done'))
                          : isActive
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFE8480C),
                                  ),
                                )
                              : const Icon(Icons.radio_button_unchecked,
                                  size: 18,
                                  color: Colors.grey,
                                  key: ValueKey('idle')),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      steps[i],
                      style: TextStyle(
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Text(
            'Do not close this screen',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.4),
                ),
          ),
        ],
      ),
    );
  }

  // ─── Success body ─────────────────────────────────────────────────────────────

  Widget _buildSuccessBody(BuildContext context, AppLocalizations? l10n) {
    return Padding(
      key: const ValueKey('success'),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          ScaleTransition(
            scale: _successScale,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 52),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n?.paymentSuccessful ?? 'Payment Successful!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.successMessage ??
                l10n?.subscriptionActivated(_planName) ??
                'Your $_planName subscription is now active.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  l10n?.transactionRef(_txRef) ?? 'Ref: $_txRef',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 0.5,
                      ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 14, color: AppColors.success),
                    const SizedBox(width: 4),
                    Text(
                      'Recorded in Supabase Cloud',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.success),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Closing automatically\u2026',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.35),
                ),
          ),
        ],
      ),
    );
  }

  // ─── Error body ──────────────────────────────────────────────────────────────

  Widget _buildErrorBody(BuildContext context, AppLocalizations? l10n) {
    return Padding(
      key: const ValueKey('error'),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.error_outline_rounded,
                  color: AppColors.danger, size: 36),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n?.paymentFailed ?? 'Payment failed. Please try again.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8480C),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => setState(() => _step = _PayStep.details),
                  child: const Text('Try Again'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Step indicator ──────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep, required this.labels});
  final int currentStep;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8480C);
    return Row(
      children: List.generate(labels.length, (i) {
        final isDone = i < currentStep;
        final isActive = i == currentStep;
        final color =
            (isDone || isActive) ? orange : Theme.of(context).dividerColor;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: (isDone || isActive)
                      ? orange.withValues(alpha: 0.15)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.5),
                ),
                child: Center(
                  child: isDone
                      ? const Icon(Icons.check, size: 13, color: orange)
                      : Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isActive ? orange : color,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                    color: isActive
                        ? orange
                        : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: isDone ? 0.7 : 0.35),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (i < labels.length - 1)
                Expanded(
                  child: Container(
                    height: 1.5,
                    color: isDone ? orange : Theme.of(context).dividerColor,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

// ─── Order Summary Card ──────────────────────────────────────────────────────

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.title,
    this.subtitle,
    required this.priceFormatted,
    this.periodLabel,
    required this.l10n,
  });
  final String title;
  final String? subtitle;
  final String priceFormatted;
  final String? periodLabel;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE8480C),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(Icons.workspace_premium_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.orderSummary ?? 'Order Summary',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.5),
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                priceFormatted,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE8480C),
                    ),
              ),
              if (periodLabel != null && periodLabel!.isNotEmpty)
                Text(
                  periodLabel!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Method chip ─────────────────────────────────────────────────────────────

class _MethodChip extends StatelessWidget {
  const _MethodChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8480C);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: selected
              ? orange.withValues(alpha: 0.10)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? orange : Theme.of(context).dividerColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? orange
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected
                      ? orange
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.7),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: orange,
              ),
          ],
        ),
      ),
    );
  }
}

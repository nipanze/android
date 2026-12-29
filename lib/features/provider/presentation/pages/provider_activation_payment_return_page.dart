import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/repositories/provider_repository_interface.dart';

class ProviderActivationPaymentReturnPage extends StatefulWidget {
  const ProviderActivationPaymentReturnPage({
    super.key,
    required this.paymentReference,
    required this.providerRepository,
  });

  final String? paymentReference;
  final IProviderRepository providerRepository;

  @override
  State<ProviderActivationPaymentReturnPage> createState() =>
      _ProviderActivationPaymentReturnPageState();
}

class _ProviderActivationPaymentReturnPageState
    extends State<ProviderActivationPaymentReturnPage> {
  bool _checking = true;
  bool _verified = false;
  bool _pending = false;
  bool _closed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_verifyPayment());
    });
  }

  Future<void> _verifyPayment() async {
    final reference = widget.paymentReference;
    if (reference == null || reference.trim().isEmpty) {
      setState(() {
        _checking = false;
        _closed = true;
        _error = AppLocalizations.of(context)!.providerFinalPaymentFailed;
      });
      return;
    }

    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final result = await widget.providerRepository
          .verifyCategoryActivationPayment(paymentReference: reference);
      if (!mounted) return;
      setState(() {
        _verified = result['verified'] == true;
        _pending = result['status'] == 'pending';
        _closed =
            result['status'] == 'failed' || result['status'] == 'cancelled';
        _checking = false;
        if (!_verified && !_pending) {
          _error = AppLocalizations.of(context)!.providerFinalPaymentFailed;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _error = userFacingErrorMessage(error);
      });
    }
  }

  void _returnToServices() => context.go(AppRoutes.accountServices);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final title = _verified
        ? l10n.providerFinalActivatedTitle
        : _pending
            ? l10n.providerFinalPaymentPending
            : l10n.providerFinalPaymentFailed;
    final message = _verified
        ? l10n.providerFinalActivatedMessage
        : _pending || _error == l10n.providerFinalPaymentFailed
            ? ''
            : _error ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.flutterwaveCheckoutTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_checking)
                  const CircularProgressIndicator()
                else
                  Icon(
                    _verified
                        ? Icons.check_circle_outline_rounded
                        : _pending
                            ? Icons.schedule_rounded
                            : Icons.error_outline_rounded,
                    size: 48,
                    color: _verified
                        ? colorScheme.primary
                        : _pending
                            ? colorScheme.tertiary
                            : colorScheme.error,
                  ),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                if (message.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(message, textAlign: TextAlign.center),
                ],
                const SizedBox(height: 24),
                if (_checking)
                  Text(
                    l10n.categoryActivationProcessingStep,
                    textAlign: TextAlign.center,
                  )
                else ...[
                  if (_pending || (_error != null && !_closed))
                    OutlinedButton.icon(
                      onPressed: _verifyPayment,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.categoryActivationCheckPaymentStatus),
                    ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _returnToServices,
                    child: Text(l10n.providerFinalReturnToServices),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

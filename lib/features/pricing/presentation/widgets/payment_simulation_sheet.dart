import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

enum PaymentSimulationOutcome { successful, failed, cancelled, pending }

/// Local development payment interface. It does not contact a payment provider.
class PaymentSimulationSheet extends StatelessWidget {
  const PaymentSimulationSheet({
    super.key,
    required this.category,
    required this.amount,
    required this.currency,
    required this.reference,
    required this.status,
    required this.onChooseOutcome,
    this.onCheckStatus,
    this.working = false,
    this.error,
  });

  final String category;
  final String amount;
  final String currency;
  final String reference;
  final String status;
  final bool working;
  final String? error;
  final Future<void> Function(PaymentSimulationOutcome outcome) onChooseOutcome;
  final Future<void> Function()? onCheckStatus;

  static Future<PaymentSimulationOutcome?> show(
    BuildContext context, {
    required String category,
    required String amount,
    required String currency,
    required String reference,
    required String status,
    required Future<void> Function(PaymentSimulationOutcome outcome)
        onChooseOutcome,
    Future<void> Function()? onCheckStatus,
  }) =>
      showModalBottomSheet<PaymentSimulationOutcome>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => PaymentSimulationSheet(
          category: category,
          amount: amount,
          currency: currency,
          reference: reference,
          status: status,
          onChooseOutcome: onChooseOutcome,
          onCheckStatus: onCheckStatus,
        ),
      );

  Color _statusColor() {
    final value = status.toLowerCase();
    if (value.contains('success') || value.contains('confirmed')) {
      return AppColors.success;
    }
    if (value.contains('fail')) return const Color(0xFFFF4055);
    if (value.contains('pending')) return const Color(0xFFFFB020);
    return const Color(0xFF33C9D5);
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        decoration: BoxDecoration(
          color: const Color(0xFF172235),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: Colors.white.withValues(alpha: .08)),
        ),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: const Color(0xFF344157),
                          borderRadius: BorderRadius.circular(4)))),
              const SizedBox(height: 18),
              Row(children: [
                const Icon(Icons.science_outlined, color: Color(0xFF29D3C2)),
                const SizedBox(width: 10),
                const Expanded(
                    child: Text('Payment Simulation',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700))),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                        color: const Color(0xFF123D47),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF168B91))),
                    child: const Text('DEMO MODE',
                        style: TextStyle(
                            color: Color(0xFF42D8D0),
                            fontSize: 11,
                            fontWeight: FontWeight.w800))),
                IconButton(
                    onPressed: () => Navigator.pop(
                        context, PaymentSimulationOutcome.cancelled),
                    icon: const Icon(Icons.close)),
              ]),
              const Text('Local development environment',
                  style: TextStyle(fontSize: 12, color: Color(0xFFB8C3D5))),
              const SizedBox(height: 16),
              Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFF183043),
                      border: Border.all(color: const Color(0xFF246779)),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                      'You are using a simulated payment environment. No real payment will be processed and no money will be deducted.',
                      style: TextStyle(fontSize: 12, height: 1.35))),
              const SizedBox(height: 14),
              Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: const Color(0xFF202D43),
                      borderRadius: BorderRadius.circular(14)),
                  child: Column(children: [
                    _row('Category', category),
                    _row('Activation amount', amount),
                    _row('Currency', currency),
                    _row('Payment reference', reference),
                    const Divider(height: 18, color: Color(0xFF344157)),
                    _row('Simulation status', status, valueColor: color),
                  ])),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!,
                    style: const TextStyle(
                        color: Color(0xFFFF5364), fontSize: 12)),
              ],
              const SizedBox(height: 18),
              const Text('Choose a simulation outcome',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              SizedBox(
                  width: double.infinity,
                  child: _button(
                      context,
                      'Successful payment',
                      const Color(0xFF19C66A),
                      Icons.check_circle_outline,
                      PaymentSimulationOutcome.successful)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                    child: _button(context, 'Pending', const Color(0xFFFFA500),
                        Icons.schedule, PaymentSimulationOutcome.pending)),
                const SizedBox(width: 10),
                Expanded(
                    child: _button(context, 'Failed', const Color(0xFFFF4055),
                        Icons.error_outline, PaymentSimulationOutcome.failed)),
              ]),
              if (onCheckStatus != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                        onPressed: working
                            ? null
                            : () async {
                                try {
                                  await onCheckStatus!();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Payment is still pending. No service has been activated.'),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(e.toString())));
                                  }
                                }
                              },
                        child: const Text('Check Payment Status'))),
              ],
              const SizedBox(height: 5),
              SizedBox(
                  width: double.infinity,
                  child: TextButton(
                      onPressed: working
                          ? null
                          : () async {
                              try {
                                await onChooseOutcome(
                                    PaymentSimulationOutcome.cancelled);
                                if (context.mounted) {
                                  Navigator.pop(context,
                                      PaymentSimulationOutcome.cancelled);
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())));
                                }
                              }
                            },
                      child: const Text('Cancelled payment'))),
              if (working)
                const Center(
                    child: Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: CircularProgressIndicator(strokeWidth: 2))),
            ]),
      ),
    );
  }

  Widget _button(BuildContext context, String label, Color color, IconData icon,
          PaymentSimulationOutcome outcome) =>
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
            backgroundColor: outcome == PaymentSimulationOutcome.successful
                ? color
                : Colors.transparent,
            foregroundColor: outcome == PaymentSimulationOutcome.successful
                ? Colors.white
                : color,
            side: outcome == PaymentSimulationOutcome.successful
                ? null
                : BorderSide(color: color.withValues(alpha: .65)),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12))),
        onPressed: working
            ? null
            : () async {
                if (outcome == PaymentSimulationOutcome.cancelled) {
                  Navigator.pop(context, outcome);
                  return;
                }
                try {
                  await onChooseOutcome(outcome);
                  if (outcome != PaymentSimulationOutcome.pending &&
                      context.mounted) {
                    Navigator.pop(context, outcome);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                }
              },
        icon: Icon(icon, size: 17),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  static Widget _row(String label, String value, {Color? valueColor}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 11))),
          Flexible(
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: valueColor),
                  overflow: TextOverflow.ellipsis))
        ]),
      );
}

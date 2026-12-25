import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/provider_category_type.dart';

/// Consistent multi-stage progress indicator for provider setup flows.
class ProviderFlowProgress extends StatelessWidget {
  const ProviderFlowProgress({
    super.key,
    required this.step,
    required this.providerType,
    this.totalSteps = 3,
  }) : assert(step >= 1 && step <= totalSteps);

  final int step;
  final ProviderCategoryType providerType;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final accent = providerType == ProviderCategoryType.company
        ? AppColors.proPurple
        : AppColors.accent;
    final inactive = Theme.of(context).colorScheme.outlineVariant;
    return Row(
      children: [
        for (var index = 1; index <= totalSteps; index++) ...[
          if (index > 1) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: index <= step ? accent : inactive,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

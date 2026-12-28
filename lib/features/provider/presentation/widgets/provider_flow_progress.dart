import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/provider_category_type.dart';
import '../provider_identity_theme.dart';

/// Supported identity-based visual themes for the unified 4-step provider
/// service wizard progress indicator.
enum ProviderFlowTheme {
  /// Purple accent theme for Business / Organization offering flows.
  business,

  /// Primary blue accent theme for Individual / Job offering flows.
  individual;

  /// Resolves the theme variant from the active [ProviderCategoryType].
  static ProviderFlowTheme fromProviderType(ProviderCategoryType? type) {
    return type == ProviderCategoryType.individual
        ? ProviderFlowTheme.individual
        : ProviderFlowTheme.business;
  }

  /// Resolves the matching [ProviderCategoryType] for theme lookup.
  ProviderCategoryType get providerType {
    return this == ProviderFlowTheme.individual
        ? ProviderCategoryType.individual
        : ProviderCategoryType.company;
  }

  /// Active brand accent color for progress segments and step label.
  Color get accentColor {
    return ProviderIdentityTheme.resolve(providerType).accent;
  }
}

/// Unified 4-step progress indicator shared by all provider-service drawers.
///
/// Automatically selects the visual variant from [providerType]:
/// - [ProviderCategoryType.company] (Business / Organization) → Purple
/// - [ProviderCategoryType.individual] (Individual / Job) → Blue
///
/// Displays four horizontal progress segments (animated on step changes) and a
/// localized step counter underneath (e.g. `STEP 1 OF 4`).
class ProviderFlowProgress extends StatelessWidget {
  const ProviderFlowProgress({
    super.key,
    required this.step,
    required this.providerType,
    this.totalSteps = defaultTotalSteps,
    this.showLabel = true,
    this.activeSegmentColor,
  }) : assert(step >= 1 && step <= totalSteps);

  /// Standard step count across all provider-service wizard drawers.
  static const int defaultTotalSteps = 4;

  /// Current 1-based step index.
  final int step;

  /// Active offering identity used to resolve the visual theme.
  final ProviderCategoryType providerType;

  /// Total number of progress segments (defaults to 4).
  final int totalSteps;

  /// Whether to render the localized `STEP X OF Y` counter underneath.
  final bool showLabel;

  /// Optional override color for the current active segment (index == [step]).
  /// Previous segments remain in the wizard identity accent color.
  final Color? activeSegmentColor;

  /// Resolved visual variant derived from [providerType].
  ProviderFlowTheme get themeVariant =>
      ProviderFlowTheme.fromProviderType(providerType);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = themeVariant.accentColor;
    final currentAccent = activeSegmentColor ?? accent;
    final inactive = theme.colorScheme.outlineVariant;
    final l10n = AppLocalizations.of(context);
    final label = l10n != null
        ? l10n.categoryActivationStepLabel(step, totalSteps)
        : 'STEP $step OF $totalSteps';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: label,
          child: Row(
            children: [
              for (var index = 1; index <= totalSteps; index++) ...[
                if (index > 1) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    height: 3,
                    decoration: BoxDecoration(
                      color: index < step
                          ? accent
                          : index == step
                              ? currentAccent
                              : inactive,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 10),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            style: (theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11))
                .copyWith(
              color: accent,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
            child: Text(label),
          ),
        ],
      ],
    );
  }
}

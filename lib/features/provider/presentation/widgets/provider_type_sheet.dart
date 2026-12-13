import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/provider_category_type.dart';

class ProviderTypeCard extends StatelessWidget {
  const ProviderTypeCard({
    required this.type,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    this.isCurrent = false,
    this.currentLabel,
    super.key,
  });

  final ProviderCategoryType type;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  final bool isCurrent;
  final String? currentLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      label:
          isCurrent && currentLabel != null ? '$title, $currentLabel' : title,
      hint: description,
      button: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected
                  ? colors.primary.withValues(alpha: .08)
                  : colors.surface,
              border: Border.all(
                color: selected ? colors.primary : colors.outlineVariant,
                width: selected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Icon(
                  type == ProviderCategoryType.individual
                      ? Icons.person_outline
                      : Icons.business_outlined,
                  color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                    Row(children: [
                      Expanded(
                        child: Text(title,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      if (isCurrent && currentLabel != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: .12),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: .35),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(currentLabel!,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10)),
                        ),
                      ],
                    ]),
                    const SizedBox(height: 3),
                    Text(description,
                        style: Theme.of(context).textTheme.bodySmall),
                  ])),
              Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected ? colors.primary : colors.outline),
            ]),
          ),
        ),
      ),
    );
  }
}

class ProviderEntitySubtypeStep extends StatelessWidget {
  const ProviderEntitySubtypeStep({
    required this.selected,
    required this.onSelect,
    required this.onContinue,
    required this.saving,
    required this.error,
    super.key,
  });

  final ProviderEntitySubtype? selected;
  final ValueChanged<ProviderEntitySubtype> onSelect;
  final VoidCallback onContinue;
  final bool saving;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                l10n.providerSubtypeQuestion,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(l10n.providerBusinessOrganizationDesc),
              const SizedBox(height: 18),
              _SubtypeCard(
                title: l10n.providerSubtypeCompany,
                description: l10n.providerSubtypeCompanyDesc,
                icon: Icons.business_outlined,
                selected: selected == ProviderEntitySubtype.company,
                onTap: () => onSelect(ProviderEntitySubtype.company),
              ),
              const SizedBox(height: 10),
              _SubtypeCard(
                title: l10n.providerSubtypeOrganization,
                description: l10n.providerSubtypeOrganizationDesc,
                icon: Icons.account_balance_outlined,
                selected: selected == ProviderEntitySubtype.organization,
                onTap: () => onSelect(ProviderEntitySubtype.organization),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error!,
                    style: TextStyle(color: colors.error),
                  ),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: saving || selected == null ? null : onContinue,
                child: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.btnContinue),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubtypeCard extends StatelessWidget {
  const _SubtypeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: title,
      hint: description,
      onTap: onTap,
      child: Material(
        color:
            selected ? colors.primary.withValues(alpha: .08) : colors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 76),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected ? colors.primary : colors.outlineVariant,
                  width: selected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(icon, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(description,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    selected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: selected ? colors.primary : colors.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

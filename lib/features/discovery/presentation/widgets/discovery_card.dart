import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../data/discovery_repository.dart';
import '../../domain/models/discovery_question_template.dart';
import '../../domain/models/user_discovery_plan.dart';
import '../cubit/discovery_cubit.dart';

class DiscoveryCard extends StatelessWidget {
  const DiscoveryCard({
    super.key,
    required this.country,
    this.compact = false,
    this.showExploreAction = true,
    this.spacingAfter = false,
    this.cubit,
  });

  final String country;
  final bool compact;
  final bool showExploreAction;
  final bool spacingAfter;
  final DiscoveryCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final sharedCubit = cubit ??
        (DiscoveryCubit(getIt<DiscoveryRepository>())
          ..loadCard(country: country));

    return BlocProvider.value(
      value: sharedCubit,
      child: _DiscoveryCardView(
        compact: compact,
        showExploreAction: showExploreAction,
        spacingAfter: spacingAfter,
      ),
    );
  }
}

class _DiscoveryCardView extends StatefulWidget {
  const _DiscoveryCardView({
    required this.compact,
    required this.showExploreAction,
    required this.spacingAfter,
  });

  final bool compact;
  final bool showExploreAction;
  final bool spacingAfter;

  @override
  State<_DiscoveryCardView> createState() => _DiscoveryCardViewState();
}

class _DiscoveryCardViewState extends State<_DiscoveryCardView> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoveryCubit, DiscoveryState>(
      builder: (context, state) {
        if (state is DiscoveryLoading) {
          return _withSpacing(
            const SkeletonBox(height: 116, width: double.infinity),
          );
        }
        if (state is! DiscoveryCardLoaded || state.template == null) {
          return const SizedBox.shrink();
        }

        final template = state.template!;
        final l10n = AppLocalizations.of(context)!;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final surface = isDark ? AppColors.bg2Dark : AppColors.bg2Light;
        final border = isDark ? AppColors.borderDark : AppColors.borderLight;
        final muted = isDark ? AppColors.text3Dark : AppColors.text3Light;
        return _withSpacing(Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome_outlined,
                      color: AppColors.accent,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _localizedTitle(l10n, template),
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _localizedQuestion(l10n, template),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: muted,
                                    height: 1.35,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l10n.discoveryOptionsTooltip,
                    icon: const Icon(Icons.more_horiz_rounded, size: 20),
                    onSelected: (value) {
                      final cubit = context.read<DiscoveryCubit>();
                      if (value == 'dismiss') {
                        unawaited(_performCardAction(
                          () => cubit.dismissTemplate(template.id),
                        ));
                      } else if (value == 'mute') {
                        unawaited(_performCardAction(
                          () => cubit.muteTemplate(template.id),
                        ));
                      } else if (value == 'saved') {
                        context.push(AppRoutes.accountPlans);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'dismiss',
                        child: Text(l10n.discoveryHideQuestion),
                      ),
                      PopupMenuItem(
                        value: 'mute',
                        child: Text(l10n.discoveryFewerQuestions),
                      ),
                      PopupMenuItem(
                        value: 'saved',
                        child: Text(l10n.savedInterestsHeading),
                      ),
                    ],
                  ),
                ],
              ),
              if (!widget.compact && widget.showExploreAction) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => _explore(template),
                        icon: const Icon(Icons.search_rounded, size: 16),
                        label: Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _localizedCta(l10n, template),
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        minimumSize: const Size(48, 48),
                        textStyle: Theme.of(context).textTheme.labelMedium,
                      ),
                      onPressed: () => _postRequest(template),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: Text(
                        l10n.discoveryPostRequest,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ],
                ),
              ] else if (!widget.compact) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      minimumSize: const Size(48, 48),
                      textStyle: Theme.of(context).textTheme.labelMedium,
                    ),
                    onPressed: () => _postRequest(template),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(
                      l10n.discoveryPostRequest,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ));
      },
    );
  }

  Widget _withSpacing(Widget child) {
    if (!widget.spacingAfter) return child;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: child,
    );
  }

  Future<void> _explore(DiscoveryQuestionTemplate template) async {
    final discoveryCubit = context.read<DiscoveryCubit>();
    try {
      await discoveryCubit.answerTemplate(
        templateId: template.id,
        answer: {
          'intent': 'browse',
          'category_slug': template.needCategorySlug,
        },
      );
    } catch (error) {
      if (mounted) _showError(error);
      return;
    }

    if (!mounted) return;
    final module = switch (template.slug) {
      'financial_interest_basic' => null,
      _ when template.needCategorySlug == 'financial_services' => 'loan',
      _ when template.needCategorySlug == 'forex_money_services' => 'forex',
      _ => 'needs',
    };
    final uri = Uri(
      path: '/marketplace',
      queryParameters: {
        if (module != null) 'module': module,
        if (module == 'needs' && template.needCategorySlug != null)
          'interests': template.needCategorySlug,
        if (template.needCategorySlug != null)
          'browse_category': template.needCategorySlug,
      },
    );
    context.go(uri.toString());
  }

  Future<void> _postRequest(DiscoveryQuestionTemplate template) async {
    final categorySlug = template.needCategorySlug;
    if (categorySlug == null || categorySlug.isEmpty) {
      await _explore(template);
      return;
    }

    try {
      await context.read<DiscoveryCubit>().answerTemplate(
        templateId: template.id,
        answer: {
          'intent': 'post_request',
          'category_slug': categorySlug,
        },
      );
    } catch (error) {
      if (mounted) _showError(error);
      return;
    }
    if (!mounted) return;
    context.push(
      '${AppRoutes.needsCreateFull}?category=${Uri.encodeComponent(categorySlug)}',
    );
  }

  Future<void> _performCardAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(userFacingErrorMessage(error))),
      );
  }

  String _localizedTitle(
    AppLocalizations l10n,
    DiscoveryQuestionTemplate template,
  ) =>
      switch (template.slug) {
        'business_equipment_basic' => l10n.discoveryBusinessTitle,
        'travel_planning_basic' => l10n.discoveryTravelTitle,
        'internship_interest_basic' => l10n.discoveryEducationTitle,
        'financial_interest_basic' => l10n.discoveryFinancialTitle,
        _ => template.title,
      };

  String _localizedQuestion(
    AppLocalizations l10n,
    DiscoveryQuestionTemplate template,
  ) =>
      switch (template.slug) {
        'business_equipment_basic' => l10n.discoveryBusinessQuestion,
        'travel_planning_basic' => l10n.discoveryTravelQuestion,
        'internship_interest_basic' => l10n.discoveryEducationQuestion,
        'financial_interest_basic' => l10n.discoveryFinancialQuestion,
        _ => template.question,
      };

  String _localizedCta(
    AppLocalizations l10n,
    DiscoveryQuestionTemplate template,
  ) =>
      switch (template.slug) {
        'business_equipment_basic' => l10n.discoveryBusinessCta,
        'travel_planning_basic' => l10n.discoveryTravelCta,
        'internship_interest_basic' => l10n.discoveryEducationCta,
        'financial_interest_basic' => l10n.discoveryFinancialCta,
        _ => template.ctaLabel ?? l10n.discoveryExploreOpportunities,
      };
}

class _PlanDetailsSheet extends StatefulWidget {
  const _PlanDetailsSheet({
    required this.template,
    required this.option,
  });

  final DiscoveryQuestionTemplate template;
  final DiscoveryAnswerOption option;

  @override
  State<_PlanDetailsSheet> createState() => _PlanDetailsSheetState();
}

class _PlanDetailsSheetState extends State<_PlanDetailsSheet> {
  late final TextEditingController _titleController;
  final _destinationController = TextEditingController();
  final _locationController = TextEditingController();
  final _timeframeController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _expectedDate;
  String _reminder = 'none';

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: _defaultTitle());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _locationController.dispose();
    _timeframeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context)!;
    final planType = widget.template.planType;
    final showDestination = planType == 'travel';

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, bottom + 18),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.makePlan,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.savedPlanName),
            ),
            const SizedBox(height: 10),
            if (showDestination) ...[
              TextField(
                controller: _destinationController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.savedPlanDestination,
                  hintText: l10n.savedPlanDestinationHint,
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _locationController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: showDestination
                    ? l10n.savedPlanStartingLocation
                    : l10n.savedPlanPreferredLocation,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _timeframeController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.savedPlanTimeframe,
                hintText: l10n.savedPlanTimeframeHint,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event_outlined, size: 18),
              label: Text(_expectedDate == null
                  ? l10n.savedPlanAddDate
                  : _formatDate(_expectedDate!)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesController,
              minLines: 2,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: planType == 'travel'
                    ? l10n.savedPlanAssistanceNeeded
                    : l10n.savedPlanWhatWouldHelp,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _reminder,
              decoration: InputDecoration(labelText: l10n.savedPlanReminder),
              items: [
                DropdownMenuItem(
                    value: 'none', child: Text(l10n.savedPlanNoReminder)),
                DropdownMenuItem(
                  value: 'one_week_before',
                  child: Text(l10n.savedPlanOneWeekBefore),
                ),
                DropdownMenuItem(
                  value: 'one_month_before',
                  child: Text(l10n.savedPlanOneMonthBefore),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _reminder = value);
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.savedPlanCancel),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _titleController.text.trim().isEmpty
                        ? null
                        : () => Navigator.of(context).pop(_draft()),
                    child: Text(l10n.savedPlanSave),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expectedDate ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _expectedDate = picked);
  }

  DiscoveryPlanDraft _draft() {
    return DiscoveryPlanDraft(
      templateId: widget.template.id,
      category: widget.template.category,
      needCategorySlug: widget.template.needCategorySlug,
      planType: widget.template.planType,
      title: _titleController.text.trim(),
      answers: {
        'selected': widget.option.value,
        'selected_label': widget.option.label,
        if (_notesController.text.trim().isNotEmpty)
          'notes': _notesController.text.trim(),
      },
      destination: _destinationController.text,
      preferredLocation: _locationController.text,
      expectedDate: _expectedDate,
      timeframe: _timeframeController.text,
      reminderPreference: _reminder,
    );
  }

  String _defaultTitle() {
    final type = widget.template.planType;
    return switch (type) {
      'travel' => 'Travel plan',
      'education_career' => 'Career plan',
      'business' => 'Business need',
      'financial' => 'Financial interest',
      _ => 'Saved interest',
    };
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

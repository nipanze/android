import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../needs/data/needs_repository.dart';
import '../../../needs/domain/models/need_category.dart';
import '../../../provider/domain/entities/provider_capability.dart';
import '../../../provider/domain/repositories/provider_repository_interface.dart';
import '../../data/discovery_repository.dart';
import '../../domain/models/user_discovery_plan.dart';
import '../cubit/discovery_cubit.dart';

Set<String> registeredProviderCategorySlugs(
  List<ProviderCapability> capabilities,
) {
  return capabilities
      .where((capability) =>
          !capability.isPaused &&
          capability.activationStatus != 'paused' &&
          !capability.isScheduledForRemoval)
      .map((capability) => capability.categorySlug)
      .whereType<String>()
      .toSet();
}

class SavedPlansPage extends StatelessWidget {
  const SavedPlansPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiscoveryCubit(getIt<DiscoveryRepository>())..loadPlans(),
      child: const _SavedPlansView(),
    );
  }
}

class _SavedPlansView extends StatefulWidget {
  const _SavedPlansView();

  @override
  State<_SavedPlansView> createState() => _SavedPlansViewState();
}

class _SavedPlansViewState extends State<_SavedPlansView> {
  Set<String> _interests = const {};
  List<NeedCategory> _categories = const [];
  Set<String> _providerCategories = const {};
  String _interestQuery = '';
  bool _interestsLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInterests();
  }

  Future<void> _loadInterests() async {
    try {
      final results = await Future.wait<Object>([
        getIt<DiscoveryRepository>().getSavedInterestCategories(),
        getIt<NeedsRepository>().getCategories(),
        getIt<IProviderRepository>().getProviderCapabilities(),
      ]);
      if (mounted) {
        final registeredProviderCategories = registeredProviderCategorySlugs(
          results[2] as List<ProviderCapability>,
        );
        final savedInterests = results[0] as Set<String>;
        final overlaps =
            savedInterests.intersection(registeredProviderCategories);
        if (overlaps.isNotEmpty) {
          await getIt<DiscoveryRepository>().clearInterestCategories(overlaps);
        }
        setState(() {
          _interests =
              savedInterests.difference(registeredProviderCategories);
          _categories = results[1] as List<NeedCategory>;
          _providerCategories = registeredProviderCategories;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingErrorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _interestsLoading = false);
    }
  }

  Future<void> _toggleInterest(String slug) async {
    if (_providerCategories.contains(slug)) return;
    final wasSelected = _interests.contains(slug);
    setState(() {
      _interests = {..._interests}..remove(slug);
      if (!wasSelected) _interests.add(slug);
    });
    try {
      if (wasSelected) {
        await getIt<DiscoveryRepository>().removeInterestCategories({slug});
      } else {
        await getIt<DiscoveryRepository>().saveInterestCategories({slug});
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (wasSelected) {
          _interests.add(slug);
        } else {
          _interests.remove(slug);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(userFacingErrorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedPlansTitle)),
      body: SafeArea(
        child: BlocConsumer<DiscoveryCubit, DiscoveryState>(
          listener: (context, state) {
            if (state is DiscoveryError) {
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is DiscoveryLoading ||
                state is DiscoveryInitial ||
                _interestsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is DiscoveryError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<DiscoveryCubit>().loadPlans(),
              );
            }
            final plans =
                state is DiscoveryPlansLoaded ? state.plans : const [];
            final availableCategories = _categories
                .where((category) => !_providerCategories.contains(category.slug))
                .toList();
            final visibleInterestSlugs = availableCategories
                .map((category) => category.slug)
                .toSet();
            final visibleSelectedCount =
                _interests.intersection(visibleInterestSlugs).length;
            final showInterestSearch = availableCategories.length > 8;
            return RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  context.read<DiscoveryCubit>().loadPlans(),
                  _loadInterests(),
                ]);
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(l10n.savedInterestsHeading,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700))),
                    Text(l10n.selectedCount(visibleSelectedCount),
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
                  if (showInterestSearch) ...[
                    const SizedBox(height: 14),
                    TextField(
                    onChanged: (value) =>
                        setState(() => _interestQuery = value.trim()),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _interestQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () => setState(() => _interestQuery = ''),
                              icon: const Icon(Icons.close_rounded),
                            ),
                      hintText: l10n.findInterests,
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    ),
                  ],
                  SizedBox(height: showInterestSearch ? 14 : 10),
                  Wrap(
                    spacing: 9,
                    runSpacing: 10,
                    children: availableCategories
                        .where((category) {
                          if (!showInterestSearch) return true;
                          if (_interests.contains(category.slug)) return true;
                          final name = category.localizedName(l10n.localeName);
                          return name
                              .toLowerCase()
                              .contains(_interestQuery.toLowerCase());
                        })
                        .map((category) {
                          final selected = _interests.contains(category.slug);
                          return FilterChip(
                            showCheckmark: false,
                            avatar: Text(category.icon, style: const TextStyle(fontSize: 16)),
                            label: Text(category.localizedName(l10n.localeName)),
                            selected: selected,
                            onSelected: (_) => _toggleInterest(category.slug),
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: .55),
                            selectedColor: AppColors.warning.withValues(alpha: .22),
                            side: BorderSide(color: selected ? AppColors.warning : Theme.of(context).dividerColor.withValues(alpha: .55), width: selected ? 1.4 : 1),
                            labelStyle: TextStyle(fontWeight: FontWeight.w700, color: selected ? AppColors.warning : null),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                          );
                        })
                        .toList(),
                  ),
                  if (showInterestSearch && availableCategories.where((category) => category.localizedName(l10n.localeName).toLowerCase().contains(_interestQuery.toLowerCase())).isEmpty) ...[
                    const SizedBox(height: 18),
                    Center(child: Text('No interests found. Try another search.', style: Theme.of(context).textTheme.bodyMedium)),
                  ],
                  const SizedBox(height: 24),
                  if (plans.isNotEmpty) ...[
                    Text(l10n.savedPlansHeading,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    ...plans.map((plan) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _PlanTile(plan: plan),
                        )),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan});

  final UserDiscoveryPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final icon = switch (plan.planType) {
      'travel' => Icons.flight_takeoff_outlined,
      'education_career' => Icons.school_outlined,
      'business' => Icons.business_center_outlined,
      'financial' => Icons.account_balance_wallet_outlined,
      _ => Icons.interests_outlined,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 21),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    plan.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: l10n.savedPlanActions,
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditSheet(context);
                    } else if (value == 'delete') {
                      _confirmDelete(context);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(l10n.savedPlanEdit),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(l10n.savedPlanDelete),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              plan.summary == 'No details added yet'
                  ? l10n.savedPlanNoDetails
                  : plan.summary,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: muted,
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _MetaChip(label: _planTypeLabel(l10n, plan.planType)),
                if (plan.reminderPreference != 'none')
                  _MetaChip(label: l10n.savedPlanReminderSet),
                _MetaChip(
                  label: l10n.savedPlanUpdated(
                    DateFormat.MMMd(l10n.localeName)
                        .format(plan.updatedAt.toLocal()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditSheet(BuildContext context) async {
    final result = await showModalBottomSheet<_PlanEditResult>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _EditPlanSheet(plan: plan),
    );
    if (result == null || !context.mounted) return;
    await context.read<DiscoveryCubit>().updatePlan(
          plan.id,
          title: result.title,
          destination: result.destination,
          preferredLocation: result.preferredLocation,
          expectedDate: result.expectedDate,
          timeframe: result.timeframe,
          reminderPreference: result.reminderPreference,
        );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.savedPlanDeleteTitle),
        content: Text(
          AppLocalizations.of(context)!.savedPlanDeleteConfirmation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppLocalizations.of(context)!.savedPlanCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppLocalizations.of(context)!.savedPlanDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<DiscoveryCubit>().deletePlan(plan.id);
    }
  }

  String _planTypeLabel(AppLocalizations l10n, String value) => switch (value) {
        'travel' => l10n.savedPlanTravel,
        'education_career' => l10n.savedPlanEducationCareer,
        'business' => l10n.savedPlanBusiness,
        'financial' => l10n.savedPlanFinancial,
        _ => l10n.savedPlanGeneral,
      };
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EditPlanSheet extends StatefulWidget {
  const _EditPlanSheet({required this.plan});

  final UserDiscoveryPlan plan;

  @override
  State<_EditPlanSheet> createState() => _EditPlanSheetState();
}

class _EditPlanSheetState extends State<_EditPlanSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _destinationController;
  late final TextEditingController _locationController;
  late final TextEditingController _timeframeController;
  DateTime? _expectedDate;
  late String _reminder;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.plan.title);
    _destinationController =
        TextEditingController(text: widget.plan.destination ?? '');
    _locationController =
        TextEditingController(text: widget.plan.preferredLocation ?? '');
    _timeframeController =
        TextEditingController(text: widget.plan.timeframe ?? '');
    _expectedDate = widget.plan.expectedDate;
    _reminder = widget.plan.reminderPreference;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _locationController.dispose();
    _timeframeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, bottom + 18),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.savedPlanEditTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l10n.savedPlanName),
            ),
            const SizedBox(height: 10),
            if (widget.plan.planType == 'travel') ...[
              TextField(
                controller: _destinationController,
                decoration:
                    InputDecoration(labelText: l10n.savedPlanDestination),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: l10n.savedPlanPreferredLocation,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _timeframeController,
              decoration: InputDecoration(labelText: l10n.savedPlanTimeframe),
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
            DropdownButtonFormField<String>(
              initialValue: _reminder,
              decoration: InputDecoration(labelText: l10n.savedPlanReminder),
              items: [
                DropdownMenuItem(
                  value: 'none',
                  child: Text(l10n.savedPlanNoReminder),
                ),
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
                        : () => Navigator.of(context).pop(_result()),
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
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _expectedDate = picked);
  }

  _PlanEditResult _result() => _PlanEditResult(
        title: _titleController.text.trim(),
        destination: _destinationController.text,
        preferredLocation: _locationController.text,
        expectedDate: _expectedDate,
        timeframe: _timeframeController.text,
        reminderPreference: _reminder,
      );

  String _formatDate(DateTime date) => DateFormat.yMMMd(
        AppLocalizations.of(context)!.localeName,
      ).format(date);
}

class _PlanEditResult {
  const _PlanEditResult({
    required this.title,
    this.destination,
    this.preferredLocation,
    this.expectedDate,
    this.timeframe,
    this.reminderPreference = 'none',
  });

  final String title;
  final String? destination;
  final String? preferredLocation;
  final DateTime? expectedDate;
  final String? timeframe;
  final String reminderPreference;
}

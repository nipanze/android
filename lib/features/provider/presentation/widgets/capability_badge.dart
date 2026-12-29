// lib/features/provider/presentation/widgets/capability_badge.dart

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../loan_products/presentation/loan_product_strings.dart';
import '../../../needs/domain/models/need_capability.dart';
import '../../../needs/domain/models/need_category.dart';
import '../../domain/entities/provider_capability.dart';
import '../../domain/entities/provider_category_type.dart';
import '../../domain/loan_financing_service_groups.dart';
import 'provider_verification_chip.dart';

enum ProviderCapabilityActionState {
  notActivated,
  verificationPending,
  evidenceRejected,
  readyToActivate,
  active,
  subscriptionExpired,
}

bool _hasRequiredProof(ProviderCapability capability) =>
    capability.verificationPolicy == ProviderVerificationPolicy.requiredProof ||
    (capability.isWork &&
        capability.roleQualificationClaims
            .any((claim) => claim['is_required_proof'] == true));

bool _hasRequiredProofPending(ProviderCapability capability) =>
    _hasRequiredProof(capability) &&
    (capability.pendingEvidenceCount > 0 ||
        capability.status == ProviderCapabilityStatus.pendingReview ||
        capability.roleQualificationClaims.any((claim) =>
            claim['is_required_proof'] == true &&
            claim['status'] == 'pending_review'));

bool _hasRequiredProofRejected(ProviderCapability capability) =>
    _hasRequiredProof(capability) &&
    (capability.rejectedEvidenceCount > 0 ||
        capability.status == ProviderCapabilityStatus.rejected ||
        capability.roleQualificationClaims.any((claim) =>
            claim['is_required_proof'] == true &&
            claim['status'] == 'rejected'));

ProviderCapabilityStatus _cardDisplayStatus(
  ProviderCapability capability, {
  bool pendingReviewOverride = false,
  bool rejectedReviewOverride = false,
}) {
  if (pendingReviewOverride || _hasRequiredProofPending(capability)) {
    return ProviderCapabilityStatus.pendingReview;
  }
  if (rejectedReviewOverride || _hasRequiredProofRejected(capability)) {
    return ProviderCapabilityStatus.rejected;
  }
  return capability.status;
}

ProviderCapabilityActionState resolveCapabilityActionState({
  required ProviderCapability capability,
  required ProviderCapabilityStatus displayStatus,
  bool pendingReviewOverride = false,
  bool subscriptionValid = true,
}) {
  if (pendingReviewOverride ||
      displayStatus == ProviderCapabilityStatus.pendingReview ||
      _hasRequiredProofPending(capability)) {
    return ProviderCapabilityActionState.verificationPending;
  }
  if (displayStatus == ProviderCapabilityStatus.rejected ||
      _hasRequiredProofRejected(capability)) {
    return ProviderCapabilityActionState.evidenceRejected;
  }
  if (capability.activationStatus == 'active' ||
      displayStatus == ProviderCapabilityStatus.active) {
    return ProviderCapabilityActionState.active;
  }
  // Subscription expiry deactivates the row but preserves activatedAt. Keep
  // previously activated services manageable instead of offering renewal.
  if (capability.activationStatus == 'expired' &&
      capability.activatedAt != null) {
    return ProviderCapabilityActionState.active;
  }
  if (capability.isWork &&
      (capability.activationStatus == 'expired' ||
          displayStatus == ProviderCapabilityStatus.expired ||
          displayStatus == ProviderCapabilityStatus.subscriptionRequired ||
          !subscriptionValid)) {
    return ProviderCapabilityActionState.subscriptionExpired;
  }
  if (capability.activationStatus == 'ready' ||
      displayStatus == ProviderCapabilityStatus.ready ||
      capability.isVerified) {
    return ProviderCapabilityActionState.readyToActivate;
  }
  return ProviderCapabilityActionState.notActivated;
}

bool _canToggleCapabilityPause(
  ProviderCapability capability, {
  required bool categoryActivated,
  required bool categorySuspended,
}) {
  if (!categoryActivated || categorySuspended) return false;
  if (_isServicePausedForActions(capability)) return true;
  final activationStatus = capability.activationStatus;
  return activationStatus == null
      ? capability.isActive
      : activationStatus == 'active';
}

bool _isServicePausedForActions(ProviderCapability capability) =>
    capability.isPaused || capability.activationStatus == 'paused';

bool _isCapabilityOperational(
  ProviderCapability capability,
  ProviderCapabilityStatus displayStatus,
) {
  if (displayStatus == ProviderCapabilityStatus.pendingReview ||
      displayStatus == ProviderCapabilityStatus.rejected) {
    return false;
  }
  if (capability.isPaused) return false;
  final activationStatus = capability.activationStatus;
  if (activationStatus != null) {
    return activationStatus == 'active' ||
        (activationStatus == 'expired' && capability.activatedAt != null);
  }
  return capability.isActive &&
      displayStatus == ProviderCapabilityStatus.active;
}

class CapabilityBadge extends StatelessWidget {
  const CapabilityBadge({
    super.key,
    required this.capability,
    this.showProfileDetails = false,
    this.opportunityCount,
    this.onTap,
    this.onAddProof,
    this.onEdit,
    this.onTogglePause,
    this.onRemove,
    this.onActivate,
    this.onViewPendingStatus,
    this.onRenewSubscription,
    this.hiddenForCompanyOnly = false,
    this.providerType,
    this.providerEntitySubtype,
    this.pendingReviewOverride = false,
    this.rejectedReviewOverride = false,
    this.rejectionReason,
    this.categoryCapabilityCount = 1,
    this.subscriptionValid = true,
    this.hasExpiredSubscription = false,
    this.categoryActivated = false,
    this.requiresCategoryActivation = false,
    this.categorySuspended = false,
    this.onCancelRemoval,
  });

  final ProviderCapability capability;
  final bool showProfileDetails;
  final int? opportunityCount;
  final VoidCallback? onTap;
  final VoidCallback? onAddProof;
  final VoidCallback? onEdit;
  final ValueChanged<bool>? onTogglePause;
  final VoidCallback? onRemove;
  final VoidCallback? onActivate;
  final VoidCallback? onViewPendingStatus;
  final VoidCallback? onRenewSubscription;
  final bool hiddenForCompanyOnly;
  final ProviderCategoryType? providerType;
  final ProviderEntitySubtype? providerEntitySubtype;
  final bool pendingReviewOverride;
  final bool rejectedReviewOverride;
  final String? rejectionReason;
  final int categoryCapabilityCount;
  final bool subscriptionValid;
  final bool hasExpiredSubscription;
  final bool categoryActivated;
  final bool requiresCategoryActivation;
  final bool categorySuspended;
  final VoidCallback? onCancelRemoval;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final bg = isDark ? AppColors.bg2Dark : AppColors.bg2Light;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final text2 = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final localeCode = Localizations.localeOf(context).languageCode;
    final displayStatus = _cardDisplayStatus(
      capability,
      pendingReviewOverride: pendingReviewOverride,
      rejectedReviewOverride: rejectedReviewOverride,
    );
    final isOperational = _isCapabilityOperational(capability, displayStatus);

    final isJob = capability.isWork;
    final hasRoleProofToAdd = !isJob ||
        capability.roleQualificationClaims.any((claim) {
          if (claim['is_evidence'] != true) return false;
          final hasEvidence = claim['has_evidence'] == true;
          final status = claim['status']?.toString();
          final proofIsAlreadySubmitted = hasEvidence &&
              (status == 'pending_review' ||
                  status == 'verified' ||
                  (status == 'expired' && claim['verified_at'] != null));
          return !proofIsAlreadySubmitted;
        });
    final noProofIndividualLoan =
        capability.categorySlug == 'financial_services' &&
            (capability.identityType == 'individual' ||
                providerType == ProviderCategoryType.individual);
    final canAddProof = onAddProof != null &&
        hasRoleProofToAdd &&
        !noProofIndividualLoan &&
        displayStatus != ProviderCapabilityStatus.providerVerified &&
        displayStatus != ProviderCapabilityStatus.pendingReview;
    final icon = capability.categoryIcon ?? (isJob ? '💼' : '🔧');
    final capabilityFallback = NeedCapability(
      slug: capability.capabilitySlug,
      categorySlug: capability.categorySlug ?? '',
      name: capability.capabilityName ?? capability.capabilitySlug,
    ).localizedName(localeCode);
    final name =
        capability.categorySlug == LoanFinancingServiceGroups.categorySlug
            ? LoanFinancingServiceGroups.groupNameForCapability(
                  capability.capabilitySlug,
                ) ??
                'Loans and Financing'
            : _capabilityDisplayName(
                capability.capabilitySlug,
                capabilityFallback,
                l10n,
              );
    final category =
        capability.categorySlug == LoanFinancingServiceGroups.categorySlug
            ? 'Loans and Financing'
            : capability.categorySlug == null
                ? capability.categoryName ?? ''
                : NeedCategory(
                    slug: capability.categorySlug!,
                    name: capability.categoryName ?? capability.categorySlug!,
                    icon: icon,
                  ).localizedName(localeCode);
    final categoryKind = isJob
        ? l10n.providerTypeIndividual
        : providerType == ProviderCategoryType.company
            ? providerEntitySubtype == ProviderEntitySubtype.organization
                ? l10n.providerSubtypeOrganization
                : l10n.providerSubtypeCompany
            : providerType == ProviderCategoryType.individual
                ? l10n.providerTypeIndividual
                : null;
    final identityAccent = providerType == ProviderCategoryType.company
        ? AppColors.proPurple
        : AppColors.accent;

    // Compute one-line status note
    String statusNote;
    if (displayStatus == ProviderCapabilityStatus.providerVerified) {
      statusNote = '';
    } else if (displayStatus == ProviderCapabilityStatus.pendingReview) {
      statusNote = l10n.providerCapabilityPendingReview;
    } else if (displayStatus == ProviderCapabilityStatus.rejected) {
      statusNote = rejectionReason?.trim().isNotEmpty == true
          ? rejectionReason!.trim()
          : capability.latestRejectReason?.trim().isNotEmpty == true
              ? capability.latestRejectReason!.trim()
              : l10n.providerCapabilityRejected;
    } else if (displayStatus == ProviderCapabilityStatus.expired) {
      statusNote = l10n.expired;
    } else if (noProofIndividualLoan) {
      statusNote = loanProductText(context, 'individual_no_proof');
    } else if (isJob &&
        providerType == ProviderCategoryType.company &&
        capability.qualificationIds.isEmpty &&
        capability.kindIds.isEmpty) {
      statusNote = l10n.providerTypeJobNeedsDetails;
    } else if (capability.verificationPolicy ==
        ProviderVerificationPolicy.requiredProof) {
      statusNote = l10n.providerPolicyProofRequired;
    } else if (capability.verificationPolicy ==
        ProviderVerificationPolicy.optionalProof) {
      statusNote = l10n.providerPolicyProofLater;
    } else {
      statusNote = l10n.providerPolicyProofLater;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: displayStatus == ProviderCapabilityStatus.pendingReview
              ? null
              : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: identityAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(icon, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 12),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tag & Category
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: identityAccent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isJob ? 'Job' : 'Service',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: identityAccent,
                              ),
                            ),
                          ),
                          if (category.isNotEmpty || categoryKind != null) ...[
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                [
                                  if (categoryKind != null) categoryKind,
                                  category,
                                ].where((part) => part.isNotEmpty).join(' · '),
                                style: TextStyle(fontSize: 12, color: text2),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (hiddenForCompanyOnly) ...[
                        const SizedBox(height: 4),
                        Text(l10n.providerTypeHiddenCompanyOnly,
                            style: TextStyle(fontSize: 11, color: text2)),
                      ],
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (!isOperational &&
                              displayStatus !=
                                  ProviderCapabilityStatus.active &&
                              displayStatus !=
                                  ProviderCapabilityStatus.inactive &&
                              displayStatus !=
                                  ProviderCapabilityStatus.providerVerified)
                            ProviderVerificationChip(
                              level: capability.verificationLevel,
                              status: displayStatus,
                            ),
                          if (opportunityCount != null && opportunityCount! > 0)
                            _OpportunityPill(
                                count: opportunityCount!, l10n: l10n),
                          if (capability.isScheduledForRemoval)
                            _ScheduledRemovalCountdownPill(
                              daysRemaining: capability.daysUntilDeletion ?? 0,
                              l10n: l10n,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (statusNote.isNotEmpty || canAddProof)
                        Row(
                          children: [
                            if (statusNote.isNotEmpty)
                              Expanded(
                                child: Text(
                                  statusNote,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: text2,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            if (canAddProof) ...[
                              if (statusNote.isNotEmpty)
                                const SizedBox(width: 8),
                              InkWell(
                                onTap: onAddProof,
                                borderRadius: BorderRadius.circular(4),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 2, horizontal: 1),
                                  child: Text(
                                    l10n.companyEvidenceAdd,
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      if (capability.isScheduledForRemoval &&
                          onCancelRemoval != null)
                        _CancelRemovalAction(
                          l10n: l10n,
                          onCancelRemoval: onCancelRemoval!,
                        )
                      else if (!categorySuspended &&
                          capability.activationStatus != 'suspended')
                        _CapabilityContextualAction(
                          actionState: displayStatus ==
                                  ProviderCapabilityStatus.pendingReview
                              ? ProviderCapabilityActionState
                                  .verificationPending
                              : displayStatus ==
                                      ProviderCapabilityStatus.rejected
                                  ? ProviderCapabilityActionState
                                      .evidenceRejected
                                  : categoryActivated
                                      ? ProviderCapabilityActionState.active
                                      : requiresCategoryActivation
                                          ? ProviderCapabilityActionState
                                              .notActivated
                                          : resolveCapabilityActionState(
                                              capability: capability,
                                              displayStatus: displayStatus,
                                              pendingReviewOverride:
                                                  pendingReviewOverride,
                                              subscriptionValid:
                                                  subscriptionValid,
                                            ),
                          isOperational: categoryActivated ||
                              (isOperational && !requiresCategoryActivation),
                          l10n: l10n,
                          hasExpiredSubscription: hasExpiredSubscription ||
                              capability.activationStatus == 'expired',
                          requiresCategoryActivation:
                              requiresCategoryActivation,
                          onActivate: onActivate,
                          onViewStatus: onViewPendingStatus ?? onTap,
                          onResubmitEvidence: onAddProof ?? onEdit ?? onTap,
                          onManageServices: onTap ?? onEdit,
                          onRenewSubscription: onRenewSubscription,
                        ),
                      if (capability.capabilitySlug ==
                          'i_have_an_audience') ...[
                        const SizedBox(height: 8),
                        _DeclaredAudience(capability: capability, l10n: l10n),
                      ],
                      if (capability.metadata['institution'] != null ||
                          capability.metadata['role'] != null) ...[
                        const SizedBox(height: 6),
                        _DeclaredOrganisation(capability: capability),
                      ],
                      if (showProfileDetails) ...[
                        const SizedBox(height: 8),
                        _CapabilityProfileSummary(capability: capability),
                      ],
                    ],
                  ),
                ),
                // Three-dot menu or remove button
                if (capability.isScheduledForRemoval &&
                        onCancelRemoval != null ||
                    onEdit != null ||
                    onRemove != null ||
                    (onTogglePause != null &&
                        _canToggleCapabilityPause(
                          capability,
                          categoryActivated: categoryActivated,
                          categorySuspended: categorySuspended,
                        )))
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert_rounded, color: text2, size: 20),
                    padding: EdgeInsets.zero,
                    menuPadding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 132,
                      maxWidth: 156,
                    ),
                    onSelected: (val) {
                      if (val == 'edit' && onEdit != null) onEdit!();
                      if (val == 'restore' && onCancelRemoval != null) {
                        onCancelRemoval!();
                      }
                      if (val == 'pause' && onTogglePause != null) {
                        onTogglePause!(
                          !_isServicePausedForActions(capability),
                        );
                      }
                      if (val == 'remove' && onRemove != null) onRemove!();
                    },
                    itemBuilder: (ctx) => [
                      if (capability.isScheduledForRemoval &&
                          onCancelRemoval != null)
                        PopupMenuItem(
                          value: 'restore',
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.undo_rounded, size: 18),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  l10n.providerActionCancelRemoval,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!capability.isScheduledForRemoval && onEdit != null)
                        const PopupMenuItem(
                          value: 'edit',
                          height: 40,
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Edit',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!capability.isScheduledForRemoval &&
                          onTogglePause != null &&
                          _canToggleCapabilityPause(
                            capability,
                            categoryActivated: categoryActivated,
                            categorySuspended: categorySuspended,
                          ))
                        PopupMenuItem(
                          value: 'pause',
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Icon(
                                _isServicePausedForActions(capability)
                                    ? Icons.play_arrow_outlined
                                    : Icons.pause_circle_outline,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _isServicePausedForActions(capability)
                                      ? 'Resume'
                                      : (isJob ? 'Pause jobs' : 'Pause'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!capability.isScheduledForRemoval && onRemove != null)
                        PopupMenuItem(
                          value: 'remove',
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.delete_outline,
                                  size: 18, color: Colors.redAccent),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  l10n.removeService,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      const TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                else if (displayStatus !=
                        ProviderCapabilityStatus.pendingReview &&
                    onRemove != null)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    color: text2,
                    tooltip: l10n.removeService,
                    onPressed: onRemove,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Displays individual work roles from one category in a single card.
class GroupedWorkCapabilityCard extends StatelessWidget {
  const GroupedWorkCapabilityCard({
    super.key,
    required this.capabilities,
    required this.providerType,
    this.providerEntitySubtype,
    this.pendingReviewOverride = false,
    this.rejectedReviewOverride = false,
    this.rejectionReason,
    this.showFinancialParents = false,
    required this.opportunityCount,
    required this.onTap,
    required this.onEdit,
    required this.onTogglePause,
    required this.onRemove,
    this.onActivate,
    this.onViewPendingStatus,
    this.onRenewSubscription,
    this.onAddProof,
    this.categoryCapabilityCount = 1,
    this.subscriptionValid = true,
    this.hasExpiredSubscription = false,
    this.categoryActivated = false,
    this.requiresCategoryActivation = false,
    this.categorySuspended = false,
    this.onCancelRemoval,
  });

  final List<ProviderCapability> capabilities;
  final ProviderCategoryType providerType;
  final ProviderEntitySubtype? providerEntitySubtype;
  final bool pendingReviewOverride;
  final bool rejectedReviewOverride;
  final String? rejectionReason;
  final bool showFinancialParents;
  final int opportunityCount;
  final ValueChanged<ProviderCapability> onTap;
  final ValueChanged<ProviderCapability> onEdit;
  final void Function(ProviderCapability, bool) onTogglePause;
  final ValueChanged<ProviderCapability> onRemove;
  final ValueChanged<ProviderCapability>? onActivate;
  final ValueChanged<ProviderCapability>? onViewPendingStatus;
  final VoidCallback? onRenewSubscription;
  final ValueChanged<ProviderCapability>? onAddProof;
  final int categoryCapabilityCount;
  final bool subscriptionValid;
  final bool hasExpiredSubscription;
  final bool categoryActivated;
  final bool requiresCategoryActivation;
  final bool categorySuspended;
  final ValueChanged<ProviderCapability>? onCancelRemoval;

  bool _hasApprovedProof(ProviderCapability capability) => capability.isWork
      ? capability.roleQualificationClaims.any((claim) =>
          claim['status'] == 'verified' && claim['has_evidence'] == true)
      : capability.verificationLevel ==
          ProviderVerificationLevel.providerVerified;

  bool _awaitingRequiredApproval(ProviderCapability capability) {
    if (_hasApprovedProof(capability)) return false;
    if (capability.verificationPolicy ==
            ProviderVerificationPolicy.requiredProof ||
        capability.pendingEvidenceCount > 0) {
      return true;
    }
    return capability.isWork &&
        capability.roleQualificationClaims.any((claim) =>
            claim['is_required_proof'] == true ||
            claim['has_evidence'] == true ||
            claim['status'] == 'pending_review');
  }

  ProviderCapabilityStatus _displayStatusFor(ProviderCapability capability) {
    final reviewStatus = _cardDisplayStatus(
      capability,
      pendingReviewOverride: pendingReviewOverride,
      rejectedReviewOverride: rejectedReviewOverride,
    );
    final requiresProof = capability.verificationPolicy ==
            ProviderVerificationPolicy.requiredProof ||
        (capability.isWork &&
            capability.roleQualificationClaims
                .any((claim) => claim['is_required_proof'] == true));
    if (reviewStatus == ProviderCapabilityStatus.pendingReview ||
        reviewStatus == ProviderCapabilityStatus.rejected) {
      return reviewStatus;
    }
    if (!_hasApprovedProof(capability) &&
        requiresProof &&
        capability.status == ProviderCapabilityStatus.active) {
      return ProviderCapabilityStatus.inactive;
    }
    return reviewStatus;
  }

  @override
  Widget build(BuildContext context) {
    final first = capabilities.first;
    final proofReviewCapability = capabilities
            .where((capability) =>
                _displayStatusFor(capability) ==
                ProviderCapabilityStatus.pendingReview)
            .firstOrNull ??
        capabilities
            .where((capability) =>
                _displayStatusFor(capability) ==
                ProviderCapabilityStatus.rejected)
            .firstOrNull;
    final cardStatusCapability = proofReviewCapability ??
        capabilities
            .where((capability) => _isCapabilityOperational(
                  capability,
                  _displayStatusFor(capability),
                ))
            .firstOrNull ??
        capabilities
            .where((c) =>
                _displayStatusFor(c) ==
                ProviderCapabilityStatus.providerVerified)
            .firstOrNull ??
        capabilities
            .where(
                (c) => _displayStatusFor(c) == ProviderCapabilityStatus.active)
            .firstOrNull ??
        first;
    final cardDisplayStatus = _displayStatusFor(cardStatusCapability);
    final roleRejectionReason = cardStatusCapability.roleQualificationClaims
        .where((claim) =>
            claim['is_required_proof'] == true && claim['status'] == 'rejected')
        .map((claim) => claim['reject_reason']?.toString())
        .whereType<String>()
        .firstOrNull;
    final cardRejectionReason = rejectionReason?.trim().isNotEmpty == true
        ? rejectionReason!.trim()
        : cardStatusCapability.latestRejectReason?.trim().isNotEmpty == true
            ? cardStatusCapability.latestRejectReason!.trim()
            : roleRejectionReason?.trim().isNotEmpty == true
                ? roleRejectionReason!.trim()
                : null;
    final isOperational =
        _isCapabilityOperational(cardStatusCapability, cardDisplayStatus);
    final isWork = first.isWork;
    bool canToggleCategoryPause(ProviderCapability capability) =>
        _canToggleCapabilityPause(
          capability,
          categoryActivated: categoryActivated,
          categorySuspended: categorySuspended,
        );
    final serviceActionCapability = capabilities.firstWhere(
      (capability) =>
          canToggleCategoryPause(capability) &&
          _isServicePausedForActions(capability),
      orElse: () => capabilities.firstWhere(
        canToggleCategoryPause,
        orElse: () => cardStatusCapability,
      ),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text2 = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final category =
        first.categorySlug == LoanFinancingServiceGroups.categorySlug
            ? 'Loans and Financing'
            : first.categorySlug == null
                ? first.categoryName ?? ''
                : NeedCategory(
                    slug: first.categorySlug!,
                    name: first.categoryName ?? first.categorySlug!,
                    icon: first.categoryIcon ?? '🔧',
                  ).localizedName(Localizations.localeOf(context).languageCode);
    final providerLabel =
        !isWork && providerType == ProviderCategoryType.company
            ? providerEntitySubtype == ProviderEntitySubtype.organization
                ? AppLocalizations.of(context)!.providerSubtypeOrganization
                : AppLocalizations.of(context)!.providerSubtypeCompany
            : AppLocalizations.of(context)!.providerTypeIndividual;
    final financeGroups = <String, List<ProviderCapability>>{};
    if (showFinancialParents) {
      for (final capability in capabilities) {
        final parent = LoanFinancingServiceGroups.groupNameForCapability(
          capability.capabilitySlug,
        );
        if (parent != null) {
          financeGroups
              .putIfAbsent(parent, () => <ProviderCapability>[])
              .add(capability);
        }
      }
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bg2Dark : AppColors.bg2Light,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: (providerType == ProviderCategoryType.company
                        ? AppColors.proPurple
                        : AppColors.accent)
                    .withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12)),
            child: Text(first.categoryIcon ?? '💼',
                style: const TextStyle(fontSize: 20))),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: (providerType == ProviderCategoryType.company
                            ? AppColors.proPurple
                            : AppColors.accent)
                        .withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(4)),
                child: Text(isWork ? 'Job' : 'Service',
                    style: TextStyle(
                        fontSize: 11,
                        color: providerType == ProviderCategoryType.company
                            ? AppColors.proPurple
                            : AppColors.accent,
                        fontWeight: FontWeight.w700))),
            const SizedBox(width: 8),
            Expanded(
                child: Text('$providerLabel · $category',
                    style: TextStyle(color: text2))),
          ]),
          if (showFinancialParents)
            for (final group in LoanFinancingServiceGroups.groups)
              if (financeGroups.containsKey(group.name)) ...[
                const SizedBox(height: 8),
                Text(group.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        )),
              ],
          if (!showFinancialParents)
            for (final item in () {
              final seen = <(String, ProviderCapabilityStatus)>{};
              return capabilities.where((candidate) {
                final label =
                    (candidate.capabilityName ?? candidate.capabilitySlug)
                        .trim()
                        .toLowerCase();
                return seen.add((label, _displayStatusFor(candidate)));
              });
            }()) ...[
              const SizedBox(height: 8),
              Builder(builder: (context) {
                final itemDisplayStatus = _displayStatusFor(item);
                final isItemPending =
                    itemDisplayStatus == ProviderCapabilityStatus.pendingReview;
                final awaitingRoleApproval = _awaitingRequiredApproval(item);
                final unapprovedWorkColor = Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: isDark ? 0.52 : 0.48);
                return InkWell(
                    onTap: isItemPending ? null : () => onTap(item),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.capabilityName ?? item.capabilitySlug,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: awaitingRoleApproval
                                        ? unapprovedWorkColor
                                        : null,
                                    fontWeight: FontWeight.w700,
                                  )),
                          if (!isWork &&
                              providerType != ProviderCategoryType.company &&
                              itemDisplayStatus !=
                                  ProviderCapabilityStatus.active &&
                              itemDisplayStatus !=
                                  ProviderCapabilityStatus.inactive &&
                              itemDisplayStatus !=
                                  ProviderCapabilityStatus
                                      .providerVerified) ...[
                            const SizedBox(height: 3),
                            ProviderVerificationChip(
                                level: item.verificationLevel,
                                status: itemDisplayStatus),
                          ],
                        ]));
              }),
            ],
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 4, children: [
            if (!isOperational &&
                !pendingReviewOverride &&
                cardDisplayStatus != ProviderCapabilityStatus.active &&
                cardDisplayStatus != ProviderCapabilityStatus.inactive &&
                cardDisplayStatus != ProviderCapabilityStatus.providerVerified)
              _CapabilityStatePill(
                capability: cardStatusCapability,
                displayStatus: cardDisplayStatus,
                pendingReviewOverride: pendingReviewOverride,
                onTap: pendingReviewOverride && onViewPendingStatus != null
                    ? () => onViewPendingStatus!(cardStatusCapability)
                    : null,
              ),
            if (opportunityCount > 0)
              _OpportunityPill(
                  count: opportunityCount, l10n: AppLocalizations.of(context)!),
            if (capabilities.any((c) => c.isScheduledForRemoval))
              _ScheduledRemovalCountdownPill(
                daysRemaining: capabilities
                        .where((c) => c.isScheduledForRemoval)
                        .map((c) => c.daysUntilDeletion ?? 0)
                        .fold<int?>(
                          null,
                          (minDays, d) =>
                              minDays == null || d < minDays ? d : minDays,
                        ) ??
                    0,
                l10n: AppLocalizations.of(context)!,
              ),
          ]),
          if (cardDisplayStatus == ProviderCapabilityStatus.rejected &&
              cardRejectionReason != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                cardRejectionReason,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.danger,
                    ),
              ),
            ),
          if (capabilities.any((c) => c.isScheduledForRemoval) &&
              onCancelRemoval != null)
            _CancelRemovalAction(
              l10n: AppLocalizations.of(context)!,
              onCancelRemoval: () => onCancelRemoval!(
                capabilities.firstWhere((c) => c.isScheduledForRemoval),
              ),
            )
          else if (!categorySuspended &&
              cardStatusCapability.activationStatus != 'suspended')
            _CapabilityContextualAction(
              actionState: cardDisplayStatus ==
                      ProviderCapabilityStatus.pendingReview
                  ? ProviderCapabilityActionState.verificationPending
                  : cardDisplayStatus == ProviderCapabilityStatus.rejected
                      ? ProviderCapabilityActionState.evidenceRejected
                      : categoryActivated
                          ? ProviderCapabilityActionState.active
                          : requiresCategoryActivation
                              ? ProviderCapabilityActionState.notActivated
                              : resolveCapabilityActionState(
                                  capability: cardStatusCapability,
                                  displayStatus: cardDisplayStatus,
                                  pendingReviewOverride: pendingReviewOverride,
                                  subscriptionValid: subscriptionValid,
                                ),
              isOperational: categoryActivated ||
                  (isOperational && !requiresCategoryActivation),
              l10n: AppLocalizations.of(context)!,
              hasExpiredSubscription: hasExpiredSubscription ||
                  cardStatusCapability.activationStatus == 'expired',
              requiresCategoryActivation: requiresCategoryActivation,
              onActivate: onActivate == null
                  ? null
                  : () => onActivate!(cardStatusCapability),
              onViewStatus: onViewPendingStatus != null
                  ? () => onViewPendingStatus!(cardStatusCapability)
                  : () => onTap(cardStatusCapability),
              onResubmitEvidence: onAddProof != null
                  ? () => onAddProof!(cardStatusCapability)
                  : () => onEdit(cardStatusCapability),
              onManageServices: () => onTap(cardStatusCapability),
              onRenewSubscription: onRenewSubscription,
            ),
        ])),
        PopupMenuButton<String>(
            menuPadding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 132, maxWidth: 156),
            onSelected: (action) {
              if (action == 'edit') onEdit(first);
              if (action == 'restore' && onCancelRemoval != null) {
                onCancelRemoval!(
                  capabilities.firstWhere((c) => c.isScheduledForRemoval),
                );
              }
              if (action == 'remove') onRemove(serviceActionCapability);
              if (action == 'pause') {
                onTogglePause(
                  serviceActionCapability,
                  !_isServicePausedForActions(serviceActionCapability),
                );
              }
            },
            itemBuilder: (_) => [
                  if (capabilities.any((c) => c.isScheduledForRemoval) &&
                      onCancelRemoval != null)
                    PopupMenuItem(
                      value: 'restore',
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(children: [
                        const Icon(Icons.undo_rounded, size: 18),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            AppLocalizations.of(context)!
                                .providerActionCancelRemoval,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ]),
                    ),
                  if (!capabilities.any((c) => c.isScheduledForRemoval))
                    const PopupMenuItem(
                        value: 'edit',
                        height: 40,
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Row(children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ])),
                  if (!capabilities.any((c) => c.isScheduledForRemoval) &&
                      canToggleCategoryPause(serviceActionCapability))
                    PopupMenuItem(
                        value: 'pause',
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(children: [
                          Icon(
                            _isServicePausedForActions(serviceActionCapability)
                                ? Icons.play_arrow_outlined
                                : Icons.pause_circle_outline,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(_isServicePausedForActions(
                                  serviceActionCapability)
                              ? 'Resume'
                              : 'Pause'),
                        ])),
                  if (!capabilities.any((c) => c.isScheduledForRemoval))
                    const PopupMenuItem(
                        value: 'remove',
                        height: 40,
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Row(children: [
                          Icon(Icons.delete_outline,
                              size: 18, color: Colors.redAccent),
                          SizedBox(width: 8),
                          Text('Remove',
                              style: TextStyle(color: Colors.redAccent)),
                        ])),
                ]),
      ]),
    );
  }
}

class _CapabilityProfileSummary extends StatelessWidget {
  const _CapabilityProfileSummary({required this.capability});

  final ProviderCapability capability;

  @override
  Widget build(BuildContext context) {
    final engagements = capability.engagements;
    final details = <String>[
      if (engagements.contains('service')) 'Provides service',
      if (engagements.contains('work')) 'Available for jobs',
    ];

    final evidenceParts = <String>[
      if (capability.pendingEvidenceCount > 0)
        '${capability.pendingEvidenceCount} pending',
      if (capability.approvedEvidenceCount > 0)
        '${capability.approvedEvidenceCount} approved',
      if (capability.rejectedEvidenceCount > 0)
        '${capability.rejectedEvidenceCount} rejected',
      if (capability.expiredEvidenceCount > 0)
        '${capability.expiredEvidenceCount} expired',
    ];

    if (details.isEmpty &&
        evidenceParts.isEmpty &&
        capability.latestRejectReason == null) {
      return const SizedBox.shrink();
    }

    final text2 =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.68);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.isNotEmpty)
          Text(
            details.join(' · '),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: text2,
                ),
          ),
        if (evidenceParts.isNotEmpty) ...[
          const SizedBox(height: 5),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final part in evidenceParts) _MiniPill(label: part),
            ],
          ),
        ],
        if (capability.latestRejectReason != null &&
            capability.latestRejectReason!.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            capability.latestRejectReason!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.danger,
                ),
          ),
        ],
      ],
    );
  }
}

class _CapabilityStatePill extends StatelessWidget {
  const _CapabilityStatePill({
    required this.capability,
    required this.displayStatus,
    this.pendingReviewOverride = false,
    this.onTap,
  });

  final ProviderCapability capability;
  final ProviderCapabilityStatus displayStatus;
  final bool pendingReviewOverride;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = ProviderVerificationChip(
      level: capability.verificationLevel,
      status: pendingReviewOverride
          ? ProviderCapabilityStatus.pendingReview
          : displayStatus,
    );
    if (onTap == null) return chip;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: chip,
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = AppColors.proPurple.withValues(alpha: isDark ? 0.14 : 0.08);
    final borderColor =
        AppColors.proPurple.withValues(alpha: isDark ? 0.42 : 0.28);
    final textColor = isDark ? const Color(0xFFB99AFF) : AppColors.proPurple;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: borderColor,
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 11,
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _DeclaredAudience extends StatelessWidget {
  const _DeclaredAudience({required this.capability, required this.l10n});

  final ProviderCapability capability;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final metadata = capability.metadata;
    final platforms = (metadata['audience_platforms'] as List? ?? const [])
        .map((platform) => _platformLabel(platform.toString(), l10n))
        .join(', ');
    final count = metadata['audience_followers_count']?.toString();
    final location = metadata['audience_main_location']?.toString();
    final interest = metadata['audience_main_interest']?.toString();
    final details = <String>[
      if (platforms.isNotEmpty) platforms,
      if (count != null && count.isNotEmpty)
        '${l10n.audienceFollowersMembersCount}: $count',
      if (location != null && location.isNotEmpty)
        '${l10n.audienceMainLocation}: $location',
      if (interest != null && interest.isNotEmpty)
        '${l10n.audienceMainInterest}: $interest',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.declaredAudience,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            details.join(' · '),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _DeclaredOrganisation extends StatelessWidget {
  const _DeclaredOrganisation({required this.capability});

  final ProviderCapability capability;

  @override
  Widget build(BuildContext context) {
    final metadata = capability.metadata;
    final institution = metadata['institution']?.toString();
    final role = metadata['role']?.toString();
    final parts = <String>[
      if (institution != null && institution.isNotEmpty) institution,
      if (role != null && role.isNotEmpty) role,
    ];
    if (parts.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        const Icon(Icons.business_outlined, size: 13, color: AppColors.accent),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            parts.join(' · '),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

String _platformLabel(String slug, AppLocalizations l10n) => switch (slug) {
      'tiktok' => l10n.audiencePlatformTikTok,
      'instagram' => l10n.audiencePlatformInstagram,
      'youtube' => l10n.audiencePlatformYouTube,
      'facebook' => l10n.audiencePlatformFacebook,
      'whatsapp' => l10n.audiencePlatformWhatsApp,
      _ => l10n.audiencePlatformOther,
    };

String _capabilityDisplayName(
  String slug,
  String fallback,
  AppLocalizations l10n,
) =>
    switch (slug) {
      // Marketing
      'marketing_services' => l10n.marketingAndPromotion,
      'social_media_marketing' => l10n.socialMediaMarketing,
      'influencer_marketing' => l10n.influencerMarketing,
      'content_creation' => l10n.contentCreation,
      'product_reviews' => l10n.productReviews,
      'event_promotion' => l10n.eventPromotion,
      'affiliate_marketing' => l10n.affiliateMarketing,
      'advertising_campaigns' => l10n.advertisingCampaigns,
      'brand_promotion' => l10n.brandPromotion,
      'other_marketing_services' => l10n.otherMarketingServices,
      'i_have_an_audience' => l10n.iHaveAnAudience,
      // Financial Services
      'bank_loan_agent' => l10n.bankLoanAgentCapability,
      'money_lender_private_lender' => l10n.moneyLenderPrivateLenderCapability,
      'financial_advisory' => l10n.financialAdvisoryCapability,
      'forex_currency_exchange' => l10n.forexCurrencyExchangeCapability,
      'loan_services' => l10n.loanServicesCapability,
      'sacco_microfinance' => l10n.saccoMicrofinanceCapability,
      'other_financial_services' => l10n.otherFinancialServicesCapability,
      _ => fallback,
    };

class _OpportunityPill extends StatelessWidget {
  const _OpportunityPill({required this.count, required this.l10n});
  final int count;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        l10n.opportunitiesCount(count),
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.success,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ScheduledRemovalCountdownPill extends StatelessWidget {
  const _ScheduledRemovalCountdownPill({
    required this.daysRemaining,
    required this.l10n,
  });

  final int daysRemaining;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final label = daysRemaining <= 0
        ? l10n.providerDeletingToday
        : l10n.providerDeletingInDays(daysRemaining);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule_rounded, size: 12, color: AppColors.danger),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelRemovalAction extends StatelessWidget {
  const _CancelRemovalAction({
    required this.l10n,
    required this.onCancelRemoval,
  });

  final AppLocalizations l10n;
  final VoidCallback onCancelRemoval;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        onPressed: onCancelRemoval,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: AppColors.danger,
          side: BorderSide(color: AppColors.danger.withValues(alpha: 0.45)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle:
              const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        icon: const Icon(Icons.undo_rounded, size: 15),
        label: Text(l10n.providerActionCancelRemoval),
      ),
    );
  }
}

class _CapabilityContextualAction extends StatelessWidget {
  const _CapabilityContextualAction({
    required this.actionState,
    required this.l10n,
    this.isOperational = false,
    this.hasExpiredSubscription = false,
    this.requiresCategoryActivation = false,
    this.onActivate,
    this.onViewStatus,
    this.onResubmitEvidence,
    this.onManageServices,
    this.onRenewSubscription,
  });

  final ProviderCapabilityActionState actionState;
  final AppLocalizations l10n;
  final bool isOperational;
  final bool hasExpiredSubscription;
  final bool requiresCategoryActivation;
  final VoidCallback? onActivate;
  final VoidCallback? onViewStatus;
  final VoidCallback? onResubmitEvidence;
  final VoidCallback? onManageServices;
  final VoidCallback? onRenewSubscription;

  @override
  Widget build(BuildContext context) {
    final (label, icon, callback) = switch (actionState) {
      ProviderCapabilityActionState.notActivated ||
      ProviderCapabilityActionState.readyToActivate =>
        (
          l10n.providerActionActivateCategory,
          Icons.power_settings_new_rounded,
          onActivate,
        ),
      ProviderCapabilityActionState.verificationPending => (
          l10n.companyVerificationPending,
          Icons.hourglass_top_rounded,
          onViewStatus,
        ),
      ProviderCapabilityActionState.evidenceRejected => (
          l10n.providerActionResubmitEvidence,
          Icons.upload_file_rounded,
          onResubmitEvidence,
        ),
      ProviderCapabilityActionState.active => (
          l10n.providerActionManageServices,
          Icons.tune_rounded,
          onManageServices,
        ),
      ProviderCapabilityActionState.subscriptionExpired => (
          hasExpiredSubscription
              ? l10n.providerActionRenewSubscription
              : l10n.providerUpgradeExplorePlans,
          Icons.workspace_premium_rounded,
          onRenewSubscription,
        ),
    };

    if (callback == null) return const SizedBox(width: 132, height: 32);

    final scheme = Theme.of(context).colorScheme;
    final isWarningAction =
        actionState == ProviderCapabilityActionState.subscriptionExpired ||
            actionState == ProviderCapabilityActionState.evidenceRejected ||
            actionState == ProviderCapabilityActionState.verificationPending;

    final actionColor = isOperational ? AppColors.success : scheme.primary;
    final buttonStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(132, 32),
      fixedSize: const Size(132, 32),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: isWarningAction ? AppColors.warning : actionColor,
      side: BorderSide(
        color: (isWarningAction ? AppColors.warning : actionColor)
            .withValues(alpha: 0.45),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        onPressed: callback,
        style: buttonStyle,
        icon: Icon(icon, size: 12),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

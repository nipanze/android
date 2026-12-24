/// Central client-side view of the server-managed provider activation policy.
/// The database RPC supplies these values; defaults mirror the initial policy
/// so the UI can still explain limits while older servers are unavailable.
class ProviderActivationPolicy {
  const ProviderActivationPolicy({
    this.individualAllowance = 5,
    this.companyAllowance = 12,
    this.tierCosts = const {'A': 1, 'B': 2, 'C': 3},
    this.individualPlan = 'provider',
    this.companyPlan = 'pro',
  });

  final int individualAllowance;
  final int companyAllowance;
  final Map<String, int> tierCosts;
  final String individualPlan;
  final String companyPlan;

  factory ProviderActivationPolicy.fromMap(Map<String, dynamic> map) {
    final costs = map['tier_costs'];
    return ProviderActivationPolicy(
      individualAllowance: (map['individual_allowance'] as num?)?.toInt() ?? 5,
      companyAllowance: (map['company_allowance'] as num?)?.toInt() ?? 12,
      tierCosts: costs is Map
          ? costs.map((key, value) => MapEntry(key.toString(),
              value is num ? value.toInt() : int.tryParse('$value') ?? 0))
          : const {'A': 1, 'B': 2, 'C': 3},
      individualPlan:
          _normalizePlan(map['individual_plan']?.toString() ?? 'provider'),
      companyPlan: map['company_plan']?.toString() ?? 'pro',
    );
  }

  int allowanceFor(String identityType) =>
      identityType == 'company' ? companyAllowance : individualAllowance;

  String requiredPlanFor(String identityType) =>
      identityType == 'company' ? companyPlan : individualPlan;

  bool subscriptionMatches(String identityType, String activePlan) =>
      _normalizePlan(activePlan) ==
      _normalizePlan(requiredPlanFor(identityType));

  static String _normalizePlan(String plan) =>
      plan == 'lender' ? 'provider' : plan;

  int costForTier(String? tier) => tierCosts[tier?.toUpperCase()] ?? 0;

  int activatedPoints(Iterable<String?> tiers) =>
      tiers.fold(0, (total, tier) => total + costForTier(tier));

  int remainingPoints(String identityType, Iterable<String?> activeTiers) =>
      allowanceFor(identityType) - activatedPoints(activeTiers);

  int additionalPointsNeeded({
    required String identityType,
    required Iterable<String?> activeTiers,
    required String? requestedTier,
  }) {
    final remaining = remainingPoints(identityType, activeTiers);
    final requested = costForTier(requestedTier);
    return requested > remaining ? requested - remaining : 0;
  }
}

/// Declarative travel work-profile rules shared by the editor and tests.
///
/// The same keys are seeded by `patch_travel_work_profile_rules.sql`; the
/// database remains authoritative for role proof approval and matching.
class TravelWorkProfilePolicy {
  const TravelWorkProfilePolicy._();

  static const categorySlug = 'travel_international';
  static const guideRole = 'tour_guide';
  static const agentRole = 'travel_agent_consultant';
  static const operationsRole = 'operations_manager';
  static const legacyDriverGuideRole = 'driver_guide';

  static const roles = [guideRole, agentRole, operationsRole];

  static const guideTours = <String, String>{
    'wildlife_safari': 'Wildlife',
    'cultural': 'Cultural',
    'city_tours': 'City',
    'adventure': 'Adventure',
  };
  static const guideVehicles = <String, String>{
    'safari_vehicle': 'Safari vehicle',
    'minibus': 'Minibus',
    'car': 'Car',
  };
  static const agentServices = <String, String>{
    'flights': 'Flights',
    'tours_packages': 'Tour packages',
    'visas': 'Visas',
    'airport_transfers': 'Airport transfers',
    'hajj_umrah': 'Hajj & Umrah',
    'relocation': 'Relocation',
  };
  static const operationsScopes = <String, String>{
    'staff': 'Staff',
    'fleet': 'Fleet',
    'bookings': 'Bookings',
    'suppliers': 'Suppliers',
  };

  /// The qualification key doubles as the role-specific proof requirement key.
  /// Conditions are evaluated from the selected role, kind, and answer data.
  static const requirements = <TravelProofRequirement>[
    TravelProofRequirement(
      roleSlug: guideRole,
      qualificationSlug: 'tourism_board_guide_licence',
      label: 'Guide licence',
    ),
    TravelProofRequirement(
      roleSlug: guideRole,
      qualificationSlug: 'valid_driving_licence_class',
      label: 'Driving licence',
      requiredKind: 'drive_guests',
    ),
    TravelProofRequirement(
      roleSlug: agentRole,
      qualificationSlug: 'travel_agency_licence',
      label: 'Travel agency licence or travel employer letter',
    ),
    TravelProofRequirement(
      roleSlug: agentRole,
      qualificationSlug: 'iata_certification',
      label: 'IATA or ticketing proof',
      requiredKind: 'flights',
    ),
    TravelProofRequirement(
      roleSlug: agentRole,
      qualificationSlug: 'hajj_operator_authorisation',
      label: 'Hajj/Umrah operator authorisation',
      requiredKind: 'hajj_umrah',
    ),
    TravelProofRequirement(
      roleSlug: agentRole,
      qualificationSlug: 'external_recruitment_licence',
      label: 'External recruitment licence',
      requiredKind: 'relocation',
      requiredAnswer: 'jobs_abroad',
      requiredAnswerValue: 'yes',
    ),
    TravelProofRequirement(
      roleSlug: operationsRole,
      qualificationSlug: 'operations_reference_letter',
      label: 'Reference confirming operations management experience',
    ),
    TravelProofRequirement(
      roleSlug: operationsRole,
      qualificationSlug: 'fleet_vehicle_proof',
      label: 'Vehicle insurance or logbook',
      requiredKind: 'fleet',
    ),
  ];

  static List<TravelProofRequirement> requiredFor({
    required Set<String> selectedRoles,
    required Map<String, Set<String>> kindsByRole,
    required Map<String, String> answersByRole,
    List<TravelProofRequirement>? policy,
  }) =>
      (policy ?? requirements).where((requirement) {
        if (!selectedRoles.contains(requirement.roleSlug)) return false;
        if (requirement.requiredKind != null &&
            !(kindsByRole[requirement.roleSlug] ?? const {}).contains(
              requirement.requiredKind,
            )) {
          return false;
        }
        if (requirement.requiredAnswer != null &&
            answersByRole[requirement.roleSlug] !=
                requirement.requiredAnswerValue) {
          return false;
        }
        return true;
      }).toList(growable: false);

  /// Returns selected roles that are missing a required Step 2 detail.
  static Set<String> rolesMissingDetails({
    required Set<String> selectedRoles,
    required Map<String, Set<String>> kindsByRole,
    required Map<String, String> answersByRole,
  }) {
    final missing = <String>{};
    for (final role in selectedRoles) {
      final kinds = kindsByRole[role] ?? const <String>{};
      if (role == guideRole) {
        final hasTour = kinds.any(guideTours.containsKey);
        final drivesGuests = kinds.contains('drive_guests');
        final hasVehicle = kinds.any(guideVehicles.containsKey);
        if (!hasTour || (drivesGuests && !hasVehicle)) missing.add(role);
      } else if (role == agentRole) {
        final hasService = kinds.any(agentServices.containsKey);
        final relocationAnswered = !kinds.contains('relocation') ||
            const {'yes', 'no'}.contains(answersByRole[role]);
        if (!hasService || !relocationAnswered) missing.add(role);
      } else if (role == operationsRole &&
          !kinds.any(operationsScopes.containsKey)) {
        missing.add(role);
      }
    }
    return missing;
  }
}

class TravelProofRequirement {
  const TravelProofRequirement({
    required this.roleSlug,
    required this.qualificationSlug,
    required this.label,
    this.requiredKind,
    this.requiredAnswer,
    this.requiredAnswerValue,
  });

  factory TravelProofRequirement.fromMap(Map<String, dynamic> map) =>
      TravelProofRequirement(
        roleSlug: map['role_slug']?.toString() ?? '',
        qualificationSlug: map['qualification_slug']?.toString() ?? '',
        label: map['display_name']?.toString() ?? '',
        requiredKind: map['required_kind_slug']?.toString(),
        requiredAnswer: map['required_answer_key']?.toString(),
        requiredAnswerValue: map['required_answer_value']?.toString(),
      );

  final String roleSlug;
  final String qualificationSlug;
  final String label;
  final String? requiredKind;
  final String? requiredAnswer;
  final String? requiredAnswerValue;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/provider/domain/entities/travel_work_profile_policy.dart';

void main() {
  group('TravelWorkProfilePolicy', () {
    Set<String> requirements({
      Set<String> roles = const {},
      Map<String, Set<String>> kinds = const {},
      Map<String, String> answers = const {},
    }) =>
        TravelWorkProfilePolicy.requiredFor(
          selectedRoles: roles,
          kindsByRole: kinds,
          answersByRole: answers,
        ).map((item) => item.qualificationSlug).toSet();

    test('guide only requires a guide licence until drive is enabled', () {
      expect(
        requirements(roles: {TravelWorkProfilePolicy.guideRole}),
        {'tourism_board_guide_licence'},
      );
      expect(
        requirements(
          roles: {TravelWorkProfilePolicy.guideRole},
          kinds: {
            TravelWorkProfilePolicy.guideRole: {'drive_guests', 'minibus'},
          },
        ),
        {'tourism_board_guide_licence', 'valid_driving_licence_class'},
      );
    });

    test('travel agent proof depends on selected services and answer', () {
      final agent = TravelWorkProfilePolicy.agentRole;
      expect(
        requirements(
          roles: {agent},
          kinds: {
            agent: {'visas'}
          },
        ),
        {'travel_agency_licence'},
      );
      expect(
        requirements(
          roles: {agent},
          kinds: {
            agent: {'flights'}
          },
        ),
        {'travel_agency_licence', 'iata_certification'},
      );
      expect(
        requirements(
          roles: {agent},
          kinds: {
            agent: {'hajj_umrah'}
          },
        ),
        {'travel_agency_licence', 'hajj_operator_authorisation'},
      );
      expect(
        requirements(
          roles: {agent},
          kinds: {
            agent: {'relocation'}
          },
          answers: {agent: 'no'},
        ),
        {'travel_agency_licence'},
      );
      expect(
        requirements(
          roles: {agent},
          kinds: {
            agent: {'relocation'}
          },
          answers: {agent: 'yes'},
        ),
        {'travel_agency_licence', 'external_recruitment_licence'},
      );
    });

    test('operations fleet proof appears only when fleet is selected', () {
      final ops = TravelWorkProfilePolicy.operationsRole;
      expect(
        requirements(roles: {
          ops
        }, kinds: {
          ops: {'staff'}
        }),
        {'operations_reference_letter'},
      );
      expect(
        requirements(roles: {
          ops
        }, kinds: {
          ops: {'fleet'}
        }),
        {'operations_reference_letter', 'fleet_vehicle_proof'},
      );
    });

    test('shows every applicable requirement once across roles', () {
      final all = TravelWorkProfilePolicy.requiredFor(
        selectedRoles: TravelWorkProfilePolicy.roles.toSet(),
        kindsByRole: {
          TravelWorkProfilePolicy.guideRole: {'drive_guests'},
          TravelWorkProfilePolicy.agentRole: {'flights', 'hajj_umrah'},
          TravelWorkProfilePolicy.operationsRole: {'staff', 'fleet'},
        },
        answersByRole: const {},
      );
      expect(all.map((item) => item.qualificationSlug).toSet(), hasLength(7));
      expect(all.map((item) => item.qualificationSlug).toList(), hasLength(7));
    });
  });
}

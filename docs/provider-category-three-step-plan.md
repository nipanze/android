# Provider category setup: three steps

Every provider category follows the same three stage setup. The chosen identity controls the accent color: company uses purple (`AppColors.proPurple`), while individual/business uses blue (`AppColors.accent`). Category specific fields and verification remain inside the relevant stage.

| Step | Company | Individual |
| --- | --- | --- |
| 1. Choose services | Select the services or roles offered by the company. | Select the services or work roles offered by the individual. |
| 2. Add details | Enter company/organization identity, contact, service area, and category specific details. | Add personal/work details such as role kinds, experience, availability, and preferences. |
| 3. Review and verify | Upload applicable category documents and save the company profile. | Add applicable qualifications or evidence, then save the profile. |

## Implemented

- Added the reusable `ProviderFlowProgress` widget with three segments and identity based purple/blue accents.
- Company details now consistently present as step 2 of 3 across categories; travel keeps its existing step 3 verification substep.
- Individual role setup already uses three stages (service/role selection, role details, and qualifications/proof); its steps retain the blue accent.
- Existing category specific fields and document requirements are preserved.

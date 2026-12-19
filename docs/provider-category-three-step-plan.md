# Provider category setup: three steps

Every provider category follows the same three-stage setup. The chosen identity controls the accent color: Company / Organization uses purple (`AppColors.proPurple`), while Individual uses blue (`AppColors.accent`). Category-specific fields and verification remain inside the relevant stage.

| Step | Company | Individual |
| --- | --- | --- |
| 1. Choose services | Select the services or roles offered by the company. | Select the services or work roles offered by the individual. |
| 2. Add details | Enter company/organization identity, contact, service area, and category-specific details. | Add personal/work details such as role kinds, experience, availability, and preferences. |
| 3. Review and verify | Upload applicable company documents and save the profile. | Add applicable qualifications or evidence, then save the profile. |

## Implemented

- Added the reusable `ProviderFlowProgress` widget with three segments and identity-based purple/blue accents.
- Company categories use step 1 for services, step 2 for company details, and step 3 for document review and saving; travel retains its dedicated verification screen.
- Individual role setup uses service/role selection, role details, and qualifications/proof with a blue accent.
- The identity selector uses purple for Company / Organization and blue for Individual.
- The identity-change prompt offers “keep current type and return” directly from the switch confirmation, separate from reviewing a switch.
- Existing category specific fields and document requirements are preserved.

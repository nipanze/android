# Needs Posting and Details UX Implementation Plan

## Goal

Reduce repeated information in Need creation and make the published Need easy for providers to scan. Structured answers should appear once, while the optional specification should contain only additional context.

## Current implementation

- `NeedsCreatePage` has separate Basics, Details, and Budget and location sections. Category-specific fields and the optional specification are both in Details.
- Transport already has structured `from_location` and `to_location` fields. The form also asks for a general location, which can repeat or conflict with the route.
- The `NeedFormPreset` model can prefill title, specification, structured details, budget, and urgency. The transport presets currently put much of their cargo and handling information in specification text.
- Published category-specific answers are stored in the existing `details` map. The details page renders those answers under “Category Details,” then renders specification under “About the need.”
- The details page currently shows the general location and urgency as facts. It does not present transport pickup and dropoff as one route.

## Product decisions

1. Keep category, service, and title in Basics.
2. Keep budget and response urgency. For transport, group pickup and dropoff visually as a route.
3. Keep the general location data for existing filtering and older requests. In transport UI, hide it when it duplicates the pickup area; show it as an area only when it adds distinct useful context.
4. Keep specification optional and rename its published heading to “Additional instructions.” Its helper text should ask for details not already captured in structured fields.
5. Add transport-specific structured fields only where they help providers quote: cargo type, approximate quantity/size, vehicle requirement, loading help, and preferred date. Keep them optional unless marketplace policy establishes a clear requirement.
6. Treat a preset as a starting point that populates relevant fields. Selecting a preset must not create a second copy of the same information in specification. Preserve the user’s ability to edit every prefilled value.
7. Do not remove existing keys or change the database contract in the first release. Store new answers in the existing `details` JSON map and keep old requests readable.

## Implementation phases

### Phase 1: Audit and define field behavior

- Review `NeedFormSchema` transport fields and presets, `_collectDetails`, draft serialization/restoration, preview generation, and repository submission.
- Define stable keys and labels for the new optional transport fields. Confirm that localization and provider capability matching use the existing category/service identifiers.
- Define how the general `location` value is used for feed filtering so the UI can hide redundant display without removing the persisted value.

### Phase 2: Improve the posting form

- Add the optional transport fields to `NeedFormSchema` and render them in the existing category-specific field area.
- Present pickup and dropoff together as a route, with distinct labels and clear examples.
- Update transport presets to populate structured cargo/handling answers where appropriate. Keep only genuinely extra context in the specification.
- Make preset application predictable: initial selection fills the form; later edits remain user-owned; switching presets should clearly replace the previous preset values rather than silently merging stale fields.
- Clarify the specification label/helper as “Additional instructions” / “Add anything not covered above.” Keep the stored field named `specification` for compatibility.
- Update the preview so route, category answers, budget, location context, and additional instructions match the final published presentation and each appear once.
- Ensure new values are saved and restored by local drafts.

### Phase 3: Improve the published Need details

- Add a transport route block using `details.from_location` and `details.to_location`.
- Exclude route keys from the generic “Category Details” list after displaying them in the route block.
- Render other non-empty category answers once under “Category Details.” Hide the section when there are no displayable answers.
- Rename the specification section to the localized equivalent of “Additional instructions,” and hide it when blank.
- For transport, suppress the generic location fact if it duplicates pickup. If it is distinct and useful, label it as an area so it cannot be mistaken for another route stop.
- Keep budget, urgency, trust, and other useful marketplace facts visible, with the existing category color and consistent section spacing.
- Keep rendering older requests that have no new transport fields; partial routes should show only the available endpoint.

### Phase 4: Localization and compatibility review

- Add or update localized labels, helper text, preview labels, and the published “Additional instructions” heading across supported locales using the project’s localization workflow.
- Check that drafts and old published requests without new keys still load correctly.
- Confirm that provider offer eligibility, feed filtering, and request submission continue to use the same identifiers and persisted location values.

## Main files to change

- `lib/features/needs/domain/models/need_form_schema.dart` — transport field definitions, guidance, and presets.
- `lib/features/needs/presentation/pages/needs_create_page.dart` — route layout, preset behavior, preview, draft persistence/restoration, and submission payload.
- `lib/features/marketplace/presentation/pages/needs_detail_page.dart` — route presentation, duplicate-field filtering, optional section rendering, and labels.
- `lib/features/marketplace/domain/models/marketplace_item.dart` — only if a typed route accessor improves clarity; preserve the existing `details` map contract.
- `lib/l10n/app_*.arb` and generated localization files — labels and helper text.
- Relevant Need form schema and marketplace presentation tests, if the implementation task authorizes adding tests.

## Acceptance criteria

- A transport request shows pickup and dropoff together in the form preview and published details.
- Each route endpoint, category answer, and instruction appears at most once in the published details.
- The generic location is retained for existing filtering, but is not shown as a duplicate route location.
- A blank optional specification creates no empty “Additional instructions” section.
- Presets populate useful structured values and do not duplicate those values in the specification.
- Users can edit preset values, save a draft, resume it, and publish without losing the answers.
- Existing requests and drafts without the new optional fields remain readable.
- Other categories keep their current schema-driven form and details rendering behavior.

## Out of scope for this change

- Database migrations or renaming the persisted `specification` field.
- Making the new transport answers mandatory.
- Replacing the category schema or changing provider eligibility and matching rules.
- Automatically rewriting previously published request text.

# Project-Wide Agent Build & Verification Rules

These rules apply to **every feature, screen, process, and database change** made by the agent within the codebase.

---

## 1. Language, Theme & Currency Verification

* **Localization & RTL**:
  * Supported languages: **English (`en`)**, **Kiswahili (`sw`)**, **French (`fr`)**, **Kinyarwanda (`rw`)**, **Arabic (`ar`)** (with full Right-to-Left / RTL layout support), **Amharic (`am`)**, and **Somali (`so`)**.
  * Every user-facing screen and notification **must strictly use the localization system** (`AppLocalizations`).
  * Never introduce hardcoded user-facing strings.
  * Verify all UI elements across localized text: page titles, labels, action buttons, placeholders, validation messages, empty states, error/success notifications, and dialogs.

* **Theme Adaptivity (Light & Dark Mode)**:
  * Every screen and custom component must adapt seamlessly to **both Light and Dark themes**.
  * Use `Theme.of(context)` dynamic tokens (`colorScheme.surface`, `colorScheme.onSurface`, `colorScheme.primary`, etc.) instead of hardcoded hex values or fixed colors.
  * Ensure card backgrounds, borders, shadows, icons, and text maintain high contrast and visual polish in both theme modes.

* **Currency & Formatting**:
  * Amounts, symbols, numbers, and dates must honor the user's currency and regional locale settings.

---

## 2. Navigation, Deep Linking & Workflow Resilience

* **Route Parameter Fallbacks**:
  * Deep-link handlers and page parameters must handle ambiguous or alternative identifiers (`agreementId`, `offerId`, `requestId`) gracefully.
  * Repositories and domain models must attempt fallback resolution (e.g. resolving `agreementId` via `offerId` or `requestId` lookup) before failing.

* **Non-Active Entity Data Handling**:
  * When listings or requests change status (e.g., `contracted`, `completed`, `cancelled`), view queries (like `v_loan_listings`) may filter them out.
  * Repositories must fall back to table queries (`loan_requests`, `loan_offers`) when listing detail views return 0 rows.

* **Graceful Error Handling**:
  * Wrap all deep-link navigations and async action flows in `try-catch` blocks.
  * Display clean, human-readable error messages using `userFacingErrorMessage(e)` via SnackBars or dialogs instead of breaking UI execution.

---

## 3. Input Validation & Form Safety

* **Button State Management**:
  * Action buttons must accurately reflect input validation states:
    * Required input missing or invalid → **Disabled**
    * Required input valid → **Enabled**
    * Async submission / loading in progress → **Disabled with loading indicator**
  * Do not rely solely on post-click error messages.

---

## 4. Database Architecture & SQL Patch Rules

* **Standalone SQL Patch Policy**:
  * **Never modify existing historical migration files** for new database changes.
  * Every new database schema change, RLS policy, RPC function, trigger, or table modification must be placed in a **new standalone SQL patch file** with a clear timestamped or descriptive name (e.g., `sql/patch_contact_reveal_permissions.sql` or `sql/20260902_add_user_blocking.sql`).

* **Multi-Party Permission Security**:
  * Database RPCs and functions for multi-party workflows (such as agreements, contact reveals, and bid acceptances) must validate **all legitimate deal participants** (e.g., both borrower and lender) rather than artificially restricting access to a single party.

---

## 5. Definition of Done & Completion Checklist

Before marking any task or feature as **complete**, the agent must verify:

- [ ] **Localization**: Screen/process accurately renders in all target languages (`en`, `sw`, `fr`, `rw`, `ar`, `am`, `so`) without hardcoded text.
- [ ] **Theme Adaptivity**: Verified UI appearance in both **Light and Dark modes** using dynamic `Theme.of(context)` tokens.
- [ ] **Currency & Formatting**: Correctly reflects locale-specific currency symbols and number formats.
- [ ] **Navigation & Deep Links**: Route handlers and fallback lookups resolve parameters (`agreementId`, `offerId`, `requestId`) without failing.
- [ ] **Form Validation**: Buttons dynamically update between enabled, disabled, and loading states based on form validity.
- [ ] **Error Handling**: Async flows catch exceptions and present localized, formatted user error messages.
- [ ] **Database Integrity**: Database modifications are contained in a new standalone SQL patch and validate multi-party permissions.
- [ ] **Documentation**: Updated `README.md` and/or build plan documents to reflect implemented changes.
- [ ] **Code Verification**: `flutter analyze` passes with zero issues and `flutter test` completes successfully.

## 6. AI Agent Operating Rules

These rules apply to any AI coding agent working on Nipanze, including local models such as Ollama/Qwen.

### Before Making Changes

- Inspect the existing implementation before proposing changes.
- Read the relevant feature files, repository, models, routes, localization files, and database definitions before editing.
- Do not invent tables, columns, RPCs, views, policies, routes, models, or services that do not exist.
- Reuse existing architecture and patterns wherever possible.
- Do not rewrite working code unnecessarily.
- Do not make unrelated changes.

### Database Safety

- Never modify historical SQL migrations or existing database patches for a new change.
- Create a new standalone SQL patch for every database change.
- Never expose, hardcode, or commit Supabase service-role keys, API keys, passwords, tokens, or other secrets.
- Never place secrets in source code, documentation, prompts, agent instructions, or test fixtures.
- Before creating SQL, inspect the current schema and existing functions/policies.

### Code Changes

- Make the smallest safe change that solves the requested task.
- Preserve existing BLoC/Cubit, repository, dependency-injection, and routing patterns.
- Do not introduce a new state-management or architectural pattern without explicit approval.
- Do not remove existing functionality unless explicitly requested.
- Do not silently change business rules.

### Verification

After implementation:

1. Run `flutter analyze`.
2. Run the relevant tests.
3. Run `flutter test`.
4. Verify localization.
5. Verify Light and Dark themes.
6. Verify currency and number formatting.
7. Verify navigation and deep-link fallbacks.
8. Verify loading, disabled, success, and error states.
9. Review the git diff for unintended changes.
10. Update README/build-plan documentation when required.

### Reporting

When finished, report:

- Files changed
- What changed
- Database patches created
- Tests run
- Verification results
- Any remaining warnings or limitations

Never claim a task is complete if required verification has not actually been performed.

---

## 7. Admin Portal Repository

* The Nipanze admin portal lives in a separate repository: <https://github.com/nipanze/newyork>
* The Flutter app and the admin portal use the **same Supabase project**.
* Keep Flutter, Supabase and Admin consistent. When a change affects data, statuses, categories, pricing or verification that administrators manage, inspect the admin repository too and report any admin changes it needs.
* The rules in section 6 also apply to the admin repository: inspect first, make the smallest safe change, and never commit secrets.
* Verify admin changes with `npm run build`. The Flutter checks in this file do not cover the admin portal.

---

## 8. PesaJet Sandbox and Production Separation

* Provider Plan and category activation payments use the `pesajet-checkout` Edge Function. Never treat a client response, redirect, or payment prompt as confirmation; verify the transaction with PesaJet before granting entitlements.
* PesaJet API keys and webhook secrets are server-side Supabase Edge Function secrets only. Sandbox uses `PESAJET_MODE=sandbox`, `PESAJET_SANDBOX_API_KEY`, `PESAJET_SANDBOX_WEBHOOK_SECRET`, and `PESAJET_SANDBOX_ALLOWED_SUPABASE_URL`.
* Use Nipanze's original Supabase project for normal and sandbox PesaJet testing. Sandbox checkout is allowed only with `NIPANZE_ENV=production`, `PESAJET_MODE=sandbox`, sandbox-only key and webhook-secret variables, an exact `PESAJET_SANDBOX_ALLOWED_SUPABASE_URL`, and a non-empty `PESAJET_SANDBOX_TEST_USER_IDS` allowlist. The Edge Function must reject all other user IDs before initiation and before payment confirmation. Never grant a sandbox entitlement to an account outside that allowlist.
* Production uses `PESAJET_MODE=live` and separate live credentials only after staging validation and explicit production-rollout approval.
* `ALLOW_PAYMENT_SIMULATION` must not be enabled or used for category activation.
* **Do NOT** grant `authenticated` execute access on `confirm_category_activation_payment`.
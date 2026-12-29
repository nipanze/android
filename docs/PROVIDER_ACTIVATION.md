# Provider service activation

## Category activation purchase

Providers select a category, complete its registration, attach the required
documents, and confirm submission. Payment is available only after
verification approval. Payment confirmation does not approve verification;
category activation is recorded only after both payment confirmation and
independent verification approval.

Each category is purchased separately. There is no point allowance, point
deduction, or limit on the number of categories a provider may register.
Activation is a one-time payment and is permanent for the account. Its default
price comes from the category's A/B/C tier and the provider's selected country:
Tier A is General Services, Tier B is Professional Services, and Tier C covers
Specialised Services and Loans and Financing. The seven configured markets are
Uganda (UGX), Kenya (KES), Tanzania (TZS), Rwanda (RWF), Nigeria (NGN), South
Africa (ZAR), and Egypt (EGP). Prices are explicit country configuration, not
exchange-rate conversions. An administrator may configure a country-specific
category override; removing it returns the category to its assigned tier
price. If no active price exists for the selected market, payment remains
unavailable and no other country's price is substituted.

The provider client receives the amount, currency, and symbol from the
server-side pricing resolver. Payment creation takes its amount from that
resolver and snapshots the country and currency on the payment and transaction
records. Subsequent pricing changes therefore do not alter historical payment
amounts or currencies. An existing activation cannot be charged again.
Administrators may suspend or restore access without deleting the activation
or payment history.

Rejected or correction-required applications show the review reason and can be
corrected and resubmitted. Existing identity, company licensing, and
category-specific evidence reviews remain independent of payment.

### Verified categories on the existing database

The standardisation migration grandfathers registrations whose verification is
already approved, plus legacy categories with approved provider, company, or
work-role evidence. It records those categories as active without creating or
changing payment records. Pending, rejected, and administrator-suspended
registrations remain unchanged. This is a one-time migration; categories
registered afterward continue through the normal verification and payment
flow.

The same identity-scoped category activation applies to service and job
capabilities. Individual and Company / Organization profiles each require
their own category activation record.

### Subscription expiry behavior

When a Provider Plan expires, the category activation and its verification
history remain recorded. The provider cannot make offers without an active
Provider Plan, even if an activated category remains approved. Provider Plan
payments have separate records, duration, start date, expiry date, and status;
daily, weekly, and monthly terms are supported.

The database preserves permanent activation separately from current operating
status. Subscription expiry may suspend offers, but must not erase activation,
approved verification, or make a previously activated category chargeable
again.

## Architecture assessment

The project already has the required provider foundation: `provider_capabilities` stores declarations and evidence links, category identity is held by `provider_category_profiles`, company evidence uses its existing submissions table, and `subscriptions` is the source for plan and expiry. The first activation patch already separated `activation_status` from registration and rechecked provider verification on offer insertion. Category tier is stored in `need_categories.verification_tier`.

The existing provider, verification, subscription, and activation records are
reused. The registration migration adds a private
`provider_category_registrations` lifecycle record, links existing document
evidence, and adds owner-facing purchase, payment, and verification statuses.
The direct-purchase migration preserves existing activation ledger rows and
their status, separates payment confirmation from verification approval, and
requires both before adding a new permanent activation.

Provider capabilities use four independent concepts:

| State | Meaning |
|---|---|
| Registered | The provider declared a capability in `provider_capabilities`. |
| Verified | Central identity, company documents, and any required capability evidence passed the existing review policies. |
| Activated | Payment and admin verification are complete; the permanent category activation is recorded. |
| Eligible | Current identity, verification, active Provider Plan, category activation, market policy, and suspension checks permit a matching Need offer. |

Registration does not activate a capability, and verification does not activate it. `is_active` and `activation_status` are changed by the server activation RPC or administrator suspension flow. Provider Plan status is checked independently when an offer is submitted.

## Legacy activation data

The migration retains historical activation ledger and point-accounting columns
for audit purposes, but revokes application access to the legacy point policy
and removes point calculations from active activation, payment, and offer
eligibility paths. Existing activation ledger entries are mapped to active
registration records with no repurchase. Registration, documents, payment
history, and verification outcomes are not deleted. The grandfathering
migration inserts zero-cost activation records for eligible verified
categories. It reactivates capability rows only when the existing provider
market, country, and plan gates allow them; a closed market gate does not
revoke the category's activation record.

## Applying the database SQL

For an existing database, apply `sql/patch.sql` after the base schema, then
apply the provider activation and monetisation migrations in timestamp order,
including `sql/20261224190000_provider_category_registration_activation.sql`
and `sql/20261224200000_direct_category_activation_purchase.sql`, followed by
`sql/20261226001000_provider_category_soft_hide.sql` and
`sql/20261226002000_standardise_provider_category_activation.sql`, then
`sql/20261227020000_marketplace_activation_tier_pricing.sql` and
`sql/20261227120000_admin_category_table_permissions.sql`, followed by
`sql/20261228010000_auto_approve_no_proof_provider_categories.sql`.
The category registration migrations create the owner-readable
`provider_category_registrations` lifecycle and reuse the dedicated
`public.provider_category_activations` table (separate from
`provider_capabilities` and verification records) with a unique constraint on
`(user_id, category_slug, identity_type)` and exposes
`public.get_provider_category_activations()` so permanent category activations
persist even if capability rows are removed or subscriptions expire.
The soft-hide migration adds a separate reversible visibility state; it retains
registration, service and job-role details, evidence, verification outcomes,
and history. Hidden categories can be restored unless an administrator has
suspended them, and existing activation and offer eligibility checks still
apply.
For a fresh database, follow the setup order documented in the repository
README, then apply the same follow-up SQL.
The pricing migration adds all seven activation-price markets but preserves
each country's existing `countries.is_active` launch flag. Use the existing
Countries administration control to launch any inactive markets providers
should be able to select; that flag affects platform-wide market availability,
not only category activation.
The final registration migration auto-approves individual registrations only
when their submitted selections include work roles and none of the selected
services or roles require proof. Registrations requiring proof and company
registrations continue through admin review.

## Client policy

The registration confirmation screen reads category pricing and lifecycle
status from the server after submission. It shows the approval state and
category activation fee, and disables payment when verification is not
approved or pricing is unavailable. Eligible no-proof individual registrations
are approved server-side when submitted; all other checkout is enabled only
after admin approval. The category remains inactive until Flutterwave is
verified server-side. Unit coverage for registration and payment states is in
`test/features/provider/provider_registration_confirmation_test.dart`.

## Security review

The final migration adds a first-running `need_offers` trigger that validates the authenticated offer maker, active Provider Plan, canonical request type and active status, expiry and moderation state, both market-country gates, block relationships, current central KYC, activation status, and configured activity/category/capability verification requirements. Country overlays in `verification_requirement_country_overrides` extend the central verification policy for market-specific identity, phone, provider verification, or approved evidence requirements. The existing validation, offer-count, acceptance, and contact-reveal flows remain in place.

Subscription rows can be read by their owner, while insert/update/delete requires an administrator or trusted service path. A pre-update per-user lock serializes subscription changes with offers and activations. Owners can still submit KYC documents, but review status, approval flags, reviewer, expiry, and review notes are trigger-protected. Profile admin status, account status, and phone verification are protected as well. Provider activation, identity, and suspension fields are trigger-protected; new declarations are forced inactive and bound to the saved category identity. The identity-switch RPC requires `p_confirm=true` and restores previously activated services through the category-activation RPC; switching identity does not require a separate subscription tier.

Category activation checkout uses Flutterwave's hosted checkout through the
`flutterwave-checkout` Edge Function. The client creates a server-priced
payment record, asks the function to initialize Flutterwave checkout, opens
the returned HTTPS payment link, and verifies the transaction on return. The
return route treats Flutterwave query parameters as untrusted and asks the
function to verify the transaction by reference before showing success. The
function also verifies webhook signatures, transaction reference, amount, and
currency before invoking the service-role confirmation RPC. Provider Plan
subscription checkout remains separate and is not used to confirm category
activation.

### Local Flutterwave test checkout

Use a separate development Supabase project (or local Supabase) and Flutterwave
test API credentials. Copy `supabase/functions/.env.example` to the ignored
`supabase/functions/.env.local`, fill in the Flutterwave test secret key and
webhook secret hash, and set `FLW_TEST_ALLOWED_SUPABASE_URL` to exactly the
Supabase URL used by the local Edge Function. Run
`supabase functions serve flutterwave-checkout --env-file supabase/functions/.env.local`
alongside local Supabase and `./run_local.sh`. The web server uses port 7357 so
the configured local callback URL remains stable. Configure the Flutterwave
test webhook to the local function tunnel when testing delayed webhook
delivery; redirect verification works without a public webhook.

For a hosted development/staging project, set `NIPANZE_ENV=staging`,
`FLW_MODE=test`, `FLW_TEST_SECRET_KEY`, `FLW_TEST_SECRET_HASH`,
`FLW_TEST_REDIRECT_URL`, and `FLW_TEST_ALLOWED_SUPABASE_URL` as Edge Function
secrets. Set the test redirect URL to the deployed app's
`/provider-activation-payment-return` route.

Production must use a separate Supabase project and only
`NIPANZE_ENV=production`, `FLW_MODE=live`, `FLW_LIVE_SECRET_KEY`,
`FLW_LIVE_SECRET_HASH`, and `FLW_LIVE_REDIRECT_URL`. The function rejects
test mode in production and rejects test credentials unless the current
Supabase URL exactly matches the explicitly allowed test project. Never copy
test secrets or the test-project allowlist into production. No Flutterwave
secret is stored in Flutter code. `ALLOW_PAYMENT_SIMULATION` is not used for
category activation.

## Request offer precheck

The needs detail page calls `check_provider_need_offer_eligibility(request_id)` before opening its existing offer sheet. The read-only RPC reports a small eligibility reason for the current authenticated user and request. Provider Services navigation carries the request ID, category, and intended `makeOffer` action; returning to the request rechecks eligibility. The `need_offers` insert trigger remains the final authority and independently repeats the checks.

The owner-read RLS repair wraps the private eligibility detail helper in a security-definer predicate. This lets the policy check public marketplace visibility without granting authenticated clients direct access to internal eligibility details.

## Provider profile presentation

The client offers two main provider identities: Individual and Business / Organization. Business / Organization requires a Company or Organization presentation subtype. The subtype is stored on the existing `provider_company_profiles` row; the existing `provider_category_profiles.provider_type = 'company'` representation remains unchanged for capability matching and verification compatibility. The standalone migration `sql/20261213030300_provider_entity_subtypes.sql` adds the subtype and optional entity details, defaulting existing rows to Company. Profile selection does not set verification status; registration and service evidence continue through the existing admin-controlled review paths.

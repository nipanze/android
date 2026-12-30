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
after admin approval. The category remains inactive until PesaJet is
verified server-side. Unit coverage for registration and payment states is in
`test/features/provider/provider_registration_confirmation_test.dart`.

## Security review

The final migration adds a first-running `need_offers` trigger that validates the authenticated offer maker, active Provider Plan, canonical request type and active status, expiry and moderation state, both market-country gates, block relationships, current central KYC, activation status, and configured activity/category/capability verification requirements. Country overlays in `verification_requirement_country_overrides` extend the central verification policy for market-specific identity, phone, provider verification, or approved evidence requirements. The existing validation, offer-count, acceptance, and contact-reveal flows remain in place.

Subscription rows can be read by their owner, while insert/update/delete requires an administrator or trusted service path. A pre-update per-user lock serializes subscription changes with offers and activations. Owners can still submit KYC documents, but review status, approval flags, reviewer, expiry, and review notes are trigger-protected. Profile admin status, account status, and phone verification are protected as well. Provider activation, identity, and suspension fields are trigger-protected; new declarations are forced inactive and bound to the saved category identity. The identity-switch RPC requires `p_confirm=true` and restores previously activated services through the category-activation RPC; switching identity does not require a separate subscription tier.

### PesaJet Mobile Money payments

Provider Plan and individual category activation purchases use the
`pesajet-checkout` Supabase Edge Function. Flutter sends the payment purpose,
Nipanze payment reference, mobile-money provider, and phone number. The
function prices from the existing database payment record, starts a PesaJet
collection, stores the PesaJet transaction ID/status, and checks PesaJet's
transaction-status endpoint. Only a verified `COMPLETED` transaction can
invoke the service-role entitlement RPC. Signed webhooks are checked using the
raw request-body HMAC-SHA256 signature and confirmed against PesaJet's status
API; webhook payload status is not trusted.

PesaJet REST API base URL: `https://payments.pesajet.com/api/v1`. Requests use
the `X-API-Key` header. Documented collection providers are `mtn` and `airtel`.
The sandbox collection flow is Uganda/UGX and requires at least UGX 500. It may
prompt a real mobile carrier, so test only with a phone you control. Payment
secrets are never stored in Flutter.

### Staging-only setup

Do not modify or deploy migrations/functions to the production Supabase
project. Import the approved baseline schema into `nipanze-staging`, then
apply `supabase/migrations/20261230100000_pesajet_payment_provider.sql` there.
Configure the staging Edge Function with:

- `NIPANZE_ENV=staging`
- `PESAJET_MODE=sandbox`
- `PESAJET_SANDBOX_API_KEY`
- `PESAJET_SANDBOX_WEBHOOK_SECRET`
- `PESAJET_SANDBOX_ALLOWED_SUPABASE_URL=https://gxzzeceszdvinzicfsuh.supabase.co`

Configure PesaJet's sandbox webhook to
`https://gxzzeceszdvinzicfsuh.supabase.co/functions/v1/pesajet-checkout`.
The function verifies `X-Webhook-Signature`, then fetches and validates the
transaction ID, reference, amount, currency, and final status.
`supabase/config.toml` disables platform JWT verification for this function
because it receives webhooks; user actions still require a verified Supabase
bearer token.

Put the staging Supabase URL and publishable/anon key in ignored `.env.local`
as `STAGING_SUPABASE_URL` and `STAGING_SUPABASE_ANON_KEY`, then run
`./run_staging.sh`. The app displays a staging/sandbox badge and rejects URLs
outside `nipanze-staging`. Use sandbox API and webhook secrets only as staging
Edge Function secrets. Do not run `db push`, `migration up`, `db reset`, or
deploy payment functions to production. Live PesaJet setup remains out of
scope until staging validation and explicit production-rollout approval.
`ALLOW_PAYMENT_SIMULATION` is not used for PesaJet activation.

## Request offer precheck

The needs detail page calls `check_provider_need_offer_eligibility(request_id)` before opening its existing offer sheet. The read-only RPC reports a small eligibility reason for the current authenticated user and request. Provider Services navigation carries the request ID, category, and intended `makeOffer` action; returning to the request rechecks eligibility. The `need_offers` insert trigger remains the final authority and independently repeats the checks.

The owner-read RLS repair wraps the private eligibility detail helper in a security-definer predicate. This lets the policy check public marketplace visibility without granting authenticated clients direct access to internal eligibility details.

## Provider profile presentation

The client offers two main provider identities: Individual and Business / Organization. Business / Organization requires a Company or Organization presentation subtype. The subtype is stored on the existing `provider_company_profiles` row; the existing `provider_category_profiles.provider_type = 'company'` representation remains unchanged for capability matching and verification compatibility. The standalone migration `sql/20261213030300_provider_entity_subtypes.sql` adds the subtype and optional entity details, defaulting existing rows to Company. Profile selection does not set verification status; registration and service evidence continue through the existing admin-controlled review paths.

# Provider service activation

## Current activation policy

New provider category registrations are submitted before activation pricing is
shown. Verification is admin-controlled; only an approved registration can
start a one-time, category-specific payment. The Provider Plan remains separate
and controls offer eligibility. Category activation and verification remain
permanent and independent of subscription expiry.

The point allowances below describe the legacy activation system only. Existing
category unlocks are grandfathered and remain permanent; new submitted
registrations use the purchase flow described below.

### Category costs and account allowances

| Category tier | Risk description | Activation cost |
|---|---|---:|
| Tier A | Low risk | 1 point |
| Tier B | Medium risk | 2 points |
| Tier C | High risk or regulated | 3 points |

| Provider identity | Available points |
|---|---:|
| Individual Provider | 5 points |
| Company / Organisation Pro | 12 points |

Users may register multiple categories and select multiple services within
each. Registration itself does not request payment. New category activation
is charged once per category registration, not per selected service; activation
pricing is configurable by category, country, and Tier A/B/C. Previously
activated categories are never charged again. The database ledger remains the
source of truth for permanent activation.
Examples:

- An Individual can activate Tier C Travel & International (3) and Tier B
  Business & Professional Services (2), using all 5 points.
- A Company / Organisation Pro can activate Tier C Travel & International (3),
  Tier C Property & Real Estate (3), Tier B Machinery & Equipment (2), Tier B
  Construction & Building (2), Tier A Events & Celebrations (1), and Tier A
  Education & Training (1), using all 12 points.

Verification must be approved before payment. Tier C categories require
relevant regulatory or professional evidence where configured. An expired
Provider Plan disables new offers without removing paid category activations.

### Subscription expiry behavior

When a subscription expires, registered and already activated categories
remain active and visible on the provider's profile. The provider can continue
viewing relevant posts on Home and can see the categories they registered.
While there is no active subscription, the provider cannot make offers on
requests. Expiry does not remove registrations or deactivate existing
categories. All category verification and licensing rules continue to apply
independently of the subscription.

The database preserves permanent activation separately from current operating
status. Subscription expiry may suspend offers, but must not erase activation,
approved verification, or make a previously activated category chargeable
again.

## Architecture assessment

The project already has the required provider foundation: `provider_capabilities` stores declarations and evidence links, category identity is held by `provider_category_profiles`, company evidence uses its existing submissions table, and `subscriptions` is the source for plan and expiry. The first activation patch already separated `activation_status` from registration and rechecked provider verification on offer insertion. Category tier is stored in `need_categories.verification_tier`.

The existing provider, verification, subscription, and activation records are
reused. The post-registration migration adds a private
`provider_category_registrations` lifecycle record, links existing document
evidence, adds owner-facing status and price reads, and gates payment creation
and server confirmation on verification approval.

Provider capabilities use four independent concepts:

| State | Meaning |
|---|---|
| Registered | The provider declared a capability in `provider_capabilities`. |
| Verified | Central identity, company documents, and any required capability evidence passed the existing review policies. |
| Activated | The category activation is permanently recorded; subscription eligibility is checked separately for offers. |
| Eligible | Current identity, verification, subscription, activation, category policy, and suspension checks permit a matching Need offer. |

Registration does not activate a capability, and verification does not activate it. `is_active` and `activation_status` are changed by the server activation RPC, subscription lifecycle, or administrator suspension flow.

## Lifetime unlock policy

The legacy `provider_activation_policy` singleton stores individual and
company allowances, tier costs, and required plan IDs. Its ledger continues to
support grandfathered activation records and historical accounting. New
category purchases use `category_activation_prices_by_category`; the app never
defines a category price. Existing activation rows are backfilled into the
registration lifecycle as active so they cannot be charged again.

`get_provider_activation_policy()` remains available for legacy allowance
display. New registration pricing and verification status are read from the
registration RPC only after submission.

Company and individual unlock allowances are tracked by identity type and
plan. Downgrading does not erase previously unlocked categories. Existing
unlocks remain available, but additional unlocks wait until the current plan
has enough capacity. The legacy backfill only grants unlocks to categories
with evidence of prior activation (`activated_at`, active activation status,
or activation history); registration by itself is not treated as an unlock.
Every registered capability in a previously unlocked category is associated
with that same category unlock. Switching between identities does not clear
the unlock ledger. Subscription status gates operation and offers, but does
not erase unlock history. Changing the policy never deletes registrations,
evidence, ratings, reviews, offers, or connections.

## Applying the database SQL

For an existing database, apply `sql/patch.sql` after the base schema, then
apply the provider activation and monetisation migrations in timestamp order,
including `sql/20261224190000_provider_category_registration_activation.sql`.
The category registration migration creates the owner-readable
`provider_category_registrations` lifecycle and reuses the dedicated
`public.provider_category_activations` table (separate from
`provider_capabilities` and verification records) with a unique constraint on
`(user_id, category_slug, identity_type)` and exposes
`public.get_provider_category_activations()` so permanent category unlocks and
point balances persist even if capability rows are removed or subscriptions are
downgraded.
For a fresh database, follow the setup order documented in the repository
README, then apply the same follow-up SQL.

## Client policy

`ProviderActivationPolicy` continues to read the legacy allowance display. The
registration confirmation screen reads category pricing and registration state
from the server after submission. It enables checkout only after the
verification RPC sets `verification_approved`; the category remains inactive
until Flutterwave is verified server-side and the payment-confirmation RPC
records the permanent activation.

Unit coverage is in `test/features/provider/provider_activation_policy_test.dart` for tier arithmetic, identity allowances, upgrade-point calculations, and administrator-provided values.

## Security review

The final migration adds a first-running `need_offers` trigger that validates the authenticated offer maker, canonical request type and active status, expiry and moderation state, both market-country gates, block relationships, current central KYC, exact identity-to-plan pairing, activation status, category point budget, and the configured activity/category/capability verification requirements. Country overlays in `verification_requirement_country_overrides` extend the central verification policy for market-specific identity, phone, provider verification, or approved evidence requirements. The existing validation, offer-count, acceptance, and contact-reveal flows remain in place.

Subscription rows can be read by their owner, while insert/update/delete requires an administrator or trusted service path. A pre-update per-user lock serializes subscription changes with offers and activations. Owners can still submit KYC documents, but review status, approval flags, reviewer, expiry, and review notes are trigger-protected. Profile admin status, account status, and phone verification are protected as well. Provider activation, identity, and suspension fields are trigger-protected; new declarations are forced inactive and bound to the saved category identity. The identity-switch RPC requires `p_confirm=true`, a matching live plan, and restores previously activated services through the point-limited activation RPC.

Category activation checkout uses the `flutterwave-checkout` Edge Function.
Configure `FLW_SECRET_KEY`, `FLW_SECRET_HASH`, and `FLW_REDIRECT_URL` as Edge
Function secrets; keep the service-role key server-only and configure the
Flutterwave webhook URL to the same function. The function authenticates
initialization and status checks, fetches the payment record and amount from the
database, verifies the transaction with Flutterwave, and only then calls the
service-role confirmation RPC. No client-supplied amount or payment-success
flag can activate a category. Provider Plan subscription checkout remains a
separate entitlement and must not be used to confirm category activation.

## Request offer precheck

The needs detail page calls `check_provider_need_offer_eligibility(request_id)` before opening its existing offer sheet. The read-only RPC reports a small eligibility reason for the current authenticated user and request. Provider Services navigation carries the request ID, category, and intended `makeOffer` action; returning to the request rechecks eligibility. The `need_offers` insert trigger remains the final authority and independently repeats the checks.

The owner-read RLS repair wraps the private eligibility detail helper in a security-definer predicate. This lets the policy check public marketplace visibility without granting authenticated clients direct access to internal eligibility details.

## Provider profile presentation

The client offers two main provider identities: Individual and Business / Organization. Business / Organization requires a Company or Organization presentation subtype. The subtype is stored on the existing `provider_company_profiles` row; the existing `provider_category_profiles.provider_type = 'company'` representation remains unchanged for capability matching and verification compatibility. The standalone migration `sql/20261213030300_provider_entity_subtypes.sql` adds the subtype and optional entity details, defaulting existing rows to Company. Profile selection does not set verification status; registration and service evidence continue through the existing admin-controlled review paths.

# Provider service activation

## Product policy draft

This document is the editable product policy for the Provider Category
Activation System. Points permanently unlock categories; the subscription
controls whether unlocked categories can operate in the marketplace. Points
are separate from a provider's credit score, reputation rating, and reviews.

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

Users may register any number of capabilities. Registration alone does not use
points. A category's tier cost is charged once, the first time that provider
unlocks the category, regardless of how many capabilities they register in
that category. Unlocks are permanent and recorded in activation history. Later
switching between previously unlocked categories is free.
Deactivating a category does not remove its unlock history or refund points.
Unlocking a new category requires enough unused points under the user's plan.
Examples:

- An Individual can activate Tier C Travel & International (3) and Tier B
  Business & Professional Services (2), using all 5 points.
- A Company / Organisation Pro can activate Tier C Travel & International (3),
  Tier C Property & Real Estate (3), Tier B Machinery & Equipment (2), Tier B
  Construction & Building (2), Tier A Events & Celebrations (1), and Tier A
  Education & Training (1), using all 12 points.

Activation also requires the applicable verification. Tier C categories
require relevant regulatory or professional evidence. An expired subscription
disables new offers. The database remains authoritative for eligibility and
point enforcement.

### Subscription expiry behavior

When a subscription expires, registered and already activated categories
remain active and visible on the provider's profile. The provider can continue
viewing relevant posts on Home and can see the categories they registered.
While there is no active subscription, the provider cannot activate additional
categories or make offers on requests. Expiry does not remove registrations or
deactivate existing categories. Switching between Individual and Company
identity does not change or reset the provider's points. A plan downgrade does
not remove previously unlocked categories. Upgrading adds the capacity defined
by the new plan, allowing additional categories to be unlocked. All category
verification and licensing rules continue to apply regardless of unlock or
subscription status.

The database implementation should preserve these permanent unlocks separately
from current operating status. Subscription expiry may suspend offers, but must
not erase unlock history or make a previously unlocked category cost points
again.

## Architecture assessment

The project already has the required provider foundation: `provider_capabilities` stores declarations and evidence links, category identity is held by `provider_category_profiles`, company evidence uses its existing submissions table, and `subscriptions` is the source for plan and expiry. The first activation patch already separated `activation_status` from registration and rechecked provider verification on offer insertion. Category tier is stored in `need_categories.verification_tier`.

The missing pieces were configurable point allowances and tier costs, enforcement that several separately activated categories share one identity allowance, a serializable server check to prevent concurrent activations exceeding that allowance, and a useful point shortfall response in the service UI. The new patch adds those pieces while reusing the existing provider, verification, and subscription tables.

Provider capabilities use four independent concepts:

| State | Meaning |
|---|---|
| Registered | The provider declared a capability in `provider_capabilities`. |
| Verified | Central identity, company documents, and any required capability evidence passed the existing review policies. |
| Activated | The provider explicitly enabled the capability and has enough activation points under the current subscription. |
| Eligible | Current identity, verification, subscription, activation, category policy, and suspension checks permit a matching Need offer. |

Registration does not activate a capability, and verification does not activate it. `is_active` and `activation_status` are changed by the server activation RPC, subscription lifecycle, or administrator suspension flow.

## Lifetime unlock policy

The `provider_activation_policy` singleton stores the individual and company allowances, tier costs, and required plan IDs. Defaults are 5 individual points, 12 company points, and costs A=1, B=2, C=3. Usage is counted by distinct unlocked category and identity, not by capability row. Category tier comes from `need_categories.verification_tier`; activation cost is not duplicated into app category data. `provider_activation_restrictions` lets administrators block activation by category. Both tables have admin-only RLS policies.

`get_provider_activation_policy()` provides a read-only client view. Activation status reports whether the category has already been permanently unlocked, its first-time cost, and the plan's remaining unlock capacity. The activation RPC records the unlock once; switching back to an unlocked category is free. Subscription, verification, category restrictions, and administrator suspension continue to gate operation and offers.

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
apply `sql/20261218013000_provider_activation_category_accounting.sql` and
`sql/20261220033500_provider_category_activations_table.sql` in the
Supabase cloud SQL editor. The latter creates the dedicated
`public.provider_category_activations` table (separate from
`provider_capabilities` and verification records) with a unique constraint on
`(user_id, category_slug, identity_type)` and exposes
`public.get_provider_category_activations()` so permanent category unlocks and
point balances persist even if capability rows are removed or subscriptions are
downgraded.
For a fresh database, follow the setup order documented in the repository
README, then apply the same follow-up SQL.

## Client policy

`ProviderActivationPolicy` in `lib/features/provider/domain/services/provider_activation_policy.dart` parses the server policy and calculates costs, allowance use, and points needed. It includes defaults only as a graceful display fallback for clients talking to an older server. The database remains authoritative. Provider Services already uses an explicit activate action; failure is returned when a verification, subscription, restriction, or budget check fails.

Unit coverage is in `test/features/provider/provider_activation_policy_test.dart` for tier arithmetic, identity allowances, upgrade-point calculations, and administrator-provided values.

## Security review

The final migration adds a first-running `need_offers` trigger that validates the authenticated offer maker, canonical request type and active status, expiry and moderation state, both market-country gates, block relationships, current central KYC, exact identity-to-plan pairing, activation status, category point budget, and the configured activity/category/capability verification requirements. Country overlays in `verification_requirement_country_overrides` extend the central verification policy for market-specific identity, phone, provider verification, or approved evidence requirements. The existing validation, offer-count, acceptance, and contact-reveal flows remain in place.

Subscription rows can be read by their owner, while insert/update/delete requires an administrator or trusted service path. A pre-update per-user lock serializes subscription changes with offers and activations. Owners can still submit KYC documents, but review status, approval flags, reviewer, expiry, and review notes are trigger-protected. Profile admin status, account status, and phone verification are protected as well. Provider activation, identity, and suspension fields are trigger-protected; new declarations are forced inactive and bound to the saved category identity. The identity-switch RPC requires `p_confirm=true`, a matching live plan, and restores previously activated services through the point-limited activation RPC.

The checkout widget currently uses a development scaffold and writes subscription rows directly. Those writes are rejected by the new RLS rules; subscription provisioning must move to a payment-server path that verifies Flutterwave with a secret before changing entitlements. No client-supplied plan or payment-success flag is trusted by these migrations.

## Request offer precheck

The needs detail page calls `check_provider_need_offer_eligibility(request_id)` before opening its existing offer sheet. The read-only RPC reports a small eligibility reason for the current authenticated user and request. Provider Services navigation carries the request ID, category, and intended `makeOffer` action; returning to the request rechecks eligibility. The `need_offers` insert trigger remains the final authority and independently repeats the checks.

The owner-read RLS repair wraps the private eligibility detail helper in a security-definer predicate. This lets the policy check public marketplace visibility without granting authenticated clients direct access to internal eligibility details.

## Provider profile presentation

The client offers two main provider identities: Individual and Business / Organization. Business / Organization requires a Company or Organization presentation subtype. The subtype is stored on the existing `provider_company_profiles` row; the existing `provider_category_profiles.provider_type = 'company'` representation remains unchanged for capability matching and verification compatibility. The standalone migration `sql/20261213030300_provider_entity_subtypes.sql` adds the subtype and optional entity details, defaulting existing rows to Company. Profile selection does not set verification status; registration and service evidence continue through the existing admin-controlled review paths.

# Provider service activation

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

## Point policy

The `provider_activation_policy` singleton stores the individual and company allowances, tier costs, and required plan IDs. Defaults are 5 individual points, 12 company points, and costs A=1, B=2, C=3. Category tier comes from `need_categories.verification_tier`; activation cost is not duplicated into app category data. `provider_activation_restrictions` lets administrators block activation by category. Both tables have admin-only RLS policies.

`get_provider_activation_policy()` provides a read-only client view. `get_provider_activation_status(capability_id)` reports tier, cost, allowance, usage, remaining points, and any additional points needed. `activate_provider_capability(capability_id)` locks per user, rechecks verification and subscription requirements, checks restrictions and point usage, then activates atomically. The offer trigger rechecks current eligibility before every new offer.

Company and individual allowances are tracked by identity type. Existing active services are retained as registrations when a subscription expires; offers and matching stop while keeping registrations and associated records. On renewal, the server rechecks previously activated services in activation order and restores only those that still pass verification and fit the current allowance. Changing the policy never deletes registrations, evidence, ratings, reviews, offers, or connections.

## Applying the database patches

Apply these standalone SQL patches in order after the provider capability, verification, and subscription schema is present:

1. `sql/20261212015934_provider_activation_subscription_gating.sql`
2. `sql/20261212090000_provider_activation_points.sql`
3. `sql/20261212100000_secure_provider_offer_eligibility.sql`
4. `sql/20261212110000_provider_need_offer_precheck.sql`
5. `sql/20261212120000_fix_provider_capability_owner_read.sql`
6. `sql/20261212130000_fix_provider_activation_status_rpc.sql`

Do not apply the monolithic `sql/patch.sql` for this feature. These patches are not deployed by this change.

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

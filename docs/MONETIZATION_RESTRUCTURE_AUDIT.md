# Provider Monetisation Restructure — Audit

## Current implementation found

- Provider categories use `provider_category_activations` for permanent unlocks.
- Category activation is backfilled from existing provider capability activation evidence.
- Activation allowances are configurable with 5 points for individuals and 12 points for companies.
- Tier A/B/C point costs are configurable in `provider_activation_policy`.
- Identity verification and capability-specific evidence are enforced by existing KYC and provider verification tables.
- Offer inserts are protected by a private `BEFORE INSERT` eligibility function and trigger.
- Free user Needs offers are limited by the `needs_free_offers_per_month` setting.
- Existing `subscriptions` and `subscription_prices` use a monthly lender/Pro model.
- Provider Plan checkout remains a separate existing entitlement flow. Category activation checkout is handled independently by a server-verified Flutterwave Edge Function.

## Conflicts identified

- Category activation eligibility still requires an active subscription in several existing SQL paths.
- Company identities are currently tied to Pro, while the requested model requires category activation for both identities and a single Provider Plan for both.
- The Provider Plan is represented as a single monthly lender plan, not daily/weekly/monthly durations.
- Provider and Pro are stored as separate plan tiers instead of separate entitlements.
- Payment success is not server-verified before Flutter grants an entitlement.
- Category activation purchases have no dedicated durable payment record or webhook-confirmed activation RPC.

## Reused structures

- `provider_category_activations`
- `provider_activation_policy`
- `provider_activation_history`
- `provider_capabilities`
- `provider_category_profiles`
- `provider_company_verification_submissions`
- `kyc_verifications`
- `subscriptions`
- `subscription_prices`
- `transactions`
- Existing offer eligibility trigger
- Existing verification evidence and catalog tables

## Base monetisation migration

`20261224094600_provider_monetisation_restructure.sql` adds or extends:

- Configurable category activation prices.
- Category activation payment records.
- Activation point ledger records.
- Provider Plan daily/weekly/monthly options.
- Provider Plan payment records.
- Separate Pro membership records.
- Server-confirmed category activation and Provider Plan payment RPCs.
- Idempotent payment confirmation callbacks.
- Free allowance enforcement in the existing offer eligibility trigger.
- Removal of subscription/evidence gating from category activation eligibility.

The migration preserves existing subscription, activation, capability, verification, offer, and transaction records.

## Post-registration category activation

`20261224190000_provider_category_registration_activation.sql` adds a
category-level registration lifecycle and reuses the existing activation,
company-document, capability-evidence, pricing, and payment tables. The current
Provider Services save paths create a private draft before persisting a
registration, then submit it and show its reference, selected services,
verification state, and configured price on the confirmation page. Pricing is
not part of category selection.

The admin RPC `admin_review_provider_category_registration` handles review,
approval, changes-required, and rejection transitions. Payment creation is
accepted only after `verification_approved`; the Flutterwave Edge Function
loads the amount from the private payment row, checks the signed webhook or
authenticated status request with Flutterwave, and invokes the
service-role-only confirmation RPC. Existing category activation rows are
backfilled as active registrations to preserve permanent access.

Configure `FLW_SECRET_KEY`, `FLW_SECRET_HASH`, and `FLW_REDIRECT_URL` in the
Supabase Edge Function environment before enabling category checkout, and set
the Flutterwave webhook to `flutterwave-checkout`. Provider Plan subscriptions
remain independent from this category payment state.

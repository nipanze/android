# Provider Monetisation Restructure

## Current architecture

- Category activation is a one-time purchase, separate for each category.
- Registration documents and information are submitted before category pricing
  is displayed.
- Payment can be recorded while verification is pending, but payment does not
  approve verification or activate the category.
- Activation occurs only after server-verified payment and independent admin
  verification approval.
- Existing `provider_category_activations` rows are preserved and backfilled
  as active registration records so existing providers are not charged again.
- The legacy point-accounting columns and rows remain available for audit, but
  app access to the point policy is revoked and active purchase, activation,
  and offer paths do not use point calculations.
- Provider Plan subscriptions remain a separate entitlement, with daily,
  weekly, and monthly durations, separate payment records, and explicit start
  and expiry dates.
- An active Provider Plan is required to make offers. Category activation and
  provider verification remain independently recorded.

## Reused structures

- `provider_category_activations`
- `provider_capabilities`
- `provider_category_profiles`
- `provider_company_verification_submissions`
- `provider_capability_evidence`
- `kyc_verifications`
- `provider_category_registrations`
- `category_activation_prices_by_category`
- `category_activation_payments`
- `provider_plan_options`
- `provider_plan_payments`
- `subscriptions`
- `transactions`
- Existing offer eligibility and verification policies

## Migrations

Apply the existing monetisation and registration SQL patches in timestamp
order, followed by
`sql/20261224200000_direct_category_activation_purchase.sql`. The final
migration separates verification and activation statuses, preserves existing
activation records, and updates payment, offer, and admin RPC behavior. Category
prices remain configurable through `admin_set_category_activation_price`.
Admin review and category suspension/restoration use separate RPCs.

The Flutter repository does not contain a separate administrator dashboard
feature. These administrator actions and price configuration are exposed by the
database RPCs for the existing external/admin tooling.

## Payment setup

Configure `FLW_SECRET_KEY`, `FLW_SECRET_HASH`, and `FLW_REDIRECT_URL` in the
Supabase Edge Function environment before enabling category checkout, and set
the Flutterwave webhook to `flutterwave-checkout`. The function reads the
amount from the database, verifies payment with Flutterwave, and invokes the
service-role-only confirmation RPC. Provider Plan subscription checkout
remains independent from category purchases.

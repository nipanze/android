# Nipanze

Nipanze is a **need-first marketplace**. Users publish Needs, and eligible providers
make offers. Loans and Financing and Forex & Money Services are categories inside
the unified Needs marketplace, not separate marketplace modules.

```text
Nipanze
  -> Needs Marketplace
  -> Category
  -> Need Request
  -> Eligible Provider Offer
```

## Marketplace architecture

All categories use one discovery feed, search experience, country filter,
category filter, request listing structure, posting entry point and activity
experience.

The provider Services Catalog remains authoritative for category IDs,
subcategories, services, country availability and verification tiers.

Loans and Financing uses the existing `financial_services` category. Forex &
Money Services uses `forex_money_services`. Other categories use their existing
catalog slugs.

Loans and Financing provider registration has exactly four independently
selectable groups for both Individual and Company / Organization identities:

1. Personal Financing
2. Business Financing
3. Asset Financing
4. Property Financing

These are the complete provider service-registration structure. Detailed legacy
capability mappings remain internal to verification history and loan-product
matching; they are not additional provider selections.

Existing specialized structures are preserved:

- `needs_requests`: unified parent request
- `loan_requests`: loan-specific details linked to a parent Need
- `forex_requests`: Forex-specific details linked to a parent Need
- `need_offers`, `loan_offers` and `forex_offers`: shared and specialized offers
- `needs_activity`, contact reveal records and audit records remain in place

No request identity or existing data is duplicated. Specialized flows remain
category-specific, while discovery and moderation use the unified architecture.

## Posting entry points

The posting sheet keeps the platform's specialized creation flows separate:

- **Post a Loan Request** opens the dedicated Loan request creation flow.
- **Post a Forex Request** opens the dedicated Forex request creation flow.
- **Post a Need** opens the general, category-driven Need creation flow.

Loans and Forex retain their existing specialized fields and workflows, including
their dedicated pages, models and database structures. General Needs use the
unified category-driven form and listing experience.

The specialized creation routes remain:

- Loan requests: `/listings/create`
- Forex requests: `/forex/create`
- General Needs: `/needs/create`

## Provider eligibility

Provider Services is the source of truth for provider capabilities.

An offer requires:

- an active, eligible provider capability for the category
- applicable Provider or Pro entitlement
- category activation and verification approval
- country and category availability
- server-side evidence and KYC checks where required

Flutter checks improve the user experience but are not authorization. PostgreSQL
RLS, RPC authorization and triggers remain authoritative.

Category activation uses three tiers:

| Tier | Category type |
|---|---|
| A | General services |
| B | Professional and operational services |
| C | Specialized, financial, health, property and investment services |

Tier prices are configured centrally per country and per tier. Category-specific
country overrides take precedence over the assigned tier price.

Launch markets are Uganda, Kenya, Tanzania, Rwanda, Nigeria, South Africa and
Egypt.

## Supabase and migrations

The Flutter app and the admin portal use the same Supabase project.

Do not reset or overwrite production data. Apply timestamped SQL migrations in
order and preserve existing UUIDs, ownership, statuses, offers, agreements,
contact reveal restrictions, audit records and RLS policies.

The category activation tier and pricing migration is:

```text
sql/20261227020000_marketplace_activation_tier_pricing.sql
sql/20261227120000_admin_category_table_permissions.sql
```

The pgTAP tests are:

```text
supabase/tests/database/marketplace_activation_tier_pricing.test.sql
supabase/tests/database/admin_category_table_permissions.test.sql
```

Apply the migration manually to the connected Supabase project through the
Supabase SQL editor or CLI, then run the test against a staging database.

## Admin portal

The linked admin repository is:
<https://github.com/nipanze/newyork>

Administrators manage:

- Need categories and country availability
- verification tiers and category pricing
- provider registration and evidence
- Loans and Forex as categories with specialized moderation
- request moderation, offers and reports
- subscriptions, transactions and audit logs

Legacy `/loans` and `/forex` admin URLs redirect into category-filtered
unified Requests views.

## Flutter architecture

- GoRouter for navigation
- Marketplace Cubits and repositories for discovery
- category-driven `NeedsCreatePage` and `PostingSystemPage`
- specialized loan and Forex detail/forms retained where required
- Provider Services and category activation as server-authorized capability gates

## Security

- Nipanze is non-custodial
- It does not hold user funds or currency
- It does not execute loans or foreign exchange
- It does not provide escrow
- Contact details are revealed only under the applicable server-side rules

## Testing

Run focused Flutter tests:

```bash
flutter test test/features/provider/provider_flow_progress_test.dart
flutter test test/features/provider/provider_registration_confirmation_test.dart
```

Run Flutter static analysis:

```bash
flutter analyze
```

Run the admin portal build:

```bash
cd ../newyork
npm run build
```

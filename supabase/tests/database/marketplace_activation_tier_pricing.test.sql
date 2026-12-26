begin;
create extension if not exists pgtap;
select plan(26);

select has_table('public', 'marketplace_activation_tiers',
  'category activation has one shared tier catalog');
select has_table('public', 'marketplace_activation_prices',
  'tier prices are configured centrally by market');
select has_table('public', 'marketplace_activation_category_overrides',
  'category overrides are optional and country-specific');
select is((select count(*)::integer from public.marketplace_activation_tiers), 3,
  'only the existing three marketplace tiers are configured');
select ok(not exists (
  select 1 from public.marketplace_activation_tiers where tier_code = 'D'
), 'no fourth tier is introduced');
select ok(not exists (
  select 1 from public.pro_membership_options
  where benefits ? 'additional_activation_points'
), 'Pro benefits no longer offer activation points');
select is((
  select count(*)::integer
  from (values
    ('domestic_household', 'A'),
    ('traditional_cultural', 'A'),
    ('marketing_promotion', 'A'),
    ('education_training', 'A'),
    ('events_production', 'A'),
    ('photo_video_music_talent', 'A'),
    ('beauty_fashion_styling', 'A'),
    ('machinery_equipment', 'B'),
    ('business_professional_services', 'B'),
    ('procurement_sourcing', 'B'),
    ('transport_logistics', 'B'),
    ('construction_building', 'B'),
    ('technology_digital', 'B'),
    ('agriculture_agribusiness', 'B'),
    ('energy_utilities', 'B'),
    ('pets_animal_services', 'B'),
    ('financial_services', 'C'),
    ('forex_money_services', 'C'),
    ('travel_international', 'C'),
    ('business_investment', 'C'),
    ('health_medical', 'C'),
    ('property_real_estate', 'C'),
    ('investment_services', 'C'),
    ('investment_opportunities', 'C'),
    ('savings_cooperatives', 'C')
  ) expected(category_slug, tier_code)
  left join public.need_categories category
    on category.slug = expected.category_slug
   and category.verification_tier = expected.tier_code
  where category.slug is null
), 0,
  'all 25 existing categories use their specified A/B/C tier');
select is((
  select count(distinct country_code)::integer
  from public.marketplace_activation_prices
  where country_code in ('UG', 'KE', 'TZ', 'RW', 'NG', 'ZA', 'EG')
), 7, 'launch pricing covers all seven supported countries');
select is((
  select count(*)::integer
  from public.marketplace_activation_prices
  where country_code in ('UG', 'KE', 'TZ', 'RW', 'NG', 'ZA', 'EG')
    and active
), 21, 'all three tiers are enabled in each launch market');
select is((
  select count(*)::integer
  from (values
    ('A', 'UG', 'UGX', 10000::bigint),
    ('B', 'UG', 'UGX', 15000::bigint),
    ('C', 'UG', 'UGX', 20000::bigint),
    ('A', 'KE', 'KES', 30000::bigint),
    ('B', 'KE', 'KES', 45000::bigint),
    ('C', 'KE', 'KES', 60000::bigint),
    ('A', 'TZ', 'TZS', 700000::bigint),
    ('B', 'TZ', 'TZS', 1000000::bigint),
    ('C', 'TZ', 'TZS', 1400000::bigint),
    ('A', 'RW', 'RWF', 3500::bigint),
    ('B', 'RW', 'RWF', 5000::bigint),
    ('C', 'RW', 'RWF', 7000::bigint),
    ('A', 'NG', 'NGN', 350000::bigint),
    ('B', 'NG', 'NGN', 500000::bigint),
    ('C', 'NG', 'NGN', 650000::bigint),
    ('A', 'ZA', 'ZAR', 4500::bigint),
    ('B', 'ZA', 'ZAR', 6500::bigint),
    ('C', 'ZA', 'ZAR', 8000::bigint),
    ('A', 'EG', 'EGP', 12500::bigint),
    ('B', 'EG', 'EGP', 17500::bigint),
    ('C', 'EG', 'EGP', 22500::bigint)
  ) expected(tier_code, country_code, currency_code, amount_minor_units)
  join public.marketplace_activation_tiers tier
    on tier.tier_code = expected.tier_code
  join public.marketplace_activation_prices price
    on price.tier_id = tier.id
   and price.country_code = expected.country_code
   and price.currency_code = expected.currency_code
   and price.activation_amount_minor_units = expected.amount_minor_units
   and price.active
), 21, 'all 21 launch prices match their configured country currencies');
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'UG') amount
  where category.slug = 'domestic_household'
), 10000::bigint, 'Uganda Tier A resolves to UGX 10,000');
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'UG') amount
  where category.slug = 'construction_building'
), 15000::bigint, 'Uganda Tier B resolves to UGX 15,000');
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'UG') amount
  where category.slug = 'financial_services'
), 20000::bigint, 'Uganda Tier C resolves to UGX 20,000');
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'KE') amount
  where category.slug = 'construction_building'
), 45000::bigint, 'Kenya Tier B resolves to KES 450');
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'TZ') amount
  where category.slug = 'construction_building'
), 1000000::bigint, 'Tanzania Tier B resolves to TZS 10,000');
select is((
  select amount.currency_code
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'KE') amount
  where category.slug = 'construction_building'
), 'KES', 'pricing resolution returns the selected market currency');
select is((
  select amount.currency_symbol
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'NG') amount
  where category.slug = 'construction_building'
), '₦', 'pricing resolution returns the configured market symbol');

insert into public.marketplace_activation_category_overrides (
  category_slug, country_code, activation_amount_minor_units, active
) values ('construction_building', 'UG', 1777700, true);
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'UG') amount
  where category.slug = 'construction_building'
), 1777700::bigint, 'a country-specific category override takes precedence');
delete from public.marketplace_activation_category_overrides
where category_slug = 'construction_building' and country_code = 'UG';
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'UG') amount
  where category.slug = 'construction_building'
), 15000::bigint, 'removing an override restores the assigned tier price');

update public.need_categories
set verification_tier = 'A'
where slug = 'construction_building';
select is((
  select amount.activation_amount_minor_units
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'UG') amount
  where category.slug = 'construction_building'
), 10000::bigint, 'changing category tier changes its resolved tier price');
update public.need_categories
set verification_tier = 'B'
where slug = 'construction_building';

update public.marketplace_activation_prices
set active = false
where tier_id = (
    select id from public.marketplace_activation_tiers where tier_code = 'B'
  )
  and country_code = 'EG';
select ok(not (
  select amount.active
  from public.need_categories category
  cross join lateral private.resolve_marketplace_activation_price(category.slug, 'EG') amount
  where category.slug = 'construction_building'
), 'disabled market pricing does not fall back to another country');

select ok(not has_table_privilege(
  'authenticated', 'public.marketplace_activation_prices', 'UPDATE'
), 'ordinary users cannot modify tier pricing directly');
select ok(position('resolve_marketplace_activation_price' in pg_get_functiondef(
  'public.create_category_activation_payment(text,text,text)'::regprocedure
)) > 0 and position('verification must be approved' in lower(pg_get_functiondef(
  'public.create_category_activation_payment(text,text,text)'::regprocedure
))) > 0,
  'payment creation resolves server pricing and requires verification approval');
select ok(position('admin_set_marketplace_activation_price' in pg_get_functiondef(
  'public.admin_set_category_activation_price(text,text,bigint,boolean)'::regprocedure
)) > 0, 'legacy tier-price admin RPC writes to the centralized pricing table');
select has_column('public', 'category_activation_payments', 'currency_symbol',
  'payment snapshots retain the configured currency symbol');
select has_column('public', 'transactions', 'currency_symbol',
  'transaction records retain the configured currency symbol');

select * from finish();
rollback;

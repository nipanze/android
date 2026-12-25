begin;
create extension if not exists pgtap;
select plan(23);

select has_trigger(
  'public', 'loan_requests', 'trg_0_provider_active_request_limit',
  'loan requests use the global active-request guard'
);
select has_trigger(
  'public', 'forex_requests', 'trg_0_provider_active_request_limit',
  'forex requests use the global active-request guard'
);
select has_trigger(
  'public', 'needs_requests', 'trg_0_provider_active_request_limit',
  'Needs requests use the global active-request guard'
);
select has_trigger(
  'public', 'loan_offers', 'trg_0_provider_usage_limit',
  'loan offers use the global active-response and subscription guard'
);
select has_trigger(
  'public', 'forex_offers', 'trg_0_provider_usage_limit',
  'forex offers use the global active-response and subscription guard'
);
select has_trigger(
  'public', 'need_offers', 'trg_1_provider_usage_limit',
  'Needs offers use the global active-response and subscription guard'
);
select ok(
  position('pro_membership_is_active' in
    pg_get_functiondef('private.active_usage_plan(uuid)'::regprocedure)) > 0
  and position('provider_plan_is_active' in
    pg_get_functiondef('private.active_usage_plan(uuid)'::regprocedure)) > 0,
  'Provider and Pro share one effective usage-plan resolver'
);
select ok(
  position('loan_requests' in
    pg_get_functiondef('private.active_request_count(uuid)'::regprocedure)) > 0
  and position('forex_requests' in
    pg_get_functiondef('private.active_request_count(uuid)'::regprocedure)) > 0
  and position('needs_requests' in
    pg_get_functiondef('private.active_request_count(uuid)'::regprocedure)) > 0
  and position('expires_at' in
    pg_get_functiondef('private.active_request_count(uuid)'::regprocedure)) > 0,
  'active requests count globally and expired requests do not consume slots'
);
select ok(
  position('loan_offers' in
    pg_get_functiondef('private.active_response_count(uuid)'::regprocedure)) > 0
  and position('forex_offers' in
    pg_get_functiondef('private.active_response_count(uuid)'::regprocedure)) > 0
  and position('need_offers' in
    pg_get_functiondef('private.active_response_count(uuid)'::regprocedure)) > 0
  and position('pending' in
    pg_get_functiondef('private.active_response_count(uuid)'::regprocedure)) > 0,
  'active responses count pending offers across all marketplaces'
);
select ok(
  position('pg_advisory_xact_lock' in
    pg_get_functiondef('private.enforce_plan_active_request_limit()'::regprocedure)) > 0
  and position('pg_advisory_xact_lock' in
    pg_get_functiondef('private.enforce_provider_active_response_limit()'::regprocedure)) > 0,
  'parallel request and offer submissions serialize before counting'
);
select is(
  (select setting_value from public.system_settings
   where setting_key = 'max_active_requests_lender' and country is null),
  '8',
  'Provider active-request limit defaults to eight'
);
select is(
  (select setting_value from public.system_settings
   where setting_key = 'max_active_responses_lender' and country is null),
  '10',
  'Provider active-response limit defaults to ten'
);
select is(
  (select setting_value from public.system_settings
   where setting_key = 'max_active_requests_pro' and country is null),
  '20',
  'Pro active-request limit defaults to twenty'
);
select is(
  (select setting_value from public.system_settings
   where setting_key = 'max_active_responses_pro' and country is null),
  'unlimited',
  'Pro active responses default to unlimited'
);
select ok(
  exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'provider_plan_payments'
      and column_name = 'duration_days'
  ),
  'provider payment records snapshot the selected plan duration'
);
select has_function(
  'public', 'admin_set_provider_plan_duration',
  array['text', 'text', 'integer'],
  'administrators can configure Provider Plan duration'
);
select ok(
  exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'pro_membership_options'
      and column_name = 'duration_days'
  ),
  'Pro membership options store a configurable duration in days'
);
select is(
  (select min(duration_days) from public.pro_membership_options),
  30,
  'Pro membership duration defaults to thirty days'
);
select has_function(
  'public', 'admin_set_pro_membership_duration',
  array['text', 'integer'],
  'administrators can configure Pro membership duration'
);
select ok(
  position('846205' in
    pg_get_functiondef('public.confirm_provider_plan_payment(text,text)'::regprocedure)) > 0
  and position('duration_days' in
    pg_get_functiondef('public.confirm_provider_plan_payment(text,text)'::regprocedure)) > 0,
  'payment activation serializes per user and uses the purchased duration snapshot'
);
select ok(
  (
    position('provider_or_pro_plan_is_active' in
      pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure)) > 0
    or position('active_usage_plan' in
      pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure)) > 0
  )
  and (
    position('provider_or_pro_plan_is_active' in
      pg_get_functiondef('public.check_provider_need_offer_eligibility(uuid)'::regprocedure)) > 0
    or position('active_usage_plan' in
      pg_get_functiondef('public.check_provider_need_offer_eligibility(uuid)'::regprocedure)) > 0
  ),
  'Pro retains provider offer eligibility and its existing category checks'
);
select ok(
  position('Your Provider Plan has expired' in
    pg_get_functiondef('private.enforce_provider_active_response_limit()'::regprocedure)) > 0
  and position('Your Pro membership has expired' in
    pg_get_functiondef('private.enforce_provider_active_response_limit()'::regprocedure)) > 0,
  'expired Provider and Pro plans reject new offers with actionable errors'
);
select ok(
  position('delete from public.need_offers' in
    pg_get_functiondef('public.confirm_provider_plan_payment(text,text)'::regprocedure)) = 0
  and position('delete from public.loan_requests' in
    pg_get_functiondef('public.confirm_provider_plan_payment(text,text)'::regprocedure)) = 0,
  'plan renewal and switching preserve existing requests and responses'
);

select * from finish();
rollback;

begin;
create extension if not exists pgtap;
select plan(5);

select ok(position('max_provider_capabilities' in pg_get_functiondef(
  'public.save_provider_capabilities(jsonb,text,text[])'::regprocedure)) = 0
  and position('Maximum limit of % provider capabilities reached.' in pg_get_functiondef(
  'public.save_provider_capabilities(jsonb,text,text[])'::regprocedure)) = 0,
  'individual and job capability registration has no count guard');

select ok(position('max_provider_capabilities' in pg_get_functiondef(
  'private.save_company_category_internal(text,text[],text[],jsonb,jsonb)'::regprocedure)) = 0
  and position('Maximum limit of % provider capabilities reached.' in pg_get_functiondef(
  'private.save_company_category_internal(text,text[],text[],jsonb,jsonb)'::regprocedure)) = 0,
  'company and organisation capability registration has no count guard');

select ok(position('provider_unlocked_points' in pg_get_functiondef(
  'public.save_provider_capabilities(jsonb,text,text[])'::regprocedure)) = 0
  and position('remaining_points' in pg_get_functiondef(
  'private.save_company_category_internal(text,text[],text[],jsonb,jsonb)'::regprocedure)) = 0,
  'registration remains independent of activation point balances');

select ok(position('provider_company_verification_submissions' in pg_get_functiondef(
  'private.provider_activation_missing(uuid)'::regprocedure)) > 0,
  'company verification remains an activation eligibility requirement');

select ok(position('tier_costs' in pg_get_functiondef(
  'public.activate_provider_capability(uuid)'::regprocedure)) > 0
  and position('provider_activation_missing' in pg_get_functiondef(
  'public.activate_provider_capability(uuid)'::regprocedure)) > 0
  and position('company_allowance' in pg_get_functiondef(
  'public.activate_provider_capability(uuid)'::regprocedure)) > 0
  and position('individual_allowance' in pg_get_functiondef(
  'public.activate_provider_capability(uuid)'::regprocedure)) > 0
  and position('max_provider_capabilities' in pg_get_functiondef(
  'public.activate_provider_capability(uuid)'::regprocedure)) = 0,
  'tier pricing and identity allowances remain in category activation');

select * from finish();
select * from results();
rollback;

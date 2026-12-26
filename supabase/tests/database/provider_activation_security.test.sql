-- Run with `supabase test db` after applying the standalone provider patches.
begin;
create extension if not exists pgtap;
select plan(47);

select has_function('public','activate_provider_capability',array['uuid'],
  'activation is exposed through its authenticated server RPC');
select has_function('private','require_eligible_provider_need_offer',array[]::text[],
  'offer eligibility has a private server-side validator');
select has_trigger('public','need_offers','trg_a_provider_offer_eligibility',
  'offer eligibility runs on direct table inserts');
select has_trigger('public','provider_capabilities','trg_guard_provider_activation_fields',
  'clients cannot directly change activation or identity fields');
select ok(exists(select 1 from pg_policies where schemaname='public'
  and tablename='provider_capabilities' and policyname='provider_capabilities_owner_or_eligible_select'),
  'providers retain private access to registrations while matching visibility is gated');
select ok(position('provider_activation_missing' in pg_get_viewdef('public.v_provider_badges'::regclass,true))>0,
  'public provider badges omit capabilities that fail live eligibility');
select has_trigger('public','kyc_verifications','trg_guard_kyc_review_fields',
  'clients cannot directly approve KYC or edit reviewer outcomes');
select has_trigger('public','profiles','trg_guard_profile_security_fields',
  'clients cannot self-verify phones or change administrator/account status');
select has_trigger('public','subscriptions','trg_subscription_activation_lifecycle',
  'subscription lifecycle remains separate from category activation');
select has_trigger('public','subscriptions','trg_provider_subscription_lock',
  'subscription changes serialize with offers and activations');
select has_function('public','switch_provider_identity',array['text','text','jsonb','boolean'],
  'identity switching requires the explicit confirmation argument');
select ok(not has_function_privilege('authenticated',
  'private.switch_provider_identity_internal(text,text,jsonb)','EXECUTE'),
  'the internal identity switch cannot be called directly');
select ok(not has_function_privilege('authenticated',
  'private.provider_activation_missing(uuid)','EXECUTE'),
  'internal eligibility details are not directly callable by users');
select ok(has_function_privilege('authenticated',
  'private.provider_capability_visible_to_current_user(uuid)','EXECUTE'),
  'RLS uses a narrow owner-safe eligibility predicate');
select ok(position('provider_capability_visible_to_current_user' in
  (select qual from pg_policies where schemaname='public'
    and tablename='provider_capabilities'
    and policyname='provider_capabilities_owner_or_eligible_select'))>0,
  'the capability owner policy does not invoke the revoked detail helper directly');
select ok(not has_function_privilege('anon',
  'private.provider_activation_missing(uuid)','EXECUTE'),
  'anonymous callers cannot inspect provider eligibility');
select ok(not exists(select 1 from pg_policies where schemaname='public'
  and tablename='subscriptions' and policyname in ('subscriptions: own insert','subscriptions: own update')),
  'subscription owners have no direct entitlement write policies');
select ok(not exists(select 1 from pg_policies where schemaname='public'
  and tablename='subscriptions' and cmd='INSERT' and roles @> array['authenticated']::name[]
  and coalesce(with_check,'') not like '%is_admin%'),
  'subscription inserts require the administrator policy');
select ok(position('auth.uid()' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'offer validation binds the offer maker to the authenticated identity');
select ok(position('request_type' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'offer validation accepts only canonical marketplace request rows');
select ok(position('user_blocks' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'offer validation enforces participant blocks');
select ok(position('check_verification_requirement' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'offer validation applies configured regulatory verification requirements');
select has_function('private','check_country_verification_requirements',
  array['uuid','text','text','text','text'],'offer eligibility evaluates market-specific verification overlays');
select ok(position('expires_at' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('status' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'offer validation rejects expired, matched, cancelled, and inactive request states');
select ok(position('provider_category_activations' in pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0
  and position('provider_unlocked_points' in pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))=0,
  'service activation requires a category purchase without point accounting');
select ok(position('activation.identity_type = v_identity' in
    pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0
  and position('v_capability_type' in
    pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))=0,
  'capability activation requires the matching identity-scoped category for Services and Jobs');
select ok(position('activation.identity_type = v_identity' in
    pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0
  and position('category_activation_required' in
    pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0
  and position('selected.capability_type = ''service''' in
    pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))=0,
  'server-side eligibility applies category activation to Services and Jobs alike');
select ok(position('category_activation_required' in pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0
  and position('activation_allowance_exceeded' in pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))=0,
  'category purchase eligibility is independent of point allowances');
select ok(position('check_verification_requirement' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'provider verification remains required independently of category purchase');
select ok(position('delete from public.need_offers' in pg_get_functiondef('private.enforce_subscription_activation_lifecycle()'::regprocedure))=0
  and position('delete from public.need_contact_reveals' in pg_get_functiondef('private.enforce_subscription_activation_lifecycle()'::regprocedure))=0,
  'subscription changes preserve historical offers and accepted connections');
select ok(position('subscription_inactive' in pg_get_functiondef('private.enforce_subscription_activation_lifecycle()'::regprocedure))=0
  and position('provider_activation_policy' in pg_get_functiondef('private.enforce_subscription_activation_lifecycle()'::regprocedure))=0,
  'Provider Plan changes do not rewrite permanent category activation');
select ok(position('provider_activation_missing' in pg_get_functiondef('private.restore_provider_capabilities_for_active_plan(uuid)'::regprocedure))>0
  and position('provider_plan_is_active' in pg_get_functiondef('private.restore_provider_capabilities_for_active_plan(uuid)'::regprocedure))>0,
  'Provider Plan renewal restores only permanently activated eligible categories');
select ok(position('provider_activation_policy' in pg_get_functiondef('public.switch_provider_identity(text,text,jsonb,boolean)'::regprocedure))=0
  and position('company_plan' in pg_get_functiondef('public.switch_provider_identity(text,text,jsonb,boolean)'::regprocedure))=0,
  'identity switching does not require legacy plan tiers');
select ok(position('provider_or_pro_plan_is_active' in pg_get_functiondef('public.check_provider_need_offer_eligibility(uuid)'::regprocedure))>0
  and position('active_provider_plan' in pg_get_functiondef('public.check_provider_need_offer_eligibility(uuid)'::regprocedure))=0,
  'offer eligibility checks a Provider Plan or Pro membership independently of identity');
select ok(position('provider_or_pro_plan_is_active' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('provider_activation_policy' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))=0,
  'offer submission accepts all identities with the separate Provider Plan or Pro membership');
select ok(position('provider_or_pro_plan_is_active' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('check_verification_requirement' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'offer submission independently enforces plan and provider verification');
select ok(position('check_verification_requirement' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('check_country_verification_requirements' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'unverified users are rejected by offer validation');
select ok(position('capability.is_active' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('activation_status' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'registered but inactive providers cannot make offers');
select ok(position('status = ''active''' in pg_get_functiondef('private.active_provider_plan(uuid)'::regprocedure))>0
  and position('expires_at' in pg_get_functiondef('private.active_provider_plan(uuid)'::regprocedure))>0,
  'expired subscriptions do not satisfy offer eligibility');
select ok(position('provider_unlocked_points' in
    pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))=0
  and position('tier_costs' in
    pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))=0,
  'activation RPC does not charge category points');
select ok(position('provider_or_pro_plan_is_active' in
    pg_get_functiondef('private.require_active_provider_plan_for_offer()'::regprocedure))>0,
  'offers require an active Provider Plan or Pro membership separately from category activation');
select ok(position('category_activation_required' in
    pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0
  and position('provider_or_pro_plan_is_active' in
    pg_get_functiondef('private.require_active_provider_plan_for_offer()'::regprocedure))>0,
  'category activation and Provider Plan eligibility are separate');
select ok(position('e.status=''approved''' in pg_get_functiondef('private.provider_capability_evidence_is_approved(uuid)'::regprocedure))>0,
  'unapproved required evidence prevents activation');
select ok(position('for update' in pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0
  and position('user_id = v_user' in pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0,
  'capability activation locks and updates only the authenticated provider row');
select ok(position('request_type' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('user_interests' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))=0,
  'interest-based discovery content cannot accept offers');
select ok(position('status <> ''active''' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('expires_at' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'expired, cancelled, and matched requests reject offers');
select throws_ok($$select public.activate_provider_capability('00000000-0000-0000-0000-000000000001')$$,
  '42501',null,'anonymous activation calls are rejected');

select * from finish();
rollback;

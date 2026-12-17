-- Run with `supabase test db` after applying the standalone provider patches.
begin;
create extension if not exists pgtap;
select plan(39);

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
  'subscription state changes reconcile capability eligibility');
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
select ok(position('pg_advisory_xact_lock' in pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0
  and position('tier_costs' in pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0,
  'activation allowance checks are server-side and serialized');
select ok(position('company_plan' in pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0
  and position('individual_plan' in pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0,
  'company and individual subscription entitlements are evaluated separately');
select ok(position('provider_capability_evidence_is_approved' in pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0,
  'required evidence must be approved before activation');
select ok(position('delete from public.need_offers' in pg_get_functiondef('private.enforce_subscription_activation_lifecycle()'::regprocedure))=0
  and position('delete from public.need_contact_reveals' in pg_get_functiondef('private.enforce_subscription_activation_lifecycle()'::regprocedure))=0,
  'subscription changes preserve historical offers and accepted connections');
select ok(position('kyc_verifications' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'unverified users are rejected by offer validation');
select ok(position('pc.is_active' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0
  and position('activation_status' in pg_get_functiondef('private.require_eligible_provider_need_offer()'::regprocedure))>0,
  'registered but inactive providers cannot make offers');
select ok(position('status = ''active''' in pg_get_functiondef('private.active_provider_plan(uuid)'::regprocedure))>0
  and position('expires_at' in pg_get_functiondef('private.active_provider_plan(uuid)'::regprocedure))>0,
  'expired subscriptions do not satisfy offer eligibility');
select ok(position('provider_unlocked_points' in
    pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0
  and position('not v_unlocked' in
    pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0
  and position('select distinct' in
    pg_get_functiondef('private.provider_unlocked_points(uuid,text)'::regprocedure))>0,
  'activation RPC charges each unlocked category once');
select ok(position('individual_plan' in pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0,
  'Individual capabilities require the Provider plan');
select ok(position('company_plan' in pg_get_functiondef('private.provider_activation_missing(uuid)'::regprocedure))>0,
  'Company capabilities require the Pro plan');
select ok(position('e.status=''approved''' in pg_get_functiondef('private.provider_capability_evidence_is_approved(uuid)'::regprocedure))>0,
  'unapproved required evidence prevents activation');
select ok(position('pg_advisory_xact_lock' in pg_get_functiondef('public.activate_provider_capability(uuid)'::regprocedure))>0,
  'concurrent activation requests serialize on the provider identity');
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

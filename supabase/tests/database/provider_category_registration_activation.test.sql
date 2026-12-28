begin;
create extension if not exists pgtap;
select plan(26);

select has_table('public', 'provider_category_registrations',
  'category registrations have their own lifecycle records');
select ok((select relrowsecurity
  from pg_class
  where oid = 'public.provider_category_registrations'::regclass),
  'category registration records enforce row-level security');
select ok(exists (
  select 1 from pg_policies
  where schemaname = 'public'
    and tablename = 'provider_category_registrations'
    and policyname = 'provider_category_registrations_owner_read'
    and qual like '%auth.uid()%'
), 'registrations are visible only to their owner or administrators');
select ok(not has_table_privilege(
  'authenticated', 'public.provider_category_registrations', 'INSERT'
), 'clients cannot create or change registration states directly');
select has_column('public', 'category_activation_payments', 'registration_id',
  'category payment rows reference the submitted registration');
select has_column('public', 'provider_company_verification_submissions', 'registration_id',
  'company verification documents link to their provider registration');
select has_column('public', 'provider_capability_evidence', 'registration_id',
  'individual evidence links to its provider registration');
select has_column('public', 'provider_category_registrations', 'verification_status',
  'provider verification has a lifecycle separate from activation');
select has_column('public', 'provider_category_registrations', 'activation_status',
  'category purchase activation has a lifecycle separate from verification');
select has_function('public', 'begin_provider_category_registration',
  array['text', 'text', 'text[]'],
  'the owner may save a private in-progress registration before submission');
select has_function('private',
  'auto_approve_no_proof_provider_category_registration',
  array[]::text[],
  'no-proof individual registrations are approved by a database-side policy');
select ok(exists (
  select 1 from pg_trigger
  where tgname = 'provider_category_registration_auto_approve_no_proof'
    and tgrelid = 'public.provider_category_registrations'::regclass
    and not tgisinternal
), 'the no-proof approval policy runs when registrations are submitted');
select ok(position('capability_type = ''work''' in pg_get_functiondef(
  'private.auto_approve_no_proof_provider_category_registration()'::regprocedure
)) > 0 and position('is_required_proof' in pg_get_functiondef(
  'private.auto_approve_no_proof_provider_category_registration()'::regprocedure
)) > 0, 'automatic approval is limited to selected roles without required proof');
select has_function('public', 'admin_review_provider_category_registration',
  array['uuid', 'text', 'text'],
  'registration verification transitions are administered through a guarded RPC');
select ok(not has_function_privilege(
  'authenticated',
  'public.confirm_category_activation_payment(text,text)',
  'EXECUTE'
), 'authenticated clients cannot confirm category payments');
select ok(has_function_privilege(
  'service_role',
  'public.confirm_category_activation_payment(text,text)',
  'EXECUTE'
), 'only the payment server role can confirm category payments');
select ok(position('verification_status <> ''approved''' in pg_get_functiondef(
  'public.create_category_activation_payment(text,text,text)'::regprocedure
)) > 0, 'payment creation requires server-approved verification');
select ok(position('service_role' in pg_get_functiondef(
  'public.confirm_category_activation_payment(text,text)'::regprocedure
)) > 0 and position('registration_id' in pg_get_functiondef(
  'public.confirm_category_activation_payment(text,text)'::regprocedure
)) > 0, 'server payment confirmation is registration-bound');
select ok(position('verification_status <> ''approved''' in pg_get_functiondef(
  'private.activate_provider_category_registration_if_ready(uuid)'::regprocedure
)) > 0 and position('status = ''successful''' in pg_get_functiondef(
  'private.activate_provider_category_registration_if_ready(uuid)'::regprocedure
)) > 0, 'activation requires both approved verification and successful payment');
select ok(position('provider_unlocked_points' in pg_get_functiondef(
  'public.activate_provider_capability(uuid)'::regprocedure
)) = 0 and position('tier_costs' in pg_get_functiondef(
  'public.activate_provider_capability(uuid)'::regprocedure
)) = 0, 'service activation no longer checks or deducts points');
select ok(position('remaining_points' in pg_get_functiondef(
  'public.get_provider_activation_status(uuid)'::regprocedure
)) = 0 and position('allowance' in pg_get_functiondef(
  'public.get_provider_activation_status(uuid)'::regprocedure
)) = 0, 'activation status exposes no point balance');
select ok(not has_table_privilege(
  'authenticated', 'public.provider_activation_policy', 'SELECT'
), 'the retired point policy is no longer available to application clients');
select has_function('public', 'admin_set_provider_category_activation_status',
  array['uuid', 'text', 'text', 'text', 'text'],
  'administrators can suspend or restore category access separately');
select ok(position('not_purchased' in pg_get_functiondef(
  'public.mark_category_activation_payment_closed(text,text,text)'::regprocedure
)) > 0, 'failed payments cannot activate categories');
select ok(position('activation_price_minor_units' in pg_get_functiondef(
  'public.get_my_provider_category_registrations()'::regprocedure
)) > 0 and position('status <> ''draft''' in pg_get_functiondef(
  'public.get_my_provider_category_registrations()'::regprocedure
)) > 0, 'activation pricing is only returned after registration submission');
select has_function('public', 'admin_set_category_activation_price',
  array['text', 'text', 'bigint', 'boolean'],
  'administrators retain category-specific price configuration');

select * from finish();
rollback;

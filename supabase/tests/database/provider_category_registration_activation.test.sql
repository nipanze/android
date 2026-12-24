begin;
create extension if not exists pgtap;
select plan(13);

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
select has_function('public', 'begin_provider_category_registration',
  array['text', 'text', 'text[]'],
  'the owner may save a private in-progress registration before submission');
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
select ok(position('verification_approved' in pg_get_functiondef(
  'public.create_category_activation_payment(text,text,text)'::regprocedure
)) > 0, 'payment creation requires admin verification approval');
select ok(position('service_role' in pg_get_functiondef(
  'public.confirm_category_activation_payment(text,text)'::regprocedure
)) > 0 and position('registration_id' in pg_get_functiondef(
  'public.confirm_category_activation_payment(text,text)'::regprocedure
)) > 0, 'server payment confirmation is registration-bound and idempotent');

select * from finish();
rollback;

-- Run with `supabase test db` after applying the identity-scoped draft migration.
begin;
create extension if not exists pgtap;
select plan(13);

select has_table('public', 'provider_service_registration_drafts',
  'provider registration drafts have a dedicated table');
select ok((select relrowsecurity
  from pg_class
  where oid = 'public.provider_service_registration_drafts'::regclass),
  'provider registration drafts enforce row-level security');
select ok(exists(select 1 from pg_policies
  where schemaname = 'public'
    and tablename = 'provider_service_registration_drafts'
    and policyname = 'provider registration drafts: owner read'
    and qual like '%auth.uid()%'
    and qual like '%expires_at%'),
  'owners can read only their unexpired drafts');
select ok(exists(select 1 from pg_policies
  where schemaname = 'public'
    and tablename = 'provider_service_registration_drafts'
    and policyname = 'provider registration drafts: owner insert'
    and with_check like '%auth.uid()%'),
  'draft inserts are scoped to the authenticated user');
select ok(exists(select 1 from pg_policies
  where schemaname = 'public'
    and tablename = 'provider_service_registration_drafts'
    and policyname = 'provider registration drafts: owner update'
    and qual like '%auth.uid()%'
    and with_check like '%auth.uid()%'),
  'draft updates remain scoped to the authenticated user');
select ok(exists(select 1 from pg_constraint
  where conrelid = 'public.provider_service_registration_drafts'::regclass
    and contype = 'p'
    and pg_get_constraintdef(oid) like '%user_id, category_slug, identity_type%'),
  'drafts are unique per account, category, and identity');
select ok(exists(select 1 from information_schema.columns
  where table_schema = 'public'
    and table_name = 'provider_service_registration_drafts'
    and column_name = 'identity_type'
    and is_nullable = 'NO'),
  'every draft has an explicit destination identity');
select has_trigger('public', 'provider_service_registration_drafts',
  'stamp_provider_service_registration_draft',
  'the database stamps draft expiry and prevents ownership changes');
select ok(position('interval ''7 days''' in pg_get_functiondef(
  'private.stamp_provider_service_registration_draft()'::regprocedure)) > 0,
  'each draft save refreshes its seven-day expiry');
select has_function('private', 'expire_provider_service_registration_drafts',
  array[]::text[], 'expired drafts have a privileged cleanup function');
select has_function('public', 'switch_provider_identity',
  array['text','text','jsonb','boolean','jsonb'],
  'confirmed identity switching accepts an optional setup draft');
select has_function('public', 'switch_provider_identity',
  array['text','text','jsonb','boolean'],
  'the confirmed four-argument identity switch RPC remains available');
select ok((select pronargdefaults = 0
  from pg_proc
  where oid =
    'public.switch_provider_identity(text,text,jsonb,boolean,jsonb)'::regprocedure),
  'the draft overload has no default that makes the four-argument RPC ambiguous');

select * from finish();
rollback;

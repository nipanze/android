-- Run with `supabase test db` after applying the provider registration draft migration.
begin;
create extension if not exists pgtap;
select plan(8);

select has_table('public', 'provider_service_registration_drafts',
  'company registration drafts have a dedicated table');
select ok((select relrowsecurity
  from pg_class
  where oid = 'public.provider_service_registration_drafts'::regclass),
  'company registration drafts enforce row-level security');
select ok(exists(select 1 from pg_policies
  where schemaname = 'public'
    and tablename = 'provider_service_registration_drafts'
    and policyname = 'company registration drafts: owner read'
    and qual like '%auth.uid()%'
    and qual like '%expires_at%'),
  'owners can read only their unexpired drafts');
select ok(exists(select 1 from pg_policies
  where schemaname = 'public'
    and tablename = 'provider_service_registration_drafts'
    and policyname = 'company registration drafts: owner insert'
    and with_check like '%auth.uid()%'),
  'draft inserts are scoped to the authenticated user');
select ok(exists(select 1 from pg_policies
  where schemaname = 'public'
    and tablename = 'provider_service_registration_drafts'
    and policyname = 'company registration drafts: owner update'
    and qual like '%auth.uid()%'
    and with_check like '%auth.uid()%'),
  'draft updates remain scoped to the authenticated user');
select has_trigger('public', 'provider_service_registration_drafts',
  'stamp_provider_service_registration_draft',
  'the database stamps draft expiry and prevents ownership changes');
select ok(position('interval ''7 days''' in pg_get_functiondef(
  'private.stamp_provider_service_registration_draft()'::regprocedure)) > 0,
  'each draft save refreshes its seven-day expiry');
select has_function('private', 'expire_provider_service_registration_drafts',
  array[]::text[], 'expired drafts have a privileged cleanup function');

select * from finish();
rollback;

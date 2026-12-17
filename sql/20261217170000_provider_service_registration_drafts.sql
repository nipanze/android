-- Store private, temporary provider company-registration drafts.
begin;

create schema if not exists private;

create table if not exists public.provider_service_registration_drafts (
  user_id uuid not null references auth.users(id) on delete cascade,
  category_slug text not null,
  draft jsonb not null check (
    jsonb_typeof(draft) = 'object'
    and pg_column_size(draft) <= 65536
  ),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '7 days'),
  primary key (user_id, category_slug)
);

create index if not exists provider_service_registration_drafts_expires_at_idx
  on public.provider_service_registration_drafts (expires_at);

alter table public.provider_service_registration_drafts enable row level security;

drop policy if exists "company registration drafts: owner read"
  on public.provider_service_registration_drafts;
create policy "company registration drafts: owner read"
  on public.provider_service_registration_drafts
  for select to authenticated
  using (user_id = auth.uid() and expires_at > now());

drop policy if exists "company registration drafts: owner insert"
  on public.provider_service_registration_drafts;
create policy "company registration drafts: owner insert"
  on public.provider_service_registration_drafts
  for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists "company registration drafts: owner update"
  on public.provider_service_registration_drafts;
create policy "company registration drafts: owner update"
  on public.provider_service_registration_drafts
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid() and expires_at > now());

drop policy if exists "company registration drafts: owner delete"
  on public.provider_service_registration_drafts;
create policy "company registration drafts: owner delete"
  on public.provider_service_registration_drafts
  for delete to authenticated
  using (user_id = auth.uid());

revoke all on public.provider_service_registration_drafts from public, anon;
grant select, insert, update, delete
  on public.provider_service_registration_drafts to authenticated;

create or replace function private.stamp_provider_service_registration_draft()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if auth.uid() is not null and new.user_id is distinct from auth.uid() then
    raise exception 'Provider registration drafts must belong to the authenticated user.'
      using errcode = '42501';
  end if;

  if tg_op = 'UPDATE' then
    if new.user_id is distinct from old.user_id
       or new.category_slug is distinct from old.category_slug then
      raise exception 'Provider registration draft ownership and category cannot change.'
        using errcode = '42501';
    end if;
    new.created_at := old.created_at;
  else
    new.created_at := statement_timestamp();
  end if;

  new.updated_at := statement_timestamp();
  new.expires_at := new.updated_at + interval '7 days';
  return new;
end;
$$;

drop trigger if exists stamp_provider_service_registration_draft
  on public.provider_service_registration_drafts;
create trigger stamp_provider_service_registration_draft
  before insert or update on public.provider_service_registration_drafts
  for each row
  execute function private.stamp_provider_service_registration_draft();

create or replace function private.expire_provider_service_registration_drafts()
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted bigint;
begin
  delete from public.provider_service_registration_drafts
  where expires_at <= statement_timestamp();
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

revoke all on function private.stamp_provider_service_registration_draft()
  from public, anon, authenticated;
revoke all on function private.expire_provider_service_registration_drafts()
  from public, anon, authenticated;

-- Expired drafts are hidden by RLS immediately; pg_cron physically purges them.
do $schedule$
declare
  v_job_id bigint;
  v_existing_job_id bigint;
begin
  if to_regnamespace('cron') is not null then
    for v_existing_job_id in execute
      'select jobid from cron.job where jobname = $1'
      using 'nipanze-expire-provider-service-drafts-v1'
    loop
      execute 'select cron.unschedule($1)' using v_existing_job_id;
    end loop;

    execute 'select cron.schedule($1, $2, $3)'
      into v_job_id
      using 'nipanze-expire-provider-service-drafts-v1',
            '15 3 * * *',
            'select private.expire_provider_service_registration_drafts()';
    raise notice 'Scheduled provider registration draft cleanup as pg_cron job %.',
      v_job_id;
  else
    raise notice 'pg_cron is unavailable: expired drafts remain inaccessible through RLS; schedule private.expire_provider_service_registration_drafts() for physical cleanup.';
  end if;
end;
$schedule$;

commit;

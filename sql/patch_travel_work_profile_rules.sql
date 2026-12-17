-- Travel & International work profile catalog and conditional proof rules.
-- This patch does not move or delete provider selections. Apply only after the
-- separate legacy role migration report has been reviewed.

begin;

update public.capability_roles
set name = 'Travel Agent',
    kind_question = 'What do you handle?'
where slug = 'travel_agent_consultant'
  and category_slug = 'travel_international';

update public.capability_roles
set name = 'Tour Guide',
    kind_question = 'What tours?'
where slug = 'tour_guide'
  and category_slug = 'travel_international';

update public.capability_roles
set name = 'Operations Manager',
    kind_question = 'What do you manage?'
where slug = 'operations_manager'
  and category_slug = 'travel_international';

insert into public.role_kinds (role_slug, slug, name, sort_order)
values
  ('travel_agent_consultant', 'flights', 'Flights', 10),
  ('travel_agent_consultant', 'tours_packages', 'Tour packages', 20),
  ('travel_agent_consultant', 'visas', 'Visas', 30),
  ('travel_agent_consultant', 'airport_transfers', 'Airport transfers', 40),
  ('travel_agent_consultant', 'hajj_umrah', 'Hajj & Umrah', 50),
  ('travel_agent_consultant', 'relocation', 'Relocation', 60),
  ('tour_guide', 'wildlife_safari', 'Wildlife', 10),
  ('tour_guide', 'cultural', 'Cultural', 20),
  ('tour_guide', 'city_tours', 'City', 30),
  ('tour_guide', 'adventure', 'Adventure', 40),
  ('tour_guide', 'drive_guests', 'I also drive guests', 50),
  ('tour_guide', 'safari_vehicle', 'Safari vehicle', 60),
  ('tour_guide', 'minibus', 'Minibus', 70),
  ('tour_guide', 'car', 'Car', 80),
  ('operations_manager', 'staff', 'Staff', 10),
  ('operations_manager', 'fleet', 'Fleet', 20),
  ('operations_manager', 'bookings', 'Bookings', 30),
  ('operations_manager', 'suppliers', 'Suppliers', 40)
on conflict (role_slug, slug) do update
set name = excluded.name,
    sort_order = excluded.sort_order;

insert into public.role_qualifications
  (role_slug, slug, name, is_evidence, is_required_proof, sort_order)
values
  ('tour_guide', 'tourism_board_guide_licence', 'Guide licence', true, true, 10),
  ('tour_guide', 'valid_driving_licence_class', 'Driving licence', true, true, 20),
  ('travel_agent_consultant', 'travel_agency_licence', 'Travel agency licence or travel employer letter', true, true, 10),
  ('travel_agent_consultant', 'iata_certification', 'IATA or ticketing proof', true, true, 20),
  ('travel_agent_consultant', 'hajj_operator_authorisation', 'Hajj/Umrah operator authorisation', true, true, 30),
  ('travel_agent_consultant', 'external_recruitment_licence', 'External recruitment licence', true, true, 40),
  ('operations_manager', 'operations_reference_letter', 'Reference confirming operations management experience', true, true, 10),
  ('operations_manager', 'fleet_vehicle_proof', 'Vehicle insurance or logbook', true, true, 20)
on conflict (role_slug, slug) do update
set name = excluded.name,
    is_evidence = excluded.is_evidence,
    is_required_proof = excluded.is_required_proof,
    sort_order = excluded.sort_order;

create table if not exists public.travel_role_proof_requirements (
  role_slug text not null references public.capability_roles(slug) on delete cascade,
  qualification_slug text not null,
  required_kind_slug text,
  required_answer_key text,
  required_answer_value text,
  display_name text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  primary key (role_slug, qualification_slug),
  constraint travel_role_proof_requirement_qualification_fk
    foreign key (role_slug, qualification_slug)
    references public.role_qualifications(role_slug, slug) on delete cascade,
  constraint travel_role_proof_requirement_role_check
    check (role_slug in ('tour_guide', 'travel_agent_consultant', 'operations_manager'))
);

alter table public.travel_role_proof_requirements enable row level security;
drop policy if exists "travel proof requirements public read"
  on public.travel_role_proof_requirements;
create policy "travel proof requirements public read"
  on public.travel_role_proof_requirements for select using (true);
drop policy if exists "travel proof requirements admin write"
  on public.travel_role_proof_requirements;
create policy "travel proof requirements admin write"
  on public.travel_role_proof_requirements for all to authenticated
  using (private.is_admin()) with check (private.is_admin());
revoke all on public.travel_role_proof_requirements from anon, public;
grant select, insert, update, delete on public.travel_role_proof_requirements
  to authenticated;

insert into public.travel_role_proof_requirements
  (role_slug, qualification_slug, required_kind_slug, required_answer_key,
   required_answer_value, display_name)
values
  ('tour_guide', 'tourism_board_guide_licence', null, null, null, 'Guide licence'),
  ('tour_guide', 'valid_driving_licence_class', 'drive_guests', null, null, 'Driving licence'),
  ('travel_agent_consultant', 'travel_agency_licence', null, null, null, 'Travel agency licence or travel employer letter'),
  ('travel_agent_consultant', 'iata_certification', 'flights', null, null, 'IATA or ticketing proof'),
  ('travel_agent_consultant', 'hajj_operator_authorisation', 'hajj_umrah', null, null, 'Hajj/Umrah operator authorisation'),
  ('travel_agent_consultant', 'external_recruitment_licence', 'relocation', 'jobs_abroad', 'yes', 'External recruitment licence'),
  ('operations_manager', 'operations_reference_letter', null, null, null, 'Reference confirming operations management experience'),
  ('operations_manager', 'fleet_vehicle_proof', 'fleet', null, null, 'Vehicle insurance or logbook')
on conflict (role_slug, qualification_slug) do update
set required_kind_slug = excluded.required_kind_slug,
    required_answer_key = excluded.required_answer_key,
    required_answer_value = excluded.required_answer_value,
    display_name = excluded.display_name,
    is_active = true;

create or replace function private.travel_required_proof_keys(
  p_role_slug text,
  p_kind_ids jsonb,
  p_answers jsonb
)
returns text[]
language sql
stable
security definer
set search_path = public, private, pg_temp
as $$
  select coalesce(array_agg(r.qualification_slug order by r.qualification_slug), '{}'::text[])
  from public.travel_role_proof_requirements r
  where r.is_active
    and r.role_slug = p_role_slug
    and (r.required_kind_slug is null or exists (
      select 1 from jsonb_array_elements_text(
        case when jsonb_typeof(p_kind_ids) = 'array' then p_kind_ids else '[]'::jsonb end
      ) k(value) where k.value = r.required_kind_slug
    ))
    and (r.required_answer_key is null or
      p_answers->>r.required_answer_key = r.required_answer_value);
$$;
revoke all on function private.travel_required_proof_keys(text, jsonb, jsonb)
  from public, anon, authenticated;

create or replace function private.trg_validate_travel_role_verification()
returns trigger
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_category_slug text;
  v_role_slug text;
  v_profiles_enabled text;
  v_required_keys text[];
  v_verified_count integer;
begin
  select setting_value
    into v_profiles_enabled
  from public.system_settings
  where setting_key = 'capability_profiles_enabled'
    and country is null
    and is_public = true
  limit 1;

  if lower(coalesce(v_profiles_enabled, 'false')) not in ('true', '1') then
    return new;
  end if;

  select nc.category_slug
    into v_category_slug
  from public.need_capabilities nc
  where nc.slug = new.capability_slug;

  if v_category_slug <> 'travel_international' then
    return new;
  end if;

  v_role_slug := nullif(btrim(new.metadata->>'role_id'), '');
  if v_role_slug not in ('tour_guide', 'travel_agent_consultant', 'operations_manager') then
    return new;
  end if;

  v_required_keys := private.travel_required_proof_keys(
    v_role_slug,
    new.metadata->'kind_ids',
    new.metadata->'travel_answers'
  );

  select count(*)::integer
    into v_verified_count
  from public.provider_role_qualification_claims c
  where c.provider_capability_id = new.id
    and c.role_slug = v_role_slug
    and c.qualification_slug = any(v_required_keys)
    and c.is_claimed
    and c.status = 'verified'
    and (c.expires_at is null or c.expires_at > now());

  if coalesce(array_length(v_required_keys, 1), 0) > 0
     and v_verified_count <> array_length(v_required_keys, 1) then
    new.verification_level := 'self_declared';
    new.verified_by := null;
    new.verified_at := null;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_travel_role_verification_requirements
  on public.provider_capabilities;
create trigger trg_travel_role_verification_requirements
  before insert or update of metadata, verification_level, verified_by, verified_at
  on public.provider_capabilities
  for each row
  execute function private.trg_validate_travel_role_verification();
revoke all on function private.trg_validate_travel_role_verification()
  from public, anon, authenticated;

comment on table public.travel_role_proof_requirements is
  'Conditional proof rules for Travel & International work profiles.';

commit;

-- Verification:
-- select role_slug, qualification_slug, required_kind_slug,
--        required_answer_key, required_answer_value
-- from public.travel_role_proof_requirements order by role_slug, qualification_slug;
-- Rollback: remove this table and the newly introduced role kind/qualification
-- rows after confirming no provider claims reference those qualifications.

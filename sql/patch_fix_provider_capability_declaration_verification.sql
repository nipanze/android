-- Fix provider capability declaration trigger blocking initial capability save
-- when a capability has provider_verification_required = true, and separate its
-- error code (P0221) from the evidence upload rate limit code (P0213).
-- Safe to rerun in the Supabase SQL editor.

begin;

-- 1. Role qualifications are optional profile details and must not block
-- saving a work role or declaring a work capability.
update public.role_qualifications
set is_required_proof = false
where is_required_proof = true;

update public.need_capabilities
set verification_policy = 'optional_proof'
where capability_type = 'work'
  and verification_policy = 'required_proof';

update public.verification_requirements r
set provider_verification_required = false,
    updated_at = now()
where r.scope_type = 'capability'
  and r.provider_verification_required = true
  and r.scope_id in (
    select nc.slug
    from public.need_capabilities nc
    where nc.capability_type = 'work'
  );

-- 2. Allow declaring a provider capability before credential/qualification
-- evidence is verified (the row must exist before evidence can be attached),
-- while still enforcing identity KYC and phone verification rules.
create or replace function private.trg_enforce_provider_capability_identity()
returns trigger
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_category_slug text;
  v_check jsonb;
  v_missing text[];
begin
  select category_slug into v_category_slug
  from public.need_capabilities
  where slug = new.capability_slug;

  if v_category_slug is null then
    raise exception 'Provider capability category was not found.'
      using errcode = 'P0215';
  end if;

  v_check := private.check_verification_requirement(
    new.user_id,
    'declare_provider_capability',
    v_category_slug,
    new.capability_slug
  );

  select coalesce(array_agg(req), array[]::text[])
  into v_missing
  from jsonb_array_elements_text(
    coalesce(v_check->'missing_requirements', '[]'::jsonb)
  ) as req
  where req <> 'provider_verification_required';

  if coalesce(array_length(v_missing, 1), 0) > 0 then
    raise exception 'Cannot declare provider capability: %', v_missing[1]
      using errcode = 'P0221';
  end if;

  return new;
end;
$$;

revoke all on function private.trg_enforce_provider_capability_identity()
  from public, anon, authenticated;

commit;

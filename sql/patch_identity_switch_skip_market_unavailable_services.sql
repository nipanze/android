-- Keep an identity switch from failing when a previously activated target
-- service is no longer available in the provider's market. The identity
-- switch still succeeds; only that service remains inactive.
begin;

do $$
begin
  if to_regprocedure(
       'public.switch_provider_identity(text,text,jsonb,boolean)'
     ) is null
     or to_regprocedure('private.switch_provider_identity_internal(text,text,jsonb)') is null
     or to_regprocedure('public.activate_provider_capability(uuid)') is null then
    raise exception 'Apply the provider identity and activation patches before this patch.';
  end if;
end;
$$;

create or replace function public.switch_provider_identity(
  p_category_slug text,
  p_to_identity text,
  p_presentation jsonb,
  p_confirm boolean
) returns jsonb
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_user uuid := auth.uid();
  v_from text;
  v_plan text;
  v_cfg public.provider_activation_policy%rowtype;
  v_result jsonb;
  v_cap public.provider_capabilities%rowtype;
  v_restored integer := 0;
  v_error_state text;
  v_error_message text;
begin
  if v_user is null then
    raise exception 'Not authenticated.' using errcode = '42501';
  end if;
  if p_confirm is distinct from true then
    raise exception 'Explicit confirmation is required to switch provider identity.'
      using errcode = 'P0216';
  end if;
  if p_to_identity not in ('individual', 'company') then
    raise exception 'Invalid provider identity.' using errcode = 'P0216';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(v_user::text, 846201));
  select provider_type
    into v_from
  from public.provider_category_profiles
  where user_id = v_user and category_slug = p_category_slug
  for update;
  if v_from is null or v_from = p_to_identity then
    raise exception 'Identity switch is unavailable.' using errcode = 'P0216';
  end if;

  select * into v_cfg
  from public.provider_activation_policy
  where singleton;
  v_plan := private.active_provider_plan(v_user);
  if v_plan is distinct from (case
      when p_to_identity = 'company' then v_cfg.company_plan
      else v_cfg.individual_plan
    end) then
    raise exception 'The % subscription is required before switching to this identity.',
      case when p_to_identity = 'company' then 'Pro' else 'Provider' end
      using errcode = 'P0215';
  end if;

  v_result := private.switch_provider_identity_internal(
    p_category_slug,
    p_to_identity,
    coalesce(p_presentation, '{}'::jsonb)
  );

  -- The internal switch changes the active identity. Re-check the existing
  -- target registrations through normal activation rules, while keeping the
  -- identity change itself independent of market availability for each row.
  update public.provider_capabilities pc
  set is_active = false,
      activation_updated_at = now()
  from public.need_capabilities n
  where n.slug = pc.capability_slug
    and pc.user_id = v_user
    and n.category_slug = p_category_slug
    and n.capability_type = 'service';

  for v_cap in
    select pc.*
    from public.provider_capabilities pc
    join public.need_capabilities n on n.slug = pc.capability_slug
    where pc.user_id = v_user
      and n.category_slug = p_category_slug
      and n.capability_type = 'service'
      and pc.identity_type = p_to_identity
      and pc.activation_status = 'active'
    order by pc.activated_at nulls last, pc.created_at, pc.id
    for update
  loop
    begin
      perform public.activate_provider_capability(v_cap.id);
      v_restored := v_restored + 1;
    exception
      when sqlstate 'P0215' or sqlstate 'P0202' then
        get stacked diagnostics
          v_error_state = returned_sqlstate,
          v_error_message = message_text;

        if v_error_state = 'P0215'
           or v_error_message ilike '%not enabled in your market%' then
          update public.provider_capabilities
          set is_active = false,
              activation_status = 'expired',
              deactivated_at = now(),
              deactivation_reason = 'identity_switch_eligibility_failed',
              activation_updated_at = now()
          where id = v_cap.id;
        else
          raise;
        end if;
    end;
  end loop;

  return v_result || jsonb_build_object(
    'restored_eligible_capabilities', v_restored
  );
end;
$$;

revoke all on function public.switch_provider_identity(text, text, jsonb, boolean)
  from public, anon;
grant execute on function public.switch_provider_identity(text, text, jsonb, boolean)
  to authenticated;

commit;

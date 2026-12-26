-- Provider capabilities describe what a provider can do. Paid category
-- activation and offer eligibility remain enforced by their existing RPCs.
do $migration$
declare
  v_function regprocedure;
  v_definition text;
  v_updated text;
begin
  v_function := to_regprocedure('public.save_provider_capabilities(jsonb,text,text[])');
  if v_function is not null then
    select pg_get_functiondef(v_function) into v_definition;
    v_updated := replace(v_definition,
      $old$if v_count + cardinality(v_incoming) > coalesce(v_max, 30) then
    raise exception 'Maximum limit of % provider capabilities reached.', coalesce(v_max, 30)
      using errcode = 'P0206';
  end if;$old$,
      $new$-- Capability registration has no service-count limit.$new$);
    v_updated := replace(v_updated,
      $old$select coalesce(nullif(setting_value, '')::int, 30) into v_max
  from public.system_settings where setting_key = 'max_provider_capabilities'
    and (country is null or country = '__global__') limit 1;
  select count(*) into v_count from public.provider_capabilities pc
  join public.need_capabilities nc on nc.slug = pc.capability_slug
  where pc.user_id = v_user
    and (p_category_slug is null or nc.category_slug <> p_category_slug
      or pc.identity_type = v_type or nc.capability_type = 'work')
    and (p_category_slug is not null
      or not (pc.capability_slug = any(coalesce(p_remove_slugs, array[]::text[]))));$old$,
      $new$-- No global capability count is calculated during registration.$new$);
    v_updated := regexp_replace(v_updated,
      $rx$select coalesce\(nullif\(setting_value, ''\)::int, 30\) into v_max[^;]*;[[:space:]]*select count\(\*\) into v_count[^;]*;$rx$,
      '-- No global capability count is calculated during registration.', 'i');
    v_updated := regexp_replace(v_updated,
      $rx$raise exception 'Maximum limit of % provider capabilities reached\.'[^;]*;$rx$,
      'null;', 'i');
    if position('max_provider_capabilities' in v_updated) > 0
       or position('Maximum limit of % provider capabilities reached.' in v_updated) > 0 then
      raise exception 'Provider capability count guard was found but could not be safely replaced.';
    end if;
    execute v_updated;
  end if;

  v_function := to_regprocedure('private.save_company_category_internal(text,text[],text[],jsonb,jsonb)');
  if v_function is not null then
    select pg_get_functiondef(v_function) into v_definition;
    v_updated := replace(v_definition,
      $old$if v_count + cardinality(v_services) > v_limit then
    raise exception 'Maximum limit of % provider capabilities reached.', v_limit using errcode = 'P0206';
  end if;$old$,
      $new$-- Company and organisation capability registration has no count limit.$new$);
    -- Keep the RPC valid if the live function uses a different historical
    -- wrapper around this same guard.
    v_updated := replace(v_updated,
      $old$raise exception 'Maximum limit of % provider capabilities reached.', v_limit using errcode = 'P0206';$old$,
      $new$null;$new$);
    v_updated := replace(v_updated,
      $old$if v_count + cardinality(v_services) > v_limit
     and v_count + cardinality(v_services) >
       v_count + (
         select count(*)
         from public.provider_capabilities pc
         join public.need_capabilities nc on nc.slug = pc.capability_slug
         where pc.user_id = v_user
           and nc.category_slug = p_category_slug
           and nc.capability_type = 'service'
           and (pc.identity_type = 'company' or pc.identity_type is null)
       ) then
  raise exception 'Maximum limit of % provider capabilities reached.', v_limit using errcode = 'P0206';
end if;$old$,
      $new$-- Company and organisation capability registration has no count limit.$new$);
    v_updated := replace(v_updated,
      $old$select coalesce(nullif(setting_value, '')::integer, 30) into v_limit
    from public.system_settings
    where setting_key = 'max_provider_capabilities'
      and (country = v_country or country is null)
    order by (country = v_country) desc nulls last limit 1;
  v_limit := coalesce(v_limit, 30);
  select count(*) into v_count
    from public.provider_capabilities pc
    join public.need_capabilities nc on nc.slug = pc.capability_slug
    where pc.user_id = v_user
      and (nc.category_slug <> p_category_slug or nc.capability_type = 'work');$old$,
      $new$-- No global capability count is calculated during registration.$new$);
    v_updated := regexp_replace(v_updated,
      $rx$select coalesce\(nullif\(setting_value, ''\)::integer, 30\) into v_limit[^;]*;[[:space:]]*v_limit := coalesce\(v_limit, 30\);[[:space:]]*select count\(\*\) into v_count[^;]*;$rx$,
      '-- No global capability count is calculated during registration.', 'i');
    v_updated := regexp_replace(v_updated,
      $rx$raise exception 'Maximum limit of % provider capabilities reached\.'[^;]*;$rx$,
      'null;', 'i');
    if position('max_provider_capabilities' in v_updated) > 0
       or position('Maximum limit of % provider capabilities reached.' in v_updated) > 0 then
      raise exception 'Company capability count guard remains after migration.';
    end if;
    execute v_updated;
  end if;
end
$migration$;

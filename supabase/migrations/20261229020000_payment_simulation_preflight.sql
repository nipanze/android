begin;

create or replace function public.is_category_payment_simulation_enabled()
returns boolean
language plpgsql stable security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is null then
    raise exception 'Authentication is required.' using errcode = '42501';
  end if;
  return current_setting('app.payment_simulation_enabled', true) = 'true';
end;
$$;
revoke all on function public.is_category_payment_simulation_enabled()
  from public, anon;
grant execute on function public.is_category_payment_simulation_enabled()
  to authenticated;

commit;

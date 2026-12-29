-- Local payment simulation is disabled unless the database administrator opts
-- this database in with: ALTER DATABASE postgres SET app.payment_simulation_enabled = 'true';
-- Keep that setting only in the local Supabase database. It is deliberately
-- absent from migrations so deployed databases remain closed by default.
begin;

create or replace function public.simulate_category_activation_payment(
  p_tx_ref text,
  p_outcome text
) returns jsonb
language plpgsql security definer
set search_path = public, private, pg_temp
as $$
declare
  v_payment public.category_activation_payments%rowtype;
  v_registration public.provider_category_registrations%rowtype;
  v_status text;
  v_activated boolean := false;
begin
  if current_setting('app.payment_simulation_enabled', true) is distinct from 'true' then
    raise exception 'Payment simulation is disabled for this database.' using errcode = '42501';
  end if;
  if auth.uid() is null then
    raise exception 'Authentication is required.' using errcode = '42501';
  end if;
  if p_outcome not in ('successful', 'failed', 'cancelled', 'pending') then
    raise exception 'Unsupported simulation outcome.' using errcode = '22023';
  end if;

  select * into v_payment
  from public.category_activation_payments
  where provider_tx_ref = p_tx_ref and user_id = auth.uid()
  for update;
  if not found or v_payment.registration_id is null then
    raise exception 'Category activation payment not found.' using errcode = 'P0002';
  end if;
  select * into v_registration
  from public.provider_category_registrations
  where id = v_payment.registration_id and user_id = auth.uid()
  for update;
  if not found or v_registration.verification_status <> 'approved' then
    raise exception 'The provider registration is not eligible for activation.' using errcode = '42501';
  end if;

  v_status := case p_outcome
    when 'successful' then 'successful'
    when 'failed' then 'failed'
    when 'cancelled' then 'cancelled'
    else 'pending'
  end;
  update public.category_activation_payments
  set status = v_status,
      provider_tx_id = case when p_outcome = 'successful' then coalesce(provider_tx_id, 'DEMO-' || p_tx_ref) else provider_tx_id end,
      webhook_verified_at = case when p_outcome = 'successful' then now() else null end,
      updated_at = now()
  where id = v_payment.id;
  update public.transactions
  set provider = 'simulation', status = v_status,
      provider_tx_id = case when p_outcome = 'successful' then coalesce(provider_tx_id, 'DEMO-' || p_tx_ref) else provider_tx_id end,
      webhook_verified_at = case when p_outcome = 'successful' then now() else null end,
      updated_at = now()
  where provider_tx_ref = p_tx_ref and user_id = auth.uid();

  if p_outcome = 'successful' then
    update public.provider_category_registrations
    set activation_status = 'payment_confirmed', status = 'payment_confirmed',
        payment_confirmed_at = now(), updated_at = now()
    where id = v_registration.id;
    select private.activate_provider_category_registration_if_ready(v_registration.id)
      into v_activated;
  elsif v_registration.activation_status <> 'active' then
    update public.provider_category_registrations
    set activation_status = case when p_outcome = 'pending' then 'payment_pending' else 'not_purchased' end,
        status = case when p_outcome = 'pending' then 'payment_pending' else 'verification_approved' end,
        updated_at = now()
    where id = v_registration.id;
  end if;

  return jsonb_build_object(
    'status', v_status,
    'verified', p_outcome = 'successful',
    'activated', coalesce(v_activated, false),
    'provider_tx_ref', p_tx_ref
  );
end;
$$;
revoke all on function public.simulate_category_activation_payment(text, text)
  from public, anon;
grant execute on function public.simulate_category_activation_payment(text, text)
  to authenticated;

commit;

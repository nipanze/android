begin;

alter table public.category_activation_payments
  add column if not exists provider_status text;

alter table public.provider_plan_payments
  add column if not exists provider_status text;

alter table public.transactions
  add column if not exists provider_status text;

alter table public.transactions
  alter column provider set default 'pesajet';

create or replace function public.set_pesajet_transaction_provider()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  if new.provider <> 'simulation' then
    new.provider := 'pesajet';
  end if;
  return new;
end;
$$;

drop trigger if exists transactions_set_pesajet_provider
  on public.transactions;
create trigger transactions_set_pesajet_provider
  before insert on public.transactions
  for each row execute function public.set_pesajet_transaction_provider();

create or replace function public.mark_provider_plan_payment_closed(
  p_tx_ref text,
  p_status text,
  p_provider_tx_id text default null
) returns jsonb
language plpgsql security definer
set search_path = public, pg_temp
as $$
declare
  v_payment public.provider_plan_payments%rowtype;
begin
  if coalesce(current_setting('request.jwt.claim.role', true), '') <> 'service_role' then
    raise exception 'Only a verified payment callback may update payment status.'
      using errcode = '42501';
  end if;
  if p_status not in ('failed', 'cancelled', 'reversed') then
    raise exception 'Only failed, cancelled, or reversed statuses may be recorded here.'
      using errcode = '22023';
  end if;

  select * into v_payment
  from public.provider_plan_payments
  where provider_tx_ref = p_tx_ref
  for update;
  if not found then
    raise exception 'Payment record not found.' using errcode = 'P0002';
  end if;
  if v_payment.status = 'successful' then
    raise exception 'A successful Provider Plan payment cannot be closed.'
      using errcode = 'P0001';
  end if;
  if v_payment.status in ('failed', 'cancelled', 'reversed') then
    if v_payment.status = p_status then
      return jsonb_build_object(
        'status', v_payment.status,
        'provider_tx_ref', p_tx_ref
      );
    end if;
    raise exception 'The Provider Plan payment is already closed.'
      using errcode = 'P0001';
  end if;

  update public.provider_plan_payments
  set status = p_status,
      provider_tx_id = coalesce(p_provider_tx_id, provider_tx_id),
      updated_at = now()
  where id = v_payment.id;

  update public.transactions
  set status = case when p_status = 'cancelled' then 'failed' else p_status end,
      provider_tx_id = coalesce(p_provider_tx_id, provider_tx_id),
      updated_at = now()
  where provider_tx_ref = p_tx_ref;

  return jsonb_build_object(
    'status', p_status,
    'provider_tx_ref', p_tx_ref
  );
end;
$$;
revoke all on function public.mark_provider_plan_payment_closed(text, text, text)
  from public, anon, authenticated;
grant execute on function public.mark_provider_plan_payment_closed(text, text, text)
  to service_role;

notify pgrst, 'reload schema';
commit;

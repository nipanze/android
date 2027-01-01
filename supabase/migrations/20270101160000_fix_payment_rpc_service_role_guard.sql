-- Fix deprecated request.jwt.claim.role guard in PesaJet payment RPCs.
-- On current Supabase PostgREST, request.jwt.claim.role is unset; auth.role()
-- reads the role from request.jwt.claims::jsonb->>'role'.
-- Keeps all revoke/grant rules strictly service_role-only.
-- Do NOT edit historical migrations; apply only after explicit approval.

begin;

create or replace function public.confirm_category_activation_payment(
  p_tx_ref text,
  p_provider_tx_id text
) returns jsonb
language plpgsql security definer
set search_path = public, private, pg_temp
as $$
declare
  v_payment public.category_activation_payments%rowtype;
  v_registration public.provider_category_registrations%rowtype;
  v_activated boolean;
begin
  if coalesce(
       auth.role(),
       nullif(current_setting('request.jwt.claim.role', true), ''),
       ''
     ) <> 'service_role' then
    raise exception 'Only a server-verified payment may confirm category activation.'
      using errcode = '42501';
  end if;
  if coalesce(p_tx_ref, '') = '' or coalesce(p_provider_tx_id, '') = '' then
    raise exception 'Payment references are required.' using errcode = '22023';
  end if;

  select * into v_payment
  from public.category_activation_payments
  where provider_tx_ref = p_tx_ref
  for update;
  if not found then
    raise exception 'Category activation payment was not found.' using errcode = 'P0002';
  end if;
  if v_payment.provider_tx_id is not null
     and v_payment.provider_tx_id <> p_provider_tx_id then
    raise exception 'A different provider transaction is already linked to this payment.'
      using errcode = 'P0001';
  end if;
  if v_payment.status in ('failed', 'cancelled', 'reversed') then
    raise exception 'This payment cannot activate a category.' using errcode = 'P0001';
  end if;
  if v_payment.registration_id is null then
    raise exception 'This payment is not linked to a category registration.'
      using errcode = 'P0001';
  end if;

  if v_payment.status = 'successful' then
    v_activated :=
      private.activate_provider_category_registration_if_ready(v_payment.registration_id);
    select * into v_registration
    from public.provider_category_registrations
    where id = v_payment.registration_id;
    return jsonb_build_object(
      'status', 'already_confirmed',
      'category_slug', v_payment.category_slug,
      'verification_status', v_registration.verification_status,
      'activation_status', case when v_activated then 'active' else v_registration.activation_status end
    );
  end if;

  update public.category_activation_payments
  set status = 'successful',
      provider_tx_id = coalesce(provider_tx_id, p_provider_tx_id),
      webhook_verified_at = coalesce(webhook_verified_at, now()),
      updated_at = now()
  where id = v_payment.id;

  update public.transactions
  set status = 'successful',
      provider = case when provider = 'simulation' then provider else 'pesajet' end,
      provider_tx_id = coalesce(provider_tx_id, p_provider_tx_id),
      webhook_verified_at = coalesce(webhook_verified_at, now()),
      updated_at = now()
  where provider_tx_ref = p_tx_ref;

  update public.provider_category_registrations
  set activation_status = case
        when activation_status = 'active' then 'active'
        else 'payment_confirmed'
      end,
      status = case
        when activation_status = 'active' then 'activation_active'
        else 'payment_confirmed'
      end,
      payment_confirmed_at = coalesce(payment_confirmed_at, now()),
      updated_at = now()
  where id = v_payment.registration_id
  returning * into v_registration;

  v_activated :=
    private.activate_provider_category_registration_if_ready(v_registration.id);

  return jsonb_build_object(
    'status', case when v_activated then 'confirmed' else 'payment_confirmed' end,
    'category_slug', v_payment.category_slug,
    'verification_status', v_registration.verification_status,
    'activation_status', case when v_activated then 'active' else 'payment_confirmed' end
  );
end;
$$;

revoke all on function public.confirm_category_activation_payment(text, text)
  from public, anon, authenticated;
grant execute on function public.confirm_category_activation_payment(text, text)
  to service_role;

create or replace function public.confirm_provider_plan_payment(
  p_tx_ref text,
  p_provider_tx_id text
) returns jsonb
language plpgsql security definer
set search_path = public, private, pg_temp
as $$
declare
  v_payment public.provider_plan_payments%rowtype;
  v_subscription public.subscriptions%rowtype;
  v_free_or_legacy public.subscriptions%rowtype;
  v_days integer;
  v_start timestamptz;
  v_expires timestamptz;
  v_renewal boolean := false;
  v_history jsonb;
  v_event jsonb;
begin
  if coalesce(
       auth.role(),
       nullif(current_setting('request.jwt.claim.role', true), ''),
       ''
     ) <> 'service_role' then
    raise exception 'Only a verified payment callback may confirm Provider Plan payment.'
      using errcode = '42501';
  end if;
  if coalesce(p_tx_ref, '') = '' or coalesce(p_provider_tx_id, '') = '' then
    raise exception 'Payment references are required.'
      using errcode = '22023';
  end if;

  select * into v_payment
  from public.provider_plan_payments
  where provider_tx_ref = p_tx_ref
  for update;
  if not found then
    raise exception 'Payment record not found.'
      using errcode = 'P0002';
  end if;
  if v_payment.provider_tx_id is not null
     and v_payment.provider_tx_id <> p_provider_tx_id then
    raise exception 'A different provider transaction is already linked to this payment.'
      using errcode = 'P0001';
  end if;
  if v_payment.status = 'successful' then
    return jsonb_build_object(
      'status', 'already_confirmed',
      'duration_type', v_payment.duration_type
    );
  end if;
  if v_payment.status in ('failed', 'cancelled', 'reversed') then
    raise exception 'Cannot confirm a failed, cancelled, or reversed payment.'
      using errcode = 'P0001';
  end if;

  perform pg_advisory_xact_lock(
    hashtextextended(v_payment.user_id::text, 846205)
  );
  v_start := clock_timestamp();
  v_days := v_payment.duration_days;

  update public.pro_memberships
  set status = 'cancelled',
      updated_at = now()
  where user_id = v_payment.user_id
    and status = 'active';

  select * into v_subscription
  from public.subscriptions
  where user_id = v_payment.user_id
    and status = 'active'
    and plan = 'provider'
  order by expires_at desc nulls last
  for update;

  if found then
    if v_subscription.expires_at is not null
       and v_subscription.expires_at > v_start then
      v_renewal := true;
      v_start := v_subscription.started_at;
      v_expires := v_subscription.expires_at + make_interval(days => v_days);
    else
      v_expires := v_start + make_interval(days => v_days);
    end if;
  else
    select * into v_free_or_legacy
    from public.subscriptions
    where user_id = v_payment.user_id
      and status = 'active'
    order by created_at desc
    limit 1
    for update;

    if found and v_free_or_legacy.plan = 'pro' then
      insert into public.pro_memberships (
        user_id, status, started_at, expires_at, payment_tx_ref
      ) values (
        v_free_or_legacy.user_id,
        'active',
        v_free_or_legacy.started_at,
        v_free_or_legacy.expires_at,
        v_free_or_legacy.payment_tx_ref
      )
      on conflict (user_id) do update
      set status = 'active',
          started_at = coalesce(
            public.pro_memberships.started_at, excluded.started_at
          ),
          expires_at = case
            when public.pro_memberships.expires_at is null then excluded.expires_at
            when excluded.expires_at is null then public.pro_memberships.expires_at
            else greatest(public.pro_memberships.expires_at, excluded.expires_at)
          end,
          payment_tx_ref = coalesce(
            excluded.payment_tx_ref, public.pro_memberships.payment_tx_ref
          ),
          updated_at = now();

      update public.subscriptions
      set status = 'expired',
          updated_at = now()
      where id = v_free_or_legacy.id;
    elsif found then
      v_subscription := v_free_or_legacy;
    end if;
    v_expires := v_start + make_interval(days => v_days);
  end if;

  v_event := jsonb_build_object(
    'event', case when v_renewal then 'renewal' else 'purchase' end,
    'duration_type', v_payment.duration_type,
    'duration_days', v_days,
    'payment_tx_ref', p_tx_ref,
    'payment_tx_id', p_provider_tx_id,
    'started_at', v_start,
    'expires_at', v_expires,
    'recorded_at', now()
  );

  if v_subscription.id is not null then
    v_history := coalesce(v_subscription.renewal_history, '[]'::jsonb);
    update public.subscriptions
    set plan = 'provider',
        status = 'active',
        duration_type = v_payment.duration_type,
        started_at = v_start,
        expires_at = v_expires,
        amount_minor_units = v_payment.amount_minor_units,
        payment_tx_ref = p_tx_ref,
        renewal_history = v_history || v_event,
        updated_at = now()
    where id = v_subscription.id
    returning * into v_subscription;
  else
    insert into public.subscriptions (
      user_id, plan, status, duration_type, started_at, expires_at,
      amount_minor_units, payment_tx_ref, renewal_history
    ) values (
      v_payment.user_id, 'provider', 'active', v_payment.duration_type,
      v_start, v_expires, v_payment.amount_minor_units, p_tx_ref,
      jsonb_build_array(v_event)
    )
    returning * into v_subscription;
  end if;

  update public.provider_plan_payments
  set status = 'successful',
      provider_tx_id = coalesce(provider_tx_id, p_provider_tx_id),
      subscription_id = v_subscription.id,
      webhook_verified_at = coalesce(webhook_verified_at, now()),
      updated_at = now()
  where id = v_payment.id;

  update public.transactions
  set status = 'successful',
      provider = case when provider = 'simulation' then provider else 'pesajet' end,
      provider_tx_id = coalesce(provider_tx_id, p_provider_tx_id),
      related_subscription_id = v_subscription.id,
      webhook_verified_at = coalesce(webhook_verified_at, now()),
      updated_at = now()
  where provider_tx_ref = p_tx_ref;

  return jsonb_build_object(
    'status', 'confirmed',
    'started_at', v_start,
    'expires_at', v_expires,
    'duration_type', v_payment.duration_type,
    'duration_days', v_days
  );
end;
$$;

revoke all on function public.confirm_provider_plan_payment(text, text)
  from public, anon, authenticated;
grant execute on function public.confirm_provider_plan_payment(text, text)
  to service_role;

create or replace function public.mark_category_activation_payment_closed(
  p_tx_ref text,
  p_status text,
  p_provider_tx_id text default null
) returns jsonb
language plpgsql security definer
set search_path = public, private, pg_temp
as $$
declare
  v_payment public.category_activation_payments%rowtype;
begin
  if coalesce(
       auth.role(),
       nullif(current_setting('request.jwt.claim.role', true), ''),
       ''
     ) <> 'service_role' then
    raise exception 'Only a verified payment callback may update payment status.'
      using errcode = '42501';
  end if;
  if p_status not in ('failed', 'cancelled', 'reversed') then
    raise exception 'Invalid closed payment status.' using errcode = '22023';
  end if;
  select * into v_payment
  from public.category_activation_payments
  where provider_tx_ref = p_tx_ref
  for update;
  if not found then
    raise exception 'Category activation payment was not found.' using errcode = 'P0002';
  end if;
  if v_payment.status = 'successful' then
    raise exception 'A successful payment cannot be closed.' using errcode = 'P0001';
  end if;

  update public.category_activation_payments
  set status = p_status,
      provider_tx_id = coalesce(p_provider_tx_id, provider_tx_id),
      updated_at = now()
  where id = v_payment.id;
  update public.transactions
  set status = case when p_status = 'cancelled' then 'failed' else p_status end,
      provider_tx_id = coalesce(p_provider_tx_id, provider_tx_id),
      updated_at = now()
  where provider_tx_ref = p_tx_ref;
  update public.provider_category_registrations
  set status = case
        when verification_status = 'approved' then 'verification_approved'
        when verification_status = 'pending' then 'verification_pending'
        when verification_status = 'rejected' then 'verification_rejected'
        when verification_status = 'changes_required' then 'verification_changes_required'
        else status
      end,
      activation_status = 'not_purchased',
      updated_at = now()
  where id = v_payment.registration_id
    and activation_status = 'payment_pending';
  return jsonb_build_object('status', p_status, 'provider_tx_ref', p_tx_ref);
end;
$$;

revoke all on function public.mark_category_activation_payment_closed(text, text, text)
  from public, anon, authenticated;
grant execute on function public.mark_category_activation_payment_closed(text, text, text)
  to service_role;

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
  if coalesce(
       auth.role(),
       nullif(current_setting('request.jwt.claim.role', true), ''),
       ''
     ) <> 'service_role' then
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

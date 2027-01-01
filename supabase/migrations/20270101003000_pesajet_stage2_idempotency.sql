-- Stage 2 PesaJet payment hardening:
-- - Record 'pesajet' directly instead of 'flutterwave' in payment creation RPCs.
-- - Enforce SQL-level idempotency and provider_tx_id conflict checks on confirm RPCs.
-- - Add partial unique indexes on provider_tx_id only when existing data has no duplicates.
-- Safe to run on nipanze-staging (gxzzeceszdvinzicfsuh). Never run on production without approval.

begin;

create or replace function public.create_category_activation_payment(
  p_category_slug text,
  p_identity_type text,
  p_tx_ref text
) returns jsonb
language plpgsql security definer
set search_path = public, private, pg_temp
as $$
declare
  v_user uuid := auth.uid();
  v_profile public.profiles%rowtype;
  v_registration public.provider_category_registrations%rowtype;
  v_payment public.category_activation_payments%rowtype;
  v_pricing record;
  v_existing_reset_at timestamptz;
begin
  if v_user is null then
    raise exception 'Authentication is required.' using errcode = '42501';
  end if;
  if p_category_slug is null or p_category_slug = ''
     or p_identity_type not in ('individual', 'company')
     or coalesce(p_tx_ref, '') = '' then
    raise exception 'A valid provider identity and payment reference are required.'
      using errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(
    v_user::text || ':' || p_category_slug, 846201
  ));

  select * into v_registration
  from public.provider_category_registrations
  where user_id = v_user
    and category_slug = p_category_slug
    and identity_type = p_identity_type
  for update;

  if exists (
    select 1 from public.provider_category_activations activation
    where activation.user_id = v_user
      and activation.category_slug = p_category_slug
      and activation.activation_status = 'active'
  ) then
    if found and v_registration.verification_status = 'approved'
       and v_registration.activation_status not in ('active', 'suspended') then
      perform private.activate_provider_category_registration_if_ready(v_registration.id);
    end if;
    return jsonb_build_object(
      'status', 'already_activated', 'charged', false,
      'category_slug', p_category_slug
    );
  end if;

  if v_registration.id is null or v_registration.status = 'draft'
     or v_registration.verification_status <> 'approved' then
    raise exception 'Your verification must be approved before paying to activate this category.'
      using errcode = 'P0215';
  end if;

  select * into v_profile
  from public.profiles
  where id = v_user;
  if not found then
    raise exception 'Your profile is required before paying to activate this category.'
      using errcode = 'P0215';
  end if;

  select * into v_pricing
  from private.resolve_marketplace_activation_price(
    p_category_slug,
    coalesce(v_profile.country, 'UG')
  );
  if not found or not v_pricing.active
     or v_pricing.activation_amount_minor_units is null
     or v_pricing.activation_amount_minor_units <= 0 then
    raise exception 'Category activation pricing is not configured for your selected market.'
      using errcode = 'P0215';
  end if;

  select max(activation.reset_at) into v_existing_reset_at
  from public.provider_category_activations activation
  where activation.user_id = v_user
    and activation.category_slug = p_category_slug;

  select * into v_payment
  from public.category_activation_payments payment
  where payment.user_id = v_user
    and payment.category_slug = p_category_slug
    and payment.status in ('pending', 'successful')
    and (
      v_existing_reset_at is null
      or coalesce(payment.webhook_verified_at, payment.updated_at, payment.created_at)
         > v_existing_reset_at
    )
  order by payment.created_at desc
  limit 1
  for update;
  if found then
    if v_payment.status = 'successful' then
      perform private.activate_provider_category_registration_if_ready(v_registration.id);
      return jsonb_build_object(
        'status', 'payment_confirmed',
        'charged', false,
        'provider_tx_ref', v_payment.provider_tx_ref,
        'amount_minor_units', v_payment.amount_minor_units,
        'currency_code', v_payment.currency_code,
        'currency_symbol', v_payment.currency_symbol,
        'country_code', v_payment.country_code
      );
    end if;
    update public.provider_category_registrations
    set status = 'payment_pending',
        activation_status = 'payment_pending',
        updated_at = now()
    where id = v_registration.id
      and activation_status not in ('active', 'suspended');
    return jsonb_build_object(
      'status', 'pending',
      'provider_tx_ref', v_payment.provider_tx_ref,
      'amount_minor_units', v_payment.amount_minor_units,
      'currency_code', v_payment.currency_code,
      'currency_symbol', v_payment.currency_symbol,
      'country_code', v_payment.country_code
    );
  end if;

  perform pg_advisory_xact_lock(hashtextextended('payment-reference:' || p_tx_ref, 846201));
  if exists (
    select 1 from public.category_activation_payments
    where provider_tx_ref = p_tx_ref
  ) or exists (
    select 1 from public.provider_plan_payments
    where provider_tx_ref = p_tx_ref
  ) or exists (
    select 1 from public.transactions
    where provider_tx_ref = p_tx_ref
  ) then
    raise exception 'This payment reference is already in use.' using errcode = 'P0001';
  end if;

  insert into public.category_activation_payments (
    user_id, category_slug, identity_type, tier, amount_minor_units,
    currency_code, provider_tx_ref, registration_id, country_code, currency_symbol
  ) values (
    v_user, p_category_slug, p_identity_type, v_pricing.tier_code,
    v_pricing.activation_amount_minor_units, v_pricing.currency_code,
    p_tx_ref, v_registration.id, v_pricing.country_code, v_pricing.currency_symbol
  ) returning * into v_payment;

  insert into public.transactions (
    user_id, type, amount, currency_code, country, provider,
    provider_tx_ref, status, currency_symbol
  ) values (
    v_user, 'category_activation', v_pricing.activation_amount_minor_units,
    v_pricing.currency_code, v_pricing.country_code,
    'pesajet', p_tx_ref, 'pending', v_pricing.currency_symbol
  );

  update public.provider_category_registrations
  set status = 'payment_pending',
      activation_status = 'payment_pending',
      updated_at = now()
  where id = v_registration.id;

  return jsonb_build_object(
    'status', 'pending',
    'provider_tx_ref', v_payment.provider_tx_ref,
    'amount_minor_units', v_payment.amount_minor_units,
    'currency_code', v_payment.currency_code,
    'currency_symbol', v_payment.currency_symbol,
    'country_code', v_payment.country_code,
    'tier', v_payment.tier
  );
end;
$$;

revoke all on function public.create_category_activation_payment(text, text, text)
  from public, anon;
grant execute on function public.create_category_activation_payment(text, text, text)
  to authenticated;

create or replace function public.create_provider_plan_payment(
  p_duration_type text,
  p_tx_ref text
) returns jsonb
language plpgsql security definer
set search_path = public, pg_temp
as $$
declare
  v_user uuid := auth.uid();
  v_profile public.profiles%rowtype;
  v_option public.provider_plan_options%rowtype;
  v_payment public.provider_plan_payments%rowtype;
begin
  if v_user is null then
    raise exception 'Authentication is required.'
      using errcode = '42501';
  end if;
  if p_duration_type not in ('daily', 'weekly', 'monthly') then
    raise exception 'Invalid Provider Plan duration.'
      using errcode = '22023';
  end if;
  if coalesce(p_tx_ref, '') = '' then
    raise exception 'A payment transaction reference is required.'
      using errcode = '22023';
  end if;

  select * into v_profile
  from public.profiles
  where id = v_user;

  select * into v_option
  from public.provider_plan_options
  where country_code = coalesce(v_profile.country, 'UG')
    and duration_type = p_duration_type
    and enabled
  for update;
  if not found then
    raise exception 'This Provider Plan duration is not available.'
      using errcode = 'P0215';
  end if;
  if v_option.price_minor_units <= 0 then
    raise exception 'This Provider Plan duration has no valid configured price.'
      using errcode = 'P0215';
  end if;

  perform pg_advisory_xact_lock(hashtextextended('payment-reference:' || p_tx_ref, 846201));

  select * into v_payment
  from public.provider_plan_payments
  where provider_tx_ref = p_tx_ref
  for update;

  if found then
    if v_payment.user_id <> v_user
       or v_payment.duration_type <> p_duration_type
       or v_payment.amount_minor_units <> v_option.price_minor_units
       or v_payment.currency_code <> v_option.currency_code then
      raise exception 'This payment transaction reference is already associated with another payment.'
        using errcode = 'P0001';
    end if;
    if v_payment.status = 'successful' then
      return jsonb_build_object(
        'status', 'already_confirmed',
        'provider_tx_ref', v_payment.provider_tx_ref,
        'amount_minor_units', v_payment.amount_minor_units,
        'currency_code', v_payment.currency_code,
        'duration_type', v_payment.duration_type,
        'duration_days', v_payment.duration_days
      );
    end if;
    if v_payment.status in ('failed', 'cancelled', 'reversed') then
      raise exception 'This payment transaction has already been closed.'
        using errcode = 'P0001';
    end if;

    update public.provider_plan_payments
    set updated_at = now()
    where id = v_payment.id;

    return jsonb_build_object(
      'status', 'pending',
      'provider_tx_ref', v_payment.provider_tx_ref,
      'amount_minor_units', v_payment.amount_minor_units,
      'currency_code', v_payment.currency_code,
      'duration_type', v_payment.duration_type,
      'duration_days', v_payment.duration_days
    );
  end if;

  if exists (
    select 1 from public.category_activation_payments
    where provider_tx_ref = p_tx_ref
  ) or exists (
    select 1 from public.transactions
    where provider_tx_ref = p_tx_ref
  ) then
    raise exception 'This payment reference is already in use.' using errcode = 'P0001';
  end if;

  insert into public.provider_plan_payments (
    user_id, duration_type, duration_days, amount_minor_units,
    currency_code, provider_tx_ref
  ) values (
    v_user, p_duration_type, v_option.duration_days,
    v_option.price_minor_units, v_option.currency_code, p_tx_ref
  )
  returning * into v_payment;

  insert into public.transactions (
    user_id, type, amount, currency_code, country, provider,
    provider_tx_ref, status
  ) values (
    v_user, 'provider_plan', v_option.price_minor_units,
    v_option.currency_code, v_profile.country, 'pesajet',
    p_tx_ref, 'pending'
  )
  on conflict (provider_tx_ref) do nothing;

  return jsonb_build_object(
    'status', 'pending',
    'provider_tx_ref', v_payment.provider_tx_ref,
    'amount_minor_units', v_payment.amount_minor_units,
    'currency_code', v_payment.currency_code,
    'duration_type', v_payment.duration_type,
    'duration_days', v_payment.duration_days
  );
end;
$$;

revoke all on function public.create_provider_plan_payment(text, text)
  from public, anon;
grant execute on function public.create_provider_plan_payment(text, text)
  to authenticated;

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
  if coalesce(current_setting('request.jwt.claim.role', true), '') <> 'service_role' then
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
  if coalesce(current_setting('request.jwt.claim.role', true), '') <> 'service_role' then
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

-- Safe partial unique indexes on provider_tx_id (only created if existing data has no duplicates).
do $$
begin
  if exists (
    select 1
    from public.category_activation_payments
    where provider_tx_id is not null
    group by provider_tx_id
    having count(*) > 1
  ) then
    raise notice 'Skipped idx_category_activation_payments_provider_tx_id_unique: duplicate provider_tx_id rows exist.';
  else
    execute 'create unique index if not exists idx_category_activation_payments_provider_tx_id_unique
      on public.category_activation_payments(provider_tx_id)
      where provider_tx_id is not null';
  end if;

  if exists (
    select 1
    from public.provider_plan_payments
    where provider_tx_id is not null
    group by provider_tx_id
    having count(*) > 1
  ) then
    raise notice 'Skipped idx_provider_plan_payments_provider_tx_id_unique: duplicate provider_tx_id rows exist.';
  else
    execute 'create unique index if not exists idx_provider_plan_payments_provider_tx_id_unique
      on public.provider_plan_payments(provider_tx_id)
      where provider_tx_id is not null';
  end if;

  if exists (
    select 1
    from public.transactions
    where provider_tx_id is not null
    group by provider_tx_id
    having count(*) > 1
  ) then
    raise notice 'Skipped idx_transactions_provider_tx_id_unique: duplicate provider_tx_id rows exist.';
  else
    execute 'create unique index if not exists idx_transactions_provider_tx_id_unique
      on public.transactions(provider_tx_id)
      where provider_tx_id is not null';
  end if;
end;
$$;

notify pgrst, 'reload schema';
commit;

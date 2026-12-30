import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
const supabaseServiceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
const nipanzeEnvironment = Deno.env.get('NIPANZE_ENV') ?? '';
const pesajetMode = Deno.env.get('PESAJET_MODE') ?? '';

type PeSajetConfig = {
  mode: 'test' | 'live';
  baseUrl: string;
  apiKey: string;
  webhookSecret: string;
};

type ActivationPayment = {
  user_id: string;
  category_slug: string;
  identity_type: string;
  amount_minor_units: number;
  currency_code: string;
  provider_tx_ref: string;
  status: string;
  registration_id: string;
};

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function constantTimeEquals(a: string, b: string): boolean {
  const left = new TextEncoder().encode(a);
  const right = new TextEncoder().encode(b);
  if (left.length !== right.length) return false;
  let difference = 0;
  for (let index = 0; index < left.length; index++) {
    difference |= left[index] ^ right[index];
  }
  return difference === 0;
}

async function verifyHmacSha256(
  rawBody: string,
  signature: string,
  secret: string,
): Promise<boolean> {
  const encoder = new TextEncoder();
  const key = await crypto.subtle.importKey(
    'raw',
    encoder.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const mac = await crypto.subtle.sign('HMAC', key, encoder.encode(rawBody));
  const computedHex = Array.from(new Uint8Array(mac))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
  const normalized = signature.replace(/^sha256=/i, '').trim().toLowerCase();
  return constantTimeEquals(computedHex, normalized);
}

function currencyExponent(currency: string): number {
  return new Set([
    'BIF',
    'CLP',
    'DJF',
    'GNF',
    'ISK',
    'JPY',
    'KMF',
    'KRW',
    'PYG',
    'RWF',
    'UGX',
    'VND',
    'VUV',
    'XAF',
    'XOF',
    'XPF',
  ]).has(currency.toUpperCase())
    ? 0
    : 2;
}

function toMajorAmount(minorUnits: number, currency: string): number {
  return minorUnits / 10 ** currencyExponent(currency);
}

function getPeSajetConfig(): PeSajetConfig {
  if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceRoleKey) {
    throw new Error('Payment checkout is not configured on the server.');
  }
  if (!['development', 'staging', 'production'].includes(nipanzeEnvironment)) {
    throw new Error('Set NIPANZE_ENV to development, staging, or production.');
  }
  if (
    (nipanzeEnvironment === 'production' && pesajetMode !== 'live') ||
    (nipanzeEnvironment !== 'production' && pesajetMode !== 'test')
  ) {
    throw new Error('PeSajet mode does not match the Nipanze environment.');
  }

  const isTest = pesajetMode === 'test';
  if (isTest && nipanzeEnvironment === 'production') {
    throw new Error('Test payments are not permitted in production.');
  }

  const baseUrl = (
    Deno.env.get('PESAJET_BASE_URL') ?? 'https://pay.pesajet.com'
  ).replace(/\/+$/, '');
  const config: PeSajetConfig = isTest
    ? {
        mode: 'test',
        baseUrl,
        apiKey: Deno.env.get('PESAJET_TEST_API_KEY') ?? '',
        webhookSecret: Deno.env.get('PESAJET_TEST_WEBHOOK_SECRET') ?? '',
      }
    : {
        mode: 'live',
        baseUrl,
        apiKey: Deno.env.get('PESAJET_LIVE_API_KEY') ?? '',
        webhookSecret: Deno.env.get('PESAJET_LIVE_WEBHOOK_SECRET') ?? '',
      };

  if (!config.apiKey || !config.webhookSecret) {
    throw new Error(`PeSajet ${config.mode} checkout is not fully configured.`);
  }

  const parsedBase = new URL(config.baseUrl);
  if (
    parsedBase.protocol !== 'https:' &&
    !(
      nipanzeEnvironment !== 'production' &&
      parsedBase.protocol === 'http:' &&
      ['localhost', '127.0.0.1'].includes(parsedBase.hostname)
    )
  ) {
    throw new Error('PeSajet base URL must use HTTPS.');
  }

  if (isTest) {
    const allowedSupabaseUrl =
      Deno.env.get('PESAJET_TEST_ALLOWED_SUPABASE_URL') ?? '';
    if (
      !allowedSupabaseUrl ||
      new URL(allowedSupabaseUrl).origin !== new URL(supabaseUrl).origin
    ) {
      throw new Error(
        'PeSajet test mode is not enabled for this Supabase project.',
      );
    }
  }

  return config;
}

async function getAuthenticatedUser(req: Request) {
  const authorization = req.headers.get('authorization');
  if (!authorization?.startsWith('Bearer ')) {
    throw new Error('Authentication is required.');
  }
  const userClient = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const {
    data: { user },
    error,
  } = await userClient.auth.getUser();
  if (error || !user) throw new Error('Authentication is invalid.');
  return user;
}

function serviceClient() {
  return createClient(supabaseUrl, supabaseServiceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

async function getPayment(
  txRef: string,
  userId?: string,
): Promise<ActivationPayment> {
  const client = serviceClient();
  let query = client
    .from('category_activation_payments')
    .select(
      'user_id, category_slug, identity_type, amount_minor_units, currency_code, provider_tx_ref, status, registration_id',
    )
    .eq('provider_tx_ref', txRef);
  if (userId) query = query.eq('user_id', userId);
  const { data: payment, error } = await query.single();
  if (error || !payment) {
    throw new Error('Category activation payment not found.');
  }
  if (!payment.registration_id) {
    throw new Error('This payment is not linked to a submitted registration.');
  }
  return payment as ActivationPayment;
}

async function getEligibleRegistration(payment: ActivationPayment) {
  const { data, error } = await serviceClient()
    .from('provider_category_registrations')
    .select(
      'id, status, verification_status, activation_status, category_slug, identity_type, user_id',
    )
    .eq('id', payment.registration_id)
    .single();
  if (
    error ||
    !data ||
    data.status === 'draft' ||
    data.verification_status !== 'approved'
  ) {
    throw new Error('Submit or correct the registration before payment.');
  }
  if (
    data.user_id !== payment.user_id ||
    data.category_slug !== payment.category_slug ||
    data.identity_type !== payment.identity_type
  ) {
    throw new Error('The payment does not match its provider registration.');
  }
}

async function verifyPeSajetPayment(
  txRef: string,
  payment: ActivationPayment,
) {
  const { baseUrl, apiKey } = getPeSajetConfig();
  const response = await fetch(
    `${baseUrl}/v1/collections/${encodeURIComponent(txRef)}`,
    {
      headers: {
        Authorization: `Bearer ${apiKey}`,
        Accept: 'application/json',
      },
    },
  );
  if (!response.ok) {
    if (response.status === 404) {
      return { successful: false, status: 'pending', providerTxId: null };
    }
    throw new Error('Could not verify this payment right now.');
  }
  const result = await response.json();
  const data = result?.data ?? result;
  const reference = String(data?.reference ?? data?.tx_ref ?? '');
  const currency = String(data?.currency ?? payment.currency_code).toUpperCase();
  const verifiedAmount = Number(data?.amount);
  const rawStatus = String(data?.status ?? '').toLowerCase();
  const providerTxId = data?.id?.toString() ?? data?.transaction_id?.toString() ?? null;

  if (
    reference !== payment.provider_tx_ref ||
    currency !== payment.currency_code.toUpperCase() ||
    !Number.isFinite(verifiedAmount) ||
    Math.abs(
      verifiedAmount -
        toMajorAmount(payment.amount_minor_units, payment.currency_code),
    ) > 1e-8
  ) {
    throw new Error('The verified payment does not match the expected amount.');
  }

  if (rawStatus === 'successful' || rawStatus === 'succeeded' || rawStatus === 'completed') {
    if (!providerTxId) {
      throw new Error('Payment provider did not return a transaction identifier.');
    }
    return {
      successful: true,
      status: 'successful',
      providerTxId,
    };
  }

  if (rawStatus === 'failed' || rawStatus === 'cancelled' || rawStatus === 'canceled') {
    const normalizedStatus = rawStatus === 'failed' ? 'failed' : 'cancelled';
    const { error } = await serviceClient().rpc(
      'mark_category_activation_payment_closed',
      {
        p_tx_ref: payment.provider_tx_ref,
        p_status: normalizedStatus,
        p_provider_tx_id: providerTxId,
      },
    );
    if (error) throw new Error('Could not update the failed payment status.');
    return {
      successful: false,
      status: normalizedStatus,
      providerTxId,
    };
  }

  return {
    successful: false,
    status: 'pending',
    providerTxId,
  };
}

async function confirmPayment(txRef: string, userId?: string) {
  const payment = await getPayment(txRef, userId);
  if (payment.status === 'successful') {
    return { verified: true, status: 'already_confirmed' };
  }
  if (payment.status !== 'pending') {
    throw new Error('This payment is no longer pending.');
  }
  await getEligibleRegistration(payment);
  const verification = await verifyPeSajetPayment(txRef, payment);
  if (!verification.successful || !verification.providerTxId) {
    return { verified: false, status: verification.status };
  }
  const { data, error } = await serviceClient().rpc(
    'confirm_category_activation_payment',
    {
      p_tx_ref: payment.provider_tx_ref,
      p_provider_tx_id: verification.providerTxId,
    },
  );
  if (error) {
    throw new Error('Payment was verified but category activation failed.');
  }
  return {
    verified: true,
    status: data?.status ?? 'confirmed',
  };
}

async function initializeCheckout(
  txRef: string,
  userId: string,
  userEmail: string | undefined,
  requestedPhone?: string,
) {
  const { baseUrl, apiKey } = getPeSajetConfig();
  const payment = await getPayment(txRef, userId);
  await getEligibleRegistration(payment);
  if (payment.status !== 'pending') {
    throw new Error('This payment is no longer pending.');
  }
  const { data: profile, error: profileError } = await serviceClient()
    .from('profiles')
    .select('full_name, phone')
    .eq('id', userId)
    .single();
  if (profileError || !profile) {
    throw new Error('Could not load your payment details.');
  }
  const phoneNumber = (requestedPhone?.trim() || profile.phone?.trim() || '');
  if (!phoneNumber) {
    throw new Error('Please provide a mobile money phone number.');
  }

  const checkout = await fetch(`${baseUrl}/v1/collections`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${apiKey}`,
      'Content-Type': 'application/json',
      Accept: 'application/json',
    },
    body: JSON.stringify({
      reference: payment.provider_tx_ref,
      amount: toMajorAmount(payment.amount_minor_units, payment.currency_code),
      currency: payment.currency_code,
      phone_number: phoneNumber,
      customer_email: userEmail ?? undefined,
      customer_name: profile.full_name ?? undefined,
      description: `Nipanze category activation (${payment.category_slug})`,
      metadata: {
        product: 'category_activation',
        category_slug: payment.category_slug,
      },
    }),
  });
  const result = await checkout.json().catch(() => ({}));
  if (!checkout.ok) {
    throw new Error(
      result?.error?.toString() ??
        result?.message?.toString() ??
        'Could not start the mobile money payment.',
    );
  }
  const data = result?.data ?? result;
  const paymentLink = data?.payment_link ?? data?.checkout_url ?? null;
  return {
    status: 'success',
    provider: 'pesajet',
    reference: payment.provider_tx_ref,
    ...(paymentLink ? { payment_link: paymentLink } : {}),
  };
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed.' }, 405);
  }

  try {
    const signature =
      req.headers.get('x-pesajet-signature') ??
      req.headers.get('pesajet-signature');
    if (signature !== null) {
      const { webhookSecret } = getPeSajetConfig();
      const rawBody = await req.text();
      const valid = await verifyHmacSha256(rawBody, signature, webhookSecret);
      if (!valid) {
        return jsonResponse({ error: 'Invalid webhook signature.' }, 401);
      }
      const payload = JSON.parse(rawBody);
      const txRef = (
        payload?.data?.reference ??
        payload?.data?.tx_ref ??
        payload?.reference ??
        payload?.tx_ref
      )?.toString();
      if (!txRef) {
        return jsonResponse({ error: 'Missing payment reference.' }, 400);
      }
      const result = await confirmPayment(txRef);
      return jsonResponse({ received: true, ...result });
    }

    getPeSajetConfig();
    const user = await getAuthenticatedUser(req);
    const body = await req.json();
    if (body?.product !== 'category_activation') {
      return jsonResponse({ error: 'Unsupported payment product.' }, 400);
    }
    const txRef = body?.tx_ref?.toString();
    if (!txRef) {
      return jsonResponse({ error: 'Missing payment reference.' }, 400);
    }

    if (body.action === 'initialize') {
      const phoneNumber = body?.phone_number?.toString();
      return jsonResponse(
        await initializeCheckout(txRef, user.id, user.email, phoneNumber),
      );
    }
    if (body.action === 'verify') {
      return jsonResponse(await confirmPayment(txRef, user.id));
    }
    return jsonResponse({ error: 'Invalid action.' }, 400);
  } catch (error) {
    console.error('PeSajet checkout failure:', error);
    const message =
      error instanceof Error ? error.message : 'Payment request failed.';
    const status =
      message === 'Authentication is required.' ||
      message === 'Authentication is invalid.'
        ? 401
        : 400;
    return jsonResponse({ error: message }, status);
  }
});

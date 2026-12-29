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
const flutterwaveMode = Deno.env.get('FLW_MODE') ?? '';

type FlutterwaveConfig = {
  mode: 'test' | 'live';
  secretKey: string;
  secretHash: string;
  redirectUrl: string;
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

function requiredEnvironment(): void {
  if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceRoleKey) {
    throw new Error('Payment checkout is not configured on the server.');
  }
  if (!['development', 'staging', 'production'].includes(nipanzeEnvironment)) {
    throw new Error('Set NIPANZE_ENV to development, staging, or production.');
  }
  if (
    (nipanzeEnvironment === 'production' && flutterwaveMode !== 'live') ||
    (nipanzeEnvironment !== 'production' && flutterwaveMode !== 'test')
  ) {
    throw new Error('Flutterwave mode does not match the Nipanze environment.');
  }
  getFlutterwaveConfig();
}

function getFlutterwaveConfig(): FlutterwaveConfig {
  const isTest = flutterwaveMode === 'test';
  if (isTest && nipanzeEnvironment === 'production') {
    throw new Error('Test payments are not permitted in production.');
  }
  if (!isTest && flutterwaveMode !== 'live') {
    throw new Error('Set FLW_MODE to test or live.');
  }

  const config = isTest
    ? {
        mode: 'test' as const,
        secretKey: Deno.env.get('FLW_TEST_SECRET_KEY') ?? '',
        secretHash: Deno.env.get('FLW_TEST_SECRET_HASH') ?? '',
        redirectUrl: Deno.env.get('FLW_TEST_REDIRECT_URL') ?? '',
      }
    : {
        mode: 'live' as const,
        secretKey: Deno.env.get('FLW_LIVE_SECRET_KEY') ?? '',
        secretHash: Deno.env.get('FLW_LIVE_SECRET_HASH') ?? '',
        redirectUrl: Deno.env.get('FLW_LIVE_REDIRECT_URL') ?? '',
      };
  if (!config.secretKey || !config.secretHash || !config.redirectUrl) {
    throw new Error(
      `Flutterwave ${config.mode} checkout is not fully configured.`,
    );
  }
  if (
    (isTest && !config.secretKey.startsWith('FLWSECK_TEST-')) ||
    (!isTest &&
      (!config.secretKey.startsWith('FLWSECK-') ||
        config.secretKey.startsWith('FLWSECK_TEST-')))
  ) {
    throw new Error(`The configured Flutterwave key is not a ${config.mode} key.`);
  }
  if (isTest) {
    const allowedSupabaseUrl =
      Deno.env.get('FLW_TEST_ALLOWED_SUPABASE_URL') ?? '';
    if (
      !allowedSupabaseUrl ||
      new URL(allowedSupabaseUrl).origin !== new URL(supabaseUrl).origin
    ) {
      throw new Error(
        'Flutterwave test mode is not enabled for this Supabase project.',
      );
    }
  }

  const callback = new URL(config.redirectUrl);
  if (
    callback.protocol !== 'https:' &&
    !(
      nipanzeEnvironment !== 'production' &&
      callback.protocol === 'http:' &&
      ['localhost', '127.0.0.1'].includes(callback.hostname)
    )
  ) {
    throw new Error('Flutterwave callback URL must use HTTPS.');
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
  if (error || !payment) throw new Error('Category activation payment not found.');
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

async function verifyFlutterwavePayment(
  txRef: string,
  payment: ActivationPayment,
) {
  const { secretKey } = getFlutterwaveConfig();
  const response = await fetch(
    `https://api.flutterwave.com/v3/transactions/verify_by_reference?tx_ref=${encodeURIComponent(txRef)}`,
    {
      headers: { Authorization: `Bearer ${secretKey}` },
    },
  );
  if (!response.ok) {
    if (response.status === 404) {
      return { successful: false, status: 'pending', providerTxId: null };
    }
    throw new Error('Flutterwave could not verify this payment.');
  }
  const result = await response.json();
  const data = result?.data;
  if (result?.status !== 'success' || !data) {
    const message = String(result?.message ?? '').toLowerCase();
    if (message.includes('no transaction')) {
      return { successful: false, status: 'pending', providerTxId: null };
    }
    throw new Error('Flutterwave has not confirmed this payment.');
  }
  const verifiedAmount = Number(data.amount);
  if (
    data.tx_ref !== payment.provider_tx_ref ||
    data.currency !== payment.currency_code ||
    !Number.isFinite(verifiedAmount) ||
    Math.abs(verifiedAmount -
        toMajorAmount(payment.amount_minor_units, payment.currency_code)) >
      1e-8
  ) {
    throw new Error('The verified payment does not match the registration amount.');
  }
  if (data.status !== 'successful') {
    if (data.status === 'failed' || data.status === 'cancelled') {
      const { error } = await serviceClient().rpc(
        'mark_category_activation_payment_closed',
        {
          p_tx_ref: payment.provider_tx_ref,
          p_status: data.status === 'cancelled' ? 'cancelled' : 'failed',
          p_provider_tx_id: data.id?.toString() ?? null,
        },
      );
      if (error) throw new Error('Could not update the failed payment status.');
      return {
        successful: false,
        status: data.status,
        providerTxId: data.id?.toString() ?? null,
      };
    }
    return {
      successful: false,
      status: 'pending',
      providerTxId: data.id?.toString() ?? null,
    };
  }
  if (!data.id) {
    throw new Error('Flutterwave did not return a transaction identifier.');
  }
  return {
    successful: true,
    status: 'successful',
    providerTxId: data.id.toString(),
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
  const verification = await verifyFlutterwavePayment(txRef, payment);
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
  if (error) throw new Error('Payment was verified but category activation failed.');
  return {
    verified: true,
    status: data?.status ?? 'confirmed',
  };
}

async function initializeCheckout(
  txRef: string,
  userId: string,
  userEmail: string | undefined,
) {
  const { secretKey, redirectUrl } = getFlutterwaveConfig();
  const payment = await getPayment(txRef, userId);
  await getEligibleRegistration(payment);
  if (payment.status !== 'pending') {
    throw new Error('This payment is no longer pending.');
  }
  if (!userEmail) {
    throw new Error('Add an email address to your Nipanze account before paying.');
  }
  const { data: profile, error: profileError } = await serviceClient()
    .from('profiles')
    .select('full_name, phone')
    .eq('id', userId)
    .single();
  if (profileError || !profile) throw new Error('Could not load your payment details.');
  if (!profile.full_name?.trim()) {
    throw new Error('Add your name to your Nipanze profile before paying.');
  }

  const checkout = await fetch('https://api.flutterwave.com/v3/payments', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${secretKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      tx_ref: payment.provider_tx_ref,
      amount: toMajorAmount(payment.amount_minor_units, payment.currency_code),
      currency: payment.currency_code,
      redirect_url: redirectUrl,
      customer: {
        email: userEmail,
        name: profile.full_name ?? undefined,
        phonenumber: profile.phone ?? undefined,
      },
      customizations: {
        title: 'Nipanze Category Activation',
        description: `One-time activation for ${payment.category_slug}`,
      },
      meta: {
        product: 'category_activation',
        category_slug: payment.category_slug,
      },
    }),
  });
  const result = await checkout.json();
  if (!checkout.ok || result?.status !== 'success' || !result?.data?.link) {
    throw new Error('Flutterwave could not start the payment.');
  }
  return { status: 'success', payment_link: result.data.link };
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (req.method !== 'POST') return jsonResponse({ error: 'Method not allowed.' }, 405);

  try {
    if (req.headers.has('verif-hash')) {
      requiredEnvironment();
      const signature = req.headers.get('verif-hash') ?? '';
      const { secretHash } = getFlutterwaveConfig();
      if (!constantTimeEquals(signature, secretHash)) {
        return jsonResponse({ error: 'Invalid webhook signature.' }, 401);
      }
      const payload = await req.json();
      const txRef = payload?.data?.tx_ref?.toString();
      if (!txRef) return jsonResponse({ error: 'Missing payment reference.' }, 400);
      const result = await confirmPayment(txRef);
      return jsonResponse({ received: true, ...result });
    }

    requiredEnvironment();
    const user = await getAuthenticatedUser(req);
    const body = await req.json();
    if (body?.product !== 'category_activation') {
      return jsonResponse({ error: 'Unsupported payment product.' }, 400);
    }
    const txRef = body?.tx_ref?.toString();
    if (!txRef) return jsonResponse({ error: 'Missing payment reference.' }, 400);

    if (body.action === 'initialize') {
      requiredEnvironment();
      return jsonResponse(await initializeCheckout(txRef, user.id, user.email));
    }
    if (body.action === 'verify') {
      return jsonResponse(await confirmPayment(txRef, user.id));
    }
    return jsonResponse({ error: 'Invalid action.' }, 400);
  } catch (error) {
    console.error('Flutterwave category activation failure:', error);
    const message = error instanceof Error ? error.message : 'Payment request failed.';
    const status = message === 'Authentication is required.' ||
        message === 'Authentication is invalid.'
      ? 401
      : 400;
    return jsonResponse({ error: message }, status);
  }
});

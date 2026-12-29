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
const flutterwaveSecretKey = Deno.env.get('FLW_SECRET_KEY') ?? '';
const flutterwaveSecretHash = Deno.env.get('FLW_SECRET_HASH') ?? '';
const redirectUrl = Deno.env.get('FLW_REDIRECT_URL') ?? '';
const allowPaymentSimulation =
  (Deno.env.get('ALLOW_PAYMENT_SIMULATION') ?? '').toLowerCase() === 'true';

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

function requiredEnvironment(requireFlutterwave = true): void {
  if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceRoleKey) {
    throw new Error('Payment checkout is not configured on the server.');
  }
  if (
    requireFlutterwave &&
    (!flutterwaveSecretKey || !flutterwaveSecretHash || !redirectUrl)
  ) {
    throw new Error('Payment checkout is not configured on the server.');
  }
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
    ['not_submitted', 'changes_required', 'rejected'].includes(
      data.verification_status,
    )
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

async function verifyFlutterwavePayment(txRef: string, payment: ActivationPayment) {
  const response = await fetch(
    `https://api.flutterwave.com/v3/transactions/verify_by_reference?tx_ref=${encodeURIComponent(txRef)}`,
    {
      headers: { Authorization: `Bearer ${flutterwaveSecretKey}` },
    },
  );
  if (!response.ok) {
    throw new Error('Flutterwave could not verify this payment.');
  }
  const result = await response.json();
  const data = result?.data;
  if (result?.status !== 'success' || !data) {
    throw new Error('Flutterwave has not confirmed this payment.');
  }
  if (
    data.tx_ref !== payment.provider_tx_ref ||
    data.currency !== payment.currency_code ||
    Math.abs(
      Number(data.amount) -
        toMajorAmount(payment.amount_minor_units, payment.currency_code),
    ) > 1e-8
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
    }
    return { successful: false, providerTxId: data.id?.toString() ?? null };
  }
  return { successful: true, providerTxId: data.id?.toString() ?? null };
}

async function confirmPayment(
  txRef: string,
  userId?: string,
  allowSimulation = false,
) {
  const payment = await getPayment(txRef, userId);
  if (payment.status === 'successful') {
    return { verified: true, status: 'already_confirmed' };
  }
  if (payment.status !== 'pending') {
    throw new Error('This payment is no longer pending.');
  }
  await getEligibleRegistration(payment);
  const verification = allowSimulation
    ? { successful: true, providerTxId: `SIM-${payment.provider_tx_ref}` }
    : await verifyFlutterwavePayment(txRef, payment);
  if (!verification.successful || !verification.providerTxId) {
    return { verified: false, status: 'pending' };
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
    ...(allowSimulation ? { simulated: true } : {}),
  };
}

async function initializeCheckout(
  txRef: string,
  userId: string,
  userEmail: string | undefined,
) {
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
    .select('phone')
    .eq('id', userId)
    .single();
  if (profileError || !profile) throw new Error('Could not load your payment details.');

  const checkout = await fetch('https://api.flutterwave.com/v3/payments', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${flutterwaveSecretKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      tx_ref: payment.provider_tx_ref,
      amount: toMajorAmount(payment.amount_minor_units, payment.currency_code),
      currency: payment.currency_code,
      redirect_url: redirectUrl,
      customer: {
        email: userEmail,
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
      requiredEnvironment(true);
      const signature = req.headers.get('verif-hash') ?? '';
      if (!constantTimeEquals(signature, flutterwaveSecretHash)) {
        return jsonResponse({ error: 'Invalid webhook signature.' }, 401);
      }
      const payload = await req.json();
      const txRef = payload?.data?.tx_ref?.toString();
      if (!txRef) return jsonResponse({ error: 'Missing payment reference.' }, 400);
      const result = await confirmPayment(txRef);
      return jsonResponse({ received: true, ...result });
    }

    requiredEnvironment(!allowPaymentSimulation);
    const user = await getAuthenticatedUser(req);
    const body = await req.json();
    if (body?.product !== 'category_activation') {
      return jsonResponse({ error: 'Unsupported payment product.' }, 400);
    }
    const txRef = body?.tx_ref?.toString();
    if (!txRef) return jsonResponse({ error: 'Missing payment reference.' }, 400);

    if (body.action === 'initialize') {
      requiredEnvironment(true);
      return jsonResponse(await initializeCheckout(txRef, user.id, user.email));
    }
    if (body.action === 'verify') {
      return jsonResponse(
        await confirmPayment(txRef, user.id, allowPaymentSimulation),
      );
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

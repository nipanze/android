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
const pesajetApiBaseUrl = 'https://payments.pesajet.com/api/v1';

type PaymentPurpose = 'category_activation' | 'provider_plan';

type Payment = {
  user_id: string;
  amount_minor_units: number;
  currency_code: string;
  provider_tx_ref: string;
  provider_tx_id: string | null;
  provider_status: string | null;
  status: string;
  category_slug?: string;
  identity_type?: string;
  registration_id?: string | null;
  duration_type?: string;
};

type ProviderTransaction = {
  transactionId: string;
  reference: string;
  amount: number;
  currency: string;
  status: string;
  failureReason?: string;
};

function plainFailureReason(raw?: string): string {
  const text = (raw ?? '').toLowerCase();
  if (text.includes('insufficient') || text.includes('funds') || text.includes('balance')) {
    return 'Your mobile money wallet does not have enough funds.';
  }
  if (text.includes('limit')) {
    return 'This payment exceeded your mobile money transaction limit.';
  }
  if (text.includes('pin')) {
    return 'The mobile money PIN was wrong or not entered in time.';
  }
  if (text.includes('cancel') || text.includes('declin') || text.includes('reject')) {
    return 'You cancelled or declined the payment prompt.';
  }
  if (text.includes('timeout') || text.includes('expir')) {
    return 'The payment prompt timed out before it was approved.';
  }
  return 'Your mobile money provider could not complete this payment.';
}

type PaymentConfiguration = {
  apiKey: string;
  webhookSecret: string;
  isLive: boolean;
  sandboxTestUserIds: ReadonlySet<string>;
};

class PaymentError extends Error {
  constructor(message: string, readonly statusCode = 400) {
    super(message);
  }
}

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function constantTimeEquals(leftValue: string, rightValue: string): boolean {
  const left = new TextEncoder().encode(leftValue);
  const right = new TextEncoder().encode(rightValue);
  if (left.length !== right.length) return false;
  let difference = 0;
  for (let index = 0; index < left.length; index++) {
    difference |= left[index] ^ right[index];
  }
  return difference === 0;
}

async function verifyWebhookSignature(
  rawBody: string,
  signature: string,
  secret: string,
): Promise<boolean> {
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const digest = await crypto.subtle.sign(
    'HMAC',
    key,
    new TextEncoder().encode(rawBody),
  );
  const expected = Array.from(new Uint8Array(digest))
    .map((byte) => byte.toString(16).padStart(2, '0'))
    .join('');
  return constantTimeEquals(expected, signature.trim().toLowerCase());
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

function getPaymentConfiguration(): PaymentConfiguration {
  if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceRoleKey) {
    throw new Error('Payment processing is not configured on the server.');
  }
  if (!['development', 'staging', 'production'].includes(nipanzeEnvironment)) {
    throw new Error('Set NIPANZE_ENV to development, staging, or production.');
  }

  const isLive = pesajetMode === 'live';
  const isProductionSandbox =
    nipanzeEnvironment === 'production' && pesajetMode === 'sandbox';
  if (
    nipanzeEnvironment === 'production'
      ? !isLive && !isProductionSandbox
      : isLive || pesajetMode !== 'sandbox'
  ) {
    throw new Error('PesaJet mode does not match the Nipanze environment.');
  }

  const apiKey = isLive
    ? Deno.env.get('PESAJET_LIVE_API_KEY') ?? ''
    : Deno.env.get('PESAJET_SANDBOX_API_KEY') ?? '';
  const webhookSecret = isLive
    ? Deno.env.get('PESAJET_LIVE_WEBHOOK_SECRET') ?? ''
    : Deno.env.get('PESAJET_SANDBOX_WEBHOOK_SECRET') ?? '';
  if (!apiKey || !webhookSecret) {
    throw new Error(`PesaJet ${pesajetMode} credentials are not configured.`);
  }

  const sandboxTestUserIds = new Set<string>();
  if (!isLive) {
    const configuredTestUserIds =
      Deno.env.get('PESAJET_SANDBOX_TEST_USER_IDS') ?? '';
    for (const value of configuredTestUserIds.split(',')) {
      const userId = value.trim().toLowerCase();
      if (!userId) continue;
      if (
        !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/
          .test(userId)
      ) {
        throw new Error(
          'PESAJET_SANDBOX_TEST_USER_IDS must contain valid user IDs.',
        );
      }
      sandboxTestUserIds.add(userId);
    }
    if (sandboxTestUserIds.size === 0) {
      throw new Error(
        'PESAJET_SANDBOX_TEST_USER_IDS must list approved sandbox test accounts.',
      );
    }

    const environmentHost = new URL(supabaseUrl).hostname.toLowerCase();
    if (
      nipanzeEnvironment === 'development' &&
      !['localhost', '127.0.0.1', '::1'].includes(environmentHost)
    ) {
      throw new Error(
        'Development sandbox payments must use local Supabase.',
      );
    }
    const allowedUrl =
      Deno.env.get('PESAJET_SANDBOX_ALLOWED_SUPABASE_URL') ?? '';
    if (
      !allowedUrl ||
      new URL(allowedUrl).origin !== new URL(supabaseUrl).origin
    ) {
      throw new Error(
        'PesaJet sandbox is not enabled for this Supabase project.',
      );
    }
    if (isProductionSandbox) {
      const projectRef = new URL(supabaseUrl).hostname.split('.')[0];
      if (projectRef !== 'lqfpeookpjtbiuhlhjut') {
        throw new Error(
          'Production-project sandbox testing is restricted to the original Nipanze project.',
        );
      }
    }
  }

  return { apiKey, webhookSecret, isLive, sandboxTestUserIds };
}

function requireSandboxTestUser(
  userId: string,
  configuration: PaymentConfiguration,
) {
  if (!configuration.isLive &&
      !configuration.sandboxTestUserIds.has(userId.toLowerCase())) {
    throw new PaymentError(
      'Sandbox payments are restricted to approved test accounts.',
      403,
    );
  }
}

async function getAuthenticatedUser(req: Request) {
  const authorization = req.headers.get('authorization');
  if (!authorization?.startsWith('Bearer ')) {
    throw new PaymentError('Authentication is required.', 401);
  }

  const client = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const {
    data: { user },
    error,
  } = await client.auth.getUser();
  if (error || !user) {
    throw new PaymentError('Authentication is invalid.', 401);
  }
  return user;
}

function serviceClient() {
  return createClient(supabaseUrl, supabaseServiceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

async function getPayment(
  purpose: PaymentPurpose,
  reference: string,
  userId?: string,
): Promise<Payment> {
  const query = purpose === 'category_activation'
    ? serviceClient()
      .from('category_activation_payments')
      .select(
        'user_id, category_slug, identity_type, amount_minor_units, currency_code, provider_tx_ref, provider_tx_id, provider_status, status, registration_id',
      )
      .eq('provider_tx_ref', reference)
    : serviceClient()
      .from('provider_plan_payments')
      .select(
        'user_id, amount_minor_units, currency_code, provider_tx_ref, provider_tx_id, provider_status, status, duration_type',
      )
      .eq('provider_tx_ref', reference);
  const { data, error } = userId
    ? await query.eq('user_id', userId).maybeSingle()
    : await query.maybeSingle();
  if (error) throw new Error('Could not load the Nipanze payment record.');
  if (!data) throw new PaymentError('Payment reference was not found.', 404);
  return data as Payment;
}

async function findPayment(reference: string) {
  const category = await serviceClient()
    .from('category_activation_payments')
    .select(
      'user_id, category_slug, identity_type, amount_minor_units, currency_code, provider_tx_ref, provider_tx_id, provider_status, status, registration_id',
    )
    .eq('provider_tx_ref', reference)
    .maybeSingle();
  if (category.error) {
    throw new Error('Could not load the category payment record.');
  }
  if (category.data) {
    return {
      purpose: 'category_activation' as const,
      payment: category.data as Payment,
    };
  }

  const plan = await serviceClient()
    .from('provider_plan_payments')
    .select(
      'user_id, amount_minor_units, currency_code, provider_tx_ref, provider_tx_id, provider_status, status, duration_type',
    )
    .eq('provider_tx_ref', reference)
    .maybeSingle();
  if (plan.error) throw new Error('Could not load the Provider Plan payment.');
  if (!plan.data) throw new PaymentError('Payment reference was not found.', 404);
  return { purpose: 'provider_plan' as const, payment: plan.data as Payment };
}

async function requireEligibleCategoryRegistration(payment: Payment) {
  if (!payment.registration_id) {
    throw new PaymentError(
      'This payment is not linked to a submitted provider registration.',
    );
  }
  const { data, error } = await serviceClient()
    .from('provider_category_registrations')
    .select(
      'id, status, verification_status, category_slug, identity_type, user_id',
    )
    .eq('id', payment.registration_id)
    .single();
  if (
    error ||
    !data ||
    data.status === 'draft' ||
    data.verification_status !== 'approved' ||
    data.user_id !== payment.user_id ||
    data.category_slug !== payment.category_slug ||
    data.identity_type !== payment.identity_type
  ) {
    throw new PaymentError(
      'The provider registration is not eligible for activation.',
    );
  }
}

async function requireSandboxMarket(
  userId: string,
  currencyCode: string,
  isLive: boolean,
) {
  if (isLive) return;
  const { data, error } = await serviceClient()
    .from('profiles')
    .select('country')
    .eq('id', userId)
    .single();
  if (error || !data) throw new Error('Could not load the payment market.');
  if (data.country !== 'UG' || currencyCode.toUpperCase() !== 'UGX') {
    throw new PaymentError(
      'PesaJet sandbox collection is currently verified for Uganda and UGX only.',
      409,
    );
  }
}

async function saveProviderTransactionId(
  purpose: PaymentPurpose,
  payment: Payment,
  transactionId: string,
  providerStatus = 'PENDING',
) {
  if (
    payment.provider_tx_id &&
    payment.provider_tx_id !== transactionId
  ) {
    throw new PaymentError(
      'A different PesaJet transaction is already linked to this payment.',
      409,
    );
  }

  const table = purpose === 'category_activation'
    ? 'category_activation_payments'
    : 'provider_plan_payments';
  const now = new Date().toISOString();
  if (!payment.provider_tx_id) {
    const { data, error } = await serviceClient()
      .from(table)
      .update({
        provider_tx_id: transactionId,
        provider_status: providerStatus,
        updated_at: now,
      })
      .eq('provider_tx_ref', payment.provider_tx_ref)
      .eq('status', 'pending')
      .is('provider_tx_id', null)
      .select('provider_tx_id')
      .maybeSingle();
    if (error) {
      throw new Error('Could not record the PesaJet transaction identifier.');
    }
    if (!data) {
      const current = await getPayment(
        purpose,
        payment.provider_tx_ref,
      );
      if (current.provider_tx_id !== transactionId) {
        throw new PaymentError(
          'A different PesaJet transaction is already linked to this payment.',
          409,
        );
      }
    }
  }
  const { data: transaction, error: transactionError } = await serviceClient()
    .from('transactions')
    .update({
      provider: 'pesajet',
      provider_tx_id: transactionId,
      provider_status: providerStatus,
      updated_at: now,
    })
    .eq('provider_tx_ref', payment.provider_tx_ref)
    .eq('status', 'pending')
    .select('provider_tx_ref')
    .maybeSingle();
  if (transactionError || !transaction) {
    throw new Error('Could not update the Nipanze transaction record.');
  }
}

async function readProviderTransaction(
  apiKey: string,
  purpose: PaymentPurpose,
  payment: Payment,
  transactionId: string,
): Promise<ProviderTransaction> {
  const response = await fetch(
    `${pesajetApiBaseUrl}/payments/${encodeURIComponent(transactionId)}`,
    {
      headers: {
        'X-API-Key': apiKey,
        Accept: 'application/json',
      },
      signal: AbortSignal.timeout(30_000),
    },
  );
  if (!response.ok) {
    throw new PaymentError(
      'PesaJet could not verify this transaction. Please check again shortly.',
      response.status === 404 ? 409 : 502,
    );
  }
  const result: unknown = await response.json();
  if (typeof result !== 'object' || result === null) {
    throw new Error('PesaJet returned an invalid transaction response.');
  }

  const data = result as Record<string, unknown>;
  const transaction: ProviderTransaction = {
    transactionId: String(data.transactionId ?? ''),
    reference: String(data.reference ?? ''),
    amount: Number(data.amount),
    currency: String(data.currency ?? '').toUpperCase(),
    status: String(data.status ?? '').toUpperCase(),
    failureReason: typeof data.failureReason === 'string'
      ? data.failureReason
      : undefined,
  };
  if (
    transaction.transactionId !== transactionId ||
    transaction.reference !== payment.provider_tx_ref ||
    transaction.currency !== payment.currency_code.toUpperCase() ||
    !Number.isFinite(transaction.amount) ||
    Math.abs(
      transaction.amount -
        toMajorAmount(payment.amount_minor_units, payment.currency_code),
    ) > 1e-8
  ) {
    throw new PaymentError(
      'The PesaJet transaction does not match the Nipanze payment.',
      409,
    );
  }
  await recordProviderStatus(purpose, payment, transaction.status);
  return transaction;
}

async function recordProviderStatus(
  purpose: PaymentPurpose,
  payment: Payment,
  status: string,
) {
  const now = new Date().toISOString();
  const table = purpose === 'category_activation'
    ? 'category_activation_payments'
    : 'provider_plan_payments';
  const { error: paymentError } = await serviceClient()
    .from(table)
    .update({ provider_status: status, updated_at: now })
    .eq('provider_tx_ref', payment.provider_tx_ref)
    .eq('status', 'pending');

  if (paymentError) {
    throw new Error('Could not update PesaJet payment status.');
  }

  const { data: transaction, error: transactionError } = await serviceClient()
    .from('transactions')
    .update({ provider_status: status, updated_at: now })
    .eq('provider_tx_ref', payment.provider_tx_ref)
    .eq('status', 'pending')
    .select('provider_tx_ref')
    .maybeSingle();
  if (transactionError || !transaction) {
    throw new Error('Could not update Nipanze transaction status.');
  }
}

async function closePayment(
  purpose: PaymentPurpose,
  payment: Payment,
  status: 'failed' | 'expired' | 'cancelled',
  transactionId: string,
  failureReason?: string,
) {
  await recordProviderStatus(purpose, payment, status.toUpperCase());
  const rpc = purpose === 'category_activation'
    ? 'mark_category_activation_payment_closed'
    : 'mark_provider_plan_payment_closed';
  const dbStatus = status === 'cancelled' ? 'cancelled' : 'failed';
  const { error } = await serviceClient().rpc(rpc, {
    p_tx_ref: payment.provider_tx_ref,
    p_status: dbStatus,
    p_provider_tx_id: transactionId,
  });
  if (error) {
    console.error('PesaJet closePayment RPC failed:', {
      step: 'close_payment',
      rpc,
      reference: payment.provider_tx_ref,
      targetStatus: dbStatus,
      code: error.code ?? null,
      message: error.message ?? null,
    });
    throw new Error('Could not update the closed payment record.');
  }
  return {
    verified: false,
    status,
    ...(status === 'failed'
      ? { failureReason: plainFailureReason(failureReason) }
      : {}),
  };
}

async function confirmPayment(
  purpose: PaymentPurpose,
  payment: Payment,
  transactionId?: string,
) {
  if (payment.status === 'successful') {
    if (
      transactionId &&
      payment.provider_tx_id &&
      payment.provider_tx_id !== transactionId
    ) {
      throw new PaymentError(
        'A different PesaJet transaction is already linked to this payment.',
        409,
      );
    }
    return { verified: true, status: 'already_confirmed' };
  }
  if (payment.status !== 'pending') {
    return {
      verified: false,
      status: payment.provider_status === 'EXPIRED'
        ? 'expired'
        : payment.status,
    };
  }
  if (purpose === 'category_activation') {
    await requireEligibleCategoryRegistration(payment);
  }

  const config = getPaymentConfiguration();
  requireSandboxTestUser(payment.user_id, config);
  const id = transactionId ?? payment.provider_tx_id;
  if (!id) return { verified: false, status: 'pending' };
  await saveProviderTransactionId(purpose, payment, id);

  const transaction = await readProviderTransaction(
    config.apiKey,
    purpose,
    payment,
    id,
  );
  if (
    transaction.status === 'PENDING' ||
    transaction.status === 'PROCESSING'
  ) {
    return { verified: false, status: 'pending' };
  }
  if (transaction.status === 'FAILED') {
    return closePayment(
      purpose,
      payment,
      'failed',
      id,
      transaction.failureReason,
    );
  }
  if (transaction.status === 'CANCELLED') {
    return closePayment(purpose, payment, 'cancelled', id);
  }
  if (transaction.status === 'EXPIRED') {
    return closePayment(purpose, payment, 'expired', id);
  }
  if (transaction.status !== 'COMPLETED') {
    throw new PaymentError(
      'PesaJet returned an unrecognized transaction status.',
      502,
    );
  }

  const rpc = purpose === 'category_activation'
    ? 'confirm_category_activation_payment'
    : 'confirm_provider_plan_payment';
  const { data, error } = await serviceClient().rpc(rpc, {
    p_tx_ref: payment.provider_tx_ref,
    p_provider_tx_id: id,
  });
  if (error) {
    console.error('PesaJet confirmPayment RPC failed:', {
      step: 'confirm_payment',
      rpc,
      reference: payment.provider_tx_ref,
      code: error.code ?? null,
      message: error.message ?? null,
    });
    throw new Error(
      'PesaJet verified payment, but Nipanze could not grant the entitlement.',
    );
  }
  return {
    verified: true,
    status: data?.status ?? 'confirmed',
  };
}

async function initializePayment(
  purpose: PaymentPurpose,
  payment: Payment,
  userId: string,
  phoneNumber: string,
  provider: string,
) {
  const config = getPaymentConfiguration();
  requireSandboxTestUser(userId, config);
  if (payment.status !== 'pending') {
    throw new PaymentError('This payment is no longer pending.', 409);
  }
  if (!['mtn', 'airtel'].includes(provider)) {
    throw new PaymentError('Choose MTN MoMo or Airtel Money.');
  }
  if (!/^\+[1-9]\d{7,14}$/.test(phoneNumber)) {
    throw new PaymentError('Enter a valid international mobile money number.');
  }
  await requireSandboxMarket(userId, payment.currency_code, config.isLive);
  if (
    !config.isLive &&
    toMajorAmount(payment.amount_minor_units, payment.currency_code) < 500
  ) {
    throw new PaymentError(
      'PesaJet sandbox collections must be at least UGX 500.',
      409,
    );
  }
  if (purpose === 'category_activation') {
    await requireEligibleCategoryRegistration(payment);
  }

  if (payment.provider_tx_id) {
    return {
      status: 'pending',
      provider: 'pesajet',
      reference: payment.provider_tx_ref,
      transactionId: payment.provider_tx_id,
    };
  }

  const table = purpose === 'category_activation'
    ? 'category_activation_payments'
    : 'provider_plan_payments';
  const now = new Date().toISOString();
  // Atomic claim prevents concurrent double-taps or retries after a lost
  // response from sending a second collection request to PesaJet.
  const { data: claimed, error: paymentError } = await serviceClient()
    .from(table)
    .update({ provider_status: 'INITIATING', updated_at: now })
    .eq('provider_tx_ref', payment.provider_tx_ref)
    .eq('status', 'pending')
    .is('provider_tx_id', null)
    .or('provider_status.is.null,and(provider_status.neq.INITIATING,provider_status.neq.INITIATION_UNKNOWN,provider_status.neq.PENDING,provider_status.neq.PROCESSING)')
    .select('provider_tx_ref')
    .maybeSingle();
  if (paymentError) {
    throw new Error('Could not prepare the Nipanze payment record.');
  }
  if (!claimed) {
    const current = await getPayment(purpose, payment.provider_tx_ref, userId);
    if (current.status === 'successful') {
      return {
        verified: true,
        status: 'already_confirmed',
        provider: 'pesajet',
        reference: current.provider_tx_ref,
        transactionId: current.provider_tx_id,
      };
    }
    if (current.provider_tx_id) {
      return {
        status: 'pending',
        provider: 'pesajet',
        reference: current.provider_tx_ref,
        transactionId: current.provider_tx_id,
      };
    }
    if (
      current.provider_status === 'INITIATING' ||
      current.provider_status === 'INITIATION_UNKNOWN'
    ) {
      throw new PaymentError(
        'A Mobile Money request for this payment is already in progress. Check payment status before retrying to avoid a duplicate charge.',
        409,
      );
    }
    throw new PaymentError('This payment is no longer pending.', 409);
  }
  const { data: transaction, error: transactionError } = await serviceClient()
    .from('transactions')
    .update({
      provider: 'pesajet',
      provider_status: 'INITIATING',
      updated_at: now,
    })
    .eq('provider_tx_ref', payment.provider_tx_ref)
    .eq('status', 'pending')
    .select('provider_tx_ref')
    .maybeSingle();
  if (transactionError || !transaction) {
    throw new Error('Could not prepare the Nipanze transaction record.');
  }

  let response: Response;
  try {
    response = await fetch(`${pesajetApiBaseUrl}/payments`, {
      method: 'POST',
      headers: {
        'X-API-Key': config.apiKey,
        'Content-Type': 'application/json',
        Accept: 'application/json',
      },
      body: JSON.stringify({
        type: 'COLLECTION',
        amount: toMajorAmount(payment.amount_minor_units, payment.currency_code),
        currency: payment.currency_code,
        phoneNumber,
        provider,
        reference: payment.provider_tx_ref,
        idempotencyKey: payment.provider_tx_ref,
        description: purpose === 'category_activation'
          ? `Nipanze category activation (${payment.category_slug})`
          : `Nipanze Provider Plan (${payment.duration_type})`,
      }),
      signal: AbortSignal.timeout(30_000),
    });
  } catch (error) {
    console.error('PesaJet initiation network error:', {
      reference: payment.provider_tx_ref,
      purpose,
      message: error instanceof Error ? error.message : 'Unknown error',
    });
    // Outcome is unknown (request may have reached PesaJet before timeout/drop).
    // Do not allow an immediate blind retry that could trigger a duplicate charge.
    await recordProviderStatus(purpose, payment, 'INITIATION_UNKNOWN').catch(
      () => undefined,
    );
    throw new PaymentError(
      'Could not confirm whether PesaJet received your request. Please check payment status before retrying.',
      502,
    );
  }
  if (!response.ok) {
    const bodyText = await response.text().catch(() => '');
    console.error('PesaJet initiation HTTP error:', {
      reference: payment.provider_tx_ref,
      purpose,
      status: response.status,
      body: bodyText.slice(0, 300),
    });
    const nextStatus = response.status >= 400 &&
        response.status < 500 &&
        response.status !== 408
      ? 'INITIATION_FAILED'
      : 'INITIATION_UNKNOWN';
    await recordProviderStatus(purpose, payment, nextStatus).catch(
      () => undefined,
    );
    throw new PaymentError(
      nextStatus === 'INITIATION_FAILED'
        ? 'PesaJet could not start the mobile money collection. Check the number and try again.'
        : 'PesaJet returned an unexpected error. Please check payment status before retrying.',
      502,
    );
  }
  const result: unknown = await response.json();
  if (
    typeof result !== 'object' ||
    result === null ||
    !('transactionId' in result) ||
    typeof result.transactionId !== 'string' ||
    result.transactionId.trim().length === 0
  ) {
    await recordProviderStatus(purpose, payment, 'INITIATION_UNKNOWN').catch(
      () => undefined,
    );
    throw new Error('PesaJet returned an invalid collection response.');
  }

  const transactionId = result.transactionId.trim();
  const providerStatus =
    'status' in result && typeof result.status === 'string'
      ? result.status.toUpperCase()
      : 'PENDING';
  await saveProviderTransactionId(
    purpose,
    payment,
    transactionId,
    providerStatus,
  );
  return {
    status: 'pending',
    provider: 'pesajet',
    reference: payment.provider_tx_ref,
    transactionId,
  };
}

function parsePurpose(value: unknown): PaymentPurpose {
  if (value === 'category_activation' || value === 'provider_plan') {
    return value;
  }
  throw new PaymentError('Unsupported payment purpose.');
}

async function handleWebhook(req: Request, signature: string) {
  const { webhookSecret } = getPaymentConfiguration();
  const rawBody = await req.text();
  if (!(await verifyWebhookSignature(rawBody, signature, webhookSecret))) {
    throw new PaymentError('Invalid webhook signature.', 401);
  }

  let payload: Record<string, unknown>;
  try {
    const parsed: unknown = JSON.parse(rawBody);
    if (typeof parsed !== 'object' || parsed === null) {
      throw new Error('Invalid webhook payload.');
    }
    payload = parsed as Record<string, unknown>;
  } catch {
    throw new PaymentError('Invalid webhook payload.');
  }

  if (payload.event === 'webhook.test') {
    return { received: true, verified: true };
  }
  if (
    !['payment.completed', 'payment.failed', 'payment.expired'].includes(
      String(payload.event),
    )
  ) {
    return { received: true, ignored: true };
  }

  const reference = typeof payload.reference === 'string'
    ? payload.reference
    : '';
  const transactionId = typeof payload.transactionId === 'string'
    ? payload.transactionId
    : '';
  if (!reference || !transactionId) {
    throw new PaymentError('Webhook is missing the transaction reference.');
  }

  const { purpose, payment } = await findPayment(reference);
  const result = await confirmPayment(purpose, payment, transactionId);
  return { received: true, ...result };
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed.' }, 405);
  }

  try {
    const signature = req.headers.get('x-webhook-signature');
    if (signature !== null) {
      return jsonResponse(await handleWebhook(req, signature));
    }

    getPaymentConfiguration();
    const user = await getAuthenticatedUser(req);
    const body: unknown = await req.json();
    if (typeof body !== 'object' || body === null) {
      throw new PaymentError('Invalid payment request.');
    }
    const input = body as Record<string, unknown>;
    const action = input.action;
    const purpose = parsePurpose(input.product);
    if (action === 'verify_latest' && purpose === 'provider_plan') {
      const { data, error } = await serviceClient()
        .from('provider_plan_payments')
        .select(
          'user_id, amount_minor_units, currency_code, provider_tx_ref, provider_tx_id, provider_status, status, duration_type',
        )
        .eq('user_id', user.id)
        .eq('status', 'pending')
        .order('created_at', { ascending: false })
        .limit(1)
        .maybeSingle();
      if (error) throw new Error('Could not load the pending Provider Plan payment.');
      if (!data) return jsonResponse({ verified: false, status: 'none' });
      return jsonResponse(await confirmPayment(purpose, data as Payment));
    }
    const reference =
      typeof input.reference === 'string' ? input.reference.trim() : '';
    if (!reference) {
      throw new PaymentError('Missing payment reference.');
    }
    const payment = await getPayment(purpose, reference, user.id);

    if (action === 'initialize') {
      const phoneNumber =
        typeof input.phoneNumber === 'string' ? input.phoneNumber.trim() : '';
      const provider =
        typeof input.provider === 'string' ? input.provider.toLowerCase() : '';
      return jsonResponse(
        await initializePayment(
          purpose,
          payment,
          user.id,
          phoneNumber,
          provider,
        ),
      );
    }
    if (action === 'verify') {
      if (
        purpose === 'category_activation' &&
        payment.registration_id
      ) {
        await requireEligibleCategoryRegistration(payment);
      }
      return jsonResponse(await confirmPayment(purpose, payment));
    }
    throw new PaymentError('Invalid payment action.');
  } catch (error) {
    if (error instanceof PaymentError) {
      return jsonResponse({ error: error.message }, error.statusCode);
    }
    console.error(
      'PesaJet payment processing failed:',
      error instanceof Error ? error.message : 'Unknown payment error.',
    );
    return jsonResponse({ error: 'Payment request could not be completed.' }, 500);
  }
});

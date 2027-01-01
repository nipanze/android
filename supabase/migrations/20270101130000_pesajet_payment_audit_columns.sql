-- Idempotent PesaJet payment audit columns for existing payment tables.
-- Does not create a duplicate payment ledger or alter historical migrations.
-- Verify target Supabase project before running. Never run sandbox migrations on production without approval.

begin;

alter table public.category_activation_payments
  add column if not exists payment_method text,
  add column if not exists failure_reason text,
  add column if not exists last_webhook_at timestamptz,
  add column if not exists gateway_response jsonb;

alter table public.provider_plan_payments
  add column if not exists payment_method text,
  add column if not exists failure_reason text,
  add column if not exists last_webhook_at timestamptz,
  add column if not exists gateway_response jsonb;

alter table public.transactions
  add column if not exists payment_method text,
  add column if not exists failure_reason text,
  add column if not exists last_webhook_at timestamptz,
  add column if not exists gateway_response jsonb;

notify pgrst, 'reload schema';
commit;

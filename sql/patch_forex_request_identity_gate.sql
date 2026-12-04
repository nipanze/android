-- Keep Forex request identity KYC enforcement on the server.
-- This complements the submit-time Flutter prompt; it is the authoritative
-- check for direct API inserts. Safe to rerun.

begin;

create or replace function private.trg_enforce_forex_request_identity()
returns trigger
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
begin
  perform private.require_identity_verified(new.requester_id);
  return new;
end;
$$;

revoke all on function private.trg_enforce_forex_request_identity() from public, anon, authenticated;

drop trigger if exists trg_enforce_forex_request_identity on public.forex_requests;
create trigger trg_enforce_forex_request_identity
  before insert on public.forex_requests
  for each row execute function private.trg_enforce_forex_request_identity();

commit;

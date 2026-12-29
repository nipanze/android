-- This file is run only by the local Supabase development workflow.
-- Production migrations never enable payment simulation.
alter database postgres set app.payment_simulation_enabled = 'true';

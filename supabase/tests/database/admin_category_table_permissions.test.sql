begin;
create extension if not exists pgtap;
select plan(9);

select ok(has_table_privilege(
  'authenticated', 'public.marketplace_activation_tiers', 'SELECT'
), 'authenticated sessions can read tier settings subject to the admin RLS policy');
select ok(has_table_privilege(
  'authenticated', 'public.marketplace_activation_prices', 'SELECT'
), 'authenticated sessions can read market prices subject to the admin RLS policy');
select ok(has_table_privilege(
  'authenticated', 'public.marketplace_activation_category_overrides', 'SELECT'
), 'authenticated sessions can read category overrides subject to the admin RLS policy');
select ok(has_table_privilege(
  'authenticated', 'public.provider_category_registrations', 'SELECT'
), 'authenticated sessions can read registrations subject to owner/admin RLS');
select ok(has_table_privilege(
  'authenticated', 'public.category_activation_payments', 'SELECT'
), 'authenticated sessions can read payment records subject to admin RLS');
select ok(not has_table_privilege(
  'authenticated', 'public.marketplace_activation_prices', 'UPDATE'
), 'authenticated clients cannot write tier prices directly');
select ok(not has_table_privilege(
  'authenticated', 'public.marketplace_activation_category_overrides', 'INSERT'
), 'authenticated clients cannot write category overrides directly');
select ok(not has_table_privilege(
  'authenticated', 'public.provider_category_registrations', 'INSERT'
), 'authenticated clients cannot create registration records directly');
select ok(has_table_privilege(
  'service_role', 'public.marketplace_activation_tiers', 'UPDATE'
), 'the secured server route can update global tier status');

select * from finish();
rollback;

-- UDITH STORE compatibility additions for the EXISTING seven-table database.
-- Do not drop, recreate, or rename the existing tables.
-- Run this in Supabase SQL Editor only after taking a project backup.

create table if not exists public.store_settings (
  key text primary key,
  value text not null default '',
  updated_at timestamptz not null default now()
);

alter table public.store_settings enable row level security;
drop policy if exists "store settings public read" on public.store_settings;
create policy "store settings public read" on public.store_settings
  for select to anon, authenticated using (true);
drop policy if exists "store settings admin write" on public.store_settings;
create policy "store settings admin write" on public.store_settings
  for all to authenticated
  using ((auth.jwt()->'app_metadata'->>'role') = 'admin')
  with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');

grant select on public.store_settings to anon, authenticated;
grant insert, update, delete on public.store_settings to authenticated;

-- Store contact information is optional; edit this row later through SQL or an admin settings module.
insert into public.store_settings(key,value)
values ('contact_details','Contact UDITH STORE through the official support channel.')
on conflict (key) do nothing;

-- Expected existing schema, based on the supplied CSV:
-- profiles(id, full_name, created_at)
-- wallets(user_id, balance, updated_at)
-- products(id, name, category, description, price, image_url, stock, active, created_at)
-- payment_methods(id, name, details, active, created_at)
-- deposits(id, user_id, payment_method_id, amount, slip_path, status, admin_note, created_at)
-- orders(id, user_id, product_id, product_name, amount, status, created_at)
-- wallet_transactions(id, user_id, amount, transaction_type, description, created_at)
--
-- The existing protected RPCs should be present:
-- purchase_product(p_product_id bigint)
-- admin_adjust_wallet(p_user_id uuid, p_amount numeric, p_note text)
-- admin_approve_deposit(p_deposit_id bigint)
-- admin_reject_deposit(p_deposit_id bigint, p_reason text)
--
-- Confirm their exact signatures in Database > Functions before deploying.

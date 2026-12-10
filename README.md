# UDITH STORE — Supabase + Netlify

## Files
- `index.html` — storefront shell
- `style.css` — responsive dark neon theme
- `config.js` — Supabase project URL and public publishable key
- `app.js` — customer authentication, wallet/deposit/order UI, and admin tools
- `supabase/compatibility.sql` — additive optional settings table for the existing database
- `netlify.toml` — static Netlify deployment and `/admin` route

## Important existing database compatibility
The supplied database CSV lists these existing tables and columns:
- `profiles(id, full_name, created_at)`
- `wallets(user_id, balance, updated_at)`
- `products(id, name, category, description, price, image_url, stock, active, created_at)`
- `payment_methods(id, name, details, active, created_at)`
- `deposits(id, user_id, payment_method_id, amount, slip_path, status, admin_note, created_at)`
- `orders(id, user_id, product_id, product_name, amount, status, created_at)`
- `wallet_transactions(id, user_id, amount, transaction_type, description, created_at)`

Do NOT run the old `supabase/schema.sql` from the original archive. It describes a different schema and could conflict with the database already created.

## Setup
1. Create the GitHub files using the same paths and paste the matching file contents from this project.
2. In Supabase, confirm the existing RPCs and their argument names:
   - `purchase_product(p_product_id bigint)`
   - `admin_adjust_wallet(p_user_id uuid, p_amount numeric, p_note text)`
   - `admin_approve_deposit(p_deposit_id bigint)`
   - `admin_reject_deposit(p_deposit_id bigint, p_reason text)`
3. Run `supabase/compatibility.sql` only if you want the optional contact settings table. It does not drop or rename existing tables.
4. In Netlify deploy the repository root (`publish = "."`).
5. Test account registration, login, logout, deposit upload, customer history, product purchase, and admin review before accepting real payments.

## Security notes
- `config.js` contains only the Supabase URL and public publishable key. Never put `sb_secret_...` or `service_role` in GitHub or browser code.
- Admin authorization is checked using the trusted `app_metadata.role = admin` claim. A user must sign out and sign in again after the claim changes to refresh the JWT.
- Customers must only receive access to their own wallet, deposits, orders, and transactions through Supabase RLS.
- A screenshot upload is only a deposit request. Admin must independently verify that funds actually arrived before approving it.
- Do not use this site for live money until all RLS policies, storage policies, RPC signatures, and end-to-end flows have been verified.

## Known limitation
This starter uses the existing protected RPC names listed above. Supabase function argument names are part of the API contract; if your Dashboard shows different argument names, update the corresponding `db.rpc()` call in `app.js` to match exactly. The supplied CSV does not describe function signatures or RLS policies.

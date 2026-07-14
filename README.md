# Project Atlas

On-demand car wash marketplace MVP built with Next.js, TypeScript, Tailwind, Supabase, and PostgreSQL.

## Start locally

1. Copy `.env.example` to `.env.local` and add the Supabase project URL and anon key.
2. Run the SQL in `supabase/migrations/001_project_atlas.sql` through Supabase CLI or SQL Editor.
3. In Supabase Auth, configure the redirect URL: `http://localhost:3000/auth/callback`.
4. `npm install && npm run dev`

Without environment variables, the complete UI remains available in safe demo mode.

## Production notes

- Add a `handle_new_user` trigger to create `profiles` on Auth signup and assign roles server-side only.
- Implement `create_and_offer_booking` as a `security definer` PostgreSQL RPC: derive the price from the package, lock/open eligible washers, write the first `booking_offers` row, and enqueue expiry handling atomically.
- A scheduled Edge Function should expire unanswered offers and offer the next ranked washer. Pricing, OTP hashes, Stripe/PayMongo webhooks, refunds, and admin mutations must stay server-side.
- Enable Realtime replication for `bookings` and `notifications`; `BookingStatusListener` is the client integration point.
- Add admin-only RLS policies via an `is_admin()` security-definer helper. Do not grant the browser direct write access to payments, logs, promo codes, or booking state transitions.

## Routes

- `/customer`, `/customer/bookings`, `/customer/profile`
- `/washer`, `/washer/jobs`, `/washer/profile`
- `/admin`, `/admin/washers`, `/admin/operations`

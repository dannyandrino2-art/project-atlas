-- Project Atlas MVP: normalized marketplace schema + security policies.
create extension if not exists "uuid-ossp";

create type public.user_role as enum ('customer', 'washer', 'admin');
create type public.booking_status as enum ('pending_match', 'offered', 'accepted', 'en_route', 'awaiting_otp', 'in_progress', 'completed', 'cancelled', 'refunded');
create type public.payment_status as enum ('pending', 'authorized', 'paid', 'failed', 'refunded');
create type public.offer_status as enum ('pending', 'accepted', 'declined', 'expired');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role public.user_role not null default 'customer', full_name text not null,
  phone text, avatar_url text, is_suspended boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.washer_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  bio text, is_approved boolean not null default false, is_online boolean not null default false,
  rating numeric(2,1) not null default 0 check (rating between 0 and 5), completed_jobs integer not null default 0,
  service_radius_km numeric(5,2) not null default 10, current_lat numeric(9,6), current_lng numeric(9,6),
  created_at timestamptz not null default now()
);
create table public.vehicles (
  id uuid primary key default uuid_generate_v4(), customer_id uuid not null references public.profiles(id) on delete cascade,
  make text not null, model text not null, color text, plate_number text, vehicle_type text not null check (vehicle_type in ('sedan','suv','van','pickup')),
  created_at timestamptz not null default now()
);
create table public.addresses (
  id uuid primary key default uuid_generate_v4(), customer_id uuid not null references public.profiles(id) on delete cascade,
  label text not null, line1 text not null, line2 text, city text not null, latitude numeric(9,6), longitude numeric(9,6), is_default boolean not null default false,
  created_at timestamptz not null default now()
);
create table public.service_packages (
  id uuid primary key default uuid_generate_v4(), name text not null, description text, duration_minutes integer not null,
  base_price numeric(10,2) not null check (base_price >= 0), is_active boolean not null default true, created_at timestamptz not null default now()
);
create table public.bookings (
  id uuid primary key default uuid_generate_v4(), customer_id uuid not null references public.profiles(id), washer_id uuid references public.profiles(id),
  vehicle_id uuid not null references public.vehicles(id), address_id uuid not null references public.addresses(id), package_id uuid not null references public.service_packages(id),
  status public.booking_status not null default 'pending_match', scheduled_for timestamptz not null, quoted_amount numeric(10,2) not null,
  promo_code text, start_otp_hash text, started_at timestamptz, completed_at timestamptz, cancellation_reason text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.booking_offers (
  id uuid primary key default uuid_generate_v4(), booking_id uuid not null references public.bookings(id) on delete cascade,
  washer_id uuid not null references public.profiles(id), rank integer not null, status public.offer_status not null default 'pending', expires_at timestamptz not null,
  responded_at timestamptz, unique(booking_id, washer_id)
);
create table public.payments (
  id uuid primary key default uuid_generate_v4(), booking_id uuid not null unique references public.bookings(id), amount numeric(10,2) not null,
  currency text not null default 'PHP', provider text, provider_reference text, status public.payment_status not null default 'pending', paid_at timestamptz, created_at timestamptz not null default now()
);
create table public.ratings (
  id uuid primary key default uuid_generate_v4(), booking_id uuid not null unique references public.bookings(id), customer_id uuid not null references public.profiles(id),
  washer_id uuid not null references public.profiles(id), score smallint not null check (score between 1 and 5), comment text, created_at timestamptz not null default now()
);
create table public.notifications (
  id uuid primary key default uuid_generate_v4(), user_id uuid not null references public.profiles(id) on delete cascade, title text not null,
  body text not null, type text not null, link text, read_at timestamptz, created_at timestamptz not null default now()
);
create table public.favorite_washers (customer_id uuid references public.profiles(id) on delete cascade, washer_id uuid references public.profiles(id) on delete cascade, created_at timestamptz default now(), primary key(customer_id, washer_id));
create table public.washer_availability (id uuid primary key default uuid_generate_v4(), washer_id uuid not null references public.profiles(id) on delete cascade, weekday smallint check (weekday between 0 and 6), start_time time not null, end_time time not null, is_available boolean not null default true);
create table public.promo_codes (id uuid primary key default uuid_generate_v4(), code text not null unique, discount_type text not null check(discount_type in ('fixed','percentage')), discount_value numeric(10,2) not null, starts_at timestamptz not null, ends_at timestamptz not null, max_redemptions integer, redeemed_count integer not null default 0, is_active boolean not null default true);
create table public.system_logs (id bigint generated always as identity primary key, actor_id uuid references public.profiles(id), action text not null, entity_type text not null, entity_id uuid, metadata jsonb not null default '{}', created_at timestamptz not null default now());

create index bookings_customer_idx on public.bookings(customer_id, created_at desc);
create index bookings_washer_idx on public.bookings(washer_id, scheduled_for desc);
create index notifications_user_idx on public.notifications(user_id, created_at desc);

alter table public.profiles enable row level security; alter table public.washer_profiles enable row level security; alter table public.vehicles enable row level security; alter table public.addresses enable row level security; alter table public.bookings enable row level security; alter table public.booking_offers enable row level security; alter table public.payments enable row level security; alter table public.ratings enable row level security; alter table public.notifications enable row level security; alter table public.favorite_washers enable row level security; alter table public.washer_availability enable row level security;
create policy "profiles readable" on public.profiles for select to authenticated using (not is_suspended or id = auth.uid());
create policy "own profile update" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid() and role = (select role from public.profiles where id = auth.uid()));
create policy "washer profiles readable" on public.washer_profiles for select to authenticated using (true);
create policy "washer manages own profile" on public.washer_profiles for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "customers manage vehicles" on public.vehicles for all to authenticated using (customer_id = auth.uid()) with check (customer_id = auth.uid());
create policy "customers manage addresses" on public.addresses for all to authenticated using (customer_id = auth.uid()) with check (customer_id = auth.uid());
create policy "booking participants read" on public.bookings for select to authenticated using (customer_id = auth.uid() or washer_id = auth.uid());
create policy "customer creates bookings" on public.bookings for insert to authenticated with check (customer_id = auth.uid());
create policy "participants see offers" on public.booking_offers for select to authenticated using (washer_id = auth.uid() or exists(select 1 from public.bookings b where b.id = booking_id and b.customer_id = auth.uid()));
create policy "own notifications" on public.notifications for select to authenticated using (user_id = auth.uid());
create policy "own favorites" on public.favorite_washers for all to authenticated using (customer_id = auth.uid()) with check (customer_id = auth.uid());
-- Service-role RPCs perform matching, OTP verification, payments/refunds, and admin operations atomically.

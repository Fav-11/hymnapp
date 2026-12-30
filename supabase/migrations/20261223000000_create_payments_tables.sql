-- Payment transactions and user entitlements for offline access.
-- Applied to project vcqrzjucroamwkwtqeqi on 2026-12-23 as tracked migration
-- "create_payments_tables". Users may read only their own rows; all writes
-- use the service role (Cloudflare Worker). No insert/update/delete policies
-- are granted to clients.

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id text not null,
  paystack_reference text not null unique,
  amount_kobo integer not null,
  currency text not null default 'NGN',
  status text not null default 'pending' check (status in ('pending','success','failed','reversed')),
  raw_event jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.entitlements (
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id text not null,
  status text not null default 'active' check (status in ('active','revoked')),
  source_reference text references public.transactions(paystack_reference),
  granted_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, product_id)
);

alter table public.transactions enable row level security;
alter table public.entitlements enable row level security;

create policy "users read own transactions"
  on public.transactions for select to authenticated
  using (auth.uid() = user_id);

create policy "users read own entitlements"
  on public.entitlements for select to authenticated
  using (auth.uid() = user_id);

create index transactions_user_id_idx on public.transactions (user_id);
create index transactions_status_idx on public.transactions (status);

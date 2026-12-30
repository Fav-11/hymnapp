-- Account deletion: anonymised payment-record archive.
--
-- When an account is deleted (Cloudflare Worker POST /account/delete), the
-- auth user is removed with the admin API. The foreign keys on
-- `transactions` and `entitlements` are `on delete cascade`, so the linked
-- rows disappear with the user. Before that, the Worker copies each
-- transaction's non-personal fields into this table so payment references
-- survive for financial reconciliation, fraud prevention and audit.
--
-- No email, no user id, no raw Paystack webhook payload is archived — only
-- a SHA-256 hash of the deleted user's id (`user_hash`) for correlation.
--
-- RLS is enabled with NO policies: clients (anon and authenticated) can
-- neither read nor write; only the service role (Worker) can.

create table if not exists public.anonymized_transactions (
  paystack_reference text primary key,
  product_id text not null,
  amount_kobo integer not null,
  currency text not null,
  status text not null,
  user_hash text not null,
  created_at timestamptz not null,
  updated_at timestamptz not null
);

alter table public.anonymized_transactions enable row level security;

-- Deliberately no policies. The service role bypasses RLS; everyone else
-- gets nothing.

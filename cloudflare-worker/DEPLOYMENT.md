# Cloudflare Worker — Deployment Procedure

The Worker holds the Paystack secret key and the Supabase service role key.
They live only in Cloudflare Worker Secrets — never in the app or this
repository.

## One-time setup

1. Install Wrangler (Cloudflare's CLI):
   ```
   npm install -g wrangler
   ```
2. Sign in:
   ```
   wrangler login
   ```
3. From the `cloudflare-worker/` folder, add the two secrets:
   ```
   wrangler secret put PAYSTACK_SECRET_KEY
   # paste the Paystack SECRET key (sk_test_... or sk_live_...)

   wrangler secret put SUPABASE_SERVICE_ROLE_KEY
   # paste the Supabase service_role key
   # (Supabase Dashboard → Project Settings → API → service_role)
   ```

## Deploy

```
cd cloudflare-worker
wrangler deploy
```

Note the printed URL, for example
`https://fsf-hymn-payments.<your-subdomain>.workers.dev`.

Then put that URL in `lib/data/services/paystack_service.dart`
(`kWorkerBaseUrl`) and rebuild the app.

## Verify after deploy

- `GET https://<worker-url>/entitlement` with no token → `{"error":"unauthorized"}`.
- `POST /webhook` with a wrong signature → `{"error":"invalid_signature"}` (401).
- A real end-to-end payment (Paystack test keys + test card) must be done once
  before production: sign in, pay, confirm the `entitlements` row appears and
  the app unlocks.

## Paystack webhook configuration

Paystack Dashboard → Settings → API Keys & Webhooks → add webhook URL:
`https://<worker-url>/webhook`. Paystack signs each webhook with the same
secret key the Worker verifies with.

## Supabase side

The `transactions` and `entitlements` tables were applied as a tracked
migration on the Supabase project (`vcqrzjucroamwkwtqeqi`); the SQL also lives
in `supabase/migrations/20261223000000_create_payments_tables.sql`. RLS allows
users to read only their own rows; all writes use the service role key from
this Worker.

## Account deletion (`POST /account/delete`)

Requires the `anonymized_transactions` table from
`supabase/migrations/20261229000000_account_deletion_archive.sql`.
**Apply that migration in the Supabase dashboard (SQL editor or CLI) BEFORE
deploying a Worker build that includes this endpoint** — the endpoint fails
closed (`500 archive_failed`) rather than delete an account whose payment
records could not be preserved.

Flow for the caller's own account (identity comes from the Bearer token;
client-supplied ids are never trusted):

1. Revoke the `fsf_hymn_offline_access` entitlement (fail-closed).
2. Archive the user's `transactions` rows into `anonymized_transactions`
   without personal data (no email, no raw webhook payload; `user_hash` is a
   SHA-256 of the user id).
3. Delete the Supabase auth user via `DELETE /auth/v1/admin/users/{id}`.
   The `on delete cascade` foreign keys remove the linked
   `transactions`/`entitlements` rows.

Every step is idempotent, so retries after partial failures are safe. No
refund is initiated — refunds remain a Paystack operation handled by the
`refund.processed` webhook path.

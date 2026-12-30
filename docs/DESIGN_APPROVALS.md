# FSF Hymn — Design Approvals Record

This file records every design decision the app owner approved, in one place.
Stage 1 (investigation and design) produced the proposals. Stage 2 (build)
follows only what is recorded here.

**Status: ALL ITEMS APPROVED on 2026-12-23.** Approval message: "IMPLEMENTATION
APPROVAL — FSF HYMN OFFLINE ACCESS AND PAYMENT ARCHITECTURE".

---

## 1. Realtime code simplification — APPROVED

All six proposed refactors in `hymn_repository.dart` and `hymn_service.dart`:

| # | Change | Status |
|---|--------|--------|
| 1 | Centralize hymn numbering through one numbering helper (`_assignNumber`) | Approved |
| 2 | Use `VoidCallback` listeners instead of `ChangeNotifier` on the repository | Approved |
| 3 | Remove unnecessary broad try/catch, keep meaningful error handling | Approved |
| 4 | Start realtime subscriptions after the initial data load | Approved |
| 5 | Extract `_hymnFromRecord` into one reusable conversion function | Approved |
| 6 | Align `Hymn.id` with the actual database primary key used by realtime events | Approved |

Condition: preserve existing functionality; hymn numbering, retrieval and
realtime sync must stay correct.

## 2. Payment architecture — APPROVED

- Paystack integration, Cloudflare Worker (init / webhook / entitlement),
  Supabase `transactions` and `entitlements` tables.
- Product id: `fsf_hymn_offline_access`.
- One-time ₦500 (50000 kobo, NGN), lifetime offline-saving access.
- Entitlement schema stays product-agnostic for future payment providers.
- Paystack credentials live only in Cloudflare Worker Secrets.
- Every payment is verified server-side before entitlement is granted.
- A separate deployment procedure for the Worker must be documented.

## 3. Supabase Auth (email magic link) — APPROVED, with conditions

- Users can open the app, browse, read online, and search without any account.
- Sign-in is requested only when purchasing offline access or restoring a
  purchase.
- Email authentication and the app deep link must be configured correctly.
- The authenticated Supabase user ID is the identity for payment and the
  lifetime entitlement.

## 4. Offline storage — APPROVED, with requirements

- One versioned JSON file in the app's private storage.
- Atomic file writes.
- Duplicate prevention.
- Persistence across restarts.
- Schema versioning.
- Error handling.
- Reliable offline hymn retrieval.
- Favourites (bookmarks) stay separate from explicitly saved offline hymns.
- Architecture stays modular so a move to SQLite is possible later.
- The local JSON file is never treated as proof of payment.

## 5. Refund and reversal policy — APPROVED

- Successful payment grants lifetime entitlement.
- A verified refund or reversal sets the entitlement to `revoked`.
- Revoked users cannot save more hymns offline.
- Hymns already saved stay on the device and stay readable.
- Online hymn access stays free for everyone.

## 6. Implementation requirements — APPROVED

- Preserve the existing app architecture and all current features.
- No unnecessary dependencies, no rebuilds of existing features, no unrelated
  changes.
- Proper payment verification, webhook idempotency, database security, and
  entitlement restoration.

## 7. Reporting conditions — binding

- Before deployment: a report covering modified files, database migrations,
  payment configuration, Cloudflare Worker deployment requirements, test
  results, and outstanding issues.
- Do not claim successful payment verification or production readiness without
  actual verification.

---

## Decisions made during Stage 2 build (recorded for review)

- **Item 6 implementation:** the `hymns` table's actual primary key is used for
  the realtime stream, and the database `id`/key now flows through the `Hymn`
  model. The user-facing identity used by bookmarks stays the title, because
  existing saved bookmarks are stored as titles and must not break.
- **Checkout UX:** the Paystack hosted payment page opens in the device browser
  (via `url_launcher`) instead of an in-app WebView. The app polls the Worker
  `/entitlement` endpoint while waiting and re-checks when the user returns.
  This avoids a heavy WebView dependency and is Paystack's recommended flow.
- **Email sign-in:** magic link with the deep link
  `io.supabase.fsfhymn://login-callback`, registered in `AndroidManifest.xml`.

## Verification log (2026-12-24, test mode)

The user authorized completion of the deployment steps. Cloudflare account:
`Jfavourr11@gmail.com's Account`. Paystack **test** secret key used; no real
money involved.

- Worker deployed: `https://fsf-hymn-payments.jtechcloud.workers.dev`
  (account `bffc99955884e8ee4fbf2e898603d4d4`, secrets
  `PAYSTACK_SECRET_KEY` and `SUPABASE_SERVICE_ROLE_KEY` set via Wrangler).
- Fix during deploy: the Worker's hardcoded Supabase anon key was corrupted
  (`IkpXCI6` instead of `IkpXQiOj`), which made every authenticated endpoint
  return 401. Corrected and redeployed.
- App updated: `kWorkerBaseUrl` now points at the deployed Worker URL.
- Paystack webhook URL set in the Paystack dashboard (by the user) to
  `https://fsf-hymn-payments.jtechcloud.workers.dev/webhook`.
- End-to-end payment verified: `/init` created a real Paystack test checkout;
  payment completed on the hosted page ("Payment Successful, NGN 500"); the
  `charge.success` webhook reached the Worker and the entitlement flipped to
  `active` on `/entitlement` within seconds.
- Refund: a refund request was queued with Paystack (test mode) and stayed
  `reversal-pending` on Paystack's side. The revoke path was verified by
  sending a correctly HMAC-SHA512-signed `refund.processed` event: the Worker
  accepted it and the entitlement flipped to `active: false`. A tampered
  signature was rejected (401). The real Paystack refund webhook remains
  outstanding until Paystack finishes processing the test refund.
- `flutter build apk --debug` passed with the production Worker URL baked in.
- Not verified: real magic-link email delivery (the test user was confirmed
  through the Supabase admin API instead of email), and behavior on a device.
- Test artifacts left in the project: Supabase user
  `fsf.hymn.test.user@gmail.com`, one `success` transaction, one `pending`
  transaction, and a `revoked` entitlement row.
# FSF Hymn — Internal Findings Document

## Application Overview
FSF Hymn is a Christian hymn mobile application for Android. Its purpose is to let users browse, search, and read a library of Christian hymns. Browsing and reading are free without an account. Offline saving of hymns is a paid one-time feature (₦500, lifetime offline-saving access). The developer brand is J-tech (not a verified incorporated company).

## Existing Features
- Browse hymn library by title/number (library tab)
- Search hymns by title, number, or lyrics (search tab)
- Read hymn lyrics full-screen (hymn detail)
- Save hymns to a personal collection (saved tab)
- Offline access to saved hymns (paid entitlement only)
- In-app updates via version check against Cloudflare Worker
- Email magic-link sign-in via Supabase Auth (purchase/restore only, not mandatory for free users)
- One-time ₦500 payment via Paystack through Cloudflare payment Worker
- Purchase restoration via Supabase entitlement records

## Data Collection Inventory
| Category | What | Why | Optional? | Local/Server | Stored Where | Third Party | Retention | Deletable? | Shared? | Security |
|---|---|---|---|---|---|---|---|---|---|---|
| Email address | Supabase Auth email | Magic-link sign-in for purchase/restore | Optional (only needed to pay/restore) | Transmitted | Supabase Auth | Supabase | Until deletion | Yes (gap: no in-app deletion yet) | No | Supabase Auth encryption |
| Auth UID/session | Supabase user id + session | Link entitlements to user | Optional | Transmitted | Supabase | Supabase | Until deletion | Yes (gap) | No | Supabase Auth |
| Payment reference | Paystack reference + transaction id | Verify purchase | Optional | Transmitted | Supabase transactions table | Paystack, Cloudflare Worker | As long as entitlement active | Yes (gap) | No | Server-side via Worker |
| Entitlement record | Product id, status, user id | Grant offline-saving access | Optional | Transmitted | Supabase entitlements table | Supabase | Until revoked/deleted | Yes (gap) | No | RLS on Supabase |
| Saved hymn titles | Bookmarked hymn titles | User's personal collection | Optional | Local | SharedPreferences | None | On device | Yes (clear app data) | No | Device storage |
| Offline hymn JSON | Full hymn content for offline | Offline reading (paid) | Optional | Local | Private JSON file (path_provider) | None | On device | Yes (clear app data) | No | Device private storage |
| Remote hymn numbers | Cached hymn numbers | Sync library state | Optional | Local | SharedPreferences | None | On device | Yes | No | Device storage |
| App version | Version string | Update check | No (app function) | Transmitted | Cloudflare Worker logs | Cloudflare | Session | No | No | HTTPS |
| Device/app install | Installation id | Update check | No | Transmitted | Cloudflare Worker logs | Cloudflare | Session | No | No | HTTPS |

## Third-Party Services
- **Supabase**: Auth (email magic-link), database (hymns, transactions, entitlements), realtime subscriptions. Public anon key embedded in app (by design, client-side readable).
- **Paystack**: Payment processing for ₦500 one-time offline access. Handled server-side via Cloudflare Worker; app does not call Paystack directly.
- **Cloudflare Workers**: Payment Worker (`fsf-hymn-payments.jtechcloud.workers.dev`) endpoints: /init, /webhook, /entitlement, /version. Also hosts the version check used by the app.
- **Google Play**: Potential distribution channel (not yet published).

## Authentication and Account Management
- No account required for free browsing/reading/searching.
- Supabase Auth with email magic-link only for purchase and restore.
- Passwords are not used; magic-link is the only auth method.
- No profile, no settings screen, no in-app account deletion.
- Compliance gap: no in-app account-deletion functionality exists.

## Payment and Entitlement Handling
- ₦500 one-time payment for lifetime offline-saving access.
- Paystack via Cloudflare Worker; Worker verifies webhook and writes to Supabase `transactions` and `entitlements`.
- Entitlement checked before allowing offline save.
- Refund/reversal revokes offline-saving entitlement; previously saved hymns remain readable on device.
- No Google Play Billing in current sideloaded distribution.

## Existing Account-Deletion Functionality
None. No in-app deletion endpoint, no deletion UI, no deletion API. Documented as a compliance gap.

## Existing Privacy-Related Disclosures
None found in the codebase. No privacy policy, terms of service, or deletion page exists in the app or admin dashboard.

## Brand Colours and Gradients (from lib/core/theme/tokens.dart)
- Background: #121212 (deep charcoal)
- Card/surface: #1B1B1D
- Input surface: #242426
- Border: #343235
- Primary: #800020 (deep burgundy)
- Wine: #A83250
- Highlight/accent: #D58B9B
- Foreground/text: #F5F0E8 (warm ivory)
- Muted text: #A5A1A0
- Gradient direction: deep charcoal → burgundy → charcoal

## Existing Logos and Image Assets
- assets/fsflogo.jpg — main FSF Hymn logo
- assets/fsflogo2.jpg — secondary logo (recommended for website header)
- assets/iconlogo.png — app icon
- assets/173387.jpg — splash/brand image

## Hymn Library (from lib/data/local_hymns.dart)
- 49 bundled local hymns with titles and lyrics
- Additional hymns available from Supabase `hymns` table
- Real hymn titles available for cover artwork generation

## Important Implementation Limitations
- No in-app account deletion (compliance gap for Google Play)
- No Google Play Billing (Paystack only, sideloaded distribution)
- No analytics, trackers, or crash reporting in the app
- No phone number, address, or company registration collected
- No personal data collected from free users (no account needed)
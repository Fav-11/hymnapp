# FSF Hymn — Google Play Compliance Report

## Deployed Website URL
**https://master.fsfhymn-website.pages.dev/**
(Also available at the unique deployment: https://df0242f8.fsfhymn-website.pages.dev)

## Google Play Privacy Requirements Supported

| Requirement | Status | Evidence |
|---|---|---|
| Privacy Policy publicly accessible | ✅ Yes | https://master.fsfhymn-website.pages.dev/privacy.html |
| Loads over HTTPS | ✅ Yes | Cloudflare Pages provides HTTPS by default |
| Works without login | ✅ Yes | No authentication required |
| Accessible internationally | ✅ Yes | No geoblocking |
| Ordinary readable webpage | ✅ Yes | HTML page, not PDF |
| Identifies FSF Hymn and developer | ✅ Yes | J-tech identified throughout |
| Explains data collected | ✅ Yes | Section 5 of Privacy Policy |
| Explains why information is used | ✅ Yes | Section 11 of Privacy Policy |
| Identifies third-party providers | ✅ Yes | Section 13 (Supabase, Paystack, Cloudflare) |
| Explains data sharing | ✅ Yes | Section 14 |
| Explains security practices | ✅ Yes | Section 15 |
| Explains data retention | ✅ Yes | Section 16 |
| Explains privacy rights | ✅ Yes | Section 18 |
| Explains deletion requests | ✅ Yes | Section 17 + /delete-account.html |
| Working privacy contact | ✅ Yes | support@jtechcloud.com |

## Data Categories Identified in the Application

| Category | Collected? | Transmitted? | Stored Where | Third Party | Deletable? |
|---|---|---|---|---|---|
| Email address | Optional (purchase only) | Yes | Supabase Auth | Supabase | Yes (via deletion page) |
| Auth user ID | Optional (purchase only) | Yes | Supabase | Supabase | Yes (via deletion page) |
| Payment reference | Optional (purchase only) | Yes | Supabase | Paystack, Cloudflare | Yes (via deletion page) |
| Entitlement record | Optional (purchase only) | Yes | Supabase | Supabase | Yes (via deletion page) |
| Saved hymn titles | Optional | No (local) | SharedPreferences (device) | None | Yes (clear app data) |
| Offline hymn content | Optional | No (local) | Private JSON file (device) | None | Yes (clear app data) |
| Cached hymn numbers | Optional | No (local) | SharedPreferences (device) | None | Yes (clear app data) |
| App version | Yes (update check) | Yes | Cloudflare Worker logs | Cloudflare | No |
| Device/install ID | Yes (update check) | Yes | Cloudflare Worker logs | Cloudflare | No |

## Third-Party Services

| Service | Purpose | Data Shared | Privacy Implications |
|---|---|---|---|
| Supabase | Auth (magic-link), database (hymns, transactions, entitlements) | Email, user ID, payment refs, entitlement | Encrypted, RLS enabled, public anon key embedded by design |
| Paystack | Payment processing for ₦500 offline access | Payment details (handled by Paystack directly) | PCI DSS compliant, app never sees card data |
| Cloudflare Workers | Backend for payment verification, version check | App version, payment webhooks | No personal data in version check; payment handled server-side |

## Account Deletion Status

**Not fully implemented.** Current state:

- ✅ External account-deletion webpage: `/delete-account.html`
- ✅ Functional deletion-request form (submits to Cloudflare Pages Function)
- ✅ Clear explanation of what happens to data
- ✅ Retention explanation for legal/fraud reasons
- ❌ In-app account deletion: NOT implemented (compliance gap)
- ❌ Automated Supabase account deletion: NOT yet wired (function logs request; owner must configure email/Supabase deletion)

The deletion form submits to `/api/delete-account` (Cloudflare Pages Function) which logs the request. The owner must configure:
1. Email notification to J-tech when a deletion request arrives
2. Automated Supabase account deletion (requires Supabase service-role key, must NOT be in frontend)

## Privacy Policy Accuracy

The Privacy Policy accurately reflects:
- No personal data collected from free users
- Optional email-only auth for purchase/restore
- Paystack handles payment details directly
- Supabase stores auth and entitlement records
- Local storage for saved hymns and offline content
- No analytics, trackers, or crash reporting

## Outstanding Compliance Gaps

1. **In-app account deletion** — The Android app has no deletion UI or endpoint. Google Play requires a readily discoverable in-app deletion option where the implementation supports it. The external page alone does not satisfy this.

2. **Automated deletion backend** — The `/api/delete-account` function logs requests but does not automatically delete Supabase accounts. Owner must wire this to Supabase (using a service-role key kept server-side only).

3. **Google Play Billing** — If a Play-distributed version charges for offline access, Paystack cannot replace Google Play Billing without a documented exception.

4. **Data Safety form** — Not yet completed. Owner must fill out Play Console Data Safety based on the inventory above.

5. **Support email confirmation** — support@jtechcloud.com is used but should be verified as the owner's actual working email.

## Owner Actions Required

1. Verify support@jtechcloud.com is a working email address
2. Configure email notification for deletion requests (or manually check Pages Function logs)
3. Wire the deletion endpoint to Supabase for automated account deletion
4. Add in-app account deletion to the Android app
5. Complete Google Play Data Safety form in Play Console
6. Complete Google Play Target Audience and Content declaration
7. Verify Google Play Billing compliance if distributing via Play Store with paid features
8. Consider legal review of Privacy Policy and Terms of Service

## Legal Document URLs

- Privacy Policy: https://master.fsfhymn-website.pages.dev/privacy.html
- Terms of Service: https://master.fsfhymn-website.pages.dev/terms.html
- Account Deletion: https://master.fsfhymn-website.pages.dev/delete-account.html
- Contact/Support: https://master.fsfhymn-website.pages.dev/support.html
- About: https://master.fsfhymn-website.pages.dev/about.html
- FAQ: https://master.fsfhymn-website.pages.dev/faq.html
- Features: https://master.fsfhymn-website.pages.dev/features.html

# FSF Hymn — Google Play Preparation Checklist

## Store Listing Information

| Item | Status | Value / Notes |
|---|---|---|
| Privacy Policy URL | ✅ Ready | https://master.fsfhymn-website.pages.dev/privacy.html |
| Account-deletion URL | ✅ Ready | https://master.fsfhymn-website.pages.dev/delete-account.html |
| Support email | ⚠️ Verify | support@jtechcloud.com (confirm this is a working inbox) |
| Website URL | ✅ Ready | https://master.fsfhymn-website.pages.dev/ |
| App name | — | FSF Hymn |
| Developer name | — | J-tech |

## Data Safety Form (Play Console)

Based on the actual codebase investigation:

| Data Safety Question | Answer | Source |
|---|---|---|
| Does the app collect or share personal data? | Yes (optional, for purchase only) | Email via Supabase Auth |
| Is data collected optionally or required? | Optional | Account not required for free use |
| Data types collected | Email, auth ID, payment ref, entitlement | Supabase, Paystack |
| Data types shared | None for marketing | Shared only with service providers |
| Ephemeral processing? | No | — |
| Account deletion available? | External only | In-app deletion is a gap |
| Third-party SDKs collect data? | Supabase, Paystack, Cloudflare | See findings |

**Do not submit guesses as verified declarations.** The owner must complete the Data Safety form in Play Console using the inventory in docs/FINDINGS.md.

## Target Audience and Content

| Item | Status | Notes |
|---|---|---|
| Target audience | ⚠️ Flag for owner | General audience (Christian hymns); not specifically for children |
| Content rating | — | To be completed in Play Console |
| Ads declaration | — | No ads in the app |
| App access instructions | — | All content accessible without account |
| Sensitive permissions | — | No sensitive permissions requested |

## Billing Compliance (if distributing via Play Store)

⚠️ **Important:** If the Play-distributed version charges ₦500 for offline access:
- Google Play Billing is required for digital content/subscriptions
- Paystack cannot replace Google Play Billing without a documented exception
- The current sideloaded distribution uses Paystack — this is acceptable for sideloading but NOT for Play Store

## Content Rating Questionnaire

To be completed in Play Console based on actual app content:
- Christian hymn lyrics (religious content)
- No violence, no sexual content, no gambling, no drugs
- No user-generated content
- No interactive elements (no chat, no social features)

## Items Still Requiring Owner Involvement

1. Verify support@jtechcloud.com is an active, monitored inbox
2. Complete Data Safety form in Play Console
3. Complete Target Audience and Content declaration
4. Complete Content Rating questionnaire
5. Determine if Google Play Billing applies to the Play-distributed version
6. Add in-app account deletion to the Android app (compliance gap)
7. Consider legal review of Privacy Policy and Terms of Service

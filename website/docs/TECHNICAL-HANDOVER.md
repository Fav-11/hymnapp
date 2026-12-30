# FSF Hymn Website — Technical Handover

## Project Structure

```
website/
├── index.html              # Homepage with 3D hero
├── about.html              # About page
├── features.html           # Features page
├── faq.html                # FAQ page
├── support.html            # Contact & Support page
├── privacy.html            # Privacy Policy
├── terms.html              # Terms of Service
├── delete-account.html     # Account Deletion page
├── assets/                 # Logo images (fsflogo.jpg, fsflogo2.jpg, iconlogo.png)
├── src/
│   ├── css/main.css        # Brand design system + component styles
│   └── js/hero.js          # Three.js 3D hymn-book hero
├── functions/
│   └── api/
│       └── delete-account.js  # Cloudflare Pages Function for deletion requests
├── public/
│   └── _headers            # Security headers
├── dist/                   # Build output (deployed to Cloudflare Pages)
├── package.json
├── tailwind.config.js
├── postcss.config.js
├── vite.config.js
└── wrangler.toml
```

## Technologies Used

- HTML5, CSS3 (Tailwind CSS via PostCSS)
- Vanilla JavaScript (no framework)
- Three.js r160 (3D hero, loaded via CDN importmap)
- Vite (build tool)
- Cloudflare Pages (hosting)
- Cloudflare Pages Functions (delete-account API)
- Google Fonts (Inter, Libre Caslon Display)

## Brand Design Tokens (from FSF Hymn app)

| Token | Value |
|---|---|
| Primary | #800020 (burgundy) |
| Wine | #A83250 |
| Highlight | #D58B9B |
| Background | #121212 (charcoal) |
| Card/Surface | #1B1B1D |
| Border | #343235 |
| Text primary | #F5F0E8 (warm ivory) |
| Text muted | #A5A1A0 |
| Display font | Libre Caslon Display |
| Body font | Inter |

## How to Run Locally

```bash
cd website
npm install
npm run dev   # Starts Vite dev server on http://localhost:5173
```

## How to Build

```bash
cd website
npm run build   # Outputs to dist/
```

## How to Deploy

```bash
cd website
wrangler pages deploy dist --project-name=fsfhymn-website \
  --account-id=bffc99955884e8ee4fbf2e898603d4d4
```

The project is deployed at: https://master.fsfhymn-website.pages.dev/

## How to Update Legal Pages

Edit the HTML files in the website root (privacy.html, terms.html, delete-account.html) and redeploy. Legal content is self-contained in each file — no CMS or database needed.

## How to Update the Homepage

Edit index.html for copy and structure. Edit src/css/main.css for design tokens and styles. Edit src/js/hero.js for the Three.js 3D book arrangement (book count, spring constants, colors, interaction).

## How to Update Download Links

The download button (#download-btn) is currently disabled with text "Coming to Google Play soon". Update the href and text in index.html when the APK or Play Store link is available.

## How to Manage Contact and Deletion Requests

- Contact form: support@jtechcloud.com (mailto link, no backend form)
- Deletion requests: Submitted via /delete-account.html → POST /api/delete-account → Cloudflare Pages Function logs the request
- **Owner action:** Configure email notification for deletion requests and/or wire to Supabase for automated account deletion

## Cloudflare Configuration

- Project name: fsfhymn-website
- Account ID: bffc99955884e8ee4fbf2e898603d4d4
- Production URL: https://master.fsfhymn-website.pages.dev/
- Pages Function: functions/api/delete-account.js (handles POST /api/delete-account)
- Security headers: public/_headers (copied to dist on build)

## Important Notes

- No secrets, API keys, or credentials are stored in frontend code
- The deletion function does NOT contain Supabase service-role keys
- No analytics, trackers, or third-party scripts (except Google Fonts and Three.js CDN)
- The 3D hero has a WebGL fallback for unsupported devices
- Reduced-motion preference is respected

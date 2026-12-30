/**
 * FSF Hymn payment Worker.
 *
 * Endpoints:
 *   POST /init             Start a Paystack checkout for a signed-in user.
 *   POST /webhook          Paystack webhook: verify signature, grant entitlement.
 *   GET  /entitlement      Check the caller's entitlement.
 *   GET  /version          App version manifest for in-app updates.
 *   POST /account/delete   Delete the caller's own account (secure, server-side).
 *
 * Secrets (Wrangler secrets, never committed):
 *   PAYSTACK_SECRET_KEY        Paystack secret key (sk_...).
 *   SUPABASE_SERVICE_ROLE_KEY  Supabase service role key (bypasses RLS).
 *
 * Product: fsf_hymn_offline_access — one-time NGN 500.00 (50000 kobo), lifetime.
 */

const PRODUCT_ID = 'fsf_hymn_offline_access';
const AMOUNT_KOBO = 50000;
const CURRENCY = 'NGN';
const REFERENCE_PREFIX = 'fsfoa-';

const SUPABASE_URL = 'https://vcqrzjucroamwkwtqeqi.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZjcXJ6anVjcm9hbXdrd3RxZXFpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE3MTY5OTUsImV4cCI6MjA2NzI5Mjk5NX0.7fD_nuT7QgTkYP7vHskKvk8QIpQEd2QMzHgYCJLNu5s';

// In-app update manifest. Update this when you cut a new GitHub release.
// The `buildNumber` must match pubspec.yaml's version (e.g. 1.0.0+1 → 1).
// The `url` is the GitHub release asset download URL for that tag.
const UPDATE_MANIFEST = {
  version: '1.1.1',
  buildNumber: 3,
  url:
    'https://github.com/Fav-11/hymnapp/releases/download/v1.1.1/app-release.apk',
  notes: 'Settings tab, secure account deletion with entitlement revocation, Privacy Policy and Terms links, support email update, and offline-hymn management in the Saved tab.',
  mandatory: true,
};

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    try {
      if (request.method === 'POST' && url.pathname === '/init') {
        return await handleInit(request, env);
      }
      if (request.method === 'POST' && url.pathname === '/webhook') {
        return await handleWebhook(request, env);
      }
      if (request.method === 'GET' && url.pathname === '/entitlement') {
        return await handleEntitlement(request, env);
      }
      if (request.method === 'GET' && url.pathname === '/version') {
        return await handleVersion(request, env);
      }
      if (request.method === 'POST' && url.pathname === '/account/delete') {
        return await handleAccountDelete(request, env);
      }
      return json({ error: 'not_found' }, 404);
    } catch (err) {
      return json({ error: 'internal', detail: String(err) }, 500);
    }
  },
};

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'content-type': 'application/json',
      // Mobile clients do not enforce CORS; this only helps web debugging.
      'access-control-allow-origin': '*',
    },
  });
}

async function handleVersion(request, env) {
  return json({
    version: UPDATE_MANIFEST.version,
    buildNumber: UPDATE_MANIFEST.buildNumber,
    url: UPDATE_MANIFEST.url,
    notes: UPDATE_MANIFEST.notes,
    mandatory: UPDATE_MANIFEST.mandatory,
  });
}

/** Verifies the Supabase access token and returns { id, email } or null. */
async function getUser(request, env) {
  const auth = request.headers.get('authorization') ?? '';
  const token = auth.startsWith('Bearer ') ? auth.slice(7) : '';
  if (!token) return null;
  const res = await fetch(`${SUPABASE_URL}/auth/v1/user`, {
    headers: {
      apikey: SUPABASE_ANON_KEY,
      authorization: `Bearer ${token}`,
    },
  });
  if (!res.ok) return null;
  const user = await res.json();
  return { id: user.id, email: user.email };
}

/** Runs a SQL-shaped REST call against Supabase with the service role. */
function supabase(env, path, init = {}) {
  return fetch(`${SUPABASE_URL}/rest/v1/${path}`, {
    ...init,
    headers: {
      apikey: env.SUPABASE_SERVICE_ROLE_KEY,
      authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
      'content-type': 'application/json',
      ...(init.headers ?? {}),
    },
  });
}

// ---------------------------------------------------------------- POST /init

async function handleInit(request, env) {
  if (!env.PAYSTACK_SECRET_KEY || !env.SUPABASE_SERVICE_ROLE_KEY) {
    return json({ error: 'worker_not_configured' }, 500);
  }

  const user = await getUser(request, env);
  if (!user) return json({ error: 'unauthorized' }, 401);
  if (!user.email) return json({ error: 'no_email' }, 400);

  // Already entitled? Nothing to buy.
  const entRes = await supabase(
    env,
    `entitlements?user_id=eq.${user.id}&product_id=eq.${PRODUCT_ID}&select=status`,
  );
  const entitlements = entRes.ok ? await entRes.json() : [];
  if (entitlements.some((e) => e.status === 'active')) {
    return json({ already_entitled: true }, 200);
  }

  // Create a fresh Paystack transaction.
  const reference = `${REFERENCE_PREFIX}${crypto.randomUUID()}`;
  const paystackRes = await fetch('https://api.paystack.co/transaction/initialize', {
    method: 'POST',
    headers: {
      authorization: `Bearer ${env.PAYSTACK_SECRET_KEY}`,
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      email: user.email,
      amount: AMOUNT_KOBO,
      currency: CURRENCY,
      reference,
      metadata: { user_id: user.id, product_id: PRODUCT_ID },
    }),
  });
  const paystack = await paystackRes.json();
  if (!paystackRes.ok || paystack.status !== true) {
    return json({ error: 'paystack_init_failed', detail: paystack.message }, 502);
  }

  // Record the pending transaction.
  await supabase(env, 'transactions', {
    method: 'POST',
    headers: { prefer: 'return=minimal' },
    body: JSON.stringify({
      user_id: user.id,
      product_id: PRODUCT_ID,
      paystack_reference: reference,
      amount_kobo: AMOUNT_KOBO,
      currency: CURRENCY,
      status: 'pending',
    }),
  });

  return json({ authorization_url: paystack.data.authorization_url, reference });
}

// -------------------------------------------------------------- POST /webhook

async function handleWebhook(request, env) {
  if (!env.PAYSTACK_SECRET_KEY || !env.SUPABASE_SERVICE_ROLE_KEY) {
    return json({ error: 'worker_not_configured' }, 500);
  }

  const rawBody = await request.text();

  // Verify the HMAC-SHA512 signature with the Paystack secret key.
  const signature = request.headers.get('x-paystack-signature') ?? '';
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(env.PAYSTACK_SECRET_KEY),
    { name: 'HMAC', hash: 'SHA-512' },
    false,
    ['sign'],
  );
  const mac = await crypto.subtle.sign('HMAC', key, enc.encode(rawBody));
  const expected = [...new Uint8Array(mac)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
  if (signature !== expected) return json({ error: 'invalid_signature' }, 401);

  const event = JSON.parse(rawBody);

  if (event.event === 'charge.success') {
    const d = event.data ?? {};
    // Only trust the exact amount and currency.
    if (d.amount !== AMOUNT_KOBO || d.currency !== CURRENCY) {
      return json({ received: true, note: 'amount/currency mismatch ignored' });
    }
    await grantEntitlement(env, d.reference, event);
    return json({ received: true });
  }

  if (event.event === 'refund.processed') {
    const reference = event.data?.transaction?.reference;
    if (reference) await revokeEntitlement(env, reference, event);
    return json({ received: true });
  }

  return json({ received: true, note: 'event ignored' });
}

/** Idempotently marks the transaction successful and grants the entitlement. */
async function grantEntitlement(env, reference, rawEvent) {
  const res = await supabase(
    env,
    `transactions?paystack_reference=eq.${reference}&select=id,user_id,status,product_id,amount_kobo,currency`,
  );
  const rows = res.ok ? await res.json() : [];
  const tx = rows[0];
  if (!tx) return; // Unknown reference: ignore.
  if (tx.status === 'success') return; // Already granted — idempotent.
  if (tx.amount_kobo !== AMOUNT_KOBO || tx.currency !== CURRENCY) return;

  await supabase(env, `transactions?id=eq.${tx.id}`, {
    method: 'PATCH',
    headers: { prefer: 'return=minimal' },
    body: JSON.stringify({ status: 'success', raw_event: rawEvent, updated_at: new Date().toISOString() }),
  });

  // Upsert the entitlement; a second payment never resets it.
  await supabase(env, 'entitlements?on_conflict=user_id,product_id', {
    method: 'POST',
    headers: { prefer: 'resolution=merge-duplicates,return=minimal' },
    body: JSON.stringify({
      user_id: tx.user_id,
      product_id: tx.product_id,
      status: 'active',
      source_reference: reference,
      updated_at: new Date().toISOString(),
    }),
  });
}

/** Marks the transaction reversed and revokes the entitlement. */
async function revokeEntitlement(env, reference, rawEvent) {
  const res = await supabase(
    env,
    `transactions?paystack_reference=eq.${reference}&select=id,user_id,product_id,status`,
  );
  const rows = res.ok ? await res.json() : [];
  const tx = rows[0];
  if (!tx) return;

  await supabase(env, `transactions?id=eq.${tx.id}`, {
    method: 'PATCH',
    headers: { prefer: 'return=minimal' },
    body: JSON.stringify({ status: 'reversed', raw_event: rawEvent, updated_at: new Date().toISOString() }),
  });

  await supabase(
    env,
    `entitlements?user_id=eq.${tx.user_id}&product_id=eq.${tx.product_id}`,
    {
      method: 'PATCH',
      headers: { prefer: 'return=minimal' },
      body: JSON.stringify({ status: 'revoked', updated_at: new Date().toISOString() }),
    },
  );
}

// ---------------------------------------------------------- GET /entitlement

async function handleEntitlement(request, env) {
  if (!env.SUPABASE_SERVICE_ROLE_KEY) {
    return json({ error: 'worker_not_configured' }, 500);
  }
  const user = await getUser(request, env);
  if (!user) return json({ error: 'unauthorized' }, 401);

  const res = await supabase(
    env,
    `entitlements?user_id=eq.${user.id}&product_id=eq.${PRODUCT_ID}&select=status`,
  );
  const entitlements = res.ok ? await res.json() : [];
  const active = entitlements.some((e) => e.status === 'active');
  return json({ active, product_id: PRODUCT_ID });
}

// ------------------------------------------------- POST /account/delete

/**
 * Deletes the caller's own account and revokes their offline entitlement.
 *
 * Auth: the caller's Supabase access token (Bearer). The user id always
 * comes from the token — a client-supplied id is never trusted, so users
 * can only delete their own account.
 *
 * No refund is initiated here. Refunds/reversals are a separate Paystack
 * operation, handled by the refund.processed webhook path below.
 *
 * The steps run in a fail-closed order and each one is idempotent, so a
 * retry after a partial failure is always safe:
 *   1. Revoke the offline-access entitlement. If every later step fails,
 *      the account is left alive but with no active entitlement.
 *   2. Archive the user's payment transactions without personal data. The
 *      rows in `transactions` are removed by the cascade in step 3; Paystack
 *      remains the system of record for the money itself.
 *   3. Delete the Supabase auth user with the admin API (service role).
 *      The foreign keys on `transactions` and `entitlements` are
 *      `on delete cascade`, so the linked rows are removed with it.
 *      404 simply means an earlier attempt already deleted it.
 */
async function handleAccountDelete(request, env) {
  if (!env.SUPABASE_SERVICE_ROLE_KEY) {
    return json({ error: 'worker_not_configured' }, 500);
  }

  const user = await getUser(request, env);
  if (!user) return json({ error: 'unauthorized' }, 401);

  // 1. Revoke the entitlement (idempotent: patching an already-revoked or
  //    missing row changes nothing).
  const revokeRes = await supabase(
    env,
    `entitlements?user_id=eq.${user.id}&product_id=eq.${PRODUCT_ID}`,
    {
      method: 'PATCH',
      headers: { prefer: 'return=minimal' },
      body: JSON.stringify({
        status: 'revoked',
        updated_at: new Date().toISOString(),
      }),
    },
  );
  if (!revokeRes.ok) return json({ error: 'revoke_failed' }, 502);

  // 2. Archive this user's transactions without personal data (no email,
  //    no raw webhook payload, no user id — only a SHA-256 hash of the id
  //    for reconciliation). Fails closed: the account is not deleted unless
  //    the financial records are preserved first.
  const txRes = await supabase(
    env,
    `transactions?user_id=eq.${user.id}&select=paystack_reference,product_id,amount_kobo,currency,status,created_at,updated_at`,
  );
  if (!txRes.ok) return json({ error: 'archive_failed' }, 500);
  const rows = await txRes.json();
  if (rows.length > 0) {
    const userHash = await sha256Hex(user.id);
    const archiveRes = await supabase(
      env,
      'anonymized_transactions?on_conflict=paystack_reference',
      {
        method: 'POST',
        headers: { prefer: 'resolution=ignore-duplicates,return=minimal' },
        body: JSON.stringify(rows.map((tx) => ({ ...tx, user_hash: userHash }))),
      },
    );
    if (!archiveRes.ok) return json({ error: 'archive_failed' }, 500);
  }

  // 3. Delete the auth user via the admin API. Cascades clean up the
  //    `transactions` and `entitlements` rows.
  const delRes = await fetch(`${SUPABASE_URL}/auth/v1/admin/users/${user.id}`, {
    method: 'DELETE',
    headers: {
      apikey: env.SUPABASE_SERVICE_ROLE_KEY,
      authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
    },
  });
  if (!delRes.ok && delRes.status !== 404) {
    return json({ error: 'delete_user_failed' }, 502);
  }

  return json({ deleted: true });
}

/** SHA-256 of a string as lowercase hex, for pseudonymous audit linkage. */
async function sha256Hex(value) {
  const digest = await crypto.subtle.digest(
    'SHA-256',
    new TextEncoder().encode(value),
  );
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

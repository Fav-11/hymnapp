/**
 * FSF Hymn — Account Deletion
 * Cloudflare Pages Function: POST /api/delete-account
 *
 * Account deletion has been removed from the website. Deletion is handled
 * inside the Android app via a delete-account button.
 *
 * Manual steps for the owner to process a deletion request received by email:
 *
 * 1. Receive deletion request by email at support@jtechcloud.com
 * 2. Verify the email address against Supabase Auth records
 * 3. Delete the user's Supabase account (use Supabase service-role key server-side)
 * 4. Delete the user's payment reference and entitlement record from the database
 * 5. Send a confirmation email to the user
 * 6. Tell the user to clear app data or uninstall to remove local saved hymns
 *
 * Never store the Supabase service-role key in frontend code.
 */

export async function onRequestPost(context) {
  return new Response(
    JSON.stringify({
      error: 'Account deletion is handled in the app, not on this website.',
    }),
    { status: 410, headers: { 'Content-Type': 'application/json' } }
  );
}

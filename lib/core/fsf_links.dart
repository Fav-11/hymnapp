/// Official FSF Hymn web links, kept in one place so they are easy to
/// update when the website changes.
///
/// The website is deployed on Cloudflare Pages (project `fsfhymn-website`).
/// Both legal pages were verified live on 2026-12-29.
class FsfLinks {
  FsfLinks._();

  /// The official FSF Hymn website.
  static const String website = 'https://fsfhymn-website.pages.dev/';

  /// Published Privacy Policy on the website.
  static const String privacyPolicy = '$website/privacy.html';

  /// Published Terms of Service on the website.
  static const String termsOfService = '$website/terms.html';

  /// Official support inbox for the app's Contact Support option.
  static const String supportEmail = 'jtech.customer.support@gmail.com';

  /// mailto: URI for the support inbox.
  static Uri get supportEmailUri =>
      Uri(scheme: 'mailto', path: supportEmail);
}

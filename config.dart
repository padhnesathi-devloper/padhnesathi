/// Central place for anything environment-specific.
///
/// [apiBaseUrl] must point at the `api.php` file you upload to the
/// website (see /server/api.php in this package, and README_BUILD.md
/// for the one-line install step). Everything the app shows — videos,
/// notes, MCQs, subjects, prices — is fetched live from this endpoint,
/// so editing content on the website is reflected in the app the next
/// time a screen loads or is pulled-to-refresh. Nothing is bundled
/// into the app itself.
class AppConfig {
  static const String siteBaseUrl = 'https://dipim.com.np';
  static const String apiBaseUrl = '$siteBaseUrl/api.php';
}

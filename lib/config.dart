/// App-wide settings that depend on where the app and its web page live.
/// Change them here before publishing if the site address changes.
library;

/// Public web page that opens shared recipes (also hosts the privacy policy).
/// Shared links look like `$kShareBaseUrl#<recipe data>`; the data never
/// reaches a server because it sits after `#`.
const String kSiteUrl = 'https://yarnix-sketch.github.io/kuhtyk';
const String kShareBaseUrl = '$kSiteUrl/r/';
const String kPrivacyUrl = '$kSiteUrl/privacy.html';

/// Custom scheme that always opens the app: kuhtyk://r#<data>.
const String kAppScheme = 'kuhtyk';

/// Android package / iOS bundle id.
const String kAppId = 'ua.kuhtyk.app';
const String kPlayStoreUrl = 'https://play.google.com/store/apps/details?id=$kAppId';

/// Web OAuth client id from Google Cloud Console, needed on Android for
/// Google Drive backup. Pass with --dart-define=GOOGLE_SERVER_CLIENT_ID=...
const String kGoogleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  // Web OAuth client of Google Cloud project "kuhtyk" (public, not a secret).
  defaultValue: '678542304477-2gl45iiliss7kas827f62c8quk1jhsdo.apps.googleusercontent.com',
);

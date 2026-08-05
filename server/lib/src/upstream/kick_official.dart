/// Bridge to Kick's official public API (`api.kick.com/public/v1`).
///
/// Requires a Kick Developer App (client_id + client_secret, plus a redirect
/// URI for OAuth 2.1 PKCE flows) from kick.com/settings/developer. Everything
/// it unlocks (send chat, moderation, follows, rewards, events) is out of v1
/// scope, so this module is stubbed. Wire it up when credentials are available
/// and the scope expands.
library;

class KickOfficialClient {
  KickOfficialClient({this.clientId, this.clientSecret});

  /// From kick.com/settings/developer.
  final String? clientId;
  final String? clientSecret;

  bool get isConfigured =>
      clientId != null && clientId!.isNotEmpty &&
      clientSecret != null && clientSecret!.isNotEmpty;

  Never _unavailable() {
    throw StateError(
      'KickOfficialClient is not configured. Add a Kick Developer App '
      '(client_id/secret) or use the unauthenticated RE bridge.',
    );
  }

  Future<String> introspectToken() => _unavailable();
}

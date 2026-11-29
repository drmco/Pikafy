# Pikafy

Pikafy is an early beta music-discovery app built with Flutter.

## Current beta features

- Supabase email/password account authentication
- Search for songs, artists, and YouTube playlists
- Lyrics lookup through LRCLIB
- AMOLED black, custom-colour, Liquid Glass, compact-layout, and reduced-motion settings
- Theme preferences saved locally on the device

## Important limitations

- **No audio playback is currently implemented.** YouTube Data API provides metadata and search results, not a licensed music-streaming service.
- The Albums tab searches YouTube playlists. Results may not be official albums.
- Search coverage depends on YouTube Data API availability and quota.
- Lyrics availability depends on LRCLIB.
- Theme settings are local to each device; cloud theme sync is not implemented.
- This is a beta, not an Apple Music or Spotify replacement.

## Backend

- Supabase handles authentication and database services.
- A Cloudflare Worker proxies Supabase requests.
- Never put a Supabase service-role key in the app.
- The YouTube API key is currently supplied at build time and can be extracted from a distributed APK. Restrict it to YouTube Data API v3 and monitor quota before public distribution.

## Build

GitHub Actions builds the Android APK on pushes to main.

The Android application ID is `com.drmco.pikafy`.

## Privacy

Read [PRIVACY.md](PRIVACY.md). A monitored developer support email must be added to the policy before public distribution.

## Release status

Pikafy is not yet ready for a Google Play production release. Before that release, the developer must complete signing and Play Console setup, test signup/login and account isolation on real devices, review API key restrictions and quota protection, add final store assets, and verify the privacy/data-safety declarations.

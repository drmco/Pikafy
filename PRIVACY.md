# Pikafy Privacy Policy

**Last updated: 29 November 2026**

Pikafy is currently a beta music-discovery app. This policy describes the data handled by the current beta build.

## Information Pikafy handles

- **Account information:** When you create an account or sign in, your email address and authentication data are processed by Supabase Auth.
- **Search requests:** Song, artist, and playlist search terms are sent to the YouTube Data API through the app's current integration.
- **Lyrics requests:** When you request lyrics, the selected track title and artist/channel name are sent to LRCLIB.
- **Appearance settings:** Theme and display preferences are stored locally on your device using Android app storage.

The current beta does not provide audio streaming, and it does not currently send listening history or playlists from the app interface to the Pikafy database.

## Service providers

Pikafy currently relies on Supabase for account authentication and backend services, Cloudflare Workers as a network proxy for Supabase requests, Google YouTube Data API for music-related search metadata, and LRCLIB for lyrics lookup. These providers process requests under their own terms and privacy policies.

## Sharing and advertising

Pikafy does not currently sell personal information or include in-app advertising. Data is sent to the providers listed above when you use the related features.

## Retention and account deletion

Account information is retained by Supabase while the account exists. The beta does not yet include an in-app account deletion control. For account deletion or privacy questions, contact the developer using the support contact published with the app.

## Children's privacy

Pikafy is not designed to collect personal information from children under 13. If you believe a child under 13 has created an account, contact the developer using the support contact published with the app.

## Security

Pikafy uses Supabase authentication and database row-level security for supported account data. No internet service can guarantee absolute security. Do not reuse passwords from other services.

## Changes

This policy may change as Pikafy adds features. The latest version will be published in this repository.

## Contact

**Before public distribution, the developer must publish and insert a monitored support email address here.**

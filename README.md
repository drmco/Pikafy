# iPod

A Flutter Android companion with a realistic classic iPod-inspired body, click wheel, wired earphones illustration, and YouTube music-category search.

## Features
- Classic silver iPod-inspired device design.
- Wired earphones illustration.
- Search YouTube's Music video category (category ID 10).
- Track title, channel and thumbnail results.
- Opens selected tracks in the official YouTube app or website.
- YouTube API key is entered inside the app and stored with Android secure storage.

## Configure
Open the app, tap Settings, and enter a YouTube Data API v3 key. The key is stored locally using Android secure storage and is not committed to this repository or embedded by the build workflow.

## Important
- YouTube Data API returns search metadata; it is not an audio-streaming API.
- Music-category filtering is best-effort and does not guarantee every result is a song.
- Playback opens YouTube externally. This app does not extract or rebroadcast YouTube audio.

## Build
GitHub Actions builds a release APK on pushes to main or manual workflow dispatch. Download the `ipod-release-apk` artifact from the workflow run.

Android application ID: `com.drmco.ipod`.

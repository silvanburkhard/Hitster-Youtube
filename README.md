# Hitster YouTube

A Flutter companion app for the [Hitster](https://hitstergame.com/) card game. Scan a card's QR code and instantly play the matching song from YouTube.

## Features

- 📷 **QR Code Scanning** — Scan Hitster cards directly with your camera
- 🔍 **Local Database Lookup** — Matches scanned codes against a local SQLite database, with normalized and fallback matching (protocol/www/trailing-slash agnostic, falls back to card number)
- 🎵 **YouTube Audio Streaming** — Streams the matching track using `youtube_explode_dart` with a multi-client fallback chain for reliable playback
- 🔒 **Background Playback** — Full lock screen and notification media controls via `audio_service`
- 🔗 **Flexible URL Parsing** — Handles `youtu.be` links, timestamped URLs, and YouTube Music URLs

## Tech Stack

- **Framework**: Flutter
- **YouTube extraction**: `youtube_explode_dart`
- **Local storage**: SQLite (`sqflite`)
- **Audio**: `just_audio` + `audio_service`

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed
- A connected device or emulator

### Installation

```bash
git clone <repository-url>
cd hitster-youtube
flutter pub get
flutter run
```

## How It Works

1. Scan the QR code on a Hitster card
2. The app looks up the corresponding entry in a local SQLite database
3. The matching YouTube video ID is extracted and streamed as audio
4. Playback continues in the background with full lock screen controls

## Known Issues

- The `android` YouTube client is intentionally excluded from the fallback chain due to 403 errors on audio-only streams caused by PO-token requirements. The app currently falls back through `androidVr`, `ios`, `safari`, and `tv` clients instead.

## Status

🚧 This project is currently in **beta**. Feedback and bug reports are welcome!

## License

_Add your license here._

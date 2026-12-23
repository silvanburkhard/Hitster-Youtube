<p align="center">
  <img src="docs/images/banner.png" alt="Hitster YouTube: scan a card, hear the song, guess the year" width="100%">
</p>

<p align="center">
  <a href="https://github.com/silvanburkhard/Hitster-Youtube/releases"><img src="https://img.shields.io/github/v/release/silvanburkhard/Hitster-Youtube?include_prereleases&label=release&color=FF2B6D" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/status-beta-6A2673" alt="Status: beta">
  <img src="https://img.shields.io/badge/Android-7.0%2B-3F3B8B?logo=android&logoColor=white" alt="Android 7.0 or newer">
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Built with Flutter">
</p>

<p align="center">
  A companion app for the <a href="https://hitstergame.com/">Hitster</a> card game.<br>
  Scan a card's QR code and play the matching song from YouTube. The interface is in German.
</p>

<p align="center">
  <a href="https://github.com/silvanburkhard/Hitster-Youtube/releases"><b>Download</b></a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#development">Development</a> ·
  <a href="#known-limitations">Known limitations</a>
</p>

## Screenshots

| Start | Scan | Listen | Settings |
| :---: | :---: | :---: | :---: |
| <img src="docs/images/home.png" alt="Start screen" width="200"> | <img src="docs/images/scanner.png" alt="QR code scanner with a card in the frame" width="200"> | <img src="docs/images/player.png" alt="Player with pause button and covered video" width="200"> | <img src="docs/images/settings.png" alt="Settings" width="200"> |

## Features

| | |
| --- | --- |
| 📷 **QR code scanning** | Scan cards with the camera, with a torch button and optional vibration |
| 🔍 **Card database** | Over 45,000 cards from more than 30 countries and regions, bundled with the app |
| 🎵 **YouTube playback** | The official YouTube player, with the video covered so it doesn't give away the answer |
| 💡 **Show solution** | Reveals the year, title, artist and video at the tap of a button |
| ⏱️ **Play time per song** | Pause after 15, 30 or 60 seconds, or play the whole song |
| 📶 **Offline detection** | Tells you when the connection drops and continues once it is back |

## Installation

Download the APK from the [releases page](https://github.com/silvanburkhard/Hitster-Youtube/releases) and open it on your Android device. You may have to allow installing apps from unknown sources.

There is no prebuilt iOS version. You can build it yourself with Xcode.

## How It Works

1. Scan the QR code on the back of a Hitster card.
2. The app looks up the address in the bundled SQLite database. Apart from `http://` or `https://`, it has to match exactly.
3. The matching YouTube video loads behind a cover and starts playing.
4. Tap "Lösung zeigen" to check your answer, or "Nächste Karte" to scan the next card.

## Development

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.12.2 or newer, and a connected device or emulator.

```bash
git clone https://github.com/silvanburkhard/Hitster-Youtube.git
cd Hitster-Youtube
flutter pub get
flutter run
```

Run the checks:

```bash
flutter analyze
flutter test
```

Build the release APK, which ends up in `build/app/outputs/flutter-apk/app-release.apk`:

```bash
flutter build apk --release
```

### Tech Stack

- **Framework**: Flutter
- **Scanner**: `mobile_scanner`
- **Playback**: `youtube_player`
- **Card database**: SQLite (`sqflite`)
- **Settings**: `shared_preferences`

### Card Database

The app reads `assets/hitster-de.db`. After changing that file, increase `_assetDbVersion` in `lib/services/database_helper.dart`. Otherwise existing installations keep their old copy.

The `song_liste` folder contains the song list as Excel and CSV files, plus PDFs with QR codes for testing.

## Known Limitations

- An internet connection is required.
- There is no background playback.
- Some videos can't be embedded or are no longer available. The app then shows an error and offers to open the video in YouTube.
- Not every link in the database has been verified. Unverified entries have the status `offen` in the song list.
- The year may differ from the one on the card. The card always wins.

## Status

🚧 This project is currently in **beta**. Feedback and bug reports are welcome in the [issues](https://github.com/silvanburkhard/Hitster-Youtube/issues).

<sub>This is an unofficial fan project and is not affiliated with Hitster or YouTube.</sub>

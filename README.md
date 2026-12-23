# Hitster YouTube

A Flutter companion app for the [Hitster](https://hitstergame.com/) card game. Scan a card's QR code and play the matching song from YouTube. The app's interface is in German.

## Features

- 📷 **QR code scanning**: scan Hitster cards with the camera, with optional vibration and a torch button
- 🔍 **Local card database**: over 45,000 cards from more than 30 countries and regions, bundled with the app
- 🎵 **YouTube playback**: songs play through the official YouTube player, with the video covered so it doesn't give away the answer
- 💡 **Show solution**: reveals the year, title, artist and video at the tap of a button
- ⏱️ **Play time per song**: pause automatically after 15, 30 or 60 seconds, or play the whole song
- 📶 **Offline detection**: the app tells you when the connection drops and continues once it is back
- ⚙️ **Settings**: autoplay, audio output (Android), solution button, keeping the screen on, and vibration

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

🚧 This project is currently in **beta**. Feedback and bug reports are welcome!

This is an unofficial fan project and is not affiliated with Hitster or YouTube.

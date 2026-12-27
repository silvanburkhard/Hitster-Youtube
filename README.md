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
  Scan a card's QR code and play the matching song from YouTube, or play without printed cards.<br>
  Available in English and German.
</p>

<p align="center">
  <a href="https://github.com/silvanburkhard/Hitster-Youtube/releases"><b>Download</b></a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#development">Development</a> ·
  <a href="#known-limitations">Known limitations</a>
</p>

## Screenshots

| Start | Single player | Team play | Card stack |
| :---: | :---: | :---: | :---: |
| <img src="docs/images/home.png" alt="Start screen with all game modes" width="200"> | <img src="docs/images/solo.png" alt="Choosing a song pack for single player" width="200"> | <img src="docs/images/team.png" alt="Team play: other teams can challenge the placed card" width="200"> | <img src="docs/images/stack.png" alt="Card stack with the QR code of the top card" width="200"> |

| Scan | Listen | Settings |
| :---: | :---: | :---: |
| <img src="docs/images/scanner.png" alt="QR code scanner with a card in the frame" width="200"> | <img src="docs/images/player.png" alt="Player with pause button and covered video" width="200"> | <img src="docs/images/settings.png" alt="Settings" width="200"> |

## Features

| | |
| --- | --- |
| 📷 **QR code scanning** | Scan cards with the camera, with a torch button and optional vibration |
| 🔍 **Card database** | Over 45,000 cards from more than 30 countries and regions, bundled with the app |
| 🎵 **YouTube playback** | The official YouTube player, with the video covered so it doesn't give away the answer |
| 🎧 **Single player** | Build a timeline of 10 songs with three lives, and beat your high score |
| 👥 **Team play** | Two to six teams share one phone and play by the official rules, with chips to skip, challenge and buy cards |
| 🃏 **Card stack** | Play without printed cards: a phone in the middle of the table shows the QR codes and, if you like, keeps each team's timeline |
| 📀 **Song packs** | Rock, Schlager, hip-hop, soundtracks and more, or any of the 151 editions |
| 🎼 **Song list** | Search, sort and play the songs of every edition |
| 💡 **Show answer** | Reveals the year, title, artist and video at the tap of a button, with a link to Wikipedia |
| ⏱️ **Play time per song** | Pause after 15, 30 or 60 seconds, with a bar for the remaining time, or play the whole song |
| 📶 **Offline detection** | Tells you when the connection drops and continues once it is back |
| 🌍 **English and German** | Follows the language of your phone, or pick one in the settings |

## Installation

Download the APK from the [releases page](https://github.com/silvanburkhard/Hitster-Youtube/releases) and open it on your Android device. You may have to allow installing apps from unknown sources.

There is no prebuilt iOS version. You can build it yourself with Xcode for iOS 15 or newer.

> [!NOTE]
> Single player, team play, the card stack, the song list and the English interface were added after 1.0.0-beta.2. Until the next release, build the app from source to use them.

## How It Works

1. Scan the QR code on the back of a Hitster card.
2. The app looks up the address in the bundled SQLite database. Apart from `http://` or `https://`, it has to match exactly.
3. The matching YouTube video loads behind a cover and starts playing.
4. Tap "Show answer" to check your guess, or "Next card" to scan the next one.

### Playing Without Printed Cards

**Single player** is a game against yourself:

1. Tap "Single player" and pick a song pack.
2. Listen to the song and drag the card to the right place in your timeline.
3. Get 10 songs right to win. Three mistakes end the game, and you can skip one song per game.

**Team play** needs just one phone:

1. Tap "Team play", pick a song pack and the number of teams. Every team starts with one card and two chips.
2. The song plays while the team drags the card into its timeline and taps "Lock in".
3. Any other team can now challenge: tap your team and put a chip where you think the card belongs. If the first team was wrong and you are right, you steal the card. The chip is gone either way.
4. Tap "Reveal". If the team named the title and artist before that, it gets a chip.

Tap a team at the top to see its timeline or to buy a card for three chips.

**Card stack** replaces the printed cards for a second phone that scans them:

1. Tap "Card stack" on one phone, pick a song pack and place the phone in the middle of the table.
2. Scan the QR code on its screen with another phone. The two phones don't need a connection to each other.
3. Tap "Reveal" to flip the card. With "Keep timelines" switched on, tap the team that gets it.

In team play and with timelines on the card stack, the goal is 10 cards. Every round is played to the end, and a tie leads to a tie-break between those teams.

## Development

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.12.2 or newer, and a connected device or emulator.

```bash
git clone https://github.com/silvanburkhard/Hitster-Youtube.git
cd Hitster-Youtube
flutter pub get
flutter run
```

The app also runs in the browser, which is handy for testing:

```bash
flutter run -d chrome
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
- **QR codes on the card stack**: `qr`
- **Playback**: `youtube_player`
- **Card database**: SQLite (`sqflite`, in the browser `sqflite_common_ffi_web`)
- **Translations**: `flutter_localizations` with the texts in `lib/l10n`
- **Settings**: `shared_preferences`

### Card Database

The app reads `assets/hitster-de.db`. After changing that file, increase `_assetDbVersion` in `lib/services/database_helper.dart`. Otherwise existing installations keep their old copy.

The `song_liste` folder contains the song list as Excel and CSV files, plus PDFs with QR codes for testing.

## Known Limitations

- An internet connection is required.
- There is no background playback.
- Some videos can't be embedded or are no longer available. The app then shows an error and offers to open the video in YouTube.
- YouTube can block playback on a network and ask for a sign-in to rule out bots. No song plays then, and the app reports that the videos only play on YouTube itself.
- Not every link in the database has been verified. Unverified entries have the status `offen` in the song list.
- The song years were compared with other editions and Wikidata, but not every year has a second source. If the app and the printed card disagree, the card counts.

## Status

🚧 This project is currently in **beta**. Feedback and bug reports are welcome in the [issues](https://github.com/silvanburkhard/Hitster-Youtube/issues).

<sub>This is an unofficial fan project and is not affiliated with Hitster or YouTube.</sub>

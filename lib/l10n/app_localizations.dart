import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @help.
  ///
  /// In de, this message translates to:
  /// **'Hilfe'**
  String get help;

  /// No description provided for @faqUrl.
  ///
  /// In de, this message translates to:
  /// **'https://hitstergame.com/de-de/faq/'**
  String get faqUrl;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @homeIntro.
  ///
  /// In de, this message translates to:
  /// **'JETZT GEHT\'S LOS'**
  String get homeIntro;

  /// No description provided for @homeSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Das Musik-Kartenspiel'**
  String get homeSubtitle;

  /// No description provided for @startGame.
  ///
  /// In de, this message translates to:
  /// **'STARTE EIN SPIEL'**
  String get startGame;

  /// No description provided for @singlePlayer.
  ///
  /// In de, this message translates to:
  /// **'EINZELSPIEL'**
  String get singlePlayer;

  /// No description provided for @rulesUrl.
  ///
  /// In de, this message translates to:
  /// **'https://hitstergame.com/de-de/spielregeln/'**
  String get rulesUrl;

  /// No description provided for @readRules.
  ///
  /// In de, this message translates to:
  /// **'LIES DIE SPIELREGELN'**
  String get readRules;

  /// No description provided for @browseSongs.
  ///
  /// In de, this message translates to:
  /// **'Alle Songs ansehen'**
  String get browseSongs;

  /// No description provided for @searchSongs.
  ///
  /// In de, this message translates to:
  /// **'Titel, Interpret oder Jahr suchen'**
  String get searchSongs;

  /// No description provided for @noSongFound.
  ///
  /// In de, this message translates to:
  /// **'Kein Song gefunden'**
  String get noSongFound;

  /// No description provided for @sort.
  ///
  /// In de, this message translates to:
  /// **'Sortieren'**
  String get sort;

  /// No description provided for @sortCard.
  ///
  /// In de, this message translates to:
  /// **'Kartennummer'**
  String get sortCard;

  /// No description provided for @sortYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get sortYear;

  /// No description provided for @sortTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get sortTitle;

  /// No description provided for @sortArtist.
  ///
  /// In de, this message translates to:
  /// **'Interpret'**
  String get sortArtist;

  /// No description provided for @sortAscending.
  ///
  /// In de, this message translates to:
  /// **'Aufsteigend'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In de, this message translates to:
  /// **'Absteigend'**
  String get sortDescending;

  /// No description provided for @yearHint.
  ///
  /// In de, this message translates to:
  /// **'Im Zweifel gilt das Jahr auf der Karte.'**
  String get yearHint;

  /// No description provided for @noEditionFound.
  ///
  /// In de, this message translates to:
  /// **'Keine Version gefunden'**
  String get noEditionFound;

  /// No description provided for @searchEditions.
  ///
  /// In de, this message translates to:
  /// **'Land oder Version suchen'**
  String get searchEditions;

  /// No description provided for @songCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Songs'**
  String songCount(int count);

  /// No description provided for @songsLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Songs konnten nicht geladen werden.'**
  String get songsLoadFailed;

  /// No description provided for @allEditions.
  ///
  /// In de, this message translates to:
  /// **'ALLE {count} VERSIONEN'**
  String allEditions(int count);

  /// No description provided for @soloGoal.
  ///
  /// In de, this message translates to:
  /// **'10 richtige Songs gewinnen, 3 Fehler beenden das Spiel.'**
  String get soloGoal;

  /// No description provided for @noRecord.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Rekord'**
  String get noRecord;

  /// No description provided for @record.
  ///
  /// In de, this message translates to:
  /// **'Rekord: {score}'**
  String record(int score);

  /// No description provided for @dealCards.
  ///
  /// In de, this message translates to:
  /// **'KARTEN AUSTEILEN'**
  String get dealCards;

  /// No description provided for @offlineTitle.
  ///
  /// In de, this message translates to:
  /// **'KEINE\nINTERNETVERBINDUNG'**
  String get offlineTitle;

  /// No description provided for @offlineText.
  ///
  /// In de, this message translates to:
  /// **'Die Songs kommen von YouTube. Prüfe dein WLAN oder die mobilen Daten. Sobald du wieder verbunden bist, geht es von selbst weiter.'**
  String get offlineText;

  /// No description provided for @checking.
  ///
  /// In de, this message translates to:
  /// **'WIRD GEPRÜFT …'**
  String get checking;

  /// No description provided for @checkAgain.
  ///
  /// In de, this message translates to:
  /// **'ERNEUT PRÜFEN'**
  String get checkAgain;

  /// No description provided for @cardLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Karte konnte nicht geladen werden.'**
  String get cardLoadFailed;

  /// No description provided for @unknownCodeTitle.
  ///
  /// In de, this message translates to:
  /// **'UPS, UNBEKANNTER\nQR-CODE!'**
  String get unknownCodeTitle;

  /// No description provided for @unknownCodeText.
  ///
  /// In de, this message translates to:
  /// **'Du hast einen QR-Code gescannt, der nicht von einer Hitster-Karte stammt. Versuche es erneut!'**
  String get unknownCodeText;

  /// No description provided for @playbackFailed.
  ///
  /// In de, this message translates to:
  /// **'SONG KONNTE NICHT\nABGESPIELT WERDEN'**
  String get playbackFailed;

  /// No description provided for @tryAgain.
  ///
  /// In de, this message translates to:
  /// **'ERNEUT VERSUCHEN'**
  String get tryAgain;

  /// No description provided for @searchWikipedia.
  ///
  /// In de, this message translates to:
  /// **'Auf Wikipedia suchen'**
  String get searchWikipedia;

  /// No description provided for @openInYoutube.
  ///
  /// In de, this message translates to:
  /// **'In YouTube öffnen'**
  String get openInYoutube;

  /// No description provided for @hideSolution.
  ///
  /// In de, this message translates to:
  /// **'Lösung verbergen'**
  String get hideSolution;

  /// No description provided for @showSolution.
  ///
  /// In de, this message translates to:
  /// **'Lösung zeigen'**
  String get showSolution;

  /// No description provided for @pause.
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get play;

  /// No description provided for @nextCard.
  ///
  /// In de, this message translates to:
  /// **'NÄCHSTE KARTE'**
  String get nextCard;

  /// No description provided for @scanHint.
  ///
  /// In de, this message translates to:
  /// **'Scanne die Rückseite der nächsten Hitster-Karte'**
  String get scanHint;

  /// No description provided for @secondsLeft.
  ///
  /// In de, this message translates to:
  /// **'Noch {seconds} s'**
  String secondsLeft(int seconds);

  /// No description provided for @livesLeft.
  ///
  /// In de, this message translates to:
  /// **'{lives} von {max} Leben'**
  String livesLeft(int lives, int max);

  /// No description provided for @correctOf.
  ///
  /// In de, this message translates to:
  /// **'{correct} von {goal} richtig'**
  String correctOf(int correct, int goal);

  /// No description provided for @quitGame.
  ///
  /// In de, this message translates to:
  /// **'Spiel beenden'**
  String get quitGame;

  /// No description provided for @placeCard.
  ///
  /// In de, this message translates to:
  /// **'Einordnen {gap}'**
  String placeCard(String gap);

  /// No description provided for @dragHint.
  ///
  /// In de, this message translates to:
  /// **'Karte gedrückt halten und in die Zeitleiste ziehen'**
  String get dragHint;

  /// No description provided for @placedHint.
  ///
  /// In de, this message translates to:
  /// **'Passt die Stelle? Du kannst sie noch ändern.'**
  String get placedHint;

  /// No description provided for @discardCount.
  ///
  /// In de, this message translates to:
  /// **'Ablage, {count, plural, =1{1 Karte} other{{count} Karten}}'**
  String discardCount(int count);

  /// No description provided for @discardPile.
  ///
  /// In de, this message translates to:
  /// **'Ablage'**
  String get discardPile;

  /// No description provided for @skipSong.
  ///
  /// In de, this message translates to:
  /// **'Song überspringen, einmal pro Spiel'**
  String get skipSong;

  /// No description provided for @cardPile.
  ///
  /// In de, this message translates to:
  /// **'Kartenstapel'**
  String get cardPile;

  /// No description provided for @tapToSkip.
  ///
  /// In de, this message translates to:
  /// **'Tippen zum\nÜberspringen'**
  String get tapToSkip;

  /// No description provided for @correct.
  ///
  /// In de, this message translates to:
  /// **'Richtig! +{points}'**
  String correct(int points);

  /// No description provided for @wrong.
  ///
  /// In de, this message translates to:
  /// **'Leider falsch'**
  String get wrong;

  /// No description provided for @belongs.
  ///
  /// In de, this message translates to:
  /// **'Sie gehört {gap}.'**
  String belongs(String gap);

  /// No description provided for @gapBefore.
  ///
  /// In de, this message translates to:
  /// **'vor {year}'**
  String gapBefore(int year);

  /// No description provided for @gapAfter.
  ///
  /// In de, this message translates to:
  /// **'nach {year}'**
  String gapAfter(int year);

  /// No description provided for @gapBetween.
  ///
  /// In de, this message translates to:
  /// **'zwischen {from} und {to}'**
  String gapBetween(int from, int to);

  /// No description provided for @toResult.
  ///
  /// In de, this message translates to:
  /// **'ZUM ERGEBNIS'**
  String get toResult;

  /// No description provided for @next.
  ///
  /// In de, this message translates to:
  /// **'WEITER'**
  String get next;

  /// No description provided for @reveal.
  ///
  /// In de, this message translates to:
  /// **'AUFDECKEN'**
  String get reveal;

  /// No description provided for @hiddenCardPause.
  ///
  /// In de, this message translates to:
  /// **'Verdeckte Karte, Song pausieren'**
  String get hiddenCardPause;

  /// No description provided for @hiddenCardPlay.
  ///
  /// In de, this message translates to:
  /// **'Verdeckte Karte, Song abspielen'**
  String get hiddenCardPlay;

  /// No description provided for @won.
  ///
  /// In de, this message translates to:
  /// **'GESCHAFFT!'**
  String get won;

  /// No description provided for @gameOver.
  ///
  /// In de, this message translates to:
  /// **'SPIEL VORBEI'**
  String get gameOver;

  /// No description provided for @pointsWith.
  ///
  /// In de, this message translates to:
  /// **'Punkte mit {correct} von {goal} Songs'**
  String pointsWith(int correct, int goal);

  /// No description provided for @newRecord.
  ///
  /// In de, this message translates to:
  /// **'Neuer Rekord für «{pack}»!'**
  String newRecord(String pack);

  /// No description provided for @yourTimeline.
  ///
  /// In de, this message translates to:
  /// **'Deine Zeitleiste'**
  String get yourTimeline;

  /// No description provided for @playAgain.
  ///
  /// In de, this message translates to:
  /// **'NOCHMAL SPIELEN'**
  String get playAgain;

  /// No description provided for @done.
  ///
  /// In de, this message translates to:
  /// **'FERTIG'**
  String get done;

  /// No description provided for @quitTitle.
  ///
  /// In de, this message translates to:
  /// **'SPIEL BEENDEN?'**
  String get quitTitle;

  /// No description provided for @quitText.
  ///
  /// In de, this message translates to:
  /// **'Der aktuelle Spielstand geht verloren.'**
  String get quitText;

  /// No description provided for @keepPlaying.
  ///
  /// In de, this message translates to:
  /// **'WEITERSPIELEN'**
  String get keepPlaying;

  /// No description provided for @quit.
  ///
  /// In de, this message translates to:
  /// **'BEENDEN'**
  String get quit;

  /// No description provided for @autoPlay.
  ///
  /// In de, this message translates to:
  /// **'Automatisch abspielen'**
  String get autoPlay;

  /// No description provided for @autoPlayText.
  ///
  /// In de, this message translates to:
  /// **'Der Song startet gleich nach dem Scannen.'**
  String get autoPlayText;

  /// No description provided for @remainingTime.
  ///
  /// In de, this message translates to:
  /// **'Restzeit anzeigen'**
  String get remainingTime;

  /// No description provided for @remainingTimeText.
  ///
  /// In de, this message translates to:
  /// **'Balken unter dem Play-Knopf, der bis zur Pause abläuft.'**
  String get remainingTimeText;

  /// No description provided for @audioOutput.
  ///
  /// In de, this message translates to:
  /// **'Audioausgabe'**
  String get audioOutput;

  /// No description provided for @audioOutputText.
  ///
  /// In de, this message translates to:
  /// **'Lautsprecher, Kopfhörer oder Bluetooth-Gerät wählen.'**
  String get audioOutputText;

  /// No description provided for @offerSolution.
  ///
  /// In de, this message translates to:
  /// **'Lösung anbieten'**
  String get offerSolution;

  /// No description provided for @offerSolutionText.
  ///
  /// In de, this message translates to:
  /// **'Jahr, Titel, Interpret und Cover auf Knopfdruck.'**
  String get offerSolutionText;

  /// No description provided for @keepScreenOn.
  ///
  /// In de, this message translates to:
  /// **'Display immer anlassen'**
  String get keepScreenOn;

  /// No description provided for @keepScreenOnText.
  ///
  /// In de, this message translates to:
  /// **'Auch beim Scannen und zwischen den Songs.'**
  String get keepScreenOnText;

  /// No description provided for @vibrateOnScan.
  ///
  /// In de, this message translates to:
  /// **'Beim Scannen vibrieren'**
  String get vibrateOnScan;

  /// No description provided for @vibrateOnScanText.
  ///
  /// In de, this message translates to:
  /// **'Kurze Vibration, sobald ein Code erkannt wird.'**
  String get vibrateOnScanText;

  /// No description provided for @haptics.
  ///
  /// In de, this message translates to:
  /// **'Haptik'**
  String get haptics;

  /// No description provided for @hapticsText.
  ///
  /// In de, this message translates to:
  /// **'Spürbare Rückmeldung in der ganzen App.'**
  String get hapticsText;

  /// No description provided for @playSeconds.
  ///
  /// In de, this message translates to:
  /// **'Spielzeit'**
  String get playSeconds;

  /// No description provided for @playSecondsText.
  ///
  /// In de, this message translates to:
  /// **'Pro Song, danach Pause.'**
  String get playSecondsText;

  /// No description provided for @fullSong.
  ///
  /// In de, this message translates to:
  /// **'Ganzer Song'**
  String get fullSong;

  /// No description provided for @invalidLink.
  ///
  /// In de, this message translates to:
  /// **'Der YouTube-Link dieser Karte ist ungültig.'**
  String get invalidLink;

  /// No description provided for @offlineSong.
  ///
  /// In de, this message translates to:
  /// **'Du bist nicht mit dem Internet verbunden. Der Song lädt von selbst, sobald die Verbindung wieder da ist.'**
  String get offlineSong;

  /// No description provided for @playerLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Der YouTube-Player konnte nicht geladen werden.'**
  String get playerLoadFailed;

  /// No description provided for @notEmbeddable.
  ///
  /// In de, this message translates to:
  /// **'Dieses Video darf nur in YouTube selbst abgespielt werden.'**
  String get notEmbeddable;

  /// No description provided for @videoNotFound.
  ///
  /// In de, this message translates to:
  /// **'Dieses Video gibt es auf YouTube nicht mehr.'**
  String get videoNotFound;

  /// No description provided for @youtubeError.
  ///
  /// In de, this message translates to:
  /// **'YouTube meldet einen Fehler ({code}).'**
  String youtubeError(int code);

  /// No description provided for @packAll.
  ///
  /// In de, this message translates to:
  /// **'Alles gemischt'**
  String get packAll;

  /// No description provided for @packSwiss.
  ///
  /// In de, this message translates to:
  /// **'Schweiz'**
  String get packSwiss;

  /// No description provided for @codeGlobal.
  ///
  /// In de, this message translates to:
  /// **'WELT'**
  String get codeGlobal;

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @languageText.
  ///
  /// In de, this message translates to:
  /// **'Automatisch folgt dem Handy.'**
  String get languageText;

  /// No description provided for @languageAuto.
  ///
  /// In de, this message translates to:
  /// **'Automatisch'**
  String get languageAuto;

  /// No description provided for @seconds.
  ///
  /// In de, this message translates to:
  /// **'{count} Sekunden'**
  String seconds(int count);

  /// No description provided for @sectionPlayback.
  ///
  /// In de, this message translates to:
  /// **'Wiedergabe'**
  String get sectionPlayback;

  /// No description provided for @sectionScanning.
  ///
  /// In de, this message translates to:
  /// **'Karten scannen'**
  String get sectionScanning;

  /// No description provided for @sectionGeneral.
  ///
  /// In de, this message translates to:
  /// **'Allgemein'**
  String get sectionGeneral;

  /// No description provided for @cardStack.
  ///
  /// In de, this message translates to:
  /// **'KARTENSTAPEL'**
  String get cardStack;

  /// No description provided for @stackIntro.
  ///
  /// In de, this message translates to:
  /// **'Leg dieses Handy in die Mitte des Tisches. Die Codes scannt ihr mit einem anderen Handy.'**
  String get stackIntro;

  /// No description provided for @shuffleCards.
  ///
  /// In de, this message translates to:
  /// **'KARTEN MISCHEN'**
  String get shuffleCards;

  /// No description provided for @timelines.
  ///
  /// In de, this message translates to:
  /// **'Zeitleisten führen'**
  String get timelines;

  /// No description provided for @timelinesText.
  ///
  /// In de, this message translates to:
  /// **'Ziel sind 10 Karten pro Team. Bei Gleichstand gibt es ein Stechen.'**
  String get timelinesText;

  /// No description provided for @teams.
  ///
  /// In de, this message translates to:
  /// **'Teams'**
  String get teams;

  /// No description provided for @team.
  ///
  /// In de, this message translates to:
  /// **'Team {number}'**
  String team(int number);

  /// No description provided for @teamTurn.
  ///
  /// In de, this message translates to:
  /// **'Team {number} ist dran'**
  String teamTurn(int number);

  /// No description provided for @teamWins.
  ///
  /// In de, this message translates to:
  /// **'TEAM {number} GEWINNT!'**
  String teamWins(int number);

  /// No description provided for @cardsLeft.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Letzte Karte} other{Noch {count} Karten}}'**
  String cardsLeft(int count);

  /// No description provided for @stackCode.
  ///
  /// In de, this message translates to:
  /// **'QR-Code der obersten Karte'**
  String get stackCode;

  /// No description provided for @scanStack.
  ///
  /// In de, this message translates to:
  /// **'Mit einem anderen Handy scannen'**
  String get scanStack;

  /// No description provided for @whoGetsCard.
  ///
  /// In de, this message translates to:
  /// **'Wer bekommt die Karte?'**
  String get whoGetsCard;

  /// No description provided for @nobodyNext.
  ///
  /// In de, this message translates to:
  /// **'NIEMAND, WEITER'**
  String get nobodyNext;

  /// No description provided for @stackEmpty.
  ///
  /// In de, this message translates to:
  /// **'Der Stapel ist leer.'**
  String get stackEmpty;

  /// No description provided for @reshuffle.
  ///
  /// In de, this message translates to:
  /// **'NEU MISCHEN'**
  String get reshuffle;

  /// No description provided for @swapCard.
  ///
  /// In de, this message translates to:
  /// **'Andere Karte'**
  String get swapCard;

  /// No description provided for @nobodyResult.
  ///
  /// In de, this message translates to:
  /// **'NIEMAND, ZUM ERGEBNIS'**
  String get nobodyResult;

  /// No description provided for @lastRound.
  ///
  /// In de, this message translates to:
  /// **'Letzte Runde: Team {number} ist dran'**
  String lastRound(int number);

  /// No description provided for @tieBreak.
  ///
  /// In de, this message translates to:
  /// **'Stechen: Team {number} ist dran'**
  String tieBreak(int number);

  /// No description provided for @teamPlay.
  ///
  /// In de, this message translates to:
  /// **'TEAMSPIEL'**
  String get teamPlay;

  /// No description provided for @teamGoal.
  ///
  /// In de, this message translates to:
  /// **'Ein Handy für alle, gespielt nach den offiziellen Regeln mit Chips und Anzweifeln. Ziel sind 10 Karten.'**
  String get teamGoal;

  /// No description provided for @teamStatus.
  ///
  /// In de, this message translates to:
  /// **'{cards} von {goal} Karten, {chips, plural, =1{1 Chip} other{{chips} Chips}}'**
  String teamStatus(int cards, int goal, int chips);

  /// No description provided for @chips.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Chip} other{{count} Chips}}'**
  String chips(int count);

  /// No description provided for @skipForChip.
  ///
  /// In de, this message translates to:
  /// **'Überspringen\n−1 Chip'**
  String get skipForChip;

  /// No description provided for @skipForChipLabel.
  ///
  /// In de, this message translates to:
  /// **'Song überspringen für 1 Chip'**
  String get skipForChipLabel;

  /// No description provided for @lockIn.
  ///
  /// In de, this message translates to:
  /// **'FESTLEGEN'**
  String get lockIn;

  /// No description provided for @anyDoubts.
  ///
  /// In de, this message translates to:
  /// **'Zweifelt jemand?'**
  String get anyDoubts;

  /// No description provided for @doubtHint.
  ///
  /// In de, this message translates to:
  /// **'Tippt auf euer Team und legt einen Chip dorthin, wo die Karte hingehört.'**
  String get doubtHint;

  /// No description provided for @doubtWhere.
  ///
  /// In de, this message translates to:
  /// **'Team {number}: Wo gehört die Karte hin?'**
  String doubtWhere(int number);

  /// No description provided for @doubts.
  ///
  /// In de, this message translates to:
  /// **'Team {number} zweifelt'**
  String doubts(int number);

  /// No description provided for @challengeAt.
  ///
  /// In de, this message translates to:
  /// **'Chip von Team {number} {gap}'**
  String challengeAt(int number, String gap);

  /// No description provided for @right.
  ///
  /// In de, this message translates to:
  /// **'Richtig!'**
  String get right;

  /// No description provided for @steals.
  ///
  /// In de, this message translates to:
  /// **'Team {number} klaut die Karte!'**
  String steals(int number);

  /// No description provided for @knewSong.
  ///
  /// In de, this message translates to:
  /// **'Titel und Interpret gewusst: +1 Chip'**
  String get knewSong;

  /// No description provided for @buyHint.
  ///
  /// In de, this message translates to:
  /// **'Tippt oben auf euer Team, um für 3 Chips eine Karte zu kaufen.'**
  String get buyHint;

  /// No description provided for @buyCard.
  ///
  /// In de, this message translates to:
  /// **'KARTE KAUFEN: {price} CHIPS'**
  String buyCard(int price);

  /// No description provided for @ruleName.
  ///
  /// In de, this message translates to:
  /// **'Titel und Interpret nennen, bevor ihr aufdeckt'**
  String get ruleName;

  /// No description provided for @ruleSkip.
  ///
  /// In de, this message translates to:
  /// **'Song überspringen'**
  String get ruleSkip;

  /// No description provided for @ruleDoubt.
  ///
  /// In de, this message translates to:
  /// **'Ein anderes Team anzweifeln'**
  String get ruleDoubt;

  /// No description provided for @ruleBuy.
  ///
  /// In de, this message translates to:
  /// **'Karte ohne Raten kaufen'**
  String get ruleBuy;

  /// No description provided for @draw.
  ///
  /// In de, this message translates to:
  /// **'UNENTSCHIEDEN!'**
  String get draw;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

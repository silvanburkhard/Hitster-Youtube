// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get help => 'Hilfe';

  @override
  String get faqUrl => 'https://hitstergame.com/de-de/faq/';

  @override
  String get settings => 'Einstellungen';

  @override
  String get homeIntro => 'JETZT GEHT\'S LOS';

  @override
  String get homeSubtitle => 'Das Musik-Kartenspiel';

  @override
  String get startGame => 'STARTE EIN SPIEL';

  @override
  String get singlePlayer => 'EINZELSPIEL';

  @override
  String get rulesUrl => 'https://hitstergame.com/de-de/spielregeln/';

  @override
  String get readRules => 'LIES DIE SPIELREGELN';

  @override
  String get browseSongs => 'Alle Songs ansehen';

  @override
  String get searchSongs => 'Titel, Interpret oder Jahr suchen';

  @override
  String get noSongFound => 'Kein Song gefunden';

  @override
  String get sort => 'Sortieren';

  @override
  String get sortCard => 'Kartennummer';

  @override
  String get sortYear => 'Jahr';

  @override
  String get sortTitle => 'Titel';

  @override
  String get sortArtist => 'Interpret';

  @override
  String get sortAscending => 'Aufsteigend';

  @override
  String get sortDescending => 'Absteigend';

  @override
  String get yearHint => 'Im Zweifel gilt das Jahr auf der Karte.';

  @override
  String get noEditionFound => 'Keine Version gefunden';

  @override
  String get searchEditions => 'Land oder Version suchen';

  @override
  String songCount(int count) {
    return '$count Songs';
  }

  @override
  String get songsLoadFailed => 'Die Songs konnten nicht geladen werden.';

  @override
  String allEditions(int count) {
    return 'ALLE $count VERSIONEN';
  }

  @override
  String get soloGoal =>
      '10 richtige Songs gewinnen, 3 Fehler beenden das Spiel.';

  @override
  String get noRecord => 'Noch kein Rekord';

  @override
  String record(int score) {
    return 'Rekord: $score';
  }

  @override
  String get dealCards => 'KARTEN AUSTEILEN';

  @override
  String get offlineTitle => 'KEINE\nINTERNETVERBINDUNG';

  @override
  String get offlineText =>
      'Die Songs kommen von YouTube. Prüfe dein WLAN oder die mobilen Daten. Sobald du wieder verbunden bist, geht es von selbst weiter.';

  @override
  String get checking => 'WIRD GEPRÜFT …';

  @override
  String get checkAgain => 'ERNEUT PRÜFEN';

  @override
  String get cardLoadFailed => 'Die Karte konnte nicht geladen werden.';

  @override
  String get unknownCodeTitle => 'UPS, UNBEKANNTER\nQR-CODE!';

  @override
  String get unknownCodeText =>
      'Du hast einen QR-Code gescannt, der nicht von einer Hitster-Karte stammt. Versuche es erneut!';

  @override
  String get playbackFailed => 'SONG KONNTE NICHT\nABGESPIELT WERDEN';

  @override
  String get tryAgain => 'ERNEUT VERSUCHEN';

  @override
  String get searchWikipedia => 'Auf Wikipedia suchen';

  @override
  String get openInYoutube => 'In YouTube öffnen';

  @override
  String get hideSolution => 'Lösung verbergen';

  @override
  String get showSolution => 'Lösung zeigen';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Abspielen';

  @override
  String get nextCard => 'NÄCHSTE KARTE';

  @override
  String get scanHint => 'Scanne die Rückseite der nächsten Hitster-Karte';

  @override
  String secondsLeft(int seconds) {
    return 'Noch $seconds s';
  }

  @override
  String livesLeft(int lives, int max) {
    return '$lives von $max Leben';
  }

  @override
  String correctOf(int correct, int goal) {
    return '$correct von $goal richtig';
  }

  @override
  String get quitGame => 'Spiel beenden';

  @override
  String placeCard(String gap) {
    return 'Einordnen $gap';
  }

  @override
  String get dragHint => 'Karte gedrückt halten und in die Zeitleiste ziehen';

  @override
  String get placedHint => 'Passt die Stelle? Du kannst sie noch ändern.';

  @override
  String discardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten',
      one: '1 Karte',
    );
    return 'Ablage, $_temp0';
  }

  @override
  String get discardPile => 'Ablage';

  @override
  String get skipSong => 'Song überspringen, einmal pro Spiel';

  @override
  String get cardPile => 'Kartenstapel';

  @override
  String get tapToSkip => 'Tippen zum\nÜberspringen';

  @override
  String correct(int points) {
    return 'Richtig! +$points';
  }

  @override
  String get wrong => 'Leider falsch';

  @override
  String belongs(String gap) {
    return 'Sie gehört $gap.';
  }

  @override
  String gapBefore(int year) {
    return 'vor $year';
  }

  @override
  String gapAfter(int year) {
    return 'nach $year';
  }

  @override
  String gapBetween(int from, int to) {
    return 'zwischen $from und $to';
  }

  @override
  String get toResult => 'ZUM ERGEBNIS';

  @override
  String get next => 'WEITER';

  @override
  String get reveal => 'AUFDECKEN';

  @override
  String get hiddenCardPause => 'Verdeckte Karte, Song pausieren';

  @override
  String get hiddenCardPlay => 'Verdeckte Karte, Song abspielen';

  @override
  String get won => 'GESCHAFFT!';

  @override
  String get gameOver => 'SPIEL VORBEI';

  @override
  String pointsWith(int correct, int goal) {
    return 'Punkte mit $correct von $goal Songs';
  }

  @override
  String newRecord(String pack) {
    return 'Neuer Rekord für «$pack»!';
  }

  @override
  String get yourTimeline => 'Deine Zeitleiste';

  @override
  String get playAgain => 'NOCHMAL SPIELEN';

  @override
  String get done => 'FERTIG';

  @override
  String get quitTitle => 'SPIEL BEENDEN?';

  @override
  String get quitText => 'Der aktuelle Spielstand geht verloren.';

  @override
  String get keepPlaying => 'WEITERSPIELEN';

  @override
  String get quit => 'BEENDEN';

  @override
  String get autoPlay => 'Automatisch abspielen';

  @override
  String get autoPlayText => 'Der Song startet gleich nach dem Scannen.';

  @override
  String get remainingTime => 'Restzeit anzeigen';

  @override
  String get remainingTimeText =>
      'Balken unter dem Play-Knopf, der bis zur Pause abläuft.';

  @override
  String get audioOutput => 'Audioausgabe';

  @override
  String get audioOutputText =>
      'Lautsprecher, Kopfhörer oder Bluetooth-Gerät wählen.';

  @override
  String get offerSolution => 'Lösung anbieten';

  @override
  String get offerSolutionText =>
      'Jahr, Titel, Interpret und Cover auf Knopfdruck.';

  @override
  String get keepScreenOn => 'Display immer anlassen';

  @override
  String get keepScreenOnText => 'Auch beim Scannen und zwischen den Songs.';

  @override
  String get vibrateOnScan => 'Beim Scannen vibrieren';

  @override
  String get vibrateOnScanText =>
      'Kurze Vibration, sobald ein Code erkannt wird.';

  @override
  String get haptics => 'Haptik';

  @override
  String get hapticsText => 'Spürbare Rückmeldung in der ganzen App.';

  @override
  String get playSeconds => 'Spielzeit';

  @override
  String get playSecondsText => 'Pro Song, danach Pause.';

  @override
  String get fullSong => 'Ganzer Song';

  @override
  String get invalidLink => 'Der YouTube-Link dieser Karte ist ungültig.';

  @override
  String get offlineSong =>
      'Du bist nicht mit dem Internet verbunden. Der Song lädt von selbst, sobald die Verbindung wieder da ist.';

  @override
  String get playerLoadFailed =>
      'Der YouTube-Player konnte nicht geladen werden.';

  @override
  String get notEmbeddable =>
      'Dieses Video darf nur in YouTube selbst abgespielt werden.';

  @override
  String get videoNotFound => 'Dieses Video gibt es auf YouTube nicht mehr.';

  @override
  String youtubeError(int code) {
    return 'YouTube meldet einen Fehler ($code).';
  }

  @override
  String get packAll => 'Alles gemischt';

  @override
  String get packSwiss => 'Schweiz';

  @override
  String get codeGlobal => 'WELT';

  @override
  String get language => 'Sprache';

  @override
  String get languageText => 'Automatisch folgt dem Handy.';

  @override
  String get languageAuto => 'Automatisch';

  @override
  String seconds(int count) {
    return '$count Sekunden';
  }

  @override
  String get sectionPlayback => 'Wiedergabe';

  @override
  String get sectionScanning => 'Karten scannen';

  @override
  String get sectionGeneral => 'Allgemein';

  @override
  String get cardStack => 'KARTENSTAPEL';

  @override
  String get stackIntro =>
      'Leg dieses Handy in die Mitte des Tisches. Die Codes scannt ihr mit einem anderen Handy.';

  @override
  String get shuffleCards => 'KARTEN MISCHEN';

  @override
  String get timelines => 'Zeitleisten führen';

  @override
  String get timelinesText =>
      'Ziel sind 10 Karten pro Team. Bei Gleichstand gibt es ein Stechen.';

  @override
  String get teams => 'Teams';

  @override
  String team(int number) {
    return 'Team $number';
  }

  @override
  String teamTurn(int number) {
    return 'Team $number ist dran';
  }

  @override
  String teamWins(int number) {
    return 'TEAM $number GEWINNT!';
  }

  @override
  String cardsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Karten',
      one: 'Letzte Karte',
    );
    return '$_temp0';
  }

  @override
  String get stackCode => 'QR-Code der obersten Karte';

  @override
  String get scanStack => 'Mit einem anderen Handy scannen';

  @override
  String get whoGetsCard => 'Wer bekommt die Karte?';

  @override
  String get nobodyNext => 'NIEMAND, WEITER';

  @override
  String get stackEmpty => 'Der Stapel ist leer.';

  @override
  String get reshuffle => 'NEU MISCHEN';

  @override
  String get swapCard => 'Andere Karte';

  @override
  String get nobodyResult => 'NIEMAND, ZUM ERGEBNIS';

  @override
  String lastRound(int number) {
    return 'Letzte Runde: Team $number ist dran';
  }

  @override
  String tieBreak(int number) {
    return 'Stechen: Team $number ist dran';
  }

  @override
  String get teamPlay => 'TEAMSPIEL';

  @override
  String get teamGoal =>
      'Ein Handy für alle, gespielt nach den offiziellen Regeln mit Chips und Anzweifeln. Ziel sind 10 Karten.';

  @override
  String teamStatus(int cards, int goal, int chips) {
    String _temp0 = intl.Intl.pluralLogic(
      chips,
      locale: localeName,
      other: '$chips Chips',
      one: '1 Chip',
    );
    return '$cards von $goal Karten, $_temp0';
  }

  @override
  String chips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Chips',
      one: '1 Chip',
    );
    return '$_temp0';
  }

  @override
  String get skipForChip => 'Überspringen\n−1 Chip';

  @override
  String get skipForChipLabel => 'Song überspringen für 1 Chip';

  @override
  String get lockIn => 'FESTLEGEN';

  @override
  String get anyDoubts => 'Zweifelt jemand?';

  @override
  String get doubtHint =>
      'Tippt auf euer Team und legt einen Chip dorthin, wo die Karte hingehört.';

  @override
  String doubtWhere(int number) {
    return 'Team $number: Wo gehört die Karte hin?';
  }

  @override
  String doubts(int number) {
    return 'Team $number zweifelt';
  }

  @override
  String challengeAt(int number, String gap) {
    return 'Chip von Team $number $gap';
  }

  @override
  String get right => 'Richtig!';

  @override
  String steals(int number) {
    return 'Team $number klaut die Karte!';
  }

  @override
  String get knewSong => 'Titel und Interpret gewusst: +1 Chip';

  @override
  String get buyHint =>
      'Tippt oben auf euer Team, um für 3 Chips eine Karte zu kaufen.';

  @override
  String buyCard(int price) {
    return 'KARTE KAUFEN: $price CHIPS';
  }

  @override
  String get ruleName => 'Titel und Interpret nennen, bevor ihr aufdeckt';

  @override
  String get ruleSkip => 'Song überspringen';

  @override
  String get ruleDoubt => 'Ein anderes Team anzweifeln';

  @override
  String get ruleBuy => 'Karte ohne Raten kaufen';

  @override
  String get draw => 'UNENTSCHIEDEN!';
}

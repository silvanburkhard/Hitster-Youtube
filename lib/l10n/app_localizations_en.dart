// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get help => 'Help';

  @override
  String get faqUrl => 'https://hitstergame.com/en-us/pages/faq';

  @override
  String get settings => 'Settings';

  @override
  String get homeIntro => 'LET\'S GO';

  @override
  String get homeSubtitle => 'The music card game';

  @override
  String get startGame => 'START A GAME';

  @override
  String get singlePlayer => 'SINGLE PLAYER';

  @override
  String get rulesUrl =>
      'https://hitstergame.com/en-us/pages/how-to-play-original';

  @override
  String get readRules => 'READ THE RULES';

  @override
  String get browseSongs => 'Browse all songs';

  @override
  String get searchSongs => 'Search title, artist or year';

  @override
  String get noSongFound => 'No song found';

  @override
  String get sort => 'Sort';

  @override
  String get sortCard => 'Card number';

  @override
  String get sortYear => 'Year';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortArtist => 'Artist';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get yearHint => 'If in doubt, the year on the card counts.';

  @override
  String get noEditionFound => 'No edition found';

  @override
  String get searchEditions => 'Search country or edition';

  @override
  String songCount(int count) {
    return '$count songs';
  }

  @override
  String get songsLoadFailed => 'The songs could not be loaded.';

  @override
  String allEditions(int count) {
    return 'ALL $count EDITIONS';
  }

  @override
  String get soloGoal => 'Get 10 songs right to win. 3 mistakes end the game.';

  @override
  String get noRecord => 'No high score yet';

  @override
  String record(int score) {
    return 'High score: $score';
  }

  @override
  String get dealCards => 'DEAL THE CARDS';

  @override
  String get offlineTitle => 'NO INTERNET\nCONNECTION';

  @override
  String get offlineText =>
      'The songs come from YouTube. Check your Wi-Fi or mobile data. The game continues by itself as soon as you\'re back online.';

  @override
  String get checking => 'CHECKING …';

  @override
  String get checkAgain => 'CHECK AGAIN';

  @override
  String get cardLoadFailed => 'The card could not be loaded.';

  @override
  String get unknownCodeTitle => 'OOPS, UNKNOWN\nQR CODE!';

  @override
  String get unknownCodeText =>
      'The QR code you scanned isn\'t from a Hitster card. Try again!';

  @override
  String get playbackFailed => 'SONG COULDN\'T\nBE PLAYED';

  @override
  String get tryAgain => 'TRY AGAIN';

  @override
  String get searchWikipedia => 'Search Wikipedia';

  @override
  String get openInYoutube => 'Open in YouTube';

  @override
  String get hideSolution => 'Hide answer';

  @override
  String get showSolution => 'Show answer';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get nextCard => 'NEXT CARD';

  @override
  String get scanHint => 'Scan the back of the next Hitster card';

  @override
  String secondsLeft(int seconds) {
    return '$seconds s left';
  }

  @override
  String livesLeft(int lives, int max) {
    return '$lives of $max lives';
  }

  @override
  String correctOf(int correct, int goal) {
    return '$correct of $goal correct';
  }

  @override
  String get quitGame => 'Quit game';

  @override
  String placeCard(String gap) {
    return 'Place $gap';
  }

  @override
  String get dragHint => 'Hold the card and drag it into the timeline';

  @override
  String get placedHint => 'Happy with the spot? You can still change it.';

  @override
  String discardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return 'Discard pile, $_temp0';
  }

  @override
  String get discardPile => 'Discarded';

  @override
  String get skipSong => 'Skip song, once per game';

  @override
  String get cardPile => 'Card pile';

  @override
  String get tapToSkip => 'Tap to\nskip';

  @override
  String correct(int points) {
    return 'Correct! +$points';
  }

  @override
  String get wrong => 'Sorry, wrong';

  @override
  String belongs(String gap) {
    return 'It belongs $gap.';
  }

  @override
  String gapBefore(int year) {
    return 'before $year';
  }

  @override
  String gapAfter(int year) {
    return 'after $year';
  }

  @override
  String gapBetween(int from, int to) {
    return 'between $from and $to';
  }

  @override
  String get toResult => 'SEE RESULT';

  @override
  String get next => 'CONTINUE';

  @override
  String get reveal => 'REVEAL';

  @override
  String get hiddenCardPause => 'Face-down card, pause song';

  @override
  String get hiddenCardPlay => 'Face-down card, play song';

  @override
  String get won => 'YOU DID IT!';

  @override
  String get gameOver => 'GAME OVER';

  @override
  String pointsWith(int correct, int goal) {
    return 'points with $correct of $goal songs';
  }

  @override
  String newRecord(String pack) {
    return 'New high score for “$pack”!';
  }

  @override
  String get yourTimeline => 'Your timeline';

  @override
  String get playAgain => 'PLAY AGAIN';

  @override
  String get done => 'DONE';

  @override
  String get quitTitle => 'QUIT GAME?';

  @override
  String get quitText => 'Your current progress will be lost.';

  @override
  String get keepPlaying => 'KEEP PLAYING';

  @override
  String get quit => 'QUIT';

  @override
  String get autoPlay => 'Play automatically';

  @override
  String get autoPlayText => 'The song starts right after scanning.';

  @override
  String get remainingTime => 'Show remaining time';

  @override
  String get remainingTimeText =>
      'Bar below the play button that counts down to the pause.';

  @override
  String get audioOutput => 'Audio output';

  @override
  String get audioOutputText =>
      'Choose speaker, headphones or a Bluetooth device.';

  @override
  String get offerSolution => 'Offer answer';

  @override
  String get offerSolutionText =>
      'Year, title, artist and cover at the tap of a button.';

  @override
  String get keepScreenOn => 'Keep screen on';

  @override
  String get keepScreenOnText => 'Also while scanning and between songs.';

  @override
  String get vibrateOnScan => 'Vibrate when scanning';

  @override
  String get vibrateOnScanText =>
      'Short vibration as soon as a code is recognised.';

  @override
  String get haptics => 'Haptics';

  @override
  String get hapticsText => 'Tactile feedback throughout the app.';

  @override
  String get playSeconds => 'Play time';

  @override
  String get playSecondsText => 'Per song, then it pauses.';

  @override
  String get fullSong => 'Full song';

  @override
  String get invalidLink => 'This card\'s YouTube link is invalid.';

  @override
  String get offlineSong =>
      'You\'re not connected to the internet. The song loads by itself as soon as you\'re back online.';

  @override
  String get playerLoadFailed => 'The YouTube player could not be loaded.';

  @override
  String get notEmbeddable =>
      'This video can only be played on YouTube itself.';

  @override
  String get videoNotFound => 'This video is no longer available on YouTube.';

  @override
  String youtubeError(int code) {
    return 'YouTube reports an error ($code).';
  }

  @override
  String get packAll => 'All mixed';

  @override
  String get packSwiss => 'Switzerland';

  @override
  String get codeGlobal => 'WORLD';

  @override
  String get language => 'Language';

  @override
  String get languageText => 'Automatic follows your phone.';

  @override
  String get languageAuto => 'Automatic';

  @override
  String seconds(int count) {
    return '$count seconds';
  }

  @override
  String get sectionPlayback => 'Playback';

  @override
  String get sectionScanning => 'Scanning cards';

  @override
  String get sectionGeneral => 'General';

  @override
  String get cardStack => 'CARD STACK';

  @override
  String get stackIntro =>
      'Place this phone in the middle of the table. Scan the codes with another phone.';

  @override
  String get shuffleCards => 'SHUFFLE CARDS';

  @override
  String get timelines => 'Keep timelines';

  @override
  String get timelinesText =>
      'The goal is 10 cards per team. A tie leads to a tie-break.';

  @override
  String get teams => 'Teams';

  @override
  String team(int number) {
    return 'Team $number';
  }

  @override
  String teamTurn(int number) {
    return 'Team $number\'s turn';
  }

  @override
  String teamWins(int number) {
    return 'TEAM $number WINS!';
  }

  @override
  String cardsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards left',
      one: 'Last card',
    );
    return '$_temp0';
  }

  @override
  String get stackCode => 'QR code of the top card';

  @override
  String get scanStack => 'Scan with another phone';

  @override
  String get whoGetsCard => 'Who gets the card?';

  @override
  String get nobodyNext => 'NOBODY, NEXT';

  @override
  String get stackEmpty => 'The stack is empty.';

  @override
  String get reshuffle => 'SHUFFLE AGAIN';

  @override
  String get swapCard => 'Other card';

  @override
  String get nobodyResult => 'NOBODY, SEE RESULT';

  @override
  String lastRound(int number) {
    return 'Last round: Team $number\'s turn';
  }

  @override
  String tieBreak(int number) {
    return 'Tie-break: Team $number\'s turn';
  }

  @override
  String get teamPlay => 'TEAM PLAY';

  @override
  String get teamGoal =>
      'One phone for everyone, played by the official rules with chips and challenges. The goal is 10 cards.';

  @override
  String teamStatus(int cards, int goal, int chips) {
    String _temp0 = intl.Intl.pluralLogic(
      chips,
      locale: localeName,
      other: '$chips chips',
      one: '1 chip',
    );
    return '$cards of $goal cards, $_temp0';
  }

  @override
  String chips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chips',
      one: '1 chip',
    );
    return '$_temp0';
  }

  @override
  String get skipForChip => 'Skip\n−1 chip';

  @override
  String get skipForChipLabel => 'Skip song for 1 chip';

  @override
  String get lockIn => 'LOCK IN';

  @override
  String get anyDoubts => 'Any doubts?';

  @override
  String get doubtHint =>
      'Tap your team and put a chip where the card belongs.';

  @override
  String doubtWhere(int number) {
    return 'Team $number: where does the card belong?';
  }

  @override
  String doubts(int number) {
    return 'Team $number challenges';
  }

  @override
  String challengeAt(int number, String gap) {
    return 'Chip of team $number $gap';
  }

  @override
  String get right => 'Correct!';

  @override
  String steals(int number) {
    return 'Team $number steals the card!';
  }

  @override
  String get knewSong => 'Knew title and artist: +1 chip';

  @override
  String get buyHint => 'Tap your team at the top to buy a card for 3 chips.';

  @override
  String buyCard(int price) {
    return 'BUY A CARD: $price CHIPS';
  }

  @override
  String get ruleName => 'Name title and artist before revealing';

  @override
  String get ruleSkip => 'Skip a song';

  @override
  String get ruleDoubt => 'Challenge another team';

  @override
  String get ruleBuy => 'Buy a card without guessing';

  @override
  String get draw => 'IT\'S A TIE!';
}

import 'dart:math';

import 'package:hitster_youtube/pages/playback_icon.dart';
import 'package:hitster_youtube/pages/solo_table.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:hitster_youtube/services/song_playback.dart';
import 'package:hitster_youtube/services/song_sort.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player/youtube_player.dart';

const _maxWidth = 1000.0;

/// Alle Songs einer Version als Playlist: Antippen spielt einen Song, danach
/// folgt von selbst der nächste. Hat mit keinem Spielstand etwas zu tun.
class SongListPage extends StatefulWidget {
  const SongListPage({super.key, required this.pack, this.songs});

  final SoloPack pack;

  /// Nur für Tests; sonst kommen die Songs aus der Datenbank.
  final List<SoloSong>? songs;

  @override
  State<SongListPage> createState() => _SongListPageState();
}

class _SongListPageState extends State<SongListPage> {
  // Die Einstellungen zu Autoplay und Spielzeit gelten nur für das Spiel
  late final _playback = SongPlayback(
    autoPlay: true,
    playSeconds: 0,
    onEnded: _playNext,
  );

  /// In der Reihenfolge der Karten
  late List<SoloSong>? _cards = widget.songs;

  /// So sortiert wie angezeigt; in dieser Folge wird auch gespielt.
  late List<SoloSong>? _songs = widget.songs;
  var _sort = SongSort.card;
  bool _isDescending = false;
  bool _loadFailed = false;
  SoloSong? _current;
  var _query = '';

  /// Der Song kam von selbst an die Reihe und wurde nicht angetippt.
  bool _isAutomatic = false;
  int _brokenInARow = 0;

  @override
  void initState() {
    super.initState();
    _playback.addListener(_onPlayback);
    isOffline.addListener(_retryWhenOnline);
    if (_cards == null) _load();
  }

  @override
  void dispose() {
    isOffline.removeListener(_retryWhenOnline);
    _playback.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final songs = await DatabaseHelper.instance.getAllSongs(widget.pack);
      if (!mounted) return;
      setState(() {
        _cards = songs;
        _applySort();
      });
    } catch (e) {
      debugPrint('Fehler beim Laden der Songs: $e');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _applySort() {
    if (_cards case final cards?) {
      _songs = sortSongs(cards, _sort, descending: _isDescending);
    }
  }

  void _chooseSort(SongSort sort) {
    haptic(HapticFeedback.selectionClick);
    setState(() {
      // Nochmals dieselbe Wahl kehrt die Reihenfolge um
      _isDescending = sort == _sort && !_isDescending;
      _sort = sort;
      _applySort();
    });
  }

  void _onPlayback() {
    if (!mounted) return;
    setState(() {});
    if (_playback.isPlaying) _brokenInARow = 0;
    // Scheitern viele Songs hintereinander, liegt es nicht am Video
    if (_playback.isVideoBroken && _isAutomatic && _brokenInARow < 4) {
      _brokenInARow++;
      _playNext();
    }
  }

  void _retryWhenOnline() {
    final current = _current;
    if (current == null || isOffline.value) return;
    if (_playback.error != null && !_playback.isVideoBroken) {
      _playback.open(current.url);
    }
  }

  void _tap(SoloSong song) {
    if (song == _current && _playback.error == null) {
      _playback.toggle();
      return;
    }
    haptic(HapticFeedback.lightImpact);
    _brokenInARow = 0;
    _isAutomatic = false;
    _current = song;
    _playback.open(song.url);
  }

  void _playNext() {
    final ended = _current;
    // Nicht mitten in der Meldung des Players den Player austauschen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _current != ended) return;
      final next = _songs!.indexOf(ended!) + 1;
      if (next == _songs!.length) return;
      _isAutomatic = true;
      _current = _songs![next];
      _playback.open(_current!.url);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SoloTable(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(child: LayoutBuilder(builder: _buildContent)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final l10n = context.l10n;
    final inset = sideInset(context, _maxWidth);
    return Padding(
      padding: EdgeInsets.fromLTRB(inset - 16, 8, inset, 12),
      child: Column(
        children: [
          Row(
            children: [
              const BackButton(color: Colors.white),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    widget.pack.fullName(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (_songs case final songs?)
                Text(
                  l10n.songCount(songs.length),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Row(
              children: [
                Expanded(
                  child: WhiteSearchField(
                    hint: l10n.searchSongs,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                const SizedBox(width: 4),
                _buildSortMenu(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortMenu() {
    final l10n = context.l10n;
    return PopupMenuButton(
      tooltip: l10n.sort,
      color: const Color(0xFF2B1B3D),
      icon: const Icon(Icons.sort, color: Colors.white),
      onSelected: _chooseSort,
      itemBuilder: (_) => [
        for (final sort in SongSort.values)
          PopupMenuItem(
            value: sort,
            child: Row(
              children: [
                Expanded(
                  child: Text(switch (sort) {
                    SongSort.card => l10n.sortCard,
                    SongSort.year => l10n.sortYear,
                    SongSort.title => l10n.sortTitle,
                    SongSort.artist => l10n.sortArtist,
                  }),
                ),
                const SizedBox(width: 16),
                if (sort == _sort)
                  Icon(
                    _isDescending ? Icons.arrow_downward : Icons.arrow_upward,
                    semanticLabel: _isDescending
                        ? l10n.sortDescending
                        : l10n.sortAscending,
                    size: 20,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, BoxConstraints constraints) {
    final size = constraints.biggest;
    // Breite Fenster zeigen Video und Liste nebeneinander
    final isWide = size.width >= 700 && size.width > size.height;
    final inset = isWide ? sideInset(context, _maxWidth) : 0.0;
    final videoWidth = isWide
        ? (size.width - 2 * inset) * 0.45
        : min(size.width, size.height * 0.45 * 16 / 9);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Flex(
        direction: isWide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: isWide
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (_current != null)
            SizedBox(
              key: const ValueKey('video'),
              width: videoWidth,
              height: min(size.height, videoWidth * 9 / 16),
              child: _buildVideo(),
            ),
          Expanded(
            key: const ValueKey('list'),
            child: _buildList(isWide ? 8 : sideInset(context, _maxWidth) - 12),
          ),
        ],
      ),
    );
  }

  Widget _buildVideo() {
    if (_playback.error case final error?) {
      return ColoredBox(
        color: const Color(0xFF20112F),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(_current!.url),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(context.l10n.openInYoutube),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final controller = _playback.controller;
    if (controller == null) return const SizedBox();
    return YoutubePlayer(key: ObjectKey(controller), controller: controller);
  }

  Widget _buildList(double inset) {
    final songs = _songs;
    if (songs == null) {
      return Center(
        child: _loadFailed
            ? _buildMessage(context.l10n.songsLoadFailed)
            : const CircularProgressIndicator(color: Colors.white),
      );
    }
    final words = _query.toLowerCase().split(' ');
    final found = [
      for (final song in songs)
        if (words.every(
          '${song.artist} ${song.title} ${song.year}'.toLowerCase().contains,
        ))
          song,
    ];
    if (found.isEmpty) {
      return Center(child: _buildMessage(context.l10n.noSongFound));
    }
    // ListTile zeichnet seine Farben auf das nächste Material
    return Material(
      type: MaterialType.transparency,
      child: ListView.builder(
        // Neu sortiert beginnt die Liste wieder oben
        key: ValueKey((_sort, _isDescending)),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          inset,
          4,
          inset,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: found.length,
        itemBuilder: (context, index) => _buildSong(found[index]),
      ),
    );
  }

  Widget _buildMessage(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(color: Colors.white, fontSize: 18),
  );

  Widget _buildSong(SoloSong song) {
    final isCurrent = song == _current;
    return ListTile(
      onTap: () => _tap(song),
      selected: isCurrent,
      selectedTileColor: Colors.white24,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: SizedBox.square(
        dimension: 28,
        child: isCurrent && _playback.error == null
            ? PlaybackIcon(playback: _playback, size: 28)
            : Icon(
                isCurrent ? Icons.error_outline : Icons.play_arrow_rounded,
                color: isCurrent ? Colors.white : Colors.white54,
                size: 28,
              ),
      ),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        song.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white70, fontSize: 14),
      ),
      trailing: Text(
        // Einzelnen Karten fehlt das Jahr
        song.year == 0 ? '' : '${song.year}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w800,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

import '../model/song.dart';
import '../model/playlist.dart';
import '../model/playback_history.dart';

class MusicLibraryService {
  final List<Song> songs = [];
  final List<Playlist> playlists = [];
  final List<PlaybackHistory> playbackHistory = [];

  DateTime _currentHistoryMonth = DateTime.now();

  void addSong({
    required String songId,
    required String songTitle,
    String? filePath,
    DateTime? dateAdded,
  }) {
    final existing = _findSongOrNull(songId);
    if (existing != null) {
      throw Exception('Song $songId already exists');
    }

    songs.add(
      Song(
        title: songTitle,
        filePath: filePath,
        dateAdded: dateAdded ?? DateTime.now(),
      ),
    );
  }

  void removeSong({required String songId}) {
    final song = _findSongOrNull(songId);
    if (song == null) {
      throw Exception('Song $songId not found');
    }
    songs.removeWhere((s) => s.id == songId);
  }

  void addPlaylist({
    required String playlistName,
    DateTime? dateAdded,
    String? description,
  }) {
    playlists.add(
      Playlist(
        name: playlistName,
        dateCreated: dateAdded ?? DateTime.now(),
        description: description,
      ),
    );
  }

  void removePlaylist({required String playlistId}) {
    final playlist = _findPlaylistOrNull(playlistId);
    if (playlist == null) {
      throw Exception('Playlist $playlistId not found');
    }
    playlists.removeWhere((p) => p.id == playlistId);
  }

  void addSongToPlaylist({required String songId, required String playlistId}) {
    final song = _findSongOrNull(songId);
    final playlist = _findPlaylistOrNull(playlistId);

    if (song == null) {
      throw Exception('Song $songId not found');
    }
    if (playlist == null) {
      throw Exception('Playlist $playlistId not found');
    }

    playlist.songs ??= [];
    if (playlist.songs!.contains(song)) {
      throw Exception('Song $songId already exists in playlist $playlistId');
    }

    playlist.songs!.add(song);
  }

  void removeSongFromPlaylist({
    required String songId,
    required String playlistId,
  }) {
    final song = _findSongOrNull(songId);
    final playlist = _findPlaylistOrNull(playlistId);

    if (song == null) {
      throw Exception('Song $songId not found');
    }
    if (playlist == null) {
      throw Exception('Playlist $playlistId not found');
    }

    final playlistSongs = playlist.songs;
    if (playlistSongs == null || !playlistSongs.remove(song)) {
      throw Exception('Song $songId does not exist in playlist $playlistId');
    }
  }

  void renameSong({required String songId, required String newTitle}) {
    final song = _findSongOrNull(songId);
    if (song == null) {
      throw Exception('Song $songId not found');
    }
    song.title = newTitle;
  }

  void renamePlaylist({required String playlistId, required String newName}) {
    final playlist = _findPlaylistOrNull(playlistId);
    if (playlist == null) {
      throw Exception('Playlist $playlistId not found');
    }
    playlist.name = newName;
  }

  List<Song> searchSongsByTitle(String title) {
    if (title.trim().isEmpty) {
      return [];
    }

    final words = title.toLowerCase().split(RegExp(r'\s+'));
    return songs
        .where(
          (song) =>
              words.every((word) => song.title.toLowerCase().contains(word)),
        )
        .toList();
  }

  Song? _findSongOrNull(String songId) {
    for (final song in songs) {
      if (song.id == songId) {
        return song;
      }
    }
    return null;
  }

  Playlist? _findPlaylistOrNull(String playlistId) {
    for (final playlist in playlists) {
      if (playlist.id == playlistId) {
        return playlist;
      }
    }
    return null;
  }

  PlaybackHistory? _findPlaybackHistoryOrNull(String? playbackHistoryId) {
    for (final history in playbackHistory) {
      if (history.id == playbackHistoryId) {
        return history;
      }
    }
    return null;
  }

  void addPlaybackHistory({required String songId, String? playbackHistoryId}) {
    if (_findPlaybackHistoryOrNull(playbackHistoryId) != null) {
      throw Exception('PlaybackHistory $playbackHistoryId already exists');
    }

    final song = _findSongOrNull(songId);
    if (song == null) {
      throw Exception('Song $songId not found');
    }

    playbackHistory.add(PlaybackHistory(song: song));
  }

  void resetPlaybackHistoryEveryMonth() {
    final now = DateTime.now();

    if (now.year != _currentHistoryMonth.year ||
        now.month != _currentHistoryMonth.month) {
      playbackHistory.clear();
      _currentHistoryMonth = now;
    }
  }

  int getPlayCount(String songId) {
    return playbackHistory.where((entry) => entry.song.id == songId).length;
  }

  List<Song> getTopPlayedThisMonth() {
    resetPlaybackHistoryEveryMonth();

    final ranked = [...songs];
    ranked.sort((a, b) => getPlayCount(b.id).compareTo(getPlayCount(a.id)));

    return ranked.where((song) => getPlayCount(song.id) > 0).take(10).toList();
  }

  List<Song> getRecentlyListenedFromHistory() {
    final Set<String> seen = {};
    final List<Song> recent = [];

    for (final entry in playbackHistory.reversed) {
      if (seen.add(entry.song.id)) {
        recent.add(entry.song);
      }
      if (recent.length == 5) {
        break;
      }
    }
    return recent;
  }

  List<Song> sortSongsByTitle({bool ascending = true, List<Song>? songList}) {
    final songs = songList ?? this.songs;
    final sorted = [...songs];
    sorted.sort(
      (a, b) => ascending
          ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
          : b.title.toLowerCase().compareTo(a.title.toLowerCase()),
    );
    return sorted;
  }

  List<Song> sortSongsByDateAdded({
    bool ascending = true,
    List<Song>? songList,
  }) {
    final songs = songList ?? this.songs;
    final sorted = [...songs];
    sorted.sort(
      (a, b) => ascending
          ? a.dateAdded.compareTo(b.dateAdded)
          : b.dateAdded.compareTo(a.dateAdded),
    );
    return sorted;
  }

  List<Playlist> sortPlaylistsByTitle({
    bool ascending = true,
    List<Playlist>? playlistList,
  }) {
    final sorted = [...(playlistList ?? playlists)];
    sorted.sort(
      (a, b) => ascending
          ? a.name.toLowerCase().compareTo(b.name.toLowerCase())
          : b.name.toLowerCase().compareTo(a.name.toLowerCase()),
    );
    return sorted;
  }

  List<Playlist> sortPlaylistByDateAdded({
    bool ascending = true,
    List<Playlist>? playlistList,
  }) {
    final sorted = [...(playlistList ?? playlists)];
    sorted.sort(
      (a, b) => ascending
          ? a.dateCreated.compareTo(b.dateCreated)
          : b.dateCreated.compareTo(a.dateCreated),
    );
    return sorted;
  }

  List<Playlist> searchPlaylistsByName(String name) {
    if (name.trim().isEmpty) {
      return [];
    }

    final words = name.toLowerCase().split(RegExp(r'\s+'));
    return playlists
        .where(
          (playlist) =>
              words.every((word) => playlist.name.toLowerCase().contains(word)),
        )
        .toList();
  }

  void syncFromDisk(List<Song> diskSongs) {
    final List<String> existingPaths = [];
    for (final song in songs) {
      final path = song.filePath;
      if (path != null) {
        existingPaths.add(path);
      }
    }

    for (final diskSong in diskSongs) {
      final path = diskSong.filePath;
      if (path != null && !existingPaths.contains(path)) {
        songs.add(
          Song(
            title: diskSong.title,
            filePath: path,
            dateAdded: diskSong.dateAdded,
          ),
        );
      }
    }
  }
}

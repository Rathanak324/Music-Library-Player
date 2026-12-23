import 'package:flutter/material.dart';
import '../../model/song.dart';
import '../../service/audio_player.dart';
import '../../service/music_library.dart';
import '../widgets/music_library.dart';
import '../widgets/search_box.dart';
import '../widgets/sort_menu_button.dart';

class MusicLibraryScreen extends StatefulWidget {
  const MusicLibraryScreen({
    super.key,
    required this.musicLibraryService,
    required this.audioPlayerService,
    required this.onSongTap,
    this.onRefresh,
  });

  final MusicLibraryService musicLibraryService;
  final AudioPlayerService audioPlayerService;
  final Future<void> Function()? onRefresh;
  final Future<void> Function(Song song) onSongTap;

  @override
  State<MusicLibraryScreen> createState() => _MusicLibraryScreenState();
}

class _MusicLibraryScreenState extends State<MusicLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  LibrarySortOption _sortOption = LibrarySortOption.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  
  Future<void> handleSongTap(Song song) async {
    await widget.onSongTap(song);
  }

  List<Song> _visibleSongs() {
    final service = widget.musicLibraryService;

    // searchSongsByTitle returns [] for empty input, so fall back to service.songs.
    final filtered = _query.trim().isEmpty
        ? service.songs
        : service.searchSongsByTitle(_query);

    switch (_sortOption) {
      case LibrarySortOption.newest:
        return service.sortSongsByDateAdded(
          songList: filtered,
          ascending: false,
        );
      case LibrarySortOption.oldest:
        return service.sortSongsByDateAdded(
          songList: filtered,
          ascending: true,
        );
      case LibrarySortOption.aToZ:
        return service.sortSongsByTitle(
          songList: filtered,
          ascending: true,
        );
      case LibrarySortOption.zToA:
        return service.sortSongsByTitle(
          songList: filtered,
          ascending: false,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleSongs = _visibleSongs();

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: 20,),
          LibrarySearchBar(
            controller: _searchController,
            query: _query,
            hintText: 'Search songs...',
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
            onClear: () {
              _searchController.clear();
              setState(() {
                _query = '';
              });
            },
          ),
          SortMenuButton(
            selectedOption: _sortOption,
            onSelected: (option) {
              setState(() {
                _sortOption = option;
              });
            },
          ),
          Expanded(
            child: MusicLibrary(
              songs: visibleSongs,
              audioPlayerService: widget.audioPlayerService,
              onRefresh: widget.onRefresh,
              onSongTap: handleSongTap,
              emptyMessage: _query.trim().isEmpty
                  ? 'No songs found'
                  : 'No matching songs',
            ),
          ),
        ],
      ),
    );
  }
}
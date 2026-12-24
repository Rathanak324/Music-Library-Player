import 'package:flutter/material.dart';

import '../../model/playlist.dart';
import '../../model/song.dart';
import '../../service/music_library.dart';
import '../widgets/abbreviation_box.dart';
import '../widgets/search_box.dart';
import '../widgets/sort_menu_button.dart';
import 'playlist_detail_screen.dart';
import 'create_playlist_screen.dart';

class PlaylistLibraryScreen extends StatefulWidget {
  const PlaylistLibraryScreen({
    super.key,
    required this.musicLibraryService,
    required this.onSongTap,
  });

  final MusicLibraryService musicLibraryService;
  final Future<void> Function(Song song) onSongTap;

  @override
  State<PlaylistLibraryScreen> createState() => _PlaylistLibraryScreenState();
}

class _PlaylistLibraryScreenState extends State<PlaylistLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  LibrarySortOption _sortOption = LibrarySortOption.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Playlist> _visiblePlaylists() {
    final service = widget.musicLibraryService;
    final filtered = _query.trim().isEmpty
        ? service.playlists
        : service.searchPlaylistsByName(_query);

    switch (_sortOption) {
      case LibrarySortOption.newest:
        return service.sortPlaylistByDateAdded(
          playlistList: filtered,
          ascending: false,
        );
      case LibrarySortOption.oldest:
        return service.sortPlaylistByDateAdded(
          playlistList: filtered,
          ascending: true,
        );
      case LibrarySortOption.aToZ:
        return service.sortPlaylistsByTitle(
          playlistList: filtered,
          ascending: true,
        );
      case LibrarySortOption.zToA:
        return service.sortPlaylistsByTitle(
          playlistList: filtered,
          ascending: false,
        );
    }
  }

  Future<void> _openCreatePlaylist() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlaylistNamingScreen(
          musicLibraryService: widget.musicLibraryService,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openPlaylistDetail(Playlist playlist) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlaylistDetailScreen(
          musicLibraryService: widget.musicLibraryService,
          playlist: playlist,
          onSongTap: widget.onSongTap,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final visiblePlaylists = _visiblePlaylists();

    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: LibrarySearchBar(
                  controller: _searchController,
                  query: _query,
                  hintText: 'Search playlists...',
                  onChanged: (value) => setState(() => _query = value),
                  onClear: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 8, 0),
                child: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _openCreatePlaylist,
                ),
              ),
            ],
          ),
          SortMenuButton(
            selectedOption: _sortOption,
            onSelected: (option) => setState(() => _sortOption = option),
          ),
          Expanded(
            child: visiblePlaylists.isEmpty
                ? Center(
                    child: Text(
                      _query.trim().isEmpty
                          ? 'No playlists yet'
                          : 'No matching playlists',
                    ),
                  )
                : ListView.builder(
                    itemCount: visiblePlaylists.length,
                    itemBuilder: (context, index) {
                      final playlist = visiblePlaylists[index];
                      final desc = playlist.description?.trim() ?? '';

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: AbbreviationBox(title: playlist.name),
                        title: Text(
                          playlist.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: desc.isNotEmpty
                            ? Text(
                                desc,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        onTap: () => _openPlaylistDetail(playlist),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../model/playlist.dart';
import '../../model/song.dart';
import '../../service/music_library.dart';
import '../theme/app_theme.dart';
import 'abbreviation_box.dart';
import 'search_box.dart';

class AddSongBottomSheet extends StatefulWidget {
  const AddSongBottomSheet({
    super.key,
    required this.musicLibraryService,
    required this.playlist,
  });

  final MusicLibraryService musicLibraryService;
  final Playlist playlist;

  @override
  State<AddSongBottomSheet> createState() => _AddSongBottomSheetState();
}

class _AddSongBottomSheetState extends State<AddSongBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Song> _visibleSongs() {
    final service = widget.musicLibraryService;
    if (_query.trim().isEmpty) return service.songs;
    return service.searchSongsByTitle(_query);
  }

  bool _isInPlaylist(Song song) {
    final songs = widget.playlist.songs ?? [];
    return songs.any((s) => s.id == song.id);
  }

  void _toggleSong(Song song) {
    setState(() {
      if (_isInPlaylist(song)) {
        widget.musicLibraryService.removeSongFromPlaylist(
          songId: song.id,
          playlistId: widget.playlist.id,
        );
      } else {
        widget.musicLibraryService.addSongToPlaylist(
          songId: song.id,
          playlistId: widget.playlist.id,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleSongs = _visibleSongs();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          children: [
            const Text(
              'Find',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            LibrarySearchBar(
              controller: _searchController,
              query: _query,
              hintText: 'Search songs...',
              onChanged: (value) => setState(() => _query = value),
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
            Expanded(
              child: visibleSongs.isEmpty
                  ? Center(
                      child: Text(
                        _query.trim().isEmpty
                            ? 'No songs available'
                            : 'No matching songs',
                      ),
                    )
                  : ListView.builder(
                      itemCount: visibleSongs.length,
                      itemBuilder: (context, index) {
                        final song = visibleSongs[index];
                        final isAdded = _isInPlaylist(song);

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: AbbreviationBox(title: song.title),
                          title: Text(
                            song.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              isAdded ? Icons.check_circle : Icons.add_circle,
                              color: isAdded
                                  ? AppTheme.primary
                                  : AppTheme.textPrimary,
                            ),
                            onPressed: () => _toggleSong(song),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

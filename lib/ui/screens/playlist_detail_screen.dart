import 'package:flutter/material.dart';
import 'package:flutter_project/ui/widgets/add_song_to_playlist.dart';
import '../../model/playlist.dart';
import '../../model/song.dart';
import '../../service/music_library.dart';
import '../theme/app_theme.dart';
import '../widgets/abbreviation_box.dart';

class PlaylistDetailScreen extends StatefulWidget {
  const PlaylistDetailScreen({
    super.key,
    required this.musicLibraryService,
    required this.playlist,
    required this.onSongTap,
  });

  final MusicLibraryService musicLibraryService;
  final Playlist playlist;
  final Future<void> Function(Song song) onSongTap;

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  Future<void> _openAddSongSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddSongBottomSheet(
        musicLibraryService: widget.musicLibraryService,
        playlist: widget.playlist,
      ),
    );

    if (mounted) setState(() {});
  }

  void _removeSong(Song song) {
    setState(() {
      widget.musicLibraryService.removeSongFromPlaylist(
        songId: song.id,
        playlistId: widget.playlist.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final playlist = widget.playlist;
    final songs = playlist.songs ?? [];
    final description = playlist.description?.trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add song',
            onPressed: _openAddSongSheet,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: AbbreviationBox(
              title: playlist.name,
              size: 120,
              borderRadius: 12,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              playlist.name,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Description',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
              child: Text(
                description,
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: songs.isEmpty
                ? const Center(
                    child: Text('No songs yet. Tap + to add songs.'),
                  )
                : ListView.builder(
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      final song = songs[index];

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
                          icon: const Icon(Icons.delete),
                          onPressed: () => _removeSong(song),
                        ),
                        onTap: () => widget.onSongTap(song),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
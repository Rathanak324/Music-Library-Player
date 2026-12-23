import 'package:flutter/material.dart';
import 'package:flutter_project/model/song.dart';
import 'package:flutter_project/service/music_library.dart';
import 'package:flutter_project/ui/theme/app_theme.dart';
import 'package:flutter_project/ui/widgets/horizontal_song_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onRefresh,
    required this.musicLibraryService,
    required this.onSongTap,
  });

  final Future<void> Function() onRefresh;
  final MusicLibraryService musicLibraryService;
  final Future<void> Function(Song song) onSongTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
 
  Future<void> handleSongTap(Song song) async {
    await widget.onSongTap(song);
  }

  @override
  Widget build(BuildContext context) {
    final List<Song> recentlyAdded = widget.musicLibraryService.sortSongsByDateAdded(ascending: false);
    final List<Song> recentlyListened = widget.musicLibraryService.getRecentlyListenedFromHistory();
    final List<Song> topPlayed = widget.musicLibraryService.getTopPlayedThisMonth();

    return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            HorizontalSongList(
              title: 'Recently Added',
              songs: recentlyAdded,
              onSongTap: handleSongTap,
            ),
            SizedBox(height: 28),
            HorizontalSongList(
              title: 'Recently Listened',
              songs: recentlyListened,
              onSongTap: handleSongTap,
            ),
            SizedBox(height: 28),
            Text(
              'Top Played This Month',
               style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            if (topPlayed.isEmpty)
              Text('No played songs this month yet.')
            else
              ...topPlayed.map((song) {
                int count = widget.musicLibraryService.getPlayCount(song.id);
                return ListTile(
                  title: Text(
                    song.title,
                  ),
                  subtitle: Text('$count ${count == 1 ? 'play' : 'plays'}'),
                );
              }),
          ],
        ),
      );
  }
}
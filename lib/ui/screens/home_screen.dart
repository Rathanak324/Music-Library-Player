import 'package:flutter/material.dart';
import 'package:flutter_project/model/song.dart';
import 'package:flutter_project/service/music_library.dart';
import 'package:flutter_project/ui/theme/app_theme.dart';
import 'package:flutter_project/ui/widgets/horizontal_song_list.dart';

class HomeScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final recentlyAdded = musicLibraryService.sortSongsByDateAdded(
      ascending: false,
    );
    final recentlyListened = musicLibraryService
        .getRecentlyListenedFromHistory();
    final topPlayed = musicLibraryService.getTopPlayedThisMonth();

   return RefreshIndicator(
  onRefresh: onRefresh,
  child: ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
    children: [
      HorizontalSongList(
        title: 'Recently Added',
        songs: recentlyAdded,
        onSongTap: onSongTap,
      ),
      const SizedBox(height: 28),
      HorizontalSongList(
        title: 'Recently Listened',
        songs: recentlyListened,
        onSongTap: onSongTap,
      ),
      const SizedBox(height: 28),
      const Text(
        'Top Played This Month',
        style: TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 12),
      if (topPlayed.isEmpty)
        const Text('No played songs this month yet.')
      else
        ...topPlayed.map((song) {
          final count = musicLibraryService.getPlayCount(song.id);
          return ListTile(
            title: Text(song.title),
            subtitle: Text('$count ${count == 1 ? 'play' : 'plays'}'),
          );
        }),
    ],
  ),
); 
  }
}

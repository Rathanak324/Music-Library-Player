import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_project/model/song.dart';
import 'package:flutter_project/service/audio_player.dart';
import 'abbreviation_box.dart';

class MusicLibrary extends StatelessWidget {
  const MusicLibrary({
    super.key,
    required this.songs,
    required this.audioPlayerService,
    required this.onSongTap,
    this.onRefresh,
    this.emptyMessage = 'No songs found',
  });

  final List<Song> songs;
  final AudioPlayerService audioPlayerService;
  final Future<void> Function()? onRefresh;
  final String emptyMessage;
  final ValueChanged<Song> onSongTap;
  

  Widget _wrapRefresh(Widget child) {
    final refresh = onRefresh;
    if (refresh == null) return child;
    return RefreshIndicator(onRefresh: refresh, child: child);
  }

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) {
      return _wrapRefresh(
        ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 240),
            Center(child: Text(emptyMessage)),
          ],
        ),
      );
    }

    return _wrapRefresh(
      StreamBuilder<PlayerState>(
        stream: audioPlayerService.player.onPlayerStateChanged,
        initialData: audioPlayerService.player.state,
        builder: (context, snapshot) {

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              final isCurrent = audioPlayerService.currentSong?.id == song.id;

              return ListTile(
                selected: isCurrent,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: AbbreviationBox(
                  title: song.title,
                  isHighlighted: isCurrent,
                ),
                title: Text(
                  song.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => onSongTap(songs[index]),
              );
            },
          );
        },
      ),
    );
  }
}
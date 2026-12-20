import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_project/model/song.dart';
import 'package:flutter_project/service/audio_player.dart';

class MusicLibrary extends StatelessWidget {
  const MusicLibrary({
    super.key,
    required this.songs,
    required this.audioPlayerService,
    this.onRefresh,
    this.emptyMessage = 'No songs found',
  });

  final List<Song> songs;
  final AudioPlayerService audioPlayerService;
  final Future<void> Function()? onRefresh;
  final String emptyMessage;

  Future<void> _onSongTap(BuildContext context, Song song) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final isCurrent = audioPlayerService.currentSong?.id == song.id;
      final state = audioPlayerService.player.state;

      if (isCurrent &&
          (state == PlayerState.playing || state == PlayerState.paused)) {
        audioPlayerService.togglePlayPause();
      } else {
        await audioPlayerService.playSong(song);
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not play "${song.title}": $e')),
      );
    }
  }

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
          final playerState = snapshot.data;

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              final isCurrent = audioPlayerService.currentSong?.id == song.id;
              final isPlaying = isCurrent && playerState == PlayerState.playing;

              return ListTile(
                selected: isCurrent,
                leading: Icon(
                  isPlaying ? Icons.pause_circle : Icons.play_circle,
                ),
                title: Text(song.title),
                onTap: () => _onSongTap(context, song),
              );
            },
          );
        },
      ),
    );
  }
}
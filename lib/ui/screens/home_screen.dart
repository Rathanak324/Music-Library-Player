import 'package:flutter/material.dart';
import 'package:flutter_project/model/song.dart';
import 'package:flutter_project/service/audio_player.dart';
import 'package:flutter_project/ui/widgets/music_library.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.songs,
    required this.onRefresh,
    required this.audioPlayerService,
  });

  final List<Song> songs;
  final Future<void> Function() onRefresh;
  final AudioPlayerService audioPlayerService;

  @override
  Widget build(BuildContext context) {
    return MusicLibrary(
      songs: songs,
      audioPlayerService: audioPlayerService,
      onRefresh: onRefresh,
      emptyMessage: 'No MP3 files found',
    );
  }
}
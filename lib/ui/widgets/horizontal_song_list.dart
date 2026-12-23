import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../model/song.dart';
import '../theme/app_theme.dart';
import 'song_card.dart';

class HorizontalSongList extends StatelessWidget {
  const HorizontalSongList({
    super.key,
    required this.title,
    required this.songs,
    required this.onSongTap,
  });

  final String title;
  final List<Song> songs;
  final ValueChanged<Song> onSongTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 130,
          child: songs.isEmpty
              ? Text("There are no songs")
              : Row(
                children: [
                  for (int i = 0 ; i < math.min(3, songs.length) ; i++)
                     SongCard(song: songs[i], onTap: () => onSongTap(songs[i])),
                ],
              )
        ),
      ],
    );
  }
}
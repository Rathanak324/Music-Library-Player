import 'package:flutter/material.dart';

import '../../model/song.dart';
import '../theme/app_theme.dart';

class SongCard extends StatelessWidget {
  const SongCard({
    super.key,
    required this.song,
    required this.onTap,
  });

  final Song song;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: EdgeInsets.only(right: 14),
        child: Column(
          children: [
            Container(
              color: AppTheme.primaryMuted,
              width: 100,
              height: 100,
              child: Center(child: Text(song.title[0], style: TextStyle(fontSize: 28),)),
            ),
            SizedBox(height: 8),
            Text(
              song.title,
              maxLines: 1,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight(500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
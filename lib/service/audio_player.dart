import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../model/song.dart';

class AudioPlayerService {
  final AudioPlayer player = AudioPlayer();

  Song? currentSong;

  Future<void> playSong(
    Song song, {
    Uint8List? webBytes,
    String? webUrl,
  }) async {
    currentSong = song;
    await player.stop();

    if (kIsWeb) {
      if (webBytes != null) {
        await player.play(BytesSource(webBytes));
      } else if (webUrl != null && webUrl.isNotEmpty) {
        await player.play(UrlSource(webUrl));
      } else if (song.filePath != null &&
          (song.filePath!.startsWith('http://') ||
              song.filePath!.startsWith('https://') ||
              song.filePath!.startsWith('blob:'))) {
        await player.play(UrlSource(song.filePath!));
      } else {
        throw ArgumentError(
          'On Flutter Web, provide webBytes, webUrl, or an http/https/blob URL.',
        );
      }
    } else {
      final path = song.filePath;
      if (path == null || path.isEmpty) {
        throw ArgumentError('Song filePath is missing');
      }
      await player.play(DeviceFileSource(path));
    }
  }

  void togglePlayPause() {
    if (player.state == PlayerState.playing) {
      player.pause();
    } else if (player.state == PlayerState.paused) {
      player.resume();
    }
  }

  void dispose() {
    player.dispose();
  }
}
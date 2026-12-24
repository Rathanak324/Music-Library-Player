import 'package:audioplayers/audioplayers.dart';
import '../model/song.dart';

class AudioPlayerService {
  final AudioPlayer player = AudioPlayer();

  Song? currentSong;

  Future<void> playSong(Song song) async {
  
  if (song.filePath.isEmpty) {
    throw Exception('Song file path is missing');
  }

  currentSong = song;
  await player.play(DeviceFileSource(song.filePath));
}

  void togglePlayPause() {
    if (player.state == PlayerState.playing) {
      player.pause();
    } else if (player.state == PlayerState.paused) {
      player.resume();
    }
  }
}
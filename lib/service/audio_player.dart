import 'package:audioplayers/audioplayers.dart';
import '../model/song.dart';

class AudioPlayerService {
  final AudioPlayer player = AudioPlayer();

  Song? currentSong;

  Future<void> playSong(Song song) async {
  String? path = song.filePath;
  
  if (path == null || path.isEmpty) {
    throw Exception('Song filePath is missing');
  }

  currentSong = song;
  await player.play(DeviceFileSource(path));
}

  void togglePlayPause() {
    if (player.state == PlayerState.playing) {
      player.pause();
    } else if (player.state == PlayerState.paused) {
      player.resume();
    }
  }
}
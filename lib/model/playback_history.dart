import 'song.dart';
import 'package:uuid/uuid.dart';

const Uuid _idGenerator = Uuid();

class PlaybackHistory {
  final String id;
  final Song song;
  final Duration listenedDuration;

  PlaybackHistory({
    String? id,
    required this.song,
    required this.listenedDuration,
  }) : id = id ?? _idGenerator.v4();
}
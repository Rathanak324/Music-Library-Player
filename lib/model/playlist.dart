import 'song.dart';
import 'package:uuid/uuid.dart';

const Uuid _idGenerator = Uuid();

class Playlist {
  String id;
  String name;
  String? description;
  String? imagePath;
  DateTime dateCreated;
  List<Song>? songs= [];

  Playlist({
    String? playlistId,
    required this.name,
    this.description,
    this.imagePath,
    required this.dateCreated,
    this.songs,
  }) : id = playlistId ?? _idGenerator.v4();
}
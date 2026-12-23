import 'package:uuid/uuid.dart';

const Uuid _idGenerator = Uuid();

class Song {
  final String id;
  String title;
  final String? filePath;
  final DateTime dateAdded;

  Song({
    String? id,
    required this.title,
    required this.filePath,
    required this.dateAdded,
  }) : id = id ?? _idGenerator.v4();
}
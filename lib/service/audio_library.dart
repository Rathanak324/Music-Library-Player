import 'dart:async';
import 'dart:io';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import '../model/song.dart';

class AudioLibraryService {
  final OnAudioQuery audioQuery = OnAudioQuery();
  final Directory downloadDir = Directory('/storage/emulated/0/Download');

  Future<bool> ensureAudioPermission() async {
    if (await Permission.audio.isGranted) return true;

    final status = await Permission.audio.request();
    return status.isGranted;
  }

  Future<List<Song>> loadDeviceAudios() async {
    if (!(await ensureAudioPermission())) return [];

    List<Song> songs = [];
    
    await for (var entity in downloadDir.list()) {
      if (entity is File && entity.path.toLowerCase().endsWith('.mp3')) {
        final title = entity.uri.pathSegments.last;

        songs.add(Song(id: entity.path, title: title, filePath: entity.path, dateAdded: DateTime.now()));
      }
    }
    
    return songs;
  }
}
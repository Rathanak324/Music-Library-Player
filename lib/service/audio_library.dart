import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import '../model/song.dart';

class AudioLibraryService {
  AudioLibraryService({
    OnAudioQuery? audioQuery,
    Directory? downloadDirectory,
  })  : _audioQuery = audioQuery ?? OnAudioQuery(),
        _downloadDir =
            downloadDirectory ?? Directory('/storage/emulated/0/Download');

  final OnAudioQuery _audioQuery;
  final Directory _downloadDir;

  Future<bool> ensureAudioPermission() async {
    if (await Permission.audio.isGranted) return true;
    final status = await Permission.audio.request();
    return status.isGranted;
  }

  Future<List<Song>> loadDeviceAudios() async {
    if (!await ensureAudioPermission()) {
      debugPrint('Audio permission denied');
      return [];
    }

    final songs = <Song>[];

    try {
      final exists = await _downloadDir.exists();
      
      if (exists) {
        await for (final entity in _downloadDir.list(followLinks: false))
         {
          if (entity is File && entity.path.toLowerCase().endsWith('.mp3')) {
            final stat = await entity.stat();
            final fileName = entity.uri.pathSegments.last;
            final title = fileName.replaceAll(
              RegExp(r'\.mp3$', caseSensitive: false),
              '',
            );
            songs.add(
              Song(
                id: entity.path,
                title: title,
                filePath: entity.path,
                dateAdded: stat.modified,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Download scan failed: $e');
    }

    return songs;
  }

  Future<void> scanUploadedFile(String filePath) async {
    try {
      await _audioQuery.scanMedia(filePath);
      debugPrint('Media scan triggered: $filePath');
    } catch (e) {
      debugPrint('Scan failed: $e');
    }
  }

}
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

  final ValueNotifier<int> songsChanged = ValueNotifier<int>(0);

  Timer? _pollTimer;
  final Set<String> _knownPaths = <String>{};
  bool _isScanning = false;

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
      if (await _downloadDir.exists()) {
        await for (final entity in _downloadDir.list(followLinks: false)) {
          if (entity is File && entity.path.toLowerCase().endsWith('.mp3')) {
            final stat = await entity.stat();
            final fileName = entity.uri.pathSegments.last;
            final title = fileName.replaceAll(RegExp(r'\.mp3$', caseSensitive: false), '');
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

  Future<void> startWatchingUploads({
    Duration interval = const Duration(seconds: 3),
  }) async {
    if (_pollTimer != null) return;

    _knownPaths
      ..clear()
      ..addAll(await _listMp3Paths());

    _pollTimer = Timer.periodic(interval, (_) {
      unawaited(_checkForNewUploads());
    });
  }

  Future<void> _checkForNewUploads() async {
    if (_isScanning) return;
    _isScanning = true;

    try {
      final currentPaths = await _listMp3Paths();
      var foundNew = false;

      for (final path in currentPaths) {
        if (_knownPaths.add(path)) {
          foundNew = true;
          await scanUploadedFile(path);
        }
      }

      if (foundNew) {
        songsChanged.value++;
      }
    } finally {
      _isScanning = false;
    }
  }

  Future<List<String>> _listMp3Paths() async {
    if (!await _downloadDir.exists()) return const [];

    final paths = <String>[];
    await for (final entity in _downloadDir.list(followLinks: false)) {
      if (entity is File && entity.path.toLowerCase().endsWith('.mp3')) {
        paths.add(entity.path);
      }
    }
    return paths;
  }

  void stopWatchingUploads() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void dispose() {
    stopWatchingUploads();
    songsChanged.dispose();
  }
}
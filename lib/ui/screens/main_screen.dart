import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_project/model/song.dart';
import 'package:flutter_project/service/audio_library.dart';
import 'package:flutter_project/service/audio_player.dart';
import 'package:flutter_project/service/file_transfer.dart';
import 'package:flutter_project/service/music_library.dart';
import 'package:flutter_project/ui/screens/home_screen.dart';
import 'package:flutter_project/ui/screens/import_music_screen.dart';
import 'package:flutter_project/ui/screens/music_library_screen.dart';
import 'package:flutter_project/ui/screens/playlist_library_screen.dart';

class MainScreen extends StatefulWidget {
  final MusicLibraryService musicLibraryService;
  final AudioLibraryService audioLibraryService;
  final AudioPlayerService audioPlayerService;
  final FileTransferService fileTransferService;

  const MainScreen({
    super.key,
    required this.musicLibraryService,
    required this.audioLibraryService,
    required this.audioPlayerService,
    required this.fileTransferService,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;
  List<Song> _songs = [];

  @override
  void initState() {
    super.initState();
    widget.audioLibraryService.songsChanged.addListener(_handleSongsChanged);
    unawaited(widget.audioLibraryService.startWatchingUploads());
    unawaited(_refreshFromDisk());
  }

  void _handleSongsChanged() {
    unawaited(_refreshFromDisk());
  }

  Future<void> _refreshFromDisk() async {
    if (!mounted) return;

    try {
      final diskSongs = await widget.audioLibraryService.loadDeviceAudios();
      if (!mounted) return;
      widget.musicLibraryService.syncFromDisk(diskSongs);
      setState(() {
        _songs = List<Song>.unmodifiable(widget.musicLibraryService.songs);
      });
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to refresh library: $e')),
      );
    }
  }

  void notifyLibraryMutated() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    widget.audioLibraryService.songsChanged.removeListener(_handleSongsChanged);
    unawaited(widget.fileTransferService.dispose());
    widget.audioLibraryService.dispose();
    widget.audioPlayerService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: [
          HomeScreen(
            songs: _songs,
            onRefresh: _refreshFromDisk,
            audioPlayerService: widget.audioPlayerService,
          ),
          const MusicLibraryScreen(),
          const PlaylistLibraryScreen(),
          ImportMusicScreen(
            audioLibraryService: widget.audioLibraryService,
            fileTransferService: widget.fileTransferService,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'home'),
          NavigationDestination(icon: Icon(Icons.music_note), label: 'Music Library'),
          NavigationDestination(icon: Icon(Icons.playlist_add), label: 'Playlist Library'),
          NavigationDestination(icon: Icon(Icons.add), label: 'Import Music'),
        ],
      ),
    );
  }
}
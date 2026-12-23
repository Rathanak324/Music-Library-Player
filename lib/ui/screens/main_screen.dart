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

  @override
  void initState() {
    super.initState();
    refreshFromDisk();
  }

  Future<void> onSongTap(Song song) async {
    final playerService = widget.audioPlayerService;

    if (playerService.currentSong?.id == song.id) {
      playerService.togglePlayPause();
      setState(() {});
      return;
    }

    await playerService.playSong(song);
    if (!mounted) return;

    widget.musicLibraryService.addPlaybackHistory(
      songId: song.id,
    );

    setState(() {});
  }

  Future<void> refreshFromDisk() async {
    final diskSongs = await widget.audioLibraryService.loadDeviceAudios();
    if (!mounted) return;

    widget.musicLibraryService.syncFromDisk(diskSongs);
    setState(() {});
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: [
          HomeScreen(
            onRefresh: refreshFromDisk,
            musicLibraryService: widget.musicLibraryService,
            onSongTap: onSongTap,
          ),
          MusicLibraryScreen(audioPlayerService: widget.audioPlayerService, musicLibraryService: widget.musicLibraryService, onRefresh: refreshFromDisk, onSongTap: onSongTap),
          
          PlaylistLibraryScreen(
            musicLibraryService: widget.musicLibraryService,
            onSongTap: onSongTap,
          ),
                    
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
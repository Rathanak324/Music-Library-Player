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
import 'package:flutter_project/ui/theme/app_theme.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AudioLibraryService audioLibraryService = AudioLibraryService();
  final FileTransferService fileTransferService = FileTransferService();
  final AudioPlayerService audioPlayerService = AudioPlayerService();
  final MusicLibraryService musicLibraryService = MusicLibraryService();
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    refreshFromDisk();
  }

  Future<void> onSongTap(Song song) async {
    if (audioPlayerService.currentSong?.id == song.id) {
      audioPlayerService.togglePlayPause();
      setState(() {});
      return;
    }

    await audioPlayerService.playSong(song);
    if (!mounted) return;

    musicLibraryService.addPlaybackHistory(
      songId: song.id,
    );

    setState(() {});
  }

  Future<void> refreshFromDisk() async {
    final diskSongs = await audioLibraryService.loadDeviceAudios();
    if (!mounted) return;

    musicLibraryService.syncFromDisk(diskSongs);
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
            musicLibraryService: musicLibraryService,
            onSongTap: onSongTap,
          ),
          MusicLibraryScreen(audioPlayerService: audioPlayerService, musicLibraryService: musicLibraryService, onRefresh: refreshFromDisk, onSongTap: onSongTap),
          
          PlaylistLibraryScreen(
            musicLibraryService: musicLibraryService,
            onSongTap: onSongTap,
          ),
                    
          ImportMusicScreen(
            audioLibraryService: audioLibraryService,
            fileTransferService: fileTransferService,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        indicatorColor: Colors.transparent,
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home, color: AppTheme.primary), label: 'home'),
          NavigationDestination(icon: Icon(Icons.music_note, color: AppTheme.primary), label: 'Music Library'),
          NavigationDestination(icon: Icon(Icons.playlist_add, color: AppTheme.primary), label: 'Playlist Library'),
          NavigationDestination(icon: Icon(Icons.add, color: AppTheme.primary), label: 'Import Music'),
        ],
      ),
    );
  }
}
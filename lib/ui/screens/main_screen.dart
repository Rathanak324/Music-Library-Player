import 'package:audioplayers/audioplayers.dart';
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
  _refreshFromDisk();
 }

 Future<void> _onSongTap(Song song) async {
  final playerService = widget.audioPlayerService;
  final state = playerService.player.state;

  // Same song: just toggle play/pause (do NOT record a new play)
  if (playerService.currentSong?.id == song.id &&
    (state == PlayerState.playing || state == PlayerState.paused)) {
   playerService.togglePlayPause();
   if (!mounted) return;
   setState(() {});
   return;
  }

  // New song: play it, then record playback history
  await playerService.playSong(song);
  if (!mounted) return;

  widget.musicLibraryService.resetPlaybackHistoryEveryMonth();
  widget.musicLibraryService.addPlaybackHistory(
   playbackHistoryId: '${song.id}_${DateTime.now().microsecondsSinceEpoch}',
   songId: song.id,
   listenedDuration: const Duration(seconds: 30), // placeholder until you track real duration
  );

  setState(() {});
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
   if (!mounted) return;
   ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Failed to refresh library: $e')),
   );
  }
 }

 @override
 void dispose() {
  widget.fileTransferService.dispose();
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
     MusicLibraryScreen(
      musicLibraryService: widget.musicLibraryService,
      audioPlayerService: widget.audioPlayerService,
      onRefresh: _refreshFromDisk,
     ),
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

import 'package:flutter/material.dart';
import 'package:flutter_project/service/audio_player.dart';
import 'package:flutter_project/service/music_library.dart';
import 'package:flutter_project/ui/screens/main_screen.dart';
import 'service/audio_library.dart';
import 'service/file_transfer.dart';
import 'ui/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  AudioLibraryService audioLibraryService = AudioLibraryService();
  FileTransferService fileTransferService = FileTransferService();
  AudioPlayerService audioPlayerService = AudioPlayerService();
  MusicLibraryService musicLibraryService = MusicLibraryService();

  runApp(
    MaterialApp(
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: MainScreen(audioLibraryService: audioLibraryService, fileTransferService: fileTransferService, audioPlayerService: audioPlayerService, musicLibraryService: musicLibraryService,),
    )
  );
}




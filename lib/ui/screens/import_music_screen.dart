import 'package:flutter/material.dart';
import 'package:flutter_project/service/audio_library.dart';
import 'package:flutter_project/service/file_transfer.dart';

class ImportMusicScreen extends StatefulWidget {
  const ImportMusicScreen({
    super.key,
    required this.fileTransferService,
    required this.audioLibraryService,
  });

  final FileTransferService fileTransferService;
  final AudioLibraryService audioLibraryService;

  @override
  State<ImportMusicScreen> createState() => _ImportMusicScreenState();
}

class _ImportMusicScreenState extends State<ImportMusicScreen> {
  bool running = false;
  String? localIp;

  @override
  void initState() {
    super.initState();
    running = widget.fileTransferService.server != null;
    localIp = widget.fileTransferService.localIp;
  }

  Future<void> _toggleServer() async {
    if (widget.fileTransferService.server != null) {
      await widget.fileTransferService.stop();
    } else {
      await widget.fileTransferService.start();
    }

    if (!mounted) return;
    setState(() {
      running = widget.fileTransferService.server != null;
      localIp = widget.fileTransferService.localIp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final host = localIp ?? '<phone-ip>';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              running
                  ? 'Server is running.\nOpen http://$host:8080 in your laptop browser.'
                  : 'Server is stopped.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _toggleServer,
              child: Text(running ? 'Stop Server' : 'Start Server'),
            ),
          ],
        ),
      ),
    );
  }
}
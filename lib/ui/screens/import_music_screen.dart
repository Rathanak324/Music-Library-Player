import 'dart:async';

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
  late bool _running;
  String? _localIp;

  @override
  void initState() {
    super.initState();
    _running = widget.fileTransferService.isRunning;
    _localIp = widget.fileTransferService.localIp;
    unawaited(widget.audioLibraryService.startWatchingUploads());
  }

  Future<void> _toggleServer() async {
    if (widget.fileTransferService.isRunning) {
      await widget.fileTransferService.stop();
    } else {
      await widget.fileTransferService.start();
    }

    if (!mounted) return;
    setState(() {
      _running = widget.fileTransferService.isRunning;
      _localIp = widget.fileTransferService.localIp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final host = _localIp ?? '<phone-ip>';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _running
                  ? 'Server is running.\nOpen http://$host:8080 in your laptop browser.'
                  : 'Server is stopped.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _toggleServer,
              child: Text(_running ? 'Stop Server' : 'Start Server'),
            ),
          ],
        ),
      ),
    );
  }
}
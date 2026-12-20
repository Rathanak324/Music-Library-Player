import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http_file_transfer_server/http_transfer_server.dart';

class FileTransferService {
  FileTransferService({
    Directory? outputDirectory,
    this.port = 8080,
    this.maxFileSizeMb = 100.0,
    this.deviceName = 'My Device',
    this._server,
  }) : _outputDir =
           outputDirectory ?? Directory('/storage/emulated/0/Download');

  final Directory _outputDir;
  final int port;
  final double maxFileSizeMb;
  final String deviceName;

  HttpTransferServer? _server;
  String? _localIp;

  bool get isRunning => _server != null;
  String? get localIp => _localIp;

  Future<String?> start() async {
    if (_server != null) return _localIp;

    await _outputDir.create(recursive: true);

    final server = HttpTransferServer(
      port: port,
      outputDirectory: _outputDir,
      maxFileSizeMb: maxFileSizeMb,
      deviceName: deviceName,
    );

    await server.start();
    _server = server;
    _localIp = await server.getLocalIp();
    debugPrint('Server running: http://$_localIp:$port');
    return _localIp;
  }

  Future<void> stop() async {
    final server = _server;
    if (server == null) return;

    await server.stop();
    _server = null;
    _localIp = null;
    debugPrint('Server stopped');
  }

  Future<void> dispose() async {
    await stop();
  }
}
import 'dart:io';
import 'package:http_file_transfer_server/http_transfer_server.dart';

class FileTransferService {
  final Directory _outputDir = Directory('/storage/emulated/0/Download');
  final int port = 8080;

  HttpTransferServer? server;
  String? localIp;

  Future<String?> start() async {
    if (server != null) return localIp;

    final newServer = HttpTransferServer(
      port: port,
      outputDirectory: _outputDir,
    );

    await newServer.start();
    server = newServer;
    localIp = await newServer.getLocalIp();
    return localIp;
  }

  Future<void> stop() async {
    final currentServer = server;
    if (currentServer != null) {
      await currentServer.stop();
      server = null;
      localIp = null;
    }
  }

  
}
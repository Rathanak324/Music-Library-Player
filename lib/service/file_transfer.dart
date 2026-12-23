import 'dart:io';
import 'package:http_file_transfer_server/http_transfer_server.dart';

class FileTransferService {
  HttpTransferServer? server;
  String? localIp;

  Future<String?> start() async {
    if (server != null){ 
      return localIp;
    }

    HttpTransferServer? newServer = HttpTransferServer(
      port: 8080,
      outputDirectory: Directory('/storage/emulated/0/Download'),
    );

    await newServer.start();

    server = newServer;
    localIp = await newServer.getLocalIp();
    return localIp;
  }

  Future<void> stop() async {
    HttpTransferServer? currentServer = server;
    
    if (currentServer != null) {
      await currentServer.stop();
      server = null;
      localIp = null;
    }
  } 
  
}
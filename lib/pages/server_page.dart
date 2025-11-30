import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart'; // Adicione ao pubspec: open_file: ^3.3.2
import 'package:dio/dio.dart';
import '../utils/constants.dart';

class ServerPage extends StatefulWidget {
  const ServerPage({super.key});

  @override
  State<ServerPage> createState() => _ServerPageState();
}

class _ServerPageState extends State<ServerPage> {
  bool isServerOnline = false;
  bool isLoading = false;
  List<FileSystemEntity> localFiles = [];

  // Caminho da pasta onde o Node.js está salvando (Pasta Downloads pública)
  final String localPath = "/storage/emulated/0/Download/GabrielNAS";

  @override
  void initState() {
    super.initState();
    _checkServerStatus();
    _loadLocalFiles();
  }

  // 1. Checa se o Termux está rodando
  Future<void> _checkServerStatus() async {
    setState(() => isLoading = true);
    try {
      // Tenta bater na rota de status do seu servidor
      final dio = Dio();
      // Timeout curto: se não responder em 2s, está desligado
      await dio.get(
        '${Constants.baseUrl}/Status',
        options: Options(receiveTimeout: const Duration(seconds: 2)),
      );
      setState(() => isServerOnline = true);
    } catch (e) {
      setState(() => isServerOnline = false);
    } finally {
      setState(() => isLoading = false);
    }
  }

  // 2. Lê os arquivos da pasta local do Android
  Future<void> _loadLocalFiles() async {
    // Pede permissão para ler arquivos
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
      // Para Android 11+ talvez precise de manageExternalStorage
      if (await Permission.manageExternalStorage.isDenied) {
        await Permission.manageExternalStorage.request();
      }
    }

    final dir = Directory(localPath);
    if (await dir.exists()) {
      setState(() {
        // Pega os arquivos e ordena do mais recente para o mais antigo
        localFiles = dir.listSync()
          ..sort(
            (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
          );
      });
    } else {
      // Se a pasta não existe, cria (embora o Node deva criar)
      await dir.create(recursive: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Painel do Servidor NAS"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _checkServerStatus();
              _loadLocalFiles();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // === ÁREA DE STATUS (O BOTÃO START/STOP VISUAL) ===
          Container(
            padding: const EdgeInsets.all(20),
            color: isServerOnline ? Colors.green.shade100 : Colors.red.shade100,
            child: Row(
              children: [
                Icon(
                  isServerOnline ? Icons.check_circle : Icons.error,
                  color: isServerOnline ? Colors.green : Colors.red,
                  size: 40,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isServerOnline ? "NAS ONLINE" : "NAS OFFLINE",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        isServerOnline
                            ? "O servidor está rodando no Termux."
                            : "Abra o Termux e rode 'node dist/server.js'",
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "Arquivos na Memória do Celular:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          // === LISTA DE ARQUIVOS LOCAIS ===
          Expanded(
            child: localFiles.isEmpty
                ? const Center(
                    child: Text("Nenhum arquivo na pasta Downloads/GabrielNAS"),
                  )
                : ListView.builder(
                    itemCount: localFiles.length,
                    itemBuilder: (context, index) {
                      final file = localFiles[index];
                      final name = file.path.split('/').last;
                      return ListTile(
                        leading: const Icon(
                          Icons.folder_shared,
                          color: Colors.orange,
                        ),
                        title: Text(name),
                        subtitle: Text(file.statSync().modified.toString()),
                        onTap: () {
                          // Abre o arquivo usando o app padrão do Android
                          OpenFile.open(file.path);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

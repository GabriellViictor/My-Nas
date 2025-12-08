import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Importante para copiar o IP
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart'; // Mantenha se ainda usar para outras coisas

class ServerPage extends StatefulWidget {
  const ServerPage({super.key});

  @override
  State<ServerPage> createState() => _ServerPageState();
}

class _ServerPageState extends State<ServerPage> {
  bool isServerOnline = false;
  bool isLoading = false;
  String myIp = "Carregando...";
  List<FileSystemEntity> localFiles = [];
  final String localPath = "/storage/emulated/0/Download/MyNas";
  
  @override
  void initState() {
    super.initState();
    _getDeviceIp();
    _checkServerStatus();
    _loadLocalFiles();
  }

  // Tenta descobrir o IP do próprio dispositivo (Visual apenas)
  Future<void> _getDeviceIp() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            setState(() {
              // Assume que a porta é 3000 (padrão do seu node)
              myIp = "http://${addr.address}:3000";
            });
            return;
          }
        }
      }
    } catch (e) {
      setState(() => myIp = "Não identificado");
    }
  }

  Future<void> _checkServerStatus() async {
    setState(() => isLoading = true);
    // Aqui usamos localhost pois o ServerPage roda no MESMO celular que o servidor
    try {
      final dio = Dio();
      await dio.get('http://localhost:3000/Status',
          options: Options(receiveTimeout: const Duration(seconds: 2)));
      setState(() => isServerOnline = true);
    } catch (e) {
      setState(() => isServerOnline = false);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadLocalFiles() async {
    var status = await Permission.storage.status;
    if (!status.isGranted) await Permission.storage.request();
    
    final dir = Directory(localPath);
    if (await dir.exists()) {
      setState(() {
        localFiles = dir.listSync()
          ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Modo Servidor (NAS)"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // === CARTÃO DE STATUS ===
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Ícone de Power
                GestureDetector(
                  onTap: _checkServerStatus,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isServerOnline ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      border: Border.all(
                        color: isServerOnline ? Colors.green : Colors.red,
                        width: 3,
                      ),
                    ),
                    child: Icon(
                      Icons.power_settings_new,
                      size: 50,
                      color: isServerOnline ? Colors.green : Colors.red,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isServerOnline ? "O NAS ESTÁ LIGADO" : "O NAS ESTÁ DESLIGADO",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  isServerOnline 
                    ? "Outros dispositivos podem se conectar." 
                    : "Rode 'node dist/server.js' no Termux.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const Divider(height: 30),
                // Exibição do IP
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Seu Endereço IP:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(myIp, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, color: Colors.blue),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: myIp));
                        ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text("IP copiado para a área de transferência!")),
                        );
                      },
                    )
                  ],
                )
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Arquivos Hospedados (Pasta Local)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),

          // === LISTA DE ARQUIVOS ===
          Expanded(
            child: Container(
              color: Colors.white,
              child: localFiles.isEmpty
                  ? Center(child: Text("Nenhum arquivo em $localPath", textAlign: TextAlign.center))
                  : ListView.separated(
                      itemCount: localFiles.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final file = localFiles[index];
                        final name = file.path.split('/').last;
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.blueGrey,
                            child: Icon(Icons.folder, color: Colors.white),
                          ),
                          title: Text(name),
                          trailing: const Icon(Icons.open_in_new, size: 18),
                          onTap: () => OpenFile.open(file.path),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
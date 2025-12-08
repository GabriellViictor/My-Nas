import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para copiar o IP
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:permission_handler/permission_handler.dart'; // <--- ADICIONEI ESTE IMPORT
import 'dart:io'; // Para pegar o IP do dispositivo
import 'dart:async';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _ipController = TextEditingController();
  
  // Variáveis de Estado
  bool isServerRunning = false;
  String myDeviceIp = "Carregando...";
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadIp();         // Carrega IP salvo (Modo Cliente)
    _getDeviceIp();    // Descobre IP local (Modo Servidor)
    _checkServiceStatus(); // Vê se o servidor já está rodando
    
    // Atualiza o status a cada 2 segundos para refletir mudanças
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _checkServiceStatus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // === MÉTODOS AUXILIARES ===

  _loadIp() async {
    final prefs = await SharedPreferences.getInstance();
    String ip = prefs.getString('server_ip') ?? 'http://192.168.0.8:3000';
    _ipController.text = ip;
  }

  _saveIp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_ip', _ipController.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("IP do Cliente salvo!")),
      );
    }
  }

  _getDeviceIp() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            setState(() => myDeviceIp = "http://${addr.address}:3000");
            return;
          }
        }
      }
    } catch (e) {
      setState(() => myDeviceIp = "Não identificado");
    }
  }

  Future<void> _checkServiceStatus() async {
    final service = FlutterBackgroundService();
    var isRunning = await service.isRunning();
    if (mounted && isRunning != isServerRunning) {
      setState(() {
        isServerRunning = isRunning;
      });
    }
  }

  Future<void> _toggleServer() async {
    final service = FlutterBackgroundService();
    var isRunning = await service.isRunning();
    
    if (isRunning) {
      service.invoke("stopService");
    } else {
      // ANTES DE INICIAR, VERIFICA PERMISSÃO
      if (await Permission.notification.request().isGranted) {
        await service.startService();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Você precisa permitir notificações para o servidor rodar!")),
          );
        }
      }
    }
    
    await Future.delayed(const Duration(milliseconds: 500));
    _checkServiceStatus();
  }

  // === INTERFACE ===

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Configurações")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BLOCO 1: MODO CLIENTE ---
            const Text(
              "Conectar a outro celular (Cliente)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _ipController,
              decoration: const InputDecoration(
                labelText: "IP do Servidor NAS",
                hintText: "Ex: http://192.168.0.15:3000",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveIp,
                child: const Text("Salvar IP"),
              ),
            ),

            const Divider(height: 40, thickness: 2),

            // --- BLOCO 2: MODO SERVIDOR ---
            const Text(
              "Transformar este celular em NAS",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isServerRunning ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: isServerRunning ? Colors.green : Colors.red),
              ),
              child: Column(
                children: [
                  Icon(
                    isServerRunning ? Icons.check_circle : Icons.power_off,
                    size: 50,
                    color: isServerRunning ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isServerRunning ? "SERVIDOR ONLINE" : "SERVIDOR DESLIGADO",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  const SizedBox(height: 10),
                  if (isServerRunning) ...[
                    const Text("Outros dispositivos podem conectar em:"),
                    const SizedBox(height: 5),
                    InkWell(
                      onTap: () {
                         Clipboard.setData(ClipboardData(text: myDeviceIp));
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text("IP copiado!")),
                         );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(myDeviceIp, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            const Icon(Icons.copy, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            // Botão Gigante de Ligar/Desligar
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isServerRunning ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: Icon(isServerRunning ? Icons.stop : Icons.play_arrow),
                label: Text(
                  isServerRunning ? "DESLIGAR SERVIDOR" : "LIGAR SERVIDOR",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: _toggleServer,
              ),
            ),
            
            const SizedBox(height: 20),
            const Text(
              "Nota: Ao ligar, uma notificação aparecerá para manter o servidor rodando mesmo com o app fechado.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
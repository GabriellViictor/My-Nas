import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart'; // Vamos precisar ajustar esse arquivo

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _ipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadIp();
  }

  _loadIp() async {
    final prefs = await SharedPreferences.getInstance();
    // Pega o IP salvo ou usa um padrão
    String ip = prefs.getString('server_ip') ?? 'http://192.168.0.15:3000';
    _ipController.text = ip;
  }

  _saveIp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_ip', _ipController.text);

    // Mostra aviso
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("IP Salvo! Reinicie o app para aplicar.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Configurações")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text("Endereço do Servidor NAS:"),
            TextField(
              controller: _ipController,
              decoration: const InputDecoration(
                hintText: "Ex: http://192.168.0.15:3000",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveIp,
              child: const Text("Salvar Novo IP"),
            ),
            const Divider(height: 40),
            // Aqui você pode colocar o botão para abrir a ServerPage (Admin)
            ListTile(
              leading: const Icon(Icons.dns),
              title: const Text("Painel de Admin (Servidor Local)"),
              subtitle: const Text("Clique apenas se este celular for o NAS"),
              onTap: () {
                // Navegar para ServerPage...
              },
            ),
          ],
        ),
      ),
    );
  }
}

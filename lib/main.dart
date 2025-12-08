import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'bloc/nas_controller.dart';
import 'pages/main_screen.dart';
import 'utils/background_service.dart';

void main() async {
  // Garante que o Flutter está pronto antes de rodar código nativo
  WidgetsFlutterBinding.ensureInitialized();
  
  // Pede permissão de notificação (Necessário para o Background Service no Android 13+)
  await Permission.notification.request();

  // Pede permissão de armazenamento (Essencial para ler/gravar arquivos)
  await Permission.storage.request();
  await Permission.manageExternalStorage.request(); 
  
  // Inicializa a configuração do serviço (mas não liga o servidor ainda)
  await initializeService();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => NasController())],
      child: MaterialApp(
        title: 'Gabriel NAS',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const MainScreen(), 
      ),
    );
  }
}
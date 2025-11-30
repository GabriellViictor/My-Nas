import 'package:flutter/material.dart';
import 'package:meu_nas_app/pages/main_screen.dart';
import 'package:provider/provider.dart';
import '../bloc/nas_controller.dart';
import 'pages/HomePage.dart'; // Verifique se o nome do arquivo está certo

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // O Provider tem que estar AQUI, antes do MaterialApp
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => NasController())],
      child: MaterialApp(
        title: 'Gabriel NAS',
        debugShowCheckedModeBanner: false, // Remove a faixinha "Debug"
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const MainScreen(), // <--- MUDE AQUI (Era HomePage)
        initialRoute: '/',
        routes: {'/': (context) => const HomePage()},
      ),
    );
  }
}

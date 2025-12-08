import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'bloc/nas_controller.dart';
import 'pages/main_screen.dart'; 

void main() {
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
        // CORREÇÃO: Apenas 'home'. Removi 'routes' e 'initialRoute'.
        home: const MainScreen(), 
      ),
    );
  }
}
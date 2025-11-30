// pages/main_screen.dart
import 'package:flutter/material.dart';
import 'homePage.dart'; // Sua página atual de lista
import 'gallery_page.dart'; // Uma nova página só para Grid
import 'settings_page.dart'; // Nova página de config

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // As telas que vamos alternar
  final List<Widget> _screens = [
    const GalleryPage(), // Vamos criar (Grade)
    const HomePage(), // Sua atual (Lista)
    const SettingsPage(), // Vamos criar (IP)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.photo_library),
            label: 'Galeria',
          ),
          NavigationDestination(icon: Icon(Icons.folder), label: 'Arquivos'),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Configurações',
          ),
        ],
      ),
    );
  }
}
